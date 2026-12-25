-- retail-lab 02: synthetic sample data
-- Runs on a serverless SQL warehouse or any cluster with Databricks Runtime 15.4 LTS or above.
-- Everything is deterministic (hash-based), so re-running gives the same data for the same dates.
-- Data runs from Monday 5 January 2026 to yesterday, so the book's "last week" and
-- "last 28 days" queries always return rows.
--
-- Size: 84 stores x 120 products, about 3.7 million inventory rows and 4 to 5 million
-- order lines by late December 2026. Takes a few minutes on a Small serverless warehouse.

-- Random numbers: every 'random' value is pmod(xxhash64(<keys>), 1000000) / 1000000.0,
-- a uniform number in [0, 1) that is the same every time for the same keys.

-- ---------- calendar ----------
CREATE OR REPLACE TEMPORARY VIEW gen_dates AS
SELECT d AS date,
       dayofweek(d) - 1 + CASE WHEN dayofweek(d) = 1 THEN 7 ELSE 0 END AS day_of_week,
       CAST(floor(datediff(d, DATE'2026-01-05') / 7) AS INT) + 1    AS trading_week,
       date_sub(d, CAST(pmod(datediff(d, DATE'2026-01-05'), 7) AS INT)) AS week_start_date,
       date_add(date_sub(d, CAST(pmod(datediff(d, DATE'2026-01-05'), 7) AS INT)), 6) AS week_end_date,
       NOT (month(d) = 12 AND day(d) = 25) AND NOT (month(d) = 1 AND day(d) = 1) AS is_trading_day
FROM (SELECT explode(sequence(DATE'2026-01-05', date_add(current_date(), 30))) AS d);

-- ---------- stores: 42 North, 42 South ----------
CREATE OR REPLACE TEMPORARY VIEW gen_stores AS
SELECT concat('S', lpad(CAST(n AS STRING), 3, '0'))                 AS store_id,
       concat('Store ', lpad(CAST(n AS STRING), 3, '0'))            AS store_name,
       CASE WHEN n % 2 = 1 THEN 'North' ELSE 'South' END            AS region,
       CASE WHEN n % 3 = 0 THEN 'Superstore'
            WHEN n % 3 = 1 THEN 'Neighbourhood' ELSE 'Express' END  AS store_format,
       CASE WHEN n IN (83, 84) THEN DATE'2026-04-06'
            ELSE date_add(DATE'2018-01-01', CAST((pmod(xxhash64(concat('open', n)), 1000000) / 1000000.0) * 2500 AS INT)) END AS opening_date,
       CAST(NULL AS DATE)                                           AS closing_date,
       n IN (81, 82)                                                AS refit_planned,
       CASE WHEN n % 3 = 0 THEN 1.6 WHEN n % 3 = 1 THEN 1.0 ELSE 0.6 END AS size_factor
FROM (SELECT explode(sequence(1, 84)) AS n);

-- ---------- products: 120 in six categories ----------
CREATE OR REPLACE TEMPORARY VIEW gen_products AS
SELECT concat('P', lpad(CAST(n AS STRING), 4, '0'))                 AS product_id,
       concat(element_at(array('Fresh', 'Dairy', 'Bakery', 'Pantry', 'Household', 'Personal care'), (n % 6) + 1),
              ' item ', CAST(n AS STRING))                          AS product_name,
       element_at(array('Fresh', 'Dairy', 'Bakery', 'Pantry', 'Household', 'Personal care'), (n % 6) + 1) AS category,
       CAST(round(1.5 + (pmod(xxhash64(concat('price', n)), 1000000) / 1000000.0) * 18, 2) AS DECIMAL(10,2)) AS unit_price,
       0.25 + (pmod(xxhash64(concat('pop', n)), 1000000) / 1000000.0) * 3.0                         AS popularity
FROM (SELECT explode(sequence(1, 120)) AS n);

-- ---------- ranging: about 4% of store-product pairs are delisted during the year ----------
CREATE OR REPLACE TEMPORARY VIEW gen_ranging AS
SELECT s.store_id, p.product_id,
       greatest(s.opening_date, DATE'2026-01-05') AS ranged_from,
       CASE WHEN (pmod(xxhash64(concat('delist', s.store_id, p.product_id)), 1000000) / 1000000.0) < 0.04
            THEN date_add(DATE'2026-02-01', CAST((pmod(xxhash64(concat('dl', s.store_id, p.product_id)), 1000000) / 1000000.0) * 280 AS INT))
            ELSE DATE'9999-12-31' END AS ranged_to
FROM gen_stores AS s CROSS JOIN gen_products AS p;

-- ---------- policy test assignment, computed the same way as listings 7.3 and 7.4 ----------
CREATE OR REPLACE TEMPORARY VIEW gen_assignment AS
SELECT store_id,
       CASE WHEN ROW_NUMBER() OVER (PARTITION BY concat(region, ' | ', store_format)
                                    ORDER BY xxhash64(store_id, 'cover-policy-2026')) % 2 = 1
            THEN 'treatment' ELSE 'comparison' END AS test_group
