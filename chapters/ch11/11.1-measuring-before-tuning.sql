-- Databricks AI/BI and Advanced Analytics (January 2027 edition)
-- Listing from section 11.1: Measuring before tuning

-- Slowest dashboard queries over the last 14 days
SELECT statement_id,
       LEFT(statement_text, 80)             AS statement_start,
       COUNT(*) OVER (PARTITION BY statement_text) AS runs,
       total_duration_ms / 1000.0           AS duration_s,
       read_bytes / POWER(1024, 3)          AS read_gb
FROM system.query.history
WHERE compute.warehouse_id = '<analytics-warehouse-id>'
  AND client_application LIKE '%Dashboard%'
  AND start_time >= current_timestamp() - INTERVAL 14 DAYS
ORDER BY duration_s DESC
LIMIT 20;
