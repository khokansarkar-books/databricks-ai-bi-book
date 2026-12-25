-- Databricks AI/BI and Advanced Analytics (January 2027 edition)
-- Listing from section 11.3: Tuning the queries and tables behind the dashboard

-- 1. Cluster the snapshot table on the dashboard's filter columns
ALTER TABLE retail.gold.inventory_daily CLUSTER BY (snapshot_date, store_id);
OPTIMIZE retail.gold.inventory_daily;

-- 2. Weekly pre-aggregation for the store-attention dataset
CREATE OR REPLACE MATERIALIZED VIEW retail.gold.store_week_stockouts AS
SELECT DATE_TRUNC('WEEK', snapshot_date) AS week_start,
       store_id,
       SUM(CAST(is_stockout AS INT))     AS stockout_days,
       COUNT(*)                          AS ranged_days
FROM retail.gold.inventory_daily
WHERE is_ranged
GROUP BY ALL;
