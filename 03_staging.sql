-- 03_staging.sql
-- Clean once, here: trim/case, type casts, dedupe, standardise status.
-- Everything downstream can then trust staging.

USE DATABASE SALES_PORTFOLIO;
USE SCHEMA STAGING;

CREATE OR REPLACE TABLE stg_customers AS
SELECT customer_id,
       TRIM(customer_name) AS customer_name,
       LOWER(TRIM(email)) AS email,
       UPPER(TRIM(country)) AS country
FROM (
  SELECT *, ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY customer_name) AS rn
  FROM RAW.raw_customers WHERE customer_id IS NOT NULL
) WHERE rn = 1;

CREATE OR REPLACE TABLE stg_products AS
SELECT product_id,
       INITCAP(TRIM(product_name)) AS product_name,
       INITCAP(TRIM(category)) AS category,
       TRY_TO_NUMBER(unit_price, 10, 2) AS unit_price
FROM RAW.raw_products
WHERE product_id IS NOT NULL;

CREATE OR REPLACE TABLE stg_orders AS
SELECT order_id,
       customer_id,
       product_id,
       TRY_TO_DATE(order_date) AS order_date,
       quantity,
       TRY_TO_NUMBER(unit_price, 10, 2) AS unit_price,
       TRY_TO_NUMBER(total_amount, 12, 2) AS total_amount,
       UPPER(TRIM(status)) AS status
FROM (
  SELECT *, ROW_NUMBER() OVER (
           PARTITION BY order_id, customer_id, product_id, order_date, total_amount
           ORDER BY status) AS rn
  FROM RAW.raw_orders
  WHERE order_id IS NOT NULL
) WHERE rn = 1;

-- Rows removed by dedupe:
SELECT (SELECT COUNT(*) FROM RAW.raw_orders) - (SELECT COUNT(*) FROM stg_orders)
       AS duplicate_rows_removed;
