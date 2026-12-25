-- Databricks AI/BI and Advanced Analytics (January 2027 edition)
-- Listing from section 8.2: Building a seasonal baseline

-- Seasonal naïve baseline with a 14-day horizon, scored over 12 weeks
WITH daily AS (
  SELECT i.snapshot_date AS sales_date, i.store_id, i.product_id,
         i.is_stockout,
         COALESCE(SUM(ol.units), 0) AS units
  FROM retail.gold.inventory_daily AS i
  LEFT JOIN retail.gold.order_lines AS ol
    ON  ol.order_date = i.snapshot_date
    AND ol.store_id   = i.store_id
    AND ol.product_id = i.product_id
  WHERE i.is_ranged
  GROUP BY ALL
),
baseline AS (
  SELECT *,
         (LAG(units, 2) OVER w + LAG(units, 3) OVER w
        + LAG(units, 4) OVER w + LAG(units, 5) OVER w) / 4
           AS baseline_units
  FROM daily
  WINDOW w AS (PARTITION BY store_id, product_id, DAYOFWEEK(sales_date)
               ORDER BY sales_date)
)
SELECT SUM(ABS(units - baseline_units)) / SUM(units) AS wape,
       SUM(baseline_units - units)      / SUM(units) AS bias
FROM baseline
WHERE sales_date BETWEEN DATE'2026-07-06' AND DATE'2026-09-27'
  AND baseline_units IS NOT NULL
  AND NOT is_stockout;
