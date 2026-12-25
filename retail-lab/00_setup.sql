-- retail-lab 00: catalog and schemas
-- Same as listing 2.1, plus the analytics and validation schemas used from Chapter 6 onwards.
CREATE CATALOG IF NOT EXISTS retail;
CREATE SCHEMA IF NOT EXISTS retail.bronze;
CREATE SCHEMA IF NOT EXISTS retail.silver;
CREATE SCHEMA IF NOT EXISTS retail.gold;
CREATE SCHEMA IF NOT EXISTS retail.analytics   COMMENT 'Experiments, model features and AI extracts (Chapters 7-9)';
CREATE SCHEMA IF NOT EXISTS retail.validation  COMMENT 'Test questions and results (Chapter 6)';
