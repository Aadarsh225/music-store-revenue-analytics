-- Support rep analysis. KPI formulas are in docs/kpi_definitions.md.
-- Sales are credited to each customer's current rep, because earlier reps are not recorded.

-- 1. How do the reps compare, before and after allowing for customers and tenure?
WITH ref AS (
    SELECT MAX(date_key) AS ref_date FROM reporting.fact_sales
),
by_rep AS (
    SELECT e.employee_name, e.hire_date,
           ROUND((r.ref_date - e.hire_date) / 30.44, 1) AS tenure_months,
           COUNT(DISTINCT f.customer_id) AS customers,
           COUNT(DISTINCT f.invoice_id) AS orders,
           SUM(f.revenue) AS revenue,
           COALESCE(SUM(f.revenue) FILTER (WHERE f.date_key < e.hire_date), 0) AS revenue_before_hire,
           SUM(f.revenue) FILTER (WHERE f.date_key >= e.hire_date) AS revenue_since_hire
    FROM reporting.fact_sales f
    JOIN reporting.dim_employee e USING (employee_id)
    CROSS JOIN ref r
    GROUP BY e.employee_id, e.employee_name, e.hire_date, r.ref_date
)
SELECT employee_name, hire_date, tenure_months, customers, orders, revenue,
       ROUND(100 * revenue / SUM(revenue) OVER (), 1) AS share_pct,
       ROUND(revenue / customers, 2) AS revenue_per_customer,
       ROUND(revenue / orders, 2) AS avg_order_value,
       revenue_before_hire, revenue_since_hire,
       ROUND(revenue_since_hire / tenure_months, 2) AS revenue_per_tenure_month,
       ROUND(revenue_since_hire / tenure_months / customers, 2) AS per_month_per_customer
FROM by_rep
ORDER BY revenue DESC;

-- 2. How do they compare over the same period, once all three were employed?
WITH shared_period AS (
    SELECT MAX(e.hire_date) AS start_date
    FROM reporting.dim_employee e
    WHERE EXISTS (SELECT 1 FROM reporting.fact_sales f WHERE f.employee_id = e.employee_id)
),
assigned AS (
    SELECT employee_id, COUNT(DISTINCT customer_id) AS customers
    FROM reporting.fact_sales GROUP BY employee_id
)
SELECT e.employee_name, p.start_date AS period_start, a.customers,
       COUNT(DISTINCT f.invoice_id) AS orders,
       SUM(f.revenue) AS revenue,
       ROUND(SUM(f.revenue) / a.customers, 2) AS revenue_per_customer,
       ROUND(COUNT(DISTINCT f.invoice_id)::numeric / a.customers, 1) AS orders_per_customer,
       ROUND(SUM(f.revenue) / COUNT(DISTINCT f.invoice_id), 2) AS avg_order_value
FROM reporting.fact_sales f
JOIN reporting.dim_employee e USING (employee_id)
JOIN assigned a USING (employee_id)
CROSS JOIN shared_period p
WHERE f.date_key >= p.start_date
GROUP BY e.employee_id, e.employee_name, p.start_date, a.customers
ORDER BY revenue DESC;

-- 3. How much do customers differ within each rep's own list?
SELECT e.employee_name,
       COUNT(*) AS customers,
       MIN(r.revenue) AS lowest,
       ROUND(AVG(r.revenue), 2) AS average,
       MAX(r.revenue) AS highest,
       ROUND(STDDEV_SAMP(r.revenue), 2) AS std_dev,
       COUNT(*) FILTER (WHERE r.status = 'Churn risk') AS churn_risk
FROM reporting.customer_rfm r
JOIN customer c USING (customer_id)
JOIN reporting.dim_employee e ON e.employee_id = c.support_rep_id
GROUP BY e.employee_id, e.employee_name
ORDER BY average DESC;
