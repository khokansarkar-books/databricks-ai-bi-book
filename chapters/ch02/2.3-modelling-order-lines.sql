-- Databricks AI/BI and Advanced Analytics (January 2027 edition)
-- Listing from section 2.3: Modelling order lines

CREATE TABLE IF NOT EXISTS retail.gold.order_lines (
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
