-- Databricks AI/BI and Advanced Analytics (January 2027 edition)
-- Listing from section 2.7: Running baseline queries on a serverless SQL warehouse

-- Baseline 3: placeholder demand forecast (replaced in Chapter 8)
CREATE OR REPLACE TABLE retail.gold.demand_forecast_daily AS
SELECT current_date() - INTERVAL 1 DAY AS forecast_date,
       store_id,
       product_id,
       SUM(units) / 28.0 AS avg_daily_demand
FROM retail.gold.order_lines
WHERE order_date >= current_date() - INTERVAL 28 DAYS
  AND order_date <  current_date()
GROUP BY store_id, product_id;
