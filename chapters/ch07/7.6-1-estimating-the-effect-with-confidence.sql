-- Databricks AI/BI and Advanced Analytics (January 2027 edition)
-- Listing from section 7.6: Estimating the effect with confidence intervals

-- Change in stockout rate per store, baseline to evaluation
CREATE OR REPLACE VIEW retail.analytics.policy_test_store_change AS
WITH daily AS (
  SELECT store_id, snapshot_date,
         MEASURE(stockout_days) AS stockout_days,
         MEASURE(ranged_days)   AS ranged_days
  FROM retail.gold.inventory_metrics
  WHERE snapshot_date BETWEEN DATE'2026-03-02' AND DATE'2026-07-05'
  GROUP BY store_id, snapshot_date
),
by_period AS (
  SELECT a.store_id, a.test_group,
         CASE WHEN d.snapshot_date <= DATE'2026-04-26' THEN 'baseline'
              WHEN d.snapshot_date >= DATE'2026-05-11' THEN 'evaluation'
         END AS period,
         SUM(d.stockout_days) / SUM(d.ranged_days) AS stockout_rate
  FROM daily AS d
  JOIN retail.analytics.policy_test_assignment AS a
    ON a.store_id = d.store_id
  GROUP BY ALL
  HAVING period IS NOT NULL
)
SELECT store_id, test_group,
       MAX(CASE WHEN period = 'evaluation' THEN stockout_rate END)
     - MAX(CASE WHEN period = 'baseline'   THEN stockout_rate END)
         AS rate_change
FROM by_period
GROUP BY store_id, test_group;
