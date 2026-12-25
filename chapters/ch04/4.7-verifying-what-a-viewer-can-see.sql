-- Databricks AI/BI and Advanced Analytics (January 2027 edition)
-- Listing from section 4.7: Verifying what a viewer can see

-- Row filter: regional managers see only their own region
CREATE OR REPLACE FUNCTION retail.gold.region_filter(region STRING)
RETURN is_account_group_member('ops_all_regions')
    OR (region = 'North' AND is_account_group_member('ops_managers_north'))
    OR (region = 'South' AND is_account_group_member('ops_managers_south'));

ALTER TABLE retail.gold.dim_store
  SET ROW FILTER retail.gold.region_filter ON (region);
