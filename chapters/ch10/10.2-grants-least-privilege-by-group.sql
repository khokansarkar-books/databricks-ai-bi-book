-- Databricks AI/BI and Advanced Analytics (January 2027 edition)
-- Listing from section 10.2: Grants: least privilege by group

-- Business users: gold metric views only, no raw tables
GRANT USE CATALOG ON CATALOG retail TO `retail_business_users`;
GRANT USE SCHEMA  ON SCHEMA  retail.gold TO `retail_business_users`;
GRANT SELECT ON TABLE retail.gold.inventory_metrics TO `retail_business_users`;
GRANT SELECT ON TABLE retail.gold.sales_metrics     TO `retail_business_users`;
GRANT SELECT ON TABLE retail.gold.stockout_risk_daily TO `retail_business_users`;
GRANT SELECT ON TABLE retail.gold.dim_store   TO `retail_business_users`;
GRANT SELECT ON TABLE retail.gold.dim_product TO `retail_business_users`;

-- Analysts: all of gold, read-only
GRANT USE CATALOG ON CATALOG retail TO `retail_analysts`;
GRANT USE SCHEMA, SELECT ON SCHEMA retail.gold TO `retail_analysts`;

-- Review what a group can actually do
SHOW GRANTS `retail_business_users` ON SCHEMA retail.gold;
