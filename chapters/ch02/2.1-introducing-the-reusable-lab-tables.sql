-- Databricks AI/BI and Advanced Analytics (January 2027 edition)
-- Listing from section 2.1: Introducing the reusable lab tables

-- Create the lab catalog and medallion schemas
CREATE CATALOG IF NOT EXISTS retail;
CREATE SCHEMA IF NOT EXISTS retail.bronze;
CREATE SCHEMA IF NOT EXISTS retail.silver;
CREATE SCHEMA IF NOT EXISTS retail.gold;
CREATE SCHEMA IF NOT EXISTS retail.analytics;  -- experiments, models and AI extracts (Chapters 7-9)

-- Make retail.gold the default for this session
USE CATALOG retail;
USE SCHEMA gold;
