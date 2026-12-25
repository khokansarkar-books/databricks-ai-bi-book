-- Databricks AI/BI and Advanced Analytics (January 2027 edition)
-- Listing from section 10.4: Protecting sensitive columns

CREATE OR REPLACE FUNCTION retail.gold.mask_loyalty_id(loyalty_id STRING)
RETURNS STRING
RETURN CASE WHEN is_account_group_member('retail_privacy_approved')
            THEN loyalty_id
            ELSE sha2(loyalty_id, 256) END;

ALTER TABLE retail.gold.order_lines
  ALTER COLUMN loyalty_id SET MASK retail.gold.mask_loyalty_id;

CREATE OR REPLACE FUNCTION retail.gold.mask_note_text(note_text STRING)
RETURNS STRING
RETURN CASE WHEN is_account_group_member('retail_store_ops')
            THEN note_text
            ELSE '[redacted — see extracted theme]' END;

ALTER TABLE retail.silver.store_incident_notes
  ALTER COLUMN note_text SET MASK retail.gold.mask_note_text;
