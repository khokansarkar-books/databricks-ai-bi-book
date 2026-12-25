-- Databricks AI/BI and Advanced Analytics (January 2027 edition)
-- Listing from section 3.5: Implementing shared measures with metric views

CREATE OR REPLACE VIEW retail.gold.inventory_metrics
WITH METRICS
LANGUAGE YAML
AS $$
version: 1.1
comment: "Availability metrics. Owner: Head of Replenishment."
source: >-
  SELECT i.* FROM retail.gold.inventory_daily AS i
  JOIN retail.gold.dim_date AS d ON d.date = i.snapshot_date
  WHERE i.is_ranged AND d.is_trading_day
joins:
  - name: store
    source: retail.gold.dim_store
    on: source.store_id = store.store_id
  - name: product
    source: retail.gold.dim_product
    on: source.product_id = product.product_id
dimensions:
  - name: snapshot_date
    expr: snapshot_date
  - name: region
    expr: store.region
  - name: store_id
    expr: source.store_id
  - name: category
    expr: product.category
measures:
  - name: stockout_days
    expr: COUNT_IF(is_stockout)
  - name: ranged_days
    expr: COUNT(1)
  - name: stockout_rate
    expr: COUNT_IF(is_stockout) / COUNT(1)
    comment: "Ratio of sums. Never average store-level rates."
$$;
