-- Databricks AI/BI and Advanced Analytics (January 2027 edition)
-- Listing from section 9.3: Extracting structured themes with SQL AI Functions

-- Production extraction: structured output, per-row errors, versioned prompt
CREATE OR REPLACE TABLE retail.analytics.incident_extracts AS
WITH calls AS (
  SELECT n.note_id, n.store_id, n.product_id, n.note_date,
         'v3' AS prompt_version,
         ai_query(
           'retail-ops-llm',
           CONCAT(
             'Classify this store incident note. Use exactly one theme from: ',
             'supplier_late, delivery_short, stock_in_backroom, ',
             'system_count_error, demand_spike, damaged_stock, unclear. ',
             'Use unclear if the note does not clearly support one theme. ',
             'Quote the words that support your answer. Note: ', n.note_text),
           responseFormat => '{"type": "json_schema", 
                "json_schema": {"name": "extract", "schema": {"type": "object", 
                "properties": {"theme": {"type": "string"}, 
                "product_text": {"type": "string"}, 
                "evidence": {"type": "string"}}}}}',
           failOnError => false
         ) AS response
  FROM retail.silver.store_incident_notes AS n
  WHERE n.note_date >= current_date() - INTERVAL 7 DAYS
)
SELECT note_id, store_id, product_id, note_date, prompt_version,
       from_json(response.result,
                 'theme STRING, product_text STRING, evidence STRING') AS extract,
       response.errorMessage AS error_message
FROM calls;
