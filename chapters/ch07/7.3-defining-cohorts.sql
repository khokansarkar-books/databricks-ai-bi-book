-- Databricks AI/BI and Advanced Analytics (January 2027 edition)
-- Listing from section 7.3: Defining cohorts

-- Eligible stores: open throughout both windows, no refit planned
CREATE OR REPLACE TABLE retail.analytics.policy_test_eligible AS
SELECT store_id, region, store_format,
       concat(region, ' | ', store_format) AS stratum
FROM retail.gold.dim_store
WHERE opening_date < DATE'2026-03-02'
  AND (closing_date IS NULL OR closing_date > DATE'2026-07-05')
  AND NOT refit_planned;
