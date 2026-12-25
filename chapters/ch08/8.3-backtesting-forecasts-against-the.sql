-- Databricks AI/BI and Advanced Analytics (January 2027 edition)
-- Listing from section 8.3: Backtesting forecasts against the baseline

-- A second baseline: ai_forecast version 2, 14 days from the forecast origin
WITH daily AS (
  SELECT i.snapshot_date AS sale_date, i.store_id, i.product_id,
         COALESCE(SUM(ol.units), 0) AS units_sold
  FROM retail.gold.inventory_daily AS i
  LEFT JOIN retail.gold.order_lines AS ol
    ON  ol.store_id = i.store_id AND ol.product_id = i.product_id
    AND ol.order_date = i.snapshot_date
  WHERE i.snapshot_date < DATE'2026-06-01'
  GROUP BY ALL
)
SELECT *
FROM ai_forecast(
  TABLE(daily),
  horizon       => '2026-06-15',
  time_col      => 'sale_date',
  value_col     => 'units_sold',
  group_col     => ARRAY('store_id', 'product_id'),
  frequency     => 'D',
  positive_only => TRUE,
  version       => '2');
