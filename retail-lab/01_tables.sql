-- retail-lab 01: lab tables
-- order_lines and inventory_daily follow listings 2.3 and 2.4. order_lines adds a loyalty_id column,
-- which the column mask in listing 10.4 and the access test in 10.7 expect (see ERRATA.md).
-- The other tables are described in the book's text but not printed as listings.

CREATE OR REPLACE TABLE retail.gold.dim_date (
  date             DATE    NOT NULL,
  day_of_week      INT     NOT NULL COMMENT '1 = Monday ... 7 = Sunday',
  trading_week     INT     NOT NULL COMMENT 'Monday-to-Sunday week number, counted from the first lab week',
  week_start_date  DATE    NOT NULL,
  week_end_date    DATE    NOT NULL,
  is_trading_day   BOOLEAN NOT NULL,
  CONSTRAINT dim_date_pk PRIMARY KEY (date)
) COMMENT 'Calendar with trading weeks (Monday to Sunday) and trading days';

CREATE OR REPLACE TABLE retail.gold.dim_store (
  store_id       STRING  NOT NULL,
  store_name     STRING  NOT NULL,
  region         STRING  NOT NULL,
  store_format   STRING  NOT NULL,
  opening_date   DATE    NOT NULL,
  closing_date   DATE,
  refit_planned  BOOLEAN NOT NULL,
  CONSTRAINT dim_store_pk PRIMARY KEY (store_id)
) COMMENT 'One row per store';

CREATE OR REPLACE TABLE retail.gold.dim_product (
  product_id    STRING        NOT NULL,
  product_name  STRING        NOT NULL,
  category      STRING        NOT NULL,
  unit_price    DECIMAL(10,2) NOT NULL,
  unit_cost     DECIMAL(10,2) NOT NULL,
  CONSTRAINT dim_product_pk PRIMARY KEY (product_id)
) COMMENT 'One row per product; unit_cost is the current standard cost';

CREATE OR REPLACE TABLE retail.gold.order_lines (
  order_id        STRING        NOT NULL,
  line_number     INT           NOT NULL,
  order_ts        TIMESTAMP     NOT NULL,
  order_date      DATE          NOT NULL,
  store_id        STRING        NOT NULL,
  product_id      STRING        NOT NULL,
  units           INT           NOT NULL,
  gross_amount    DECIMAL(12,2) NOT NULL,
  discount_amount DECIMAL(12,2) NOT NULL,
  net_amount      DECIMAL(12,2) NOT NULL,
  loyalty_id      STRING        COMMENT 'Loyalty card number; masked in Chapter 10',
  CONSTRAINT order_lines_pk PRIMARY KEY (order_id, line_number),
  CONSTRAINT order_lines_store_fk FOREIGN KEY (store_id)
    REFERENCES retail.gold.dim_store,
  CONSTRAINT order_lines_product_fk FOREIGN KEY (product_id)
    REFERENCES retail.gold.dim_product
)
COMMENT 'One row per order line. Returns are held in retail.gold.returns.';

CREATE OR REPLACE TABLE retail.gold.returns (
  return_id       STRING        NOT NULL,
  order_id        STRING        NOT NULL,
  return_date     DATE          NOT NULL,
  store_id        STRING        NOT NULL,
  product_id      STRING        NOT NULL,
  units_returned  INT           NOT NULL,
  refund_amount   DECIMAL(12,2) NOT NULL,
  is_resaleable   BOOLEAN       NOT NULL,
  CONSTRAINT returns_pk PRIMARY KEY (return_id)
) COMMENT 'One row per return, dated on the day it is received';

CREATE OR REPLACE TABLE retail.gold.inventory_daily (
  snapshot_date   DATE    NOT NULL,
  store_id        STRING  NOT NULL,
  product_id      STRING  NOT NULL,
  on_hand_units   INT     NOT NULL,
  on_order_units  INT     NOT NULL,
  is_ranged       BOOLEAN NOT NULL,
  is_stockout     BOOLEAN GENERATED ALWAYS AS (is_ranged AND on_hand_units <= 0),
  CONSTRAINT inventory_daily_pk
    PRIMARY KEY (store_id, product_id, snapshot_date)
)
CLUSTER BY (snapshot_date, store_id)
COMMENT 'Closing stock per store, product, and trading day; semi-additive.';

CREATE OR REPLACE TABLE retail.silver.product_ranging (
  store_id     STRING NOT NULL,
  product_id   STRING NOT NULL,
  ranged_from  DATE   NOT NULL,
  ranged_to    DATE   NOT NULL COMMENT '9999-12-31 while still ranged'
) COMMENT 'Which products each store is meant to stock, and when';

CREATE OR REPLACE TABLE retail.silver.store_incident_notes (
  note_id     STRING NOT NULL,
  store_id    STRING NOT NULL,
  product_id  STRING,
  note_date   DATE   NOT NULL,
  note_text   STRING NOT NULL
) COMMENT 'Free-text notes written by store staff about availability incidents';

CREATE TABLE IF NOT EXISTS retail.validation.test_questions (
  test_id        STRING  NOT NULL,
  category       STRING  NOT NULL,
  surface        STRING  NOT NULL,
  persona        STRING  NOT NULL,
  question_text  STRING  NOT NULL,
  reference_sql  STRING  NOT NULL,
  tolerance_pct  DOUBLE  DEFAULT 0.0,
  owner          STRING,
  added_on       DATE
) COMMENT 'Validation questions with independent reference SQL'
TBLPROPERTIES ('delta.feature.allowColumnDefaults' = 'supported');

CREATE TABLE IF NOT EXISTS retail.validation.test_results (
  test_id   STRING    NOT NULL,
  surface   STRING    NOT NULL,
  run_id    STRING    NOT NULL,
  run_ts    TIMESTAMP NOT NULL,
  passed    BOOLEAN   NOT NULL,
  note      STRING
) COMMENT 'One row per test, surface and run (used by listing 6.8)';
