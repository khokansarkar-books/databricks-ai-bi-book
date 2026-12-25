-- Databricks AI/BI and Advanced Analytics (January 2027 edition)
-- Listing from section 2.4: Modelling inventory snapshots

CREATE TABLE IF NOT EXISTS retail.gold.inventory_daily (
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
