-- Databricks AI/BI and Advanced Analytics (January 2027 edition)
-- Listing from section 7.6: Estimating the effect with confidence intervals

-- Difference in differences with a 95% confidence interval
WITH g AS (
  SELECT test_group,
         AVG(rate_change)      AS mean_change,
         VAR_SAMP(rate_change) AS var_change,
         COUNT(*)              AS n_stores
  FROM retail.analytics.policy_test_store_change
  GROUP BY test_group
)
SELECT t.mean_change - c.mean_change                      AS effect,
       SQRT(t.var_change / t.n_stores
          + c.var_change / c.n_stores)                    AS std_error,
       effect - 1.96 * std_error                          AS ci_lower,
       effect + 1.96 * std_error                          AS ci_upper
FROM g AS t
JOIN g AS c
  ON t.test_group = 'treatment' AND c.test_group = 'comparison';
