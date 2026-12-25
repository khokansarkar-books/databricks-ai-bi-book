-- Databricks AI/BI and Advanced Analytics (January 2027 edition)
-- Listing from section 2.7: Running baseline queries on a serverless SQL warehouse

-- Baseline 2: stockout days by store, last 28 days
SELECT i.store_id,
       COUNT_IF(i.is_stockout)                     AS stockout_days,
       COUNT_IF(i.is_ranged)                       AS ranged_days,
       ROUND(COUNT_IF(i.is_stockout)
             / NULLIF(COUNT_IF(i.is_ranged), 0), 4) AS stockout_rate
FROM retail.gold.inventory_daily AS i
WHERE i.snapshot_date >= current_date() - INTERVAL 28 DAYS
GROUP BY i.store_id
ORDER BY stockout_rate DESC
LIMIT 20;
