-- Databricks AI/BI and Advanced Analytics (January 2027 edition)
-- Listing from section 8.4: Features available at decision time

-- Training rows: features at end of snapshot day, label over next 7 days
CREATE OR REPLACE VIEW retail.analytics.stockout_risk_training AS
SELECT i.snapshot_date, i.store_id, i.product_id,
       i.on_hand_units,
       i.on_order_units,
       (i.on_hand_units + i.on_order_units)
         / NULLIF(f.avg_daily_demand, 0)          AS days_of_cover,
       MAX(CAST(nxt.is_stockout AS INT))          AS label_stockout_7d
FROM retail.gold.inventory_daily AS i
JOIN retail.gold.demand_forecast_daily AS f
  ON  f.store_id             = i.store_id
  AND f.product_id           = i.product_id
  AND f.forecast_date        = i.snapshot_date + 1
  AND f.forecast_origin_date = i.snapshot_date
JOIN retail.gold.inventory_daily AS nxt
  ON  nxt.store_id   = i.store_id
  AND nxt.product_id = i.product_id
  AND nxt.snapshot_date BETWEEN i.snapshot_date + 1
                            AND i.snapshot_date + 7
WHERE i.is_ranged
GROUP BY ALL;
