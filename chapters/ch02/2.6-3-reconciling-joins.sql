-- Databricks AI/BI and Advanced Analytics (January 2027 edition)
-- Listing from section 2.6: Reconciling joins

-- 4. Totals before and after joining to the snapshot grain
WITH daily_sales AS (
  SELECT order_date AS sales_date, store_id, product_id,
         SUM(units) AS units, SUM(net_amount) AS net_amount
  FROM retail.gold.order_lines
  GROUP BY order_date, store_id, product_id
)
SELECT
  (SELECT SUM(units) FROM retail.gold.order_lines
    WHERE order_date = current_date() - INTERVAL 1 DAY)  AS units_source,
  SUM(s.units)                                          AS units_after_join
FROM daily_sales AS s
JOIN retail.gold.inventory_daily AS i
  ON  i.snapshot_date = s.sales_date
  AND i.store_id      = s.store_id
  AND i.product_id    = s.product_id
WHERE s.sales_date = current_date() - INTERVAL 1 DAY;
