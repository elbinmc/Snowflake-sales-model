-- 04_dimensions_fact.sql
-- Star schema. Fact grain: one row per order line item.
-- Surrogate keys + unknown members (-1) so no fact row is ever lost.

USE DATABASE SALES_PORTFOLIO;
USE SCHEMA ANALYTICS;

CREATE OR REPLACE TABLE dim_customer AS
SELECT ROW_NUMBER() OVER (ORDER BY customer_id) AS customer_key,
       customer_id, customer_name, email, country
FROM STAGING.stg_customers
UNION ALL
SELECT -1, -1, 'Unknown Customer', NULL, 'UNKNOWN';

CREATE OR REPLACE TABLE dim_product AS
SELECT ROW_NUMBER() OVER (ORDER BY product_id) AS product_key,
       product_id, product_name, category, unit_price
FROM STAGING.stg_products
UNION ALL
SELECT -1, -1, 'Unknown Product', 'Unknown', 0;

CREATE OR REPLACE TABLE dim_date AS
SELECT TO_NUMBER(TO_CHAR(d, 'YYYYMMDD')) AS date_key,
       d AS full_date,
       YEAR(d) AS year, MONTH(d) AS month, MONTHNAME(d) AS month_name,
       DAY(d) AS day, DAYNAME(d) AS day_name,
       QUARTER(d) AS quarter
FROM (
  SELECT DATEADD(day, SEQ4(), '2026-01-01'::DATE) AS d
  FROM TABLE(GENERATOR(ROWCOUNT => 365))
);

CREATE OR REPLACE TABLE fact_orders AS
SELECT o.order_id,
       COALESCE(c.customer_key, -1) AS customer_key,
       COALESCE(p.product_key, -1) AS product_key,
       TO_NUMBER(TO_CHAR(o.order_date, 'YYYYMMDD')) AS date_key,
       o.order_date,
       o.quantity,
       o.unit_price,
       o.total_amount,
       o.status,
       CASE WHEN o.status = 'COMPLETED' THEN o.total_amount ELSE 0 END AS revenue_amount
FROM STAGING.stg_orders o
LEFT JOIN dim_customer c ON c.customer_id = o.customer_id
LEFT JOIN dim_product  p ON p.product_id  = o.product_id;
