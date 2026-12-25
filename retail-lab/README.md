# The retail replenishment lab

A runnable version of the lab used throughout *Databricks AI/BI and Advanced Analytics*: one fictional retailer with 84 stores in two regions, 120 products, and a year of daily sales, stock snapshots, returns and store incident notes. Once it is loaded, the listings in [`../chapters/`](../chapters/) run against real rows instead of empty tables.

## What you need

- A Databricks workspace with Unity Catalog, and permission to create a catalog (or ask an admin to create `retail` for you).
- A serverless or Pro SQL warehouse (Small is enough), or a cluster on a recent Databricks Runtime.
- For Chapters 4 and 10: the account groups listed in [`06_governance_groups.md`](06_governance_groups.md).
- For Chapter 9: a chat model serving endpoint. The book calls it `retail-ops-llm`; replace the name with an endpoint available in your workspace.

## Run order

Open each file in the SQL editor (or a notebook with a SQL cell) and run all of it in one go.

| Step | File | What it does | Time on a Small warehouse |
| --- | --- | --- | --- |
| 1 | `00_setup.sql` | Catalog `retail` with the bronze, silver, gold, analytics and validation schemas | seconds |
| 2 | `01_tables.sql` | Creates every lab table (drops and recreates them if they exist) | seconds |
| 3 | `02_generate_sample_data.sql` | Generates the sample data, from 5 January 2026 to yesterday | a few minutes |
| 4 | `03_forecast_and_risk.sql` | `demand_forecast_daily` and `stockout_risk_daily` | about a minute |
| 5 | `04_metric_views.sql` | The `inventory_metrics` and `sales_metrics` metric views from Chapter 3 | seconds |
| 6 | `05_validation_seed.sql` | A starter test set and two test runs for Chapter 6 | seconds |
| 7 | `tests/lab_checks.sql` | Nine checks; every row should show `passed = true` | seconds |

`02_generate_sample_data.sql` uses temporary views, so run the whole file in one session. To refresh the data later (for example so that "last week" moves on), run steps 3 to 5 again.

## What to expect

These are the results from a local run of the generator on 26 December 2026 (see "What has been tested" below). Your numbers depend on the day you run it.

| Item | Result |
| --- | --- |
| `inventory_daily` | about 3.6 million rows (84 stores × 120 products × trading days so far) |
| `order_lines` | about 3.9 million rows, about 6.4 million units |
| `store_incident_notes` | about 5,700 notes, in seven themes plus deliberately ambiguous ones |
| Company stockout rate | 5 to 6% on trading days |
| Eligible stores for the Chapter 7 test (listing 7.3) | 80 |
| Policy effect (listing 7.6-2) | about −0.9 points, 95% interval about −1.1 to −0.8 |

The book's figures (for example the −1.1-point effect in Chapter 7) are illustrative; the lab is built to show the same patterns, not to reproduce every number.

The data is synthetic and deterministic: rerunning the generator on the same day produces the same rows. Stores are closed on 25 December and 1 January, so on 26 December and 2 January "yesterday" queries such as listing 2.6-3 return no sales.

## Following the chapters

- **Chapter 2:** the lab already contains the tables from listings 2.1 to 2.4. If you run listing 2.7-3, it replaces the forecast table with a one-day placeholder; run `03_forecast_and_risk.sql` again afterwards.
- **Chapters 4 and 10:** see [`06_governance_groups.md`](06_governance_groups.md) before you attach row filters or masks.
- **Chapter 7:** listings 7.3 and 7.4 create tables in `retail.analytics`; run them before 7.6.
- **Chapter 8:** listing 8.5 is a fragment. Build `X_train`, `y_train`, `X_test` and `y_test` from the `retail.analytics.stockout_risk_training` view in listing 8.4, splitting by date at `train_end_date`.
- **Chapter 11:** replace `<analytics-warehouse-id>` in listing 11.1 with your warehouse's ID.

## Clean up

```sql
DROP CATALOG retail CASCADE;
```

## What has been tested

The generator (`02`), the forecast and risk tables (`03`), and listings 1.4, 2.6-1 to 2.6-3, 2.7-1, 2.7-2, 6.3, 7.3, 7.4, 7.6-2 (with 7.6-1's `MEASURE()` calls replaced by the equivalent aggregates) and 8.2 were run on Apache Spark 3.5, not on Databricks. Everything that needs Databricks itself has **not** been run yet: table constraints and generated columns, metric views and `MEASURE()`, dashboards and Genie, AI Functions and `ai_forecast`, grants, row filters and masks, system tables and MLflow. If something fails in your workspace, please open an issue with the file name and the error message.
