-- Databricks AI/BI and Advanced Analytics (January 2027 edition)
-- Listing from section 4.2: Configuring datasets

-- ds_store_attention: stores ranked by stockout rate for each trading week
SELECT region,
       store_id,
       DATE_TRUNC('WEEK', snapshot_date) AS trading_week,
       MEASURE(stockout_rate) AS stockout_rate,
       MEASURE(stockout_days) AS stockout_days,
       MEASURE(ranged_days)   AS ranged_days
FROM retail.gold.inventory_metrics
GROUP BY ALL
ORDER BY stockout_rate DESC;
