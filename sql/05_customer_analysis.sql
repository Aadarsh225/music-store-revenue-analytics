-- Customer analysis. KPI formulas are in docs/kpi_definitions.md.
-- The reference date is the last invoice date, not today's date.

-- 1. Which customers are most valuable, and which segment is each one in?
-- Scores run from 1 to 3 (3 is best). NTILE splits customers into three near-equal groups,
-- and customer_id breaks ties so the result is the same on every run.
CREATE OR REPLACE VIEW reporting.customer_rfm AS
WITH ref AS (
    SELECT MAX(date_key) AS ref_date FROM reporting.fact_sales
),
base AS (
    SELECT f.customer_id,
           MAX(f.date_key) AS last_order,
           r.ref_date - MAX(f.date_key) AS recency_days,
           COUNT(DISTINCT f.invoice_id) AS orders,
           SUM(f.revenue) AS revenue
    FROM reporting.fact_sales f
    CROSS JOIN ref r
    GROUP BY f.customer_id, r.ref_date
),
scored AS (
    SELECT base.*,
           NTILE(3) OVER (ORDER BY recency_days DESC, customer_id) AS r_score,
           NTILE(3) OVER (ORDER BY orders, customer_id) AS f_score,
           NTILE(3) OVER (ORDER BY revenue, customer_id) AS m_score
    FROM base
)
SELECT s.customer_id, c.customer_name, c.city, c.country,
       s.last_order, s.recency_days, s.orders, s.revenue,
       s.r_score, s.f_score, s.m_score,
       CASE WHEN s.recency_days <= 180 THEN 'Active' ELSE 'Churn risk' END AS status,
       CASE
           WHEN s.recency_days > 180 AND s.m_score = 3 THEN 'High value at risk'
           WHEN s.recency_days > 180 THEN 'At risk'
           WHEN s.m_score = 3 AND s.f_score = 3 THEN 'Champions'
           WHEN s.m_score >= 2 OR s.f_score >= 2 THEN 'Core'
           ELSE 'Low engagement'
       END AS segment
FROM scored s
JOIN reporting.dim_customer c USING (customer_id);

SELECT segment,
       COUNT(*) AS customers,
       SUM(revenue) AS revenue,
       ROUND(100 * SUM(revenue) / SUM(SUM(revenue)) OVER (), 1) AS revenue_share_pct,
       ROUND(AVG(revenue), 2) AS revenue_per_customer,
       ROUND(AVG(orders), 1) AS avg_orders,
       ROUND(AVG(recency_days)) AS avg_recency_days
FROM reporting.customer_rfm
GROUP BY segment
ORDER BY revenue DESC;

-- 2. Who is slipping away? Highest past revenue first.
SELECT RANK() OVER (ORDER BY revenue DESC) AS value_rank,
       customer_name, city, country, last_order, recency_days, orders, revenue, segment
FROM reporting.customer_rfm
WHERE status = 'Churn risk'
ORDER BY value_rank, customer_name;

-- 3. How many customers are active, and how much past revenue do the at-risk ones represent?
SELECT status, COUNT(*) AS customers, SUM(revenue) AS revenue,
       ROUND(100 * SUM(revenue) / SUM(SUM(revenue)) OVER (), 1) AS revenue_share_pct
FROM reporting.customer_rfm
GROUP BY status
ORDER BY status;

-- 4. How often do customers buy again?
WITH orders AS (
    SELECT DISTINCT customer_id, invoice_id, date_key FROM reporting.fact_sales
),
sequenced AS (
    SELECT customer_id, date_key,
           LEAD(date_key) OVER (PARTITION BY customer_id ORDER BY date_key, invoice_id) AS next_order,
           MAX(date_key) OVER () AS ref_date
    FROM orders
),
lifetime AS (
    SELECT customer_id, COUNT(*) AS orders FROM orders GROUP BY customer_id
)
SELECT 'Lifetime: customers with 2+ orders' AS measure,
       COUNT(*) FILTER (WHERE orders >= 2) AS repeated, COUNT(*) AS total,
       ROUND(100.0 * COUNT(*) FILTER (WHERE orders >= 2) / COUNT(*), 1) AS rate_pct
