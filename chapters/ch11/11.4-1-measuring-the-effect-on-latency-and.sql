-- Databricks AI/BI and Advanced Analytics (January 2027 edition)
-- Listing from section 11.4: Measuring the effect on latency and spend

-- Weekly spend by workload tag (DBUs × list price)
SELECT DATE_TRUNC('WEEK', u.usage_date)       AS week_start,
       u.custom_tags['workload']              AS workload,
       SUM(u.usage_quantity * p.pricing.default) AS list_cost
FROM system.billing.usage AS u
JOIN system.billing.list_prices AS p
  ON  p.sku_name = u.sku_name
  AND u.usage_end_time >= p.price_start_time
  AND (p.price_end_time IS NULL OR u.usage_end_time < p.price_end_time)
WHERE u.usage_date >= current_date() - INTERVAL 8 WEEKS
GROUP BY ALL
ORDER BY week_start, list_cost DESC;
