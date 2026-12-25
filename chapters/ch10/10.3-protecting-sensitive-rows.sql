-- Databricks AI/BI and Advanced Analytics (January 2027 edition)
-- Listing from section 10.3: Protecting sensitive rows

-- One rule, reused on every table with a store_id
CREATE OR REPLACE FUNCTION retail.gold.store_access(store_id STRING)
RETURNS BOOLEAN
RETURN is_account_group_member('ops_all_regions')
    OR is_account_group_member('retail_analysts')
    OR EXISTS (
         SELECT 1 FROM retail.gold.dim_store AS s
         WHERE s.store_id = store_access.store_id
           AND is_account_group_member(concat('ops_managers_', lower(s.region))));

ALTER TABLE retail.gold.inventory_daily
  SET ROW FILTER retail.gold.store_access ON (store_id);
ALTER TABLE retail.gold.order_lines
  SET ROW FILTER retail.gold.store_access ON (store_id);
ALTER TABLE retail.gold.stockout_risk_daily
  SET ROW FILTER retail.gold.store_access ON (store_id);
