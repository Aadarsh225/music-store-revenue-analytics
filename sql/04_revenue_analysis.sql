-- Revenue analysis. KPI formulas are in docs/kpi_definitions.md.

-- 1. How do revenue, orders and average order value change each year?
WITH yearly AS (
    SELECT d.year,
           SUM(f.revenue) AS revenue,
           COUNT(DISTINCT f.invoice_id) AS orders,
           COUNT(DISTINCT f.customer_id) AS customers
    FROM reporting.fact_sales f
    JOIN reporting.dim_date d USING (date_key)
    GROUP BY d.year
)
SELECT year, revenue, orders, customers,
       ROUND(revenue / orders, 2) AS avg_order_value,
       ROUND(100 * (revenue / LAG(revenue) OVER (ORDER BY year) - 1), 1) AS revenue_growth_pct,
       ROUND(100 * (orders::numeric / LAG(orders) OVER (ORDER BY year) - 1), 1) AS order_growth_pct
FROM yearly
ORDER BY year;

-- 2. What is the monthly trend? The 3-month average smooths out small monthly order counts.
WITH monthly AS (
    SELECT d.month_start,
           SUM(f.revenue) AS revenue,
           COUNT(DISTINCT f.invoice_id) AS orders
    FROM reporting.fact_sales f
    JOIN reporting.dim_date d USING (date_key)
    GROUP BY d.month_start
)
SELECT month_start, revenue, orders,
       ROUND(revenue / orders, 2) AS avg_order_value,
       ROUND(100 * (revenue / LAG(revenue) OVER (ORDER BY month_start) - 1), 1) AS growth_pct,
       CASE WHEN COUNT(*) OVER last_3 = 3 THEN ROUND(AVG(revenue) OVER last_3, 2) END AS avg_3_months
FROM monthly
WINDOW last_3 AS (ORDER BY month_start ROWS BETWEEN 2 PRECEDING AND CURRENT ROW)
ORDER BY month_start;

-- 3. Which countries drive revenue?
WITH by_country AS (
    SELECT billing_country,
           SUM(revenue) AS revenue,
           COUNT(DISTINCT invoice_id) AS orders,
           COUNT(DISTINCT customer_id) AS customers
    FROM reporting.fact_sales
    GROUP BY billing_country
)
SELECT RANK() OVER (ORDER BY revenue DESC) AS revenue_rank,
       billing_country, revenue,
       ROUND(100 * revenue / SUM(revenue) OVER (), 1) AS share_pct,
       ROUND(100 * SUM(revenue) OVER (ORDER BY revenue DESC, billing_country) / SUM(revenue) OVER (), 1) AS running_share_pct,
       customers,
       ROUND(revenue / customers, 2) AS revenue_per_customer,
       ROUND(revenue / orders, 2) AS avg_order_value,
       CASE WHEN customers = 1 THEN 'one customer' ELSE '' END AS small_sample
FROM by_country
ORDER BY revenue_rank, billing_country;

-- 4. Which cities drive revenue?
WITH by_city AS (
    SELECT billing_city, billing_country,
           SUM(revenue) AS revenue,
           COUNT(DISTINCT invoice_id) AS orders,
           COUNT(DISTINCT customer_id) AS customers
    FROM reporting.fact_sales
    GROUP BY billing_city, billing_country
),
ranked AS (
    SELECT RANK() OVER (ORDER BY revenue DESC) AS revenue_rank,
           billing_city, billing_country, revenue,
           ROUND(100 * revenue / SUM(revenue) OVER (), 1) AS share_pct,
           orders, customers,
           ROUND(revenue / orders, 2) AS avg_order_value
    FROM by_city
)
SELECT * FROM ranked
WHERE revenue_rank <= 10
ORDER BY revenue_rank, billing_city;

-- 5. Which countries gained or lost the most revenue between 2019 and 2020?
WITH by_year AS (
    SELECT f.billing_country,
           COALESCE(SUM(f.revenue) FILTER (WHERE d.year = 2019), 0) AS revenue_2019,
           COALESCE(SUM(f.revenue) FILTER (WHERE d.year = 2020), 0) AS revenue_2020,
           COUNT(DISTINCT f.customer_id) AS customers
    FROM reporting.fact_sales f
    JOIN reporting.dim_date d USING (date_key)
    GROUP BY f.billing_country
)
SELECT billing_country, customers, revenue_2019, revenue_2020,
       revenue_2020 - revenue_2019 AS change
FROM by_year
ORDER BY change, billing_country;
