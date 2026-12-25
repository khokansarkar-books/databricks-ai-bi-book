-- Databricks AI/BI and Advanced Analytics (January 2027 edition)
-- Listing from section 2.7: Running baseline queries on a serverless SQL warehouse

-- Baseline 1: net sales and units by region, last full trading week
SELECT s.region,
       SUM(ol.units)      AS units,
       SUM(ol.net_amount) AS net_sales
FROM retail.gold.order_lines AS ol
JOIN retail.gold.dim_store   AS s ON s.store_id = ol.store_id
JOIN retail.gold.dim_date    AS d ON d.date     = ol.order_date
WHERE d.trading_week = (SELECT MAX(trading_week) - 1 FROM retail.gold.dim_date
                       WHERE date <= current_date())
GROUP BY s.region
ORDER BY net_sales DESC;
