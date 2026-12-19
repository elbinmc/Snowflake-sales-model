# Snowflake Sales Data Model

A portfolio project by Elbin Manoj — data engineer (2.5 years, SQL + Snowflake).
All data is synthetic and generated for this project. No employer or client data is used.

## Business problem
A small e-commerce business receives raw order exports that are messy: duplicate rows,
missing customer emails, inconsistent casing, cancelled and returned orders mixed with
completed sales, and amounts stored as text. Analysts cannot trust revenue numbers, and
every dashboard query re-implements cleaning logic differently.

Goal: build a clean, documented Snowflake model — raw -> staging -> dimensions/fact —
so revenue, top customers, repeat rate, average order value (AOV) and cancellation rate
can be answered with simple, consistent SQL.

## Architecture
```
RAW (as-loaded, text-friendly)
  raw_orders, raw_customers, raw_products
        |
STAGING (cleaned, typed, deduplicated)
  stg_orders, stg_customers, stg_products
        |
ANALYTICS (star schema)
  dim_customer, dim_product, dim_date, fact_orders
        |
  business queries + data-quality checks
```

Design choices:
- Raw layer keeps source values unchanged for auditability.
- Staging does all cleaning once: trimming, casing, type casts, dedupe with
  `ROW_NUMBER()`, null handling, and status standardisation.
- Fact table grain: one row per order line item. Cancelled/returned orders are kept
  with a status flag (not deleted) so cancellation rate can be measured; revenue
  queries filter to completed orders.
- Surrogate keys (`customer_key`, `product_key`, `date_key`) decouple the model from
  source IDs and make joins fast and stable.
- Unknown members (`-1`) in dimensions prevent fact rows being lost when a customer
  or product is missing.

## How to run
In a Snowflake worksheet (any trial/standard account), run in order:
1. `sql/01_setup.sql` — database, schemas, warehouse
2. `sql/02_raw_sample_data.sql` — synthetic raw tables (includes dirty rows on purpose)
3. `sql/03_staging.sql` — cleaning and dedupe
4. `sql/04_dimensions_fact.sql` — star schema
5. `sql/05_data_quality_checks.sql` — validation queries (should return PASS)
6. `sql/06_business_queries.sql` — revenue, top customers, repeat rate, AOV, cancellations
7. `sql/07_optimisation_notes.sql` — clustering, pruning, warehouse sizing examples

`data/sample_orders.csv` is a small extract of the raw orders for inspection / COPY INTO practice.

## Results / insights (from the synthetic data)
- Cleaning removes exact duplicate order lines and standardises statuses, so revenue
  is no longer double-counted.
- Revenue by month and category, top 10 customers by lifetime spend, repeat-purchase
  rate, AOV and cancellation rate are each answered in one short query against
  `fact_orders` — no repeated cleaning logic.
- Data-quality checks catch duplicates, null keys, orphan foreign keys, negative
  amounts and stale data before dashboards consume them.

## Skills shown
- Snowflake DDL, schemas, warehouses, `COPY INTO` concepts
- SQL cleaning: `TRIM`, `LOWER/UPPER`, `TRY_TO_NUMBER`, `TRY_TO_DATE`, `COALESCE`
- Deduplication with `ROW_NUMBER() OVER (PARTITION BY ...)`
- Dimensional modelling: star schema, surrogate keys, unknown members, date dimension
- Data-quality checks as SQL assertions
- Business analytics SQL: aggregation, CTEs, window functions
- Performance/cost awareness: clustering keys, partition pruning, warehouse sizing,
  result caching, `EXPLAIN` / query profile habits

## What I would do next for a real client
- Load raw data continuously with Snowpipe / Tasks + Streams
- Add dbt models + tests, or scheduled SQL tasks with alerting
- Add slowly changing dimensions (Type 2) for customer attributes
- Connect Power BI / Tableau / Looker to the analytics schema
