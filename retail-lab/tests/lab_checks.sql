-- retail-lab checks: run after 00-04. Every row should show passed = true.
WITH checks AS (
  SELECT 'dim_store has 84 stores' AS check_name,
         (SELECT COUNT(*) FROM retail.gold.dim_store) = 84 AS passed
  UNION ALL
  SELECT 'dim_product has 120 products',
         (SELECT COUNT(*) FROM retail.gold.dim_product) = 120
  UNION ALL
  SELECT 'inventory_daily has no duplicate keys (listing 2.6-1)',
         NOT EXISTS (SELECT 1 FROM retail.gold.inventory_daily
                     GROUP BY store_id, product_id, snapshot_date HAVING COUNT(*) > 1)
  UNION ALL
  SELECT 'every order line has a product (listing 2.6-1)',
         NOT EXISTS (SELECT 1 FROM retail.gold.order_lines AS ol
                     LEFT ANTI JOIN retail.gold.dim_product AS p ON p.product_id = ol.product_id)
  UNION ALL
  SELECT 'yesterday has a snapshot',
         (SELECT COUNT(*) FROM retail.gold.inventory_daily
          WHERE snapshot_date = current_date() - INTERVAL 1 DAY) > 0
  UNION ALL
  SELECT 'company stockout rate is between 4% and 7%',
         (SELECT AVG(CAST(i.is_stockout AS INT)) FROM retail.gold.inventory_daily AS i
          JOIN retail.gold.dim_date AS d ON d.date = i.snapshot_date
          WHERE i.is_ranged AND d.is_trading_day) BETWEEN 0.04 AND 0.07
  UNION ALL
  SELECT 'metric view matches the reference rate for last 28 days (listing 3.8)',
         ABS((SELECT MEASURE(stockout_rate) FROM retail.gold.inventory_metrics
              WHERE snapshot_date >= current_date() - INTERVAL 28 DAYS)
           - (SELECT COUNT_IF(i.is_stockout) / COUNT(*) FROM retail.gold.inventory_daily AS i
              JOIN retail.gold.dim_date AS d ON d.date = i.snapshot_date
              WHERE i.is_ranged AND d.is_trading_day
                AND i.snapshot_date >= current_date() - INTERVAL 28 DAYS)) < 0.000001
  UNION ALL
  SELECT 'forecast exists for every ranged row of yesterday (listing 1.4)',
         (SELECT COUNT(*) FROM retail.gold.inventory_daily AS i
          LEFT ANTI JOIN retail.gold.demand_forecast_daily AS f
            ON f.store_id = i.store_id AND f.product_id = i.product_id
           AND f.forecast_date = i.snapshot_date
          WHERE i.snapshot_date = current_date() - INTERVAL 1 DAY AND i.is_ranged) = 0
  UNION ALL
  SELECT 'incident notes exist for the last 7 days (listing 9.3)',
         (SELECT COUNT(*) FROM retail.silver.store_incident_notes
          WHERE note_date >= current_date() - INTERVAL 7 DAYS) > 0
)
SELECT * FROM checks;
