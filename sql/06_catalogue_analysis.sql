-- Catalogue analysis. KPI formulas are in docs/kpi_definitions.md.

-- 1. Which genres sell, and how much of each genre's catalogue has ever sold?
WITH catalogue AS (
    SELECT genre, COUNT(*) AS tracks FROM reporting.dim_track GROUP BY genre
),
sales AS (
    SELECT t.genre, SUM(f.revenue) AS revenue, SUM(f.quantity) AS units,
           COUNT(DISTINCT f.track_id) AS tracks_sold,
           COUNT(DISTINCT f.customer_id) AS customers
    FROM reporting.fact_sales f
    JOIN reporting.dim_track t USING (track_id)
    GROUP BY t.genre
)
SELECT RANK() OVER (ORDER BY COALESCE(revenue, 0) DESC) AS revenue_rank,
       genre, COALESCE(revenue, 0) AS revenue,
       ROUND(100 * COALESCE(revenue, 0) / SUM(revenue) OVER (), 1) AS revenue_share_pct,
       tracks,
       ROUND(100.0 * tracks / SUM(tracks) OVER (), 1) AS catalogue_share_pct,
       ROUND(100.0 * COALESCE(tracks_sold, 0) / tracks, 1) AS tracks_sold_pct,
       ROUND(COALESCE(units, 0)::numeric / tracks, 2) AS units_per_track,
       COALESCE(customers, 0) AS customers
FROM catalogue
LEFT JOIN sales USING (genre)
ORDER BY revenue_rank, genre;

-- 2. What are the top genres in each country? Ties share a rank.
WITH by_country AS (
    SELECT f.billing_country, t.genre, SUM(f.quantity) AS units,
           RANK() OVER (PARTITION BY f.billing_country ORDER BY SUM(f.quantity) DESC) AS genre_rank,
           ROUND(100.0 * SUM(f.quantity) / SUM(SUM(f.quantity)) OVER (PARTITION BY f.billing_country), 1) AS share_pct
    FROM reporting.fact_sales f
    JOIN reporting.dim_track t USING (track_id)
    GROUP BY f.billing_country, t.genre
),
country_size AS (
    SELECT billing_country, COUNT(DISTINCT customer_id) AS customers
    FROM reporting.fact_sales GROUP BY billing_country
)
SELECT b.billing_country, s.customers,
       STRING_AGG(b.genre || ' (' || b.units || ', ' || b.share_pct || '%)', '; ' ORDER BY b.genre_rank, b.genre)
           FILTER (WHERE genre_rank = 1) AS top_genre,
       STRING_AGG(b.genre || ' (' || b.units || ', ' || b.share_pct || '%)', '; ' ORDER BY b.genre_rank, b.genre)
           FILTER (WHERE genre_rank = 2) AS second_genre
FROM by_country b
JOIN country_size s USING (billing_country)
GROUP BY b.billing_country, s.customers
ORDER BY s.customers DESC, b.billing_country;

-- 3. Who are the top artists?
WITH by_artist AS (
    SELECT t.artist_name, SUM(f.revenue) AS revenue,
           COUNT(DISTINCT f.customer_id) AS customers,
           STRING_AGG(DISTINCT t.genre, ', ') AS genres,
           RANK() OVER (ORDER BY SUM(f.revenue) DESC) AS revenue_rank
    FROM reporting.fact_sales f
    JOIN reporting.dim_track t USING (track_id)
    GROUP BY t.artist_id, t.artist_name
)
SELECT revenue_rank, artist_name, genres, revenue,
       ROUND(100 * revenue / (SELECT SUM(revenue) FROM reporting.fact_sales), 1) AS share_pct,
       customers
FROM by_artist
WHERE revenue_rank <= 10
ORDER BY revenue_rank, artist_name;

-- 4. How much of the catalogue has never sold, and does list price matter?
WITH track_sales AS (
    SELECT t.track_id, t.list_price,
           EXISTS (SELECT 1 FROM reporting.fact_sales f WHERE f.track_id = t.track_id) AS has_sold
    FROM reporting.dim_track t
)
SELECT COALESCE(list_price::text, 'All tracks') AS list_price,
       COUNT(*) AS tracks,
       COUNT(*) FILTER (WHERE NOT has_sold) AS never_sold,
       ROUND(100.0 * COUNT(*) FILTER (WHERE NOT has_sold) / COUNT(*), 1) AS never_sold_pct
FROM track_sales
GROUP BY ROLLUP (list_price)
ORDER BY list_price;

-- 5. Which albums have never sold a track? (largest 10; ties included)
WITH album_sales AS (
    SELECT t.album_id, t.album_title, t.artist_name, MIN(t.genre) AS genre,
           COUNT(DISTINCT t.track_id) AS tracks, COUNT(f.invoice_line_id) AS units
    FROM reporting.dim_track t
    LEFT JOIN reporting.fact_sales f USING (track_id)
    GROUP BY t.album_id, t.album_title, t.artist_name
),
unsold AS (
    SELECT RANK() OVER (ORDER BY tracks DESC) AS size_rank,
           COUNT(*) OVER () AS unsold_albums,
           SUM(tracks) OVER () AS tracks_on_unsold_albums,
           album_title, artist_name, genre, tracks
    FROM album_sales WHERE units = 0
)
SELECT * FROM unsold WHERE size_rank <= 10 ORDER BY size_rank, album_title;

-- 6. Do customers buy full albums or single tracks?
-- An order is an album order if it contains every track of at least one album.
-- Albums with fewer than 3 tracks are ignored, because buying one or two tracks
-- does not show that the customer wanted an album.
CREATE OR REPLACE VIEW reporting.order_type AS
WITH album_size AS (
    SELECT album_id, COUNT(*) AS tracks FROM reporting.dim_track GROUP BY album_id
),
bought AS (
    SELECT f.invoice_id, t.album_id, COUNT(DISTINCT f.track_id) AS tracks_bought
    FROM reporting.fact_sales f
    JOIN reporting.dim_track t USING (track_id)
    GROUP BY f.invoice_id, t.album_id
)
SELECT b.invoice_id,
       CASE WHEN BOOL_OR(b.tracks_bought = a.tracks AND a.tracks >= 3)
            THEN 'Full album' ELSE 'Individual tracks' END AS order_type
FROM bought b
JOIN album_size a USING (album_id)
GROUP BY b.invoice_id;

SELECT o.order_type,
       COUNT(DISTINCT f.invoice_id) AS orders,
       ROUND(100.0 * COUNT(DISTINCT f.invoice_id) / SUM(COUNT(DISTINCT f.invoice_id)) OVER (), 1) AS order_share_pct,
       SUM(f.revenue) AS revenue,
       ROUND(100 * SUM(f.revenue) / SUM(SUM(f.revenue)) OVER (), 1) AS revenue_share_pct,
       ROUND(SUM(f.revenue) / COUNT(DISTINCT f.invoice_id), 2) AS avg_order_value,
       COUNT(DISTINCT f.customer_id) AS customers
FROM reporting.fact_sales f
JOIN reporting.order_type o USING (invoice_id)
GROUP BY o.order_type
ORDER BY o.order_type;