FROM gen_stores
WHERE opening_date < DATE'2026-03-02' AND NOT refit_planned;

-- ---------- daily store-product grain with demand and stockouts ----------
-- Stores are closed on non-trading days (25 December, 1 January), so those days have no sales.
-- Stockout probability: about 6.1% until the end of April, 5.5% afterwards (season),
-- and 4.6% for treatment stores once the seven-day cover rule is live (from 11 May 2026).
CREATE OR REPLACE TEMPORARY VIEW gen_daily AS
WITH grid AS (
  SELECT d.date, d.day_of_week, d.is_trading_day, r.store_id, r.product_id, s.region, s.size_factor, p.popularity, p.unit_price,
         (d.date BETWEEN r.ranged_from AND r.ranged_to) AND d.date >= s.opening_date AS is_ranged,
         a.test_group
  FROM gen_dates AS d
  CROSS JOIN gen_ranging AS r
  JOIN gen_stores   AS s ON s.store_id = r.store_id
  JOIN gen_products AS p ON p.product_id = r.product_id
  LEFT JOIN gen_assignment AS a ON a.store_id = r.store_id
  WHERE d.date < current_date() AND d.date >= s.opening_date
),
probs AS (
  SELECT *,
         CASE WHEN test_group = 'treatment' AND date >= DATE'2026-05-11' THEN 0.046
              WHEN test_group = 'treatment' AND date >= DATE'2026-04-27' THEN 0.052
              WHEN date >= DATE'2026-05-01' THEN 0.055
              ELSE 0.061 END
         + CASE WHEN region = 'North' THEN 0.003 ELSE -0.003 END AS p_stockout,
         popularity * size_factor
         * element_at(array(0.85, 0.9, 0.95, 1.0, 1.2, 1.35, 1.1), day_of_week)
         * (1 + 0.15 * sin(2 * pi() * dayofyear(date) / 365.0)) AS mu,
         (pmod(xxhash64(concat('so', store_id, product_id, CAST(date AS STRING))), 1000000) / 1000000.0) AS u_so,
         (pmod(xxhash64(concat('d1', store_id, product_id, CAST(date AS STRING))), 1000000) / 1000000.0) AS u1,
         (pmod(xxhash64(concat('d2', store_id, product_id, CAST(date AS STRING))), 1000000) / 1000000.0) AS u2,
         (pmod(xxhash64(concat('oh', store_id, product_id, CAST(date AS STRING))), 1000000) / 1000000.0) AS u3,
         (pmod(xxhash64(concat('oo', store_id, product_id, CAST(date AS STRING))), 1000000) / 1000000.0) AS u4
  FROM grid
)
SELECT date, store_id, product_id, unit_price, test_group, is_ranged,
       is_ranged AND u_so < p_stockout AS stockout,
       CASE WHEN NOT is_ranged OR NOT is_trading_day OR u_so < p_stockout THEN 0
            ELSE greatest(0, CAST(round(mu + sqrt(mu) * sqrt(-2 * ln(greatest(u1, 1e-9))) * cos(2 * pi() * u2)) AS INT))
       END AS units,
       CASE WHEN NOT is_ranged OR u_so < p_stockout THEN 0
            ELSE 1 + CAST(u3 * 12 * mu AS INT) END AS on_hand_units,
       CASE WHEN u4 < 0.35 THEN CAST(2 + u4 * 30 * mu AS INT) ELSE 0 END AS on_order_units
FROM probs;

-- ---------- order lines: units split into one to three orders ----------
CREATE OR REPLACE TEMPORARY VIEW gen_order_lines AS
WITH sold AS (
  SELECT *, LEAST(units, 1 + CAST((pmod(xxhash64(concat('n', store_id, product_id, CAST(date AS STRING))), 1000000) / 1000000.0) * 3 AS INT)) AS n_orders
  FROM gen_daily WHERE units > 0
),
split AS (
  SELECT s.*, k,
         CAST(floor(units / n_orders) AS INT) + CASE WHEN k <= units % n_orders THEN 1 ELSE 0 END AS line_units
  FROM sold AS s
  LATERAL VIEW explode(sequence(1, n_orders)) t AS k
)
SELECT concat('O', date_format(date, 'yyyyMMdd'), '-', store_id, '-', product_id, '-', CAST(k AS STRING)) AS order_id,
       1 AS line_number,
       CAST(date AS TIMESTAMP) + make_interval(0, 0, 0, 0, 8 + CAST((pmod(xxhash64(concat('t', store_id, product_id, k, CAST(date AS STRING))), 1000000) / 1000000.0) * 13 AS INT),
                                               CAST((pmod(xxhash64(concat('m', store_id, product_id, k, CAST(date AS STRING))), 1000000) / 1000000.0) * 59 AS INT), 0) AS order_ts,
       date AS order_date, store_id, product_id,
       line_units AS units,
       CAST(line_units * unit_price AS DECIMAL(12,2)) AS gross_amount,
       CAST(CASE WHEN (pmod(xxhash64(concat('disc', store_id, product_id, k, CAST(date AS STRING))), 1000000) / 1000000.0) < 0.15
                 THEN line_units * unit_price * 0.10 ELSE 0 END AS DECIMAL(12,2)) AS discount_amount,
       CAST(line_units * unit_price * CASE WHEN (pmod(xxhash64(concat('disc', store_id, product_id, k, CAST(date AS STRING))), 1000000) / 1000000.0) < 0.15
                                           THEN 0.90 ELSE 1.0 END AS DECIMAL(12,2)) AS net_amount,
       CASE WHEN (pmod(xxhash64(concat('loy', store_id, product_id, k, CAST(date AS STRING))), 1000000) / 1000000.0) < 0.4
            THEN concat('L', lpad(CAST(pmod(xxhash64(store_id, product_id, k, date), 900000) + 100000 AS STRING), 9, '0'))
       END AS loyalty_id
