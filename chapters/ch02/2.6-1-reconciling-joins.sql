-- Databricks AI/BI and Advanced Analytics (January 2027 edition)
-- Listing from section 2.6: Reconciling joins

-- 1. Key uniqueness: duplicate snapshot rows
SELECT store_id, product_id, snapshot_date, COUNT(*) AS row_count
FROM retail.gold.inventory_daily
GROUP BY store_id, product_id, snapshot_date
HAVING COUNT(*) > 1;

-- 2. Orphan keys: order lines whose product is missing from dim_product
SELECT ol.product_id, COUNT(*) AS orphan_lines
FROM retail.gold.order_lines AS ol
LEFT ANTI JOIN retail.gold.dim_product AS p
  ON p.product_id = ol.product_id
GROUP BY ol.product_id;
