-- Databricks AI/BI and Advanced Analytics (January 2027 edition)
-- Listing from section 11.4: Measuring the effect on latency and spend

-- Genie usage by product and user, last 30 days
SELECT u.usage_metadata.genie.surface AS genie_product,
       u.identity_metadata.run_as     AS user_name,
       SUM(u.usage_quantity)          AS dbus
FROM system.billing.usage AS u
WHERE u.usage_date >= current_date() - INTERVAL 30 DAYS
  AND u.usage_metadata.genie IS NOT NULL
GROUP BY ALL
ORDER BY dbus DESC;
