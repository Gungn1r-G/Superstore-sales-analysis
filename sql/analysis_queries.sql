-- analysis_queries.sql
-- Business questions answered against the cleaned `orders` table
-- (data/superstore.db). Run with: sqlite3 data/superstore.db < sql/analysis_queries.sql

-- 1. Total revenue and profit by region
SELECT
    region,
    ROUND(SUM(sales), 2)  AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit,
    ROUND(SUM(profit) * 100.0 / SUM(sales), 2) AS profit_margin_pct
FROM orders
GROUP BY region
ORDER BY total_sales DESC;

-- 2. Revenue and profit trend by year
SELECT
    year,
    ROUND(SUM(sales), 2)  AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit,
    COUNT(DISTINCT order_id) AS num_orders
FROM orders
GROUP BY year
ORDER BY year;

-- 3. Top 10 sub-categories by profit
SELECT
    sub_category,
    ROUND(SUM(sales), 2)  AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit,
    ROUND(SUM(profit) * 100.0 / SUM(sales), 2) AS profit_margin_pct
FROM orders
GROUP BY sub_category
ORDER BY total_profit DESC
LIMIT 10;

-- 4. Categories/sub-categories that LOSE money (negative margin) - key insight
SELECT
    category,
    sub_category,
    ROUND(SUM(sales), 2)  AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit,
    ROUND(AVG(discount) * 100, 1) AS avg_discount_pct
FROM orders
GROUP BY category, sub_category
HAVING total_profit < 0
ORDER BY total_profit ASC;

-- 5. Does higher discount hurt profit? (discount bucket vs avg profit margin)
SELECT
    CASE
        WHEN discount = 0 THEN '0%'
        WHEN discount <= 0.2 THEN '1-20%'
        WHEN discount <= 0.4 THEN '21-40%'
        ELSE '40%+'
    END AS discount_bucket,
    COUNT(*) AS num_orders,
    ROUND(AVG(profit), 2) AS avg_profit_per_order,
    ROUND(SUM(profit) * 100.0 / SUM(sales), 2) AS profit_margin_pct
FROM orders
GROUP BY discount_bucket
ORDER BY discount_bucket;

-- 6. Top 10 customers by total sales
SELECT
    customer_name,
    ROUND(SUM(sales), 2) AS total_sales,
    COUNT(DISTINCT order_id) AS num_orders
FROM orders
GROUP BY customer_name
ORDER BY total_sales DESC
LIMIT 10;

-- 7. Segment performance (Consumer / Corporate / Home Office)
SELECT
    segment,
    ROUND(SUM(sales), 2)  AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit,
    ROUND(SUM(profit) * 100.0 / SUM(sales), 2) AS profit_margin_pct
FROM orders
GROUP BY segment
ORDER BY total_sales DESC;

-- 8. Ship mode vs average shipping cost and order priority mix
SELECT
    ship_mode,
    COUNT(*) AS num_orders,
    ROUND(AVG(shipping_cost), 2) AS avg_shipping_cost
FROM orders
GROUP BY ship_mode
ORDER BY avg_shipping_cost DESC;
