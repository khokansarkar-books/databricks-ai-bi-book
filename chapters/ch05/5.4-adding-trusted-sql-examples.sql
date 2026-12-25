-- Databricks AI/BI and Advanced Analytics (January 2027 edition)
-- Listing from section 5.4: Adding trusted SQL examples

-- Example: Which stores had the most stockouts last week?
-- Parameter :top_n (integer, default 10)
WITH last_week AS (
  SELECT MIN(date) AS week_start, MAX(date) AS week_end
  FROM retail.gold.dim_date
  WHERE trading_week = (
    SELECT MAX(trading_week) FROM retail.gold.dim_date
    WHERE week_end_date < current_date()
  )
),
store_week AS (
  SELECT m.region, m.store_id,
         MEASURE(m.stockout_rate) AS stockout_rate,
         MEASURE(m.stockout_days) AS stockout_days,
         MEASURE(m.ranged_days)   AS ranged_days
  FROM retail.gold.inventory_metrics AS m
  WHERE m.snapshot_date BETWEEN (SELECT week_start FROM last_week)
                            AND (SELECT week_end FROM last_week)
  GROUP BY m.region, m.store_id
)
SELECT sw.region, s.store_name,
       sw.stockout_rate, sw.stockout_days, sw.ranged_days
FROM store_week AS sw
JOIN retail.gold.dim_store AS s ON s.store_id = sw.store_id
ORDER BY sw.stockout_rate DESC
LIMIT :top_n;
