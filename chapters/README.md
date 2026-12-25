# Listings by chapter

Every listing from the January 2027 edition, as printed in copies built on or after 26 December 2026, one file per listing. Files are named by section number; a section with more than one listing has `-1`, `-2` and so on. Each SQL file starts with two comment lines naming the section.

Corrections to printed listings are in [`../ERRATA.md`](../ERRATA.md). The runnable lab is in [`../retail-lab/`](../retail-lab/).

## Chapter 1: From Lakehouse Data to Business Decisions

| Section | File | What it does |
| --- | --- | --- |
| 1.4 Tracing source data to the decision | [`1.4-tracing-source-data-to-the-decision.sql`](ch01/1.4-tracing-source-data-to-the-decision.sql) | Product–store pairs with the lowest days of cover (yesterday's snapshot) |

## Chapter 2: Prepare Data and Run Databricks SQL

| Section | File | What it does |
| --- | --- | --- |
| 2.1 Introducing the reusable lab tables | [`2.1-introducing-the-reusable-lab-tables.sql`](ch02/2.1-introducing-the-reusable-lab-tables.sql) | Create the lab catalog and medallion schemas |
| 2.3 Modelling order lines | [`2.3-modelling-order-lines.sql`](ch02/2.3-modelling-order-lines.sql) | Create the order_lines fact table |
| 2.4 Modelling inventory snapshots | [`2.4-modelling-inventory-snapshots.sql`](ch02/2.4-modelling-inventory-snapshots.sql) | Create the inventory_daily snapshot table |
| 2.6 Reconciling joins | [`2.6-1-reconciling-joins.sql`](ch02/2.6-1-reconciling-joins.sql) | 1. Key uniqueness: duplicate snapshot rows |
| 2.6 Reconciling joins | [`2.6-2-reconciling-joins.sql`](ch02/2.6-2-reconciling-joins.sql) | 3. Snapshot completeness for the last 28 trading days |
| 2.6 Reconciling joins | [`2.6-3-reconciling-joins.sql`](ch02/2.6-3-reconciling-joins.sql) | 4. Totals before and after joining to the snapshot grain |
| 2.7 Running baseline queries on a serverless SQL warehouse | [`2.7-1-running-baseline-queries-on-a-serverless.sql`](ch02/2.7-1-running-baseline-queries-on-a-serverless.sql) | Baseline 1: net sales and units by region, last full trading week |
| 2.7 Running baseline queries on a serverless SQL warehouse | [`2.7-2-running-baseline-queries-on-a-serverless.sql`](ch02/2.7-2-running-baseline-queries-on-a-serverless.sql) | Baseline 2: stockout days by store, last 28 days |
| 2.7 Running baseline queries on a serverless SQL warehouse | [`2.7-3-running-baseline-queries-on-a-serverless.sql`](ch02/2.7-3-running-baseline-queries-on-a-serverless.sql) | Baseline 3: placeholder demand forecast (replaced in Chapter 8) |

## Chapter 3: Define Trusted Metrics with Unity Catalog

| Section | File | What it does |
| --- | --- | --- |
| 3.5 Implementing shared measures with metric views | [`3.5-1-implementing-shared-measures-with-metric.sql`](ch03/3.5-1-implementing-shared-measures-with-metric.sql) | The inventory_metrics metric view (stockout rate) |
| 3.5 Implementing shared measures with metric views | [`3.5-2-implementing-shared-measures-with-metric.sql`](ch03/3.5-2-implementing-shared-measures-with-metric.sql) | The sales_activity view and sales_metrics metric view |
| 3.6 Querying metric views | [`3.6-querying-metric-views.sql`](ch03/3.6-querying-metric-views.sql) | Query stockout measures by region with MEASURE() |
| 3.8 Reconciling store and regional results | [`3.8-reconciling-store-and-regional-results.sql`](ch03/3.8-reconciling-store-and-regional-results.sql) | Reference check: metric view vs. independent query, last full week |

## Chapter 4: Build and Publish AI/BI Dashboards

| Section | File | What it does |
| --- | --- | --- |
| 4.2 Configuring datasets | [`4.2-configuring-datasets.sql`](ch04/4.2-configuring-datasets.sql) | ds_store_attention: stores ranked by stockout rate for each trading week |
| 4.7 Verifying what a viewer can see | [`4.7-verifying-what-a-viewer-can-see.sql`](ch04/4.7-verifying-what-a-viewer-can-see.sql) | Row filter: regional managers see only their own region |

## Chapter 5: Configure Genie for Business Questions

| Section | File | What it does |
| --- | --- | --- |
| 5.3 Encoding business definitions | [`5.3-encoding-business-definitions.txt`](ch05/5.3-encoding-business-definitions.txt) | Genie Agent general instructions (text, not SQL) |
| 5.4 Adding trusted SQL examples | [`5.4-adding-trusted-sql-examples.sql`](ch05/5.4-adding-trusted-sql-examples.sql) | Example: Which stores had the most stockouts last week? |

## Chapter 6: Validate Dashboards and Genie Answers

| Section | File | What it does |
| --- | --- | --- |
| 6.2 Building a test set | [`6.2-building-a-test-set.sql`](ch06/6.2-building-a-test-set.sql) | Test set for the dashboard and Genie Agent |
| 6.3 Comparing outputs with reference SQL | [`6.3-comparing-outputs-with-reference-sql.sql`](ch06/6.3-comparing-outputs-with-reference-sql.sql) | Reference: stockout rate by region, last complete trading week |
| 6.8 Regression checks after changes | [`6.8-regression-checks-after-changes.sql`](ch06/6.8-regression-checks-after-changes.sql) | Regressions: passed in the previous run, failed in the latest |

## Chapter 7: Explain Changes with Statistical Analysis

| Section | File | What it does |
| --- | --- | --- |
| 7.3 Defining cohorts | [`7.3-defining-cohorts.sql`](ch07/7.3-defining-cohorts.sql) | Eligible stores: open throughout both windows, no refit planned |
| 7.4 Designing a simple experiment | [`7.4-designing-a-simple-experiment.sql`](ch07/7.4-designing-a-simple-experiment.sql) | Stratified random assignment, reproducible from a fixed seed |
| 7.6 Estimating the effect with confidence intervals | [`7.6-1-estimating-the-effect-with-confidence.sql`](ch07/7.6-1-estimating-the-effect-with-confidence.sql) | Change in stockout rate per store, baseline to evaluation |
| 7.6 Estimating the effect with confidence intervals | [`7.6-2-estimating-the-effect-with-confidence.sql`](ch07/7.6-2-estimating-the-effect-with-confidence.sql) | Difference in differences with a 95% confidence interval |

## Chapter 8: Forecast Demand and Predict Stockout Risk

| Section | File | What it does |
| --- | --- | --- |
| 8.2 Building a seasonal baseline | [`8.2-building-a-seasonal-baseline.sql`](ch08/8.2-building-a-seasonal-baseline.sql) | Seasonal naïve baseline with a 14-day horizon, scored over 12 weeks |
| 8.3 Backtesting forecasts against the baseline | [`8.3-backtesting-forecasts-against-the.sql`](ch08/8.3-backtesting-forecasts-against-the.sql) | A second baseline: ai_forecast version 2, 14 days from the forecast origin |
| 8.4 Features available at decision time | [`8.4-features-available-at-decision-time.sql`](ch08/8.4-features-available-at-decision-time.sql) | Training rows: features at end of snapshot day, label over next 7 days |
| 8.5 Tracking model runs with MLflow | [`8.5-tracking-model-runs-with-mlflow.py`](ch08/8.5-tracking-model-runs-with-mlflow.py) | Train a stockout-risk model and log it to MLflow and Unity Catalog |

## Chapter 9: Use SQL AI Functions and Generative AI

| Section | File | What it does |
| --- | --- | --- |
| 9.3 Extracting structured themes with SQL AI Functions | [`9.3-1-extracting-structured-themes-with-sql-ai.sql`](ch09/9.3-1-extracting-structured-themes-with-sql-ai.sql) | Quick start: classify each note into one theme |
| 9.3 Extracting structured themes with SQL AI Functions | [`9.3-2-extracting-structured-themes-with-sql-ai.sql`](ch09/9.3-2-extracting-structured-themes-with-sql-ai.sql) | Production extraction: structured output, per-row errors, versioned prompt |
| 9.5 Handling failed and uncertain results | [`9.5-handling-failed-and-uncertain-results.sql`](ch09/9.5-handling-failed-and-uncertain-results.sql) | Assign a status to each extract |
| 9.6 Drafting the operations brief from approved facts | [`9.6-drafting-the-operations-brief-from.sql`](ch09/9.6-drafting-the-operations-brief-from.sql) | 1. Approved facts for last trading week, one row per fact |

## Chapter 10: Govern Analytics with Unity Catalog

| Section | File | What it does |
| --- | --- | --- |
| 10.2 Grants: least privilege by group | [`10.2-grants-least-privilege-by-group.sql`](ch10/10.2-grants-least-privilege-by-group.sql) | Business users: gold metric views only, no raw tables |
| 10.3 Protecting sensitive rows | [`10.3-protecting-sensitive-rows.sql`](ch10/10.3-protecting-sensitive-rows.sql) | One rule, reused on every table with a store_id |
| 10.4 Protecting sensitive columns | [`10.4-protecting-sensitive-columns.sql`](ch10/10.4-protecting-sensitive-columns.sql) | Column masks for loyalty_id and incident note text |
| 10.5 Using lineage and audit records to investigate access | [`10.5-using-lineage-and-audit-records-to.sql`](ch10/10.5-using-lineage-and-audit-records-to.sql) | 1. Lineage: everything that reads from dim_product |
| 10.7 Verifying access for three roles | [`10.7-verifying-access-for-three-roles.sql`](ch10/10.7-verifying-access-for-three-roles.sql) | Run as each test account |

## Chapter 11: Manage Performance, Cost, and Adoption

| Section | File | What it does |
| --- | --- | --- |
| 11.1 Measuring before tuning | [`11.1-measuring-before-tuning.sql`](ch11/11.1-measuring-before-tuning.sql) | Slowest dashboard queries over the last 14 days |
| 11.3 Tuning the queries and tables behind the dashboard | [`11.3-tuning-the-queries-and-tables-behind-the.sql`](ch11/11.3-tuning-the-queries-and-tables-behind-the.sql) | 1. Cluster the snapshot table on the dashboard's filter columns |
| 11.4 Measuring the effect on latency and spend | [`11.4-1-measuring-the-effect-on-latency-and.sql`](ch11/11.4-1-measuring-the-effect-on-latency-and.sql) | Weekly spend by workload tag (DBUs × list price) |
| 11.4 Measuring the effect on latency and spend | [`11.4-2-measuring-the-effect-on-latency-and.sql`](ch11/11.4-2-measuring-the-effect-on-latency-and.sql) | Genie usage by product and user, last 30 days |
