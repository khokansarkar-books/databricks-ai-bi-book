-- Databricks AI/BI and Advanced Analytics (January 2027 edition)
-- Listing from section 2.6: Reconciling joins

-- 3. Snapshot completeness for the last 28 trading days
WITH expected AS (
  SELECT d.date AS snapshot_date, r.store_id, r.product_id
  FROM retail.gold.dim_date AS d
  JOIN retail.silver.product_ranging AS r
    ON d.date BETWEEN r.ranged_from AND r.ranged_to
  WHERE d.date >= current_date() - INTERVAL 28 DAYS
    AND d.date <  current_date()
)
SELECT COUNT(*) AS missing_rows
FROM expected AS e
LEFT ANTI JOIN retail.gold.inventory_daily AS i
  ON  i.snapshot_date = e.snapshot_date
  AND i.store_id      = e.store_id
  AND i.product_id    = e.product_id;
