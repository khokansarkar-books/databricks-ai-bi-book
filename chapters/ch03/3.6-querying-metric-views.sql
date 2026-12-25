-- Databricks AI/BI and Advanced Analytics (January 2027 edition)
-- Listing from section 3.6: Querying metric views

SELECT region,       MEASURE(stockout_days)  AS stockout_days,
       MEASURE(ranged_days)    AS ranged_days,
       MEASURE(stockout_rate)  AS stockout_rate
FROM retail.gold.inventory_metrics
WHERE snapshot_date >= current_date() - INTERVAL 7 DAYS
  AND snapshot_date <  current_date()
GROUP BY region
ORDER BY stockout_rate DESC;
