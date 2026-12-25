-- retail-lab 04: metric views (listings 3.5-1 and 3.5-2, unchanged)
-- Needs a current Databricks SQL warehouse or a recent Databricks Runtime that supports metric views.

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

CREATE OR REPLACE VIEW retail.gold.sales_activity AS
SELECT ol.order_date AS activity_date, ol.store_id, ol.product_id,
       ol.units, ol.net_amount,
       ol.units * p.unit_cost AS cost_amount
FROM retail.gold.order_lines AS ol
JOIN retail.gold.dim_product AS p ON p.product_id = ol.product_id
UNION ALL
SELECT r.return_date, r.store_id, r.product_id,
       -r.units_returned, -r.refund_amount,
       -CASE WHEN r.is_resaleable THEN r.units_returned * p.unit_cost
             ELSE 0 END
FROM retail.gold.returns AS r
JOIN retail.gold.dim_product AS p ON p.product_id = r.product_id;

CREATE OR REPLACE VIEW retail.gold.sales_metrics
WITH METRICS
LANGUAGE YAML
AS $$
version: 1.1
comment: "Sales and margin metrics. Owner: Finance."
source: retail.gold.sales_activity
joins:
  - name: store
    source: retail.gold.dim_store
    on: source.store_id = store.store_id
dimensions:
  - name: activity_date
    expr: activity_date
  - name: region
    expr: store.region
  - name: store_id
    expr: source.store_id
measures:
  - name: net_sales
    expr: SUM(net_amount)
  - name: gross_margin
    expr: SUM(net_amount) - SUM(cost_amount)
  - name: gross_margin_pct
    expr: (SUM(net_amount) - SUM(cost_amount)) / NULLIF(SUM(net_amount), 0)
$$;
