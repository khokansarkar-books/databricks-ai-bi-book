-- Databricks AI/BI and Advanced Analytics (January 2027 edition)
-- Listing from section 10.5: Using lineage and audit records to investigate access

-- 1. Lineage: everything that reads from dim_product
SELECT DISTINCT target_table_full_name, entity_type, entity_id
FROM system.access.table_lineage
WHERE source_table_full_name = 'retail.gold.dim_product'
  AND event_date >= current_date() - INTERVAL 30 DAYS;

-- 2. Audit: who read those objects in the last 30 days
SELECT event_time, user_identity.email AS user_email,
       service_name, action_name,
       request_params.full_name_arg AS object_name
FROM system.access.audit
WHERE event_date >= current_date() - INTERVAL 30 DAYS
  AND service_name = 'unityCatalog'
  AND request_params.full_name_arg LIKE 'retail.gold.%'
ORDER BY event_time DESC;
