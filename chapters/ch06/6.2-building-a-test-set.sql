-- Databricks AI/BI and Advanced Analytics (January 2027 edition)
-- Listing from section 6.2: Building a test set

-- Test set for the dashboard and Genie Agent
CREATE SCHEMA IF NOT EXISTS retail.validation;

CREATE TABLE IF NOT EXISTS retail.validation.test_questions (
  test_id        STRING  NOT NULL,
  category       STRING  NOT NULL,  -- see Table 6.1
  surface        STRING  NOT NULL,  -- dashboard, genie, or both
  persona        STRING  NOT NULL,  -- see Table 6.3
  question_text  STRING  NOT NULL,
  reference_sql  STRING  NOT NULL,
  tolerance_pct  DOUBLE  DEFAULT 0.0,
  owner          STRING,
  added_on       DATE
) COMMENT 'Validation questions with independent reference SQL';
