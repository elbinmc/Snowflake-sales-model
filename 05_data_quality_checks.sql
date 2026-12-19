-- 05_data_quality_checks.sql
-- Each check returns PASS/FAIL with the offending row count.
-- In production these run after every load; FAIL blocks dashboard refresh / alerts.

USE DATABASE SALES_PORTFOLIO;
USE SCHEMA ANALYTICS;

SELECT 'no_duplicate_order_lines' AS check_name,
       COUNT(*) - COUNT(DISTINCT order_id || '-' || product_key || '-' || date_key) AS bad_rows,
       IFF(COUNT(*) = COUNT(DISTINCT order_id || '-' || product_key || '-' || date_key),
           'PASS', 'FAIL') AS result
FROM fact_orders
UNION ALL
SELECT 'no_null_keys', COUNT(*), IFF(COUNT(*) = 0, 'PASS', 'FAIL')
FROM fact_orders WHERE customer_key IS NULL OR product_key IS NULL OR date_key IS NULL
UNION ALL
SELECT 'no_orphan_customers', COUNT(*), IFF(COUNT(*) = 0, 'PASS', 'FAIL')
FROM fact_orders f LEFT JOIN dim_customer c ON c.customer_key = f.customer_key
WHERE c.customer_key IS NULL
UNION ALL
SELECT 'no_negative_amounts', COUNT(*), IFF(COUNT(*) = 0, 'PASS', 'FAIL')
FROM fact_orders WHERE total_amount < 0 OR quantity <= 0
UNION ALL
SELECT 'valid_statuses_only', COUNT(*), IFF(COUNT(*) = 0, 'PASS', 'FAIL')
FROM fact_orders WHERE status NOT IN ('COMPLETED', 'CANCELLED', 'RETURNED')
UNION ALL
SELECT 'revenue_reconciles_to_staging',
       ABS((SELECT SUM(revenue_amount) FROM fact_orders)
         - (SELECT SUM(total_amount) FROM STAGING.stg_orders WHERE status = 'COMPLETED')),
       IFF(ABS((SELECT SUM(revenue_amount) FROM fact_orders)
             - (SELECT SUM(total_amount) FROM STAGING.stg_orders WHERE status = 'COMPLETED')) < 0.01,
           'PASS', 'FAIL');
