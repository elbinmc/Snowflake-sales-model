-- 06_business_queries.sql
-- Revenue = completed orders only (revenue_amount already encodes this).

USE DATABASE SALES_PORTFOLIO;
USE SCHEMA ANALYTICS;

-- 1) Revenue and orders by month
SELECT d.year, d.month, d.month_name,
       COUNT(DISTINCT f.order_id) AS orders,
       SUM(f.revenue_amount) AS revenue
FROM fact_orders f JOIN dim_date d ON d.date_key = f.date_key
GROUP BY 1, 2, 3 ORDER BY 1, 2;

-- 2) Revenue by product category
SELECT p.category,
       COUNT(DISTINCT f.order_id) AS orders,
       SUM(f.quantity) AS units_sold,
       SUM(f.revenue_amount) AS revenue
FROM fact_orders f JOIN dim_product p ON p.product_key = f.product_key
WHERE f.status = 'COMPLETED'
GROUP BY 1 ORDER BY revenue DESC;

-- 3) Top 10 customers by lifetime spend
SELECT c.customer_name, c.country,
       COUNT(DISTINCT f.order_id) AS orders,
       SUM(f.revenue_amount) AS lifetime_spend
FROM fact_orders f JOIN dim_customer c ON c.customer_key = f.customer_key
WHERE f.status = 'COMPLETED' AND c.customer_key <> -1
GROUP BY 1, 2 ORDER BY lifetime_spend DESC LIMIT 10;

-- 4) Repeat-purchase rate: % of customers with 2+ completed orders
WITH per_customer AS (
  SELECT customer_key, COUNT(DISTINCT order_id) AS orders
  FROM fact_orders
  WHERE status = 'COMPLETED' AND customer_key <> -1
  GROUP BY 1
)
SELECT COUNT(*) AS customers,
       SUM(IFF(orders >= 2, 1, 0)) AS repeat_customers,
       ROUND(100.0 * SUM(IFF(orders >= 2, 1, 0)) / NULLIF(COUNT(*), 0), 1) AS repeat_rate_pct
FROM per_customer;

-- 5) Average order value (completed orders)
SELECT ROUND(SUM(revenue_amount) / NULLIF(COUNT(DISTINCT order_id), 0), 2) AS avg_order_value
FROM fact_orders WHERE status = 'COMPLETED';

-- 6) Cancellation / return rate
SELECT status, COUNT(DISTINCT order_id) AS orders,
       ROUND(100.0 * COUNT(DISTINCT order_id)
             / SUM(COUNT(DISTINCT order_id)) OVER (), 1) AS pct_of_orders
FROM fact_orders GROUP BY status ORDER BY orders DESC;
