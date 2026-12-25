-- Databricks AI/BI and Advanced Analytics (January 2027 edition)
-- Listing from section 6.8: Regression checks after changes

-- Regressions: passed in the previous run, failed in the latest
WITH runs AS (
  SELECT test_id, surface, run_id, run_ts, passed,
         ROW_NUMBER() OVER (PARTITION BY test_id, surface
                            ORDER BY run_ts DESC) AS run_rank
  FROM retail.validation.test_results
)
SELECT cur.test_id, cur.surface, q.category, q.question_text
FROM runs AS cur
JOIN runs AS prev
  ON  prev.test_id  = cur.test_id
  AND prev.surface  = cur.surface
  AND prev.run_rank = 2
JOIN retail.validation.test_questions AS q
  ON q.test_id = cur.test_id
WHERE cur.run_rank = 1
  AND prev.passed
  AND NOT cur.passed
ORDER BY q.category, cur.test_id;
