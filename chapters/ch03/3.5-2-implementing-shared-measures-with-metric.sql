-- Databricks AI/BI and Advanced Analytics (January 2027 edition)
-- Listing from section 3.5: Implementing shared measures with metric views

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