FROM lifetime
UNION ALL
SELECT * FROM (
    SELECT 'Orders in ' || EXTRACT(year FROM date_key) || ' followed by another within 90 days',
           COUNT(*) FILTER (WHERE next_order - date_key <= 90), COUNT(*),
           ROUND(100.0 * COUNT(*) FILTER (WHERE next_order - date_key <= 90) / COUNT(*), 1)
    FROM sequenced
    WHERE date_key <= ref_date - 90
    GROUP BY EXTRACT(year FROM date_key)
    ORDER BY EXTRACT(year FROM date_key)
) AS by_year
UNION ALL
SELECT 'All orders followed by another within 90 days',
       COUNT(*) FILTER (WHERE next_order - date_key <= 90), COUNT(*),
       ROUND(100.0 * COUNT(*) FILTER (WHERE next_order - date_key <= 90) / COUNT(*), 1)
FROM sequenced
WHERE date_key <= ref_date - 90;

-- 5. Do customers keep buying after they join? Cohort = quarter of first order.
-- Each column is the share of the cohort that ordered in a given year since joining.
-- NULL means the cohort has not had that full year yet.
-- The data starts in January 2017, so early cohorts may include customers who joined before then.
WITH orders AS (
    SELECT DISTINCT customer_id, invoice_id, date_key FROM reporting.fact_sales
),
firsts AS (
    SELECT customer_id, MIN(date_key) AS first_order,
           date_trunc('quarter', MIN(date_key))::date AS cohort
    FROM orders GROUP BY customer_id
),
activity AS (
    SELECT DISTINCT f.cohort, o.customer_id,
           EXTRACT(year FROM age(o.date_key, f.first_order))::integer AS year_no
    FROM orders o JOIN firsts f USING (customer_id)
),
cohorts AS (
    SELECT cohort, COUNT(*) AS customers, MAX(first_order) AS last_joined FROM firsts GROUP BY cohort
),
ref AS (SELECT MAX(date_key) AS ref_date FROM orders)
SELECT c.cohort, c.customers,
       CASE WHEN c.last_joined + INTERVAL '1 year' <= r.ref_date THEN ROUND(100.0 * COUNT(*) FILTER (WHERE a.year_no = 0) / c.customers) END AS year_1_pct,
       CASE WHEN c.last_joined + INTERVAL '2 years' <= r.ref_date THEN ROUND(100.0 * COUNT(*) FILTER (WHERE a.year_no = 1) / c.customers) END AS year_2_pct,
       CASE WHEN c.last_joined + INTERVAL '3 years' <= r.ref_date THEN ROUND(100.0 * COUNT(*) FILTER (WHERE a.year_no = 2) / c.customers) END AS year_3_pct
FROM cohorts c
JOIN activity a USING (cohort)
CROSS JOIN ref r
GROUP BY c.cohort, c.customers, c.last_joined, r.ref_date
ORDER BY c.cohort;

-- 6. How much revenue comes from the top 20% of customers?
WITH ranked AS (
    SELECT revenue,
           ROW_NUMBER() OVER (ORDER BY revenue DESC, customer_id) AS position,
           COUNT(*) OVER () AS customers
    FROM reporting.customer_rfm
)
SELECT COUNT(*) FILTER (WHERE position <= CEIL(customers * 0.2)) AS top_customers,
       MAX(customers) AS all_customers,
       SUM(revenue) FILTER (WHERE position <= CEIL(customers * 0.2)) AS top_revenue,
       ROUND(100 * SUM(revenue) FILTER (WHERE position <= CEIL(customers * 0.2)) / SUM(revenue), 1) AS top_share_pct
FROM ranked;

-- 7. Who are the top 10 customers?
WITH ranked AS (
    SELECT RANK() OVER (ORDER BY revenue DESC) AS value_rank,
           customer_name, city, country, orders, revenue, recency_days, segment
    FROM reporting.customer_rfm
)
SELECT * FROM ranked WHERE value_rank <= 10 ORDER BY value_rank, customer_name;
