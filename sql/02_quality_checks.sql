-- Data quality checks. Each row shows one check and how many records it found.
-- "must be 0" checks would make the analysis wrong. "review" checks are explained
-- in docs/data_quality_log.md.

WITH line_totals AS (
    SELECT invoice_id, SUM(unit_price * quantity) AS line_total
    FROM invoice_line
    GROUP BY invoice_id
),
checks (category, check_name, rule, issues) AS (

    -- Missing values
    SELECT 'nulls', 'Invoices with no billing state', 'review',
           COUNT(*) FROM invoice WHERE billing_state IS NULL
    UNION ALL
    SELECT 'nulls', 'Invoices with no billing postcode', 'review',
           COUNT(*) FROM invoice WHERE billing_postal_code IS NULL
    UNION ALL
    SELECT 'nulls', 'Tracks with no composer', 'review',
           COUNT(*) FROM track WHERE composer IS NULL

    -- Duplicates (primary keys already block repeated IDs)
    UNION ALL
    SELECT 'duplicates', 'Extra customers sharing an email', 'must be 0',
           COUNT(*) - COUNT(DISTINCT LOWER(email)) FROM customer
    UNION ALL
    SELECT 'duplicates', 'Same track repeated within an invoice', 'review',
           COUNT(*) - COUNT(DISTINCT (invoice_id, track_id)) FROM invoice_line
    UNION ALL
    SELECT 'duplicates', 'Extra invoices for one customer on one day', 'review',
           COUNT(*) - COUNT(DISTINCT (customer_id, invoice_date)) FROM invoice
    UNION ALL
    SELECT 'duplicates', 'Extra tracks with the same name on one album', 'review',
           COUNT(*) - COUNT(DISTINCT (album_id, LOWER(name))) FROM track
    UNION ALL
    SELECT 'duplicates', 'Extra playlists sharing a name', 'review',
           COUNT(*) - COUNT(DISTINCT name) FROM playlist

    -- Orphans and empty parents (foreign keys already block orphan rows)
    UNION ALL
    SELECT 'orphans', 'Invoice lines with no invoice or track', 'must be 0',
           COUNT(*) FROM invoice_line il
           LEFT JOIN invoice i USING (invoice_id)
           LEFT JOIN track t USING (track_id)
           WHERE i.invoice_id IS NULL OR t.track_id IS NULL
    UNION ALL
    SELECT 'orphans', 'Invoices with no lines', 'must be 0',
           COUNT(*) FROM invoice i
           WHERE NOT EXISTS (SELECT 1 FROM invoice_line il WHERE il.invoice_id = i.invoice_id)
    UNION ALL
    SELECT 'orphans', 'Artists with no albums', 'review',
           COUNT(*) FROM artist a
           WHERE NOT EXISTS (SELECT 1 FROM album al WHERE al.artist_id = a.artist_id)
    UNION ALL
    SELECT 'orphans', 'Playlists with no tracks', 'review',
           COUNT(*) FROM playlist p
           WHERE NOT EXISTS (SELECT 1 FROM playlist_track pt WHERE pt.playlist_id = p.playlist_id)

    -- Dates
    UNION ALL
    SELECT 'dates', 'Invoices outside 2017 to 2020', 'must be 0',
           COUNT(*) FROM invoice
           WHERE invoice_date NOT BETWEEN DATE '2017-01-01' AND DATE '2020-12-31'
    UNION ALL
    SELECT 'dates', 'Employees hired before age 18', 'must be 0',
           COUNT(*) FROM employee WHERE hire_date < birthdate + INTERVAL '18 years'
    UNION ALL
    SELECT 'dates', 'Months with no invoices', 'must be 0',
           COUNT(*) FROM generate_series(DATE '2017-01-01', DATE '2020-12-01', INTERVAL '1 month') AS m(month_start)
           WHERE NOT EXISTS (SELECT 1 FROM invoice i WHERE date_trunc('month', i.invoice_date) = m.month_start)
    UNION ALL
    SELECT 'dates', 'Invoices dated before the current rep was hired', 'review',
           COUNT(*) FROM invoice i
           JOIN customer c USING (customer_id)
           JOIN employee e ON e.employee_id = c.support_rep_id
           WHERE i.invoice_date < e.hire_date

    -- Amounts and consistency
    UNION ALL
    SELECT 'amounts', 'Invoice total differs from its line items', 'must be 0',
           COUNT(*) FROM invoice i JOIN line_totals lt USING (invoice_id)
           WHERE i.total <> lt.line_total
    UNION ALL
    SELECT 'amounts', 'Lines sold at a price other than the list price', 'review',
           COUNT(*) FROM invoice_line il JOIN track t USING (track_id)
           WHERE il.unit_price <> t.unit_price
    UNION ALL
    SELECT 'consistency', 'Invoices billed to a different city or country than the customer record', 'review',
           COUNT(*) FROM invoice i JOIN customer c USING (customer_id)
           WHERE (i.billing_city, i.billing_country) IS DISTINCT FROM (c.city, c.country)
)
SELECT category, check_name, rule, issues,
       CASE WHEN issues = 0 THEN 'pass' WHEN rule = 'must be 0' THEN 'FAIL' ELSE 'review' END AS result
FROM checks
ORDER BY CASE rule WHEN 'must be 0' THEN 1 ELSE 2 END, category, check_name;
