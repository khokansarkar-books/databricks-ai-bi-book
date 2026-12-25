-- Databricks AI/BI and Advanced Analytics (January 2027 edition)
-- Listing from section 1.4: Tracing source data to the decision

-- Product–store pairs with the lowest days of cover (yesterday's snapshot)
SELECT s.region,
       i.store_id,
       i.product_id,
       i.on_hand_units + i.on_order_units AS available_units,
       f.avg_daily_demand,
       ROUND((i.on_hand_units + i.on_order_units)
             / NULLIF(f.avg_daily_demand, 0), 1) AS days_of_cover
FROM retail.gold.inventory_daily AS i
JOIN retail.gold.demand_forecast_daily AS f
  ON  f.store_id = i.store_id
  AND f.product_id = i.product_id
  AND f.forecast_date = i.snapshot_date
JOIN retail.gold.dim_store AS s
  ON s.store_id = i.store_id
WHERE i.snapshot_date = current_date() - INTERVAL 1 DAY
ORDER BY days_of_cover ASC
LIMIT 50;
