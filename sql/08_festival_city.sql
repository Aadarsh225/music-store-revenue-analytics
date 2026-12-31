-- Festival city recommendation.
-- Each city gets three scores from 0 to 1:
--   revenue:   its revenue compared with the lowest and highest city
--   customers: its customer count compared with the lowest and highest city
--   growth:    2019-2020 revenue compared with 2017-2018. A fall of 100% scores 0,
--              no change scores 0.5, and growth of 100% or more scores 1.
-- Two-year periods are used because one city has only a few orders a year.
-- Base weights: revenue 50%, customers 30%, growth 20%. Growth has the lowest weight
-- because it is the least reliable measure with so few customers.

CREATE OR REPLACE VIEW reporting.city_scores AS
WITH by_city AS (
    SELECT f.billing_city, f.billing_country,
           SUM(f.revenue) AS revenue,
           COUNT(DISTINCT f.customer_id) AS customers,
           COALESCE(SUM(f.revenue) FILTER (WHERE d.year IN (2017, 2018)), 0) AS revenue_2017_18,
           COALESCE(SUM(f.revenue) FILTER (WHERE d.year IN (2019, 2020)), 0) AS revenue_2019_20
    FROM reporting.fact_sales f
    JOIN reporting.dim_date d USING (date_key)
    GROUP BY f.billing_city, f.billing_country
),
with_growth AS (
    SELECT *, revenue_2019_20 / NULLIF(revenue_2017_18, 0) - 1 AS growth FROM by_city
)
SELECT billing_city, billing_country, revenue, customers, revenue_2017_18, revenue_2019_20,
       ROUND(100 * growth, 1) AS growth_pct,
       (revenue - MIN(revenue) OVER ()) / (MAX(revenue) OVER () - MIN(revenue) OVER ()) AS revenue_score,
       (customers - MIN(customers) OVER ())::numeric / (MAX(customers) OVER () - MIN(customers) OVER ()) AS customer_score,
       -- A city with no 2017-2018 sales has no growth rate, so it gets the neutral score.
       COALESCE((LEAST(growth, 1) + 1) / 2, 0.5) AS growth_score
FROM with_growth;

-- 1. Which city scores highest with the base weights?
WITH scored AS (
    SELECT *, 0.5 * revenue_score + 0.3 * customer_score + 0.2 * growth_score AS score
    FROM reporting.city_scores
),
ranked AS (
    SELECT RANK() OVER (ORDER BY score DESC) AS city_rank, * FROM scored
)
SELECT city_rank, billing_city, billing_country, revenue, customers, growth_pct,
       ROUND(revenue_score, 2) AS revenue_score,
       ROUND(customer_score, 2) AS customer_score,
       ROUND(growth_score, 2) AS growth_score,
       ROUND(score, 3) AS score
FROM ranked
WHERE city_rank <= 10
ORDER BY city_rank, billing_city;

-- 2. Does the winner change when the weights change?
-- Tests every mix of the three weights in steps of 10% (66 mixes). Ties count for each city.
WITH steps AS (
    SELECT generate_series(0, 10) AS n
),
mixes AS (
    SELECT r.n / 10.0 AS w_revenue, c.n / 10.0 AS w_customers, (10 - r.n - c.n) / 10.0 AS w_growth
    FROM steps r CROSS JOIN steps c
    WHERE r.n + c.n <= 10
),
ranked AS (
    SELECT m.*, s.billing_city,
           RANK() OVER (
               PARTITION BY m.w_revenue, m.w_customers
               ORDER BY m.w_revenue * s.revenue_score + m.w_customers * s.customer_score
                        + m.w_growth * s.growth_score DESC
           ) AS city_rank
    FROM mixes m CROSS JOIN reporting.city_scores s
)
SELECT billing_city,
       COUNT(*) AS mixes_won,
       (SELECT COUNT(*) FROM mixes) AS mixes_tested,
       ROUND(100 * MIN(w_revenue)) || '-' || ROUND(100 * MAX(w_revenue)) || '%' AS revenue_weight_range,
       ROUND(100 * MIN(w_growth)) || '-' || ROUND(100 * MAX(w_growth)) || '%' AS growth_weight_range
FROM ranked
WHERE city_rank = 1
GROUP BY billing_city
ORDER BY mixes_won DESC, billing_city;

-- 3. Does the winner depend on one person? Remove each city's best customer and compare again.
WITH by_customer AS (
    SELECT billing_city, billing_country, customer_id, SUM(revenue) AS revenue,
           ROW_NUMBER() OVER (PARTITION BY billing_city, billing_country ORDER BY SUM(revenue) DESC, customer_id) AS position
    FROM reporting.fact_sales
    GROUP BY billing_city, billing_country, customer_id
)
SELECT RANK() OVER (ORDER BY SUM(revenue) FILTER (WHERE position > 1) DESC) AS rank_without_best,
       billing_city, SUM(revenue) AS revenue,
       MAX(revenue) AS best_customer,
       SUM(revenue) FILTER (WHERE position > 1) AS revenue_without_best
FROM by_customer
GROUP BY billing_city, billing_country
HAVING COUNT(*) > 1
ORDER BY rank_without_best;

-- 4. Which genres do customers buy in the top five cities?
WITH top_cities AS (
    SELECT billing_city, billing_country,
           RANK() OVER (ORDER BY 0.5 * revenue_score + 0.3 * customer_score + 0.2 * growth_score DESC) AS city_rank
    FROM reporting.city_scores
),
genres AS (
    SELECT c.city_rank, c.billing_city, t.genre, SUM(f.quantity) AS units,
           ROUND(100.0 * SUM(f.quantity) / SUM(SUM(f.quantity)) OVER (PARTITION BY c.billing_city), 1) AS share_pct,
           RANK() OVER (PARTITION BY c.billing_city ORDER BY SUM(f.quantity) DESC) AS genre_rank
    FROM top_cities c
    JOIN reporting.fact_sales f USING (billing_city, billing_country)
    JOIN reporting.dim_track t USING (track_id)
    WHERE c.city_rank <= 5
    GROUP BY c.city_rank, c.billing_city, t.genre
)
SELECT city_rank, billing_city, genre_rank, genre, units, share_pct
FROM genres
WHERE genre_rank <= 3
ORDER BY city_rank, genre_rank, genre;

-- 5. Are the customers in the leading cities still buying?
SELECT s.billing_city, r.customer_name, r.last_order, r.recency_days, r.revenue, r.status
FROM reporting.city_scores s
JOIN reporting.customer_rfm r ON r.city = s.billing_city AND r.country = s.billing_country
WHERE s.customers > 1
ORDER BY s.revenue DESC, s.billing_city, r.revenue DESC;
