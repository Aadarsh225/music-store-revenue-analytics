-- Star schema for analysis and Power BI: one fact view and four dimensions.
-- Safe to rerun.

CREATE SCHEMA IF NOT EXISTS reporting;

-- One row per invoice line. Revenue comes from the line, never from invoice.total.
CREATE OR REPLACE VIEW reporting.fact_sales AS
SELECT
    il.invoice_line_id,
    il.invoice_id,
    i.invoice_date                AS date_key,
    i.customer_id,
    il.track_id,
    c.support_rep_id              AS employee_id, -- current rep; earlier reps are not recorded
    i.billing_city,
    i.billing_country,
    il.quantity,
    il.unit_price,
    il.unit_price * il.quantity   AS revenue
FROM invoice_line il
JOIN invoice i USING (invoice_id)
JOIN customer c USING (customer_id);

-- One row per customer.
CREATE OR REPLACE VIEW reporting.dim_customer AS
SELECT
    customer_id,
    first_name || ' ' || last_name AS customer_name,
    company,
    city,
    state,
    country
FROM customer;

-- One row per track, including tracks that have never sold.
CREATE OR REPLACE VIEW reporting.dim_track AS
SELECT
    t.track_id,
    t.name          AS track_name,
    t.album_id,
    al.title        AS album_title,
    al.artist_id,
    ar.name         AS artist_name,
    g.name          AS genre,
    m.name          AS media_type,
    t.milliseconds,
    t.unit_price    AS list_price
FROM track t
JOIN album al USING (album_id)
JOIN artist ar USING (artist_id)
JOIN genre g USING (genre_id)
JOIN media_type m USING (media_type_id);

-- One row per employee.
CREATE OR REPLACE VIEW reporting.dim_employee AS
SELECT
    e.employee_id,
    e.first_name || ' ' || e.last_name AS employee_name,
    e.title,
    e.hire_date,
    m.first_name || ' ' || m.last_name AS manager_name
FROM employee e
LEFT JOIN employee m ON m.employee_id = e.reports_to;

-- One row per day for every full year in the data, so days without sales still appear.
CREATE OR REPLACE VIEW reporting.dim_date AS
WITH bounds AS (
    SELECT date_trunc('year', MIN(invoice_date)) AS first_day,
           date_trunc('year', MAX(invoice_date)) + INTERVAL '1 year - 1 day' AS last_day
    FROM invoice
)
SELECT
    d::date                              AS date_key,
    EXTRACT(year FROM d)::integer        AS year,
    EXTRACT(quarter FROM d)::integer     AS quarter,
    EXTRACT(month FROM d)::integer       AS month,
    to_char(d, 'Mon')                    AS month_name,
    date_trunc('month', d)::date         AS month_start
FROM bounds, generate_series(first_day, last_day, INTERVAL '1 day') AS d;
