-- retail-lab 03: demand forecast and stockout risk tables
-- Listing 2.7-3 creates a one-day placeholder forecast. Chapters 1 and 8 also need one forecast
-- per day with its origin date, so the lab builds the fuller version here. If you run listing
-- 2.7-3 while following Chapter 2, run this file again afterwards.

-- Trailing 28-day average demand, as known at the end of each origin day, for the next day
CREATE OR REPLACE TABLE retail.gold.demand_forecast_daily
COMMENT 'Naive demand forecast: trailing 28-day average, one row per store, product and origin day' AS
WITH daily AS (
  SELECT i.snapshot_date, i.store_id, i.product_id,
         COALESCE(SUM(ol.units), 0) AS units
  FROM retail.gold.inventory_daily AS i
  LEFT JOIN retail.gold.order_lines AS ol
    ON  ol.order_date = i.snapshot_date
    AND ol.store_id   = i.store_id
    AND ol.product_id = i.product_id
  WHERE i.is_ranged
  GROUP BY ALL
)
SELECT date_add(snapshot_date, 1) AS forecast_date,
       snapshot_date              AS forecast_origin_date,
       store_id, product_id,
       AVG(units) OVER (PARTITION BY store_id, product_id ORDER BY snapshot_date
                        ROWS BETWEEN 27 PRECEDING AND CURRENT ROW) AS avg_daily_demand
FROM daily;

-- Simple rule-based risk score so dashboards and row filters have a table to use before
-- Chapter 8's model exists: the fewer days of cover, the higher the risk.
CREATE OR REPLACE TABLE retail.gold.stockout_risk_daily
COMMENT 'Stockout risk for the next 7 days, one row per store, product and snapshot day' AS
SELECT i.snapshot_date, i.store_id, i.product_id,
       ROUND((i.on_hand_units + i.on_order_units) / NULLIF(f.avg_daily_demand, 0), 1) AS days_of_cover,
       ROUND(1 / (1 + EXP(((i.on_hand_units + i.on_order_units) / NULLIF(f.avg_daily_demand, 0)) - 3)), 3) AS risk_score,
       CASE WHEN (i.on_hand_units + i.on_order_units) / NULLIF(f.avg_daily_demand, 0) < 2 THEN 'high'
            WHEN (i.on_hand_units + i.on_order_units) / NULLIF(f.avg_daily_demand, 0) < 5 THEN 'medium'
            ELSE 'low' END AS risk_band
FROM retail.gold.inventory_daily AS i
JOIN retail.gold.demand_forecast_daily AS f
  ON  f.store_id             = i.store_id
  AND f.product_id           = i.product_id
  AND f.forecast_origin_date = i.snapshot_date
WHERE i.is_ranged;
