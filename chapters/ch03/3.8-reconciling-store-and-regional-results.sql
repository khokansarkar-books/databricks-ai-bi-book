-- Databricks AI/BI and Advanced Analytics (January 2027 edition)
-- Listing from section 3.8: Reconciling store and regional results

-- Reference check: metric view vs. independent query, last full week
WITH reference AS (
  SELECT s.region,
         SUM(CASE WHEN i.is_stockout THEN 1 ELSE 0 END) AS stockout_days,
         COUNT(*)                                      AS ranged_days
  FROM retail.gold.inventory_daily AS i
  JOIN retail.gold.dim_store AS s ON s.store_id = i.store_id
  JOIN retail.gold.dim_date  AS d ON d.date = i.snapshot_date
  WHERE i.is_ranged AND d.is_trading_day
    AND i.snapshot_date BETWEEN date_sub(current_date(), 7)
                            AND date_sub(current_date(), 1)
  GROUP BY s.region
),
governed AS (
  SELECT region,
         MEASURE(stockout_days) AS stockout_days,
         MEASURE(ranged_days)   AS ranged_days
  FROM retail.gold.inventory_metrics
  WHERE snapshot_date BETWEEN date_sub(current_date(), 7)
                          AND date_sub(current_date(), 1)
  GROUP BY region
)
SELECT r.region,
       g.stockout_days - r.stockout_days AS stockout_days_diff,
       g.ranged_days   - r.ranged_days   AS ranged_days_diff
FROM reference AS r
FULL OUTER JOIN governed AS g ON g.region = r.region
WHERE g.region IS NULL OR r.region IS NULL
   OR g.stockout_days <> r.stockout_days
   OR g.ranged_days   <> r.ranged_days;
