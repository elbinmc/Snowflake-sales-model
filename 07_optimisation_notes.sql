-- 07_optimisation_notes.sql
-- Performance & cost habits for Snowflake. Examples are commented where they
-- would change real tables; uncomment deliberately, measure before/after.

USE DATABASE SALES_PORTFOLIO;
USE SCHEMA ANALYTICS;

-- 1) Clustering: only worth it on large fact tables (100M+ rows) filtered by date.
--    Check first whether pruning is already good:
-- SELECT SYSTEM$CLUSTERING_INFORMATION('fact_orders', '(order_date)');
-- ALTER TABLE fact_orders CLUSTER BY (order_date);

-- 2) Pruning: always filter on the clustering/date column with sargable predicates.
--    Good:  WHERE order_date >= '2026-12-01'
--    Bad:   WHERE MONTH(order_date) = 12   -- function on column hurts pruning

-- 3) Warehouse sizing: start XSMALL, scale up only if queries queue or spill.
--    Multi-cluster helps concurrency, not single-query speed.
-- ALTER WAREHOUSE PORTFOLIO_WH SET WAREHOUSE_SIZE = 'SMALL';
-- ALTER WAREHOUSE PORTFOLIO_WH SET AUTO_SUSPEND = 60;  -- stop paying when idle

-- 4) Cost audit: credits by warehouse, last 30 days (ACCOUNT_USAGE, ~45 min latency)
SELECT warehouse_name, SUM(credits_used) AS credits_30d
FROM SNOWFLAKE.ACCOUNT_USAGE.WAREHOUSE_METERING_HISTORY
WHERE start_time >= DATEADD(day, -30, CURRENT_TIMESTAMP())
GROUP BY 1 ORDER BY credits_30d DESC;

-- 5) Slowest recent queries to optimise first
SELECT query_text, total_elapsed_time / 1000 AS seconds, bytes_scanned
FROM SNOWFLAKE.ACCOUNT_USAGE.QUERY_HISTORY
WHERE start_time >= DATEADD(day, -7, CURRENT_TIMESTAMP())
ORDER BY total_elapsed_time DESC LIMIT 10;

-- Habits: SELECT only needed columns, avoid SELECT *, use result cache for
-- repeated dashboard queries, and check the Query Profile for spilling/pruning.
