-- Databricks AI/BI and Advanced Analytics (January 2027 edition)
-- Listing from section 9.3: Extracting structured themes with SQL AI Functions

-- Quick start: classify each note into one theme
SELECT note_id,
       ai_classify(note_text,
         '["supplier_late", "delivery_short", "stock_in_backroom",
           "system_count_error", "demand_spike", "damaged_stock",
           "unclear"]',
         MAP('version', '2.0')):response[0]::STRING AS theme
FROM retail.silver.store_incident_notes
WHERE note_date >= current_date() - INTERVAL 7 DAYS;
