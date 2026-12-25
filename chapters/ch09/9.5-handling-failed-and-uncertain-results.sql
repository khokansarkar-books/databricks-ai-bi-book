-- Databricks AI/BI and Advanced Analytics (January 2027 edition)
-- Listing from section 9.5: Handling failed and uncertain results

-- Assign a status to each extract
CREATE OR REPLACE VIEW retail.analytics.incident_extract_status AS
SELECT e.*,
       CASE
         WHEN e.error_message IS NOT NULL                  THEN 'failed'
         WHEN e.extract.theme NOT IN ('supplier_late', 'delivery_short',
              'stock_in_backroom', 'system_count_error', 'demand_spike',
              'damaged_stock', 'unclear')                  THEN 'failed'
         WHEN NOT contains(lower(n.note_text),
                           lower(e.extract.evidence))      THEN 'review'
         WHEN e.extract.theme IN ('unclear', 'system_count_error')
                                                          THEN 'review'
         ELSE 'accepted'
       END AS status
FROM retail.analytics.incident_extracts AS e
JOIN retail.silver.store_incident_notes AS n
  ON n.note_id = e.note_id;
