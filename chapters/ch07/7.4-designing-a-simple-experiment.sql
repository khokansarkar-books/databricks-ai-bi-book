-- Databricks AI/BI and Advanced Analytics (January 2027 edition)
-- Listing from section 7.4: Designing a simple experiment

-- Stratified random assignment, reproducible from a fixed seed
CREATE OR REPLACE TABLE retail.analytics.policy_test_assignment AS
SELECT store_id, region, store_format, stratum,
       CASE WHEN ROW_NUMBER() OVER (
                   PARTITION BY stratum
                   ORDER BY xxhash64(store_id, 'cover-policy-2026')
                 ) % 2 = 1
            THEN 'treatment' ELSE 'comparison'
       END AS test_group
FROM retail.analytics.policy_test_eligible;
