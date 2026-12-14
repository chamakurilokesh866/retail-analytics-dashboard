-- Retail analytics queries.
-- Dialect: SQLite (strftime for dates). For PostgreSQL, replace
-- strftime('%Y-%m', order_date) with TO_CHAR(order_date, 'YYYY-MM').

-- 1. Headline KPIs ------------------------------------------------------------
SELECT
    COUNT(*)                                  AS orders,
    COUNT(DISTINCT customer_id)               AS unique_customers,
    ROUND(SUM(revenue_eur), 2)                AS total_revenue_eur,
    ROUND(SUM(profit_eur), 2)                 AS total_profit_eur,
    ROUND(SUM(profit_eur) / SUM(revenue_eur), 4) AS profit_margin,
    ROUND(AVG(revenue_eur), 2)                AS avg_order_value_eur
FROM retail_sales;

-- 2. Monthly revenue trend with month-over-month growth (window function) -----
WITH monthly AS (
    SELECT strftime('%Y-%m', order_date) AS month,
           SUM(revenue_eur)             AS revenue
    FROM retail_sales
    GROUP BY month
)
SELECT
    month,
    ROUND(revenue, 2) AS revenue_eur,
    ROUND(100.0 * (revenue - LAG(revenue) OVER (ORDER BY month))
          / LAG(revenue) OVER (ORDER BY month), 1) AS mom_growth_pct
FROM monthly
ORDER BY month;

-- 3. Category performance: revenue share and margin ---------------------------
SELECT
    category,
    COUNT(*)                                       AS orders,
    ROUND(SUM(revenue_eur), 2)                     AS revenue_eur,
    ROUND(100.0 * SUM(revenue_eur) / SUM(SUM(revenue_eur)) OVER (), 1)
                                                   AS revenue_share_pct,
    ROUND(SUM(profit_eur) / SUM(revenue_eur), 4)   AS profit_margin
FROM retail_sales
GROUP BY category
ORDER BY revenue_eur DESC;

-- 4. Region x channel revenue matrix ------------------------------------------
SELECT
    region,
    ROUND(SUM(CASE WHEN channel = 'Online' THEN revenue_eur ELSE 0 END), 2) AS online_eur,
    ROUND(SUM(CASE WHEN channel = 'Store'  THEN revenue_eur ELSE 0 END), 2) AS store_eur,
    ROUND(SUM(revenue_eur), 2)                                               AS total_eur
FROM retail_sales
GROUP BY region
ORDER BY total_eur DESC;

-- 5. Top 10 products by revenue, ranked within their category -----------------
WITH product_revenue AS (
    SELECT category, product, SUM(revenue_eur) AS revenue
    FROM retail_sales
    GROUP BY category, product
)
SELECT
    category,
    product,
    ROUND(revenue, 2) AS revenue_eur,
    RANK() OVER (PARTITION BY category ORDER BY revenue DESC) AS rank_in_category
FROM product_revenue
ORDER BY revenue_eur DESC
LIMIT 10;

-- 6. Discount impact on margin -------------------------------------------------
SELECT
    discount_rate,
    COUNT(*)                                     AS orders,
    ROUND(SUM(revenue_eur), 2)                   AS revenue_eur,
    ROUND(SUM(profit_eur) / SUM(revenue_eur), 4) AS profit_margin
FROM retail_sales
GROUP BY discount_rate
ORDER BY discount_rate;

-- 7. Customer value segments (simple RFM-style frequency/value split) ----------
WITH customers AS (
    SELECT customer_id,
           COUNT(*)          AS orders,
           SUM(revenue_eur)  AS lifetime_value
    FROM retail_sales
    GROUP BY customer_id
)
SELECT
    CASE
        WHEN orders >= 10 THEN 'Loyal (10+ orders)'
        WHEN orders >= 5  THEN 'Regular (5-9 orders)'
        WHEN orders >= 2  THEN 'Repeat (2-4 orders)'
        ELSE 'One-time'
    END                          AS customer_segment,
    COUNT(*)                     AS customers,
    ROUND(AVG(lifetime_value), 2) AS avg_lifetime_value_eur,
    ROUND(SUM(lifetime_value), 2) AS total_revenue_eur
FROM customers
GROUP BY customer_segment
ORDER BY total_revenue_eur DESC;

-- 8. Year-over-year revenue growth ---------------------------------------------
WITH yearly AS (
    SELECT CAST(strftime('%Y', order_date) AS INTEGER) AS year,
           SUM(revenue_eur) AS revenue
    FROM retail_sales
    GROUP BY year
)
SELECT
    year,
    ROUND(revenue, 2) AS revenue_eur,
    ROUND(100.0 * (revenue - LAG(revenue) OVER (ORDER BY year))
          / LAG(revenue) OVER (ORDER BY year), 1) AS yoy_growth_pct
FROM yearly
ORDER BY year;
