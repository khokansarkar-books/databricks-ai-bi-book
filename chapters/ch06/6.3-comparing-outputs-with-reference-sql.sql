-- Databricks AI/BI and Advanced Analytics (January 2027 edition)
-- Listing from section 6.3: Comparing outputs with reference SQL

-- Reference: stockout rate by region, last complete trading week
WITH last_week AS (
  SELECT MIN(date) AS week_start, MAX(date) AS week_end
  FROM retail.gold.dim_date
  WHERE trading_week = (
    SELECT MAX(trading_week) FROM retail.gold.dim_date
    WHERE week_end_date < current_date()
  )
)
SELECT s.region,
       SUM(CASE WHEN i.is_stockout THEN 1 ELSE 0 END)  AS stockout_days,
       COUNT(*)                                       AS ranged_days,
       ROUND(SUM(CASE WHEN i.is_stockout THEN 1 ELSE 0 END)
             / COUNT(*), 4)                           AS stockout_rate
FROM retail.gold.inventory_daily AS i
JOIN retail.gold.dim_store AS s ON s.store_id = i.store_id
JOIN retail.gold.dim_date  AS d ON d.date = i.snapshot_date
CROSS JOIN last_week AS w
WHERE i.is_ranged
  AND d.is_trading_day
  AND i.snapshot_date BETWEEN w.week_start AND w.week_end
GROUP BY s.region;
