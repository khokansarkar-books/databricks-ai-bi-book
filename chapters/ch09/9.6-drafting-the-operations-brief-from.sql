-- Databricks AI/BI and Advanced Analytics (January 2027 edition)
-- Listing from section 9.6: Drafting the operations brief from approved facts

-- 1. Approved facts for last trading week, one row per fact
CREATE OR REPLACE TABLE retail.analytics.brief_facts AS
SELECT 'stockout_rate_chain' AS fact_id,
       CAST(ROUND(MEASURE(stockout_rate) * 100, 1) AS STRING) AS value,
       'Chain stockout rate, last trading week (%)' AS label
FROM retail.gold.inventory_metrics
WHERE snapshot_date BETWEEN :week_start AND :week_end
UNION ALL
(SELECT 'top_theme', extract.theme,
        'Most frequent accepted incident theme, last trading week'
 FROM retail.analytics.incident_extract_status
 WHERE status = 'accepted'
   AND note_date BETWEEN :week_start AND :week_end
 GROUP BY extract.theme
 ORDER BY COUNT(*) DESC
 LIMIT 1);

-- 2. Draft the brief from those facts only
SELECT ai_query(
  'retail-ops-llm',
  CONCAT(
    'Write a weekly operations brief of no more than 150 words. ',
    'Use only the facts below. Cite each fact by its fact_id in brackets. ',
    'Do not state any number that is not in the facts. Facts: ',
    to_json(collect_list(named_struct('fact_id', fact_id,
                                      'value', value, 'label', label)))))
  AS draft_brief
FROM retail.analytics.brief_facts;