FROM split;

-- ---------- incident notes: about 3% of stockout rows get a note ----------
CREATE OR REPLACE TEMPORARY VIEW gen_notes AS
WITH picked AS (
  SELECT *, CAST((pmod(xxhash64(concat('th', store_id, product_id, CAST(date AS STRING))), 1000000) / 1000000.0) * 8 AS INT) AS t
  FROM gen_daily
  WHERE stockout AND (pmod(xxhash64(concat('note', store_id, product_id, CAST(date AS STRING))), 1000000) / 1000000.0) < 0.03
)
SELECT concat('N', date_format(date, 'yyyyMMdd'), '-', store_id, '-', product_id) AS note_id,
       store_id, product_id, date AS note_date,
       element_at(array(
         concat('Supplier delivery for ', product_id, ' arrived two days late again. Shelf empty since opening.'),
         concat('Delivery was short: ordered 24 of ', product_id, ', received 12. Sold through by lunchtime.'),
         concat('Found two cases of ', product_id, ' in the backroom after the gap was reported. Restocked at 3pm.'),
         concat('System shows stock for ', product_id, ' but shelf and backroom are empty. Count looks wrong.'),
         concat('Unusual rush on ', product_id, ' after a local event, sold out by mid-morning.'),
         concat('Pallet of ', product_id, ' damaged in transit, all units written off.'),
         concat('Gap on ', product_id, ' again today. Not sure why, will check with the team tomorrow.'),
         concat('Customer complaint about missing ', product_id, '. Delivery late and part of it damaged.')
       ), t + 1) AS note_text
FROM picked;

-- ---------- write the tables ----------
INSERT OVERWRITE retail.gold.dim_date
SELECT date, day_of_week, trading_week, week_start_date, week_end_date, is_trading_day FROM gen_dates;

INSERT OVERWRITE retail.gold.dim_store
SELECT store_id, store_name, region, store_format, opening_date, closing_date, refit_planned FROM gen_stores;

INSERT OVERWRITE retail.gold.dim_product
SELECT product_id, product_name, category, unit_price,
       CAST(unit_price * (0.55 + (pmod(xxhash64(concat('cost', product_id)), 1000000) / 1000000.0) * 0.2) AS DECIMAL(10,2)) AS unit_cost
FROM gen_products;

INSERT OVERWRITE retail.silver.product_ranging
SELECT store_id, product_id, ranged_from, ranged_to FROM gen_ranging;

INSERT OVERWRITE retail.gold.inventory_daily
  (snapshot_date, store_id, product_id, on_hand_units, on_order_units, is_ranged)
SELECT date, store_id, product_id, on_hand_units, on_order_units, is_ranged FROM gen_daily;

INSERT OVERWRITE retail.gold.order_lines
SELECT * FROM gen_order_lines;

-- About 1.5% of order lines are returned within 1 to 14 days
INSERT OVERWRITE retail.gold.returns
SELECT concat('R-', order_id) AS return_id, order_id,
       date_add(order_date, 1 + CAST((pmod(xxhash64(concat('rd', order_id)), 1000000) / 1000000.0) * 14 AS INT)) AS return_date,
       store_id, product_id, units AS units_returned, net_amount AS refund_amount,
       (pmod(xxhash64(concat('rs', order_id)), 1000000) / 1000000.0) < 0.7 AS is_resaleable
FROM retail.gold.order_lines
WHERE (pmod(xxhash64(concat('ret', order_id)), 1000000) / 1000000.0) < 0.015
  AND date_add(order_date, 1 + CAST((pmod(xxhash64(concat('rd', order_id)), 1000000) / 1000000.0) * 14 AS INT)) < current_date();

INSERT OVERWRITE retail.silver.store_incident_notes
SELECT note_id, store_id, product_id, note_date, note_text FROM gen_notes;
