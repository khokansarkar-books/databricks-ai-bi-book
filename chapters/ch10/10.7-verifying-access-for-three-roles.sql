-- Databricks AI/BI and Advanced Analytics (January 2027 edition)
-- Listing from section 10.7: Verifying access for three roles

-- Run as each test account
SELECT current_user()                           AS test_user,
       COUNT(DISTINCT s.region)                 AS regions_visible,
       COUNT(DISTINCT i.store_id)               AS stores_visible,
       MAX(ol.loyalty_id)                       AS sample_loyalty_id,
       MAX(n.note_text)                         AS sample_note_text
FROM retail.gold.inventory_daily AS i
JOIN retail.gold.dim_store AS s ON s.store_id = i.store_id
LEFT JOIN retail.gold.order_lines AS ol
  ON ol.store_id = i.store_id AND ol.order_date = i.snapshot_date
LEFT JOIN retail.silver.store_incident_notes AS n
  ON n.store_id = i.store_id AND n.note_date = i.snapshot_date
WHERE i.snapshot_date = current_date() - INTERVAL 1 DAY;
