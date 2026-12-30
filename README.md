<div align="center">

<a href="https://www.amazon.com/dp/B0HR22G39N"><img src="docs/images/cover.jpg" alt="Databricks AI/BI and Advanced Analytics, January 2027 edition" width="300"></a>

# Databricks AI/BI and Advanced Analytics

**A Practitioner's Guide to Intelligent Dashboards, Genie, and Analytics on the Lakehouse**

Companion code for the book by **Khokan Sarkar** · January 2027 edition · The Databricks Data and AI Engineering Series

[**Kindle**](https://www.amazon.com/dp/B0HR22G39N) · [**Paperback**](https://www.amazon.com/dp/B0HR1R8MJR)

</div>

---

## About the book

A dashboard flags rising stockouts. Which stores should you investigate first, and how much should you order? The book follows a retail replenishment team from that first alert to an approved order decision. Along the way you define governed metrics with Unity Catalog metric views, publish AI/BI dashboards, configure a Genie Agent, check every answer against reference SQL, and add experiments, forecasts, stockout risk scores and SQL AI Functions.

## What you will build

- A retail lakehouse with daily sales, stock snapshots, returns and store incident notes, at the right grain
- Shared measures for net sales, gross margin and stockout rate, as metric views
- Dashboard datasets and a Genie Agent with trusted SQL examples and a test set
- A controlled experiment with a difference-in-differences estimate
- A seasonal forecast baseline, an `ai_forecast` comparison and a stockout risk model tracked with MLflow
- Structured evidence from incident notes with `ai_classify` and `ai_query`, and a verified weekly brief
- Row filters, column masks, grants and the cost and performance queries behind a rollout

## Figures from the book

<p align="center"><img src="docs/images/fig-1.2-architecture.png" alt="Figure 1.2" width="640"><br><em>Figure 1.2: From retail source systems through governed tables to the replenishment decision.</em></p>

<p align="center"><img src="docs/images/fig-3.2-metric-lineage.png" alt="Figure 3.2" width="640"><br><em>Figure 3.2: One stockout-rate definition, used by SQL, dashboards and Genie.</em></p>

<p align="center"><img src="docs/images/fig-12.2-decision-workflow.png" alt="Figure 12.2" width="640"><br><em>Figure 12.2: The weekly decision, from signal to measured outcome.</em></p>

<p align="center"><a href="https://www.amazon.com/dp/B0HR22G39N"><strong>Get the Kindle edition</strong></a> · <a href="https://www.amazon.com/dp/B0HR1R8MJR"><strong>Get the paperback</strong></a></p>

---

## What is in this repository

| Folder or file | What it holds |
| --- | --- |
| [`chapters/`](chapters/) | All 42 listings from the book, one file each, named by section number (for example `3.5-1-implementing-shared-measures-with-metric-views.sql`), with an [index](chapters/README.md) |
| [`retail-lab/`](retail-lab/) | The lab as scripts you can run: schemas, tables, a year of generated sample data (several million rows), forecast and risk tables, metric views, a starter test set and checks |
| [`ERRATA.md`](ERRATA.md) | Corrections to printed listings, and where the lab differs from them |

## Requirements

- A Databricks workspace with Unity Catalog and a serverless or Pro SQL warehouse
- Permission to create the `retail` catalog
- For Chapters 4 and 10, a few account groups; for Chapter 9, a chat model serving endpoint (see [`retail-lab/README.md`](retail-lab/README.md))

## Getting started

1. Clone this repository, or add it to your workspace as a Git folder.
2. Run the files in `retail-lab/` in order, as described in [`retail-lab/README.md`](retail-lab/README.md). The last step, `tests/lab_checks.sql`, should show `passed = true` on every row.
3. Follow the book chapter by chapter, running the matching files in `chapters/`.

To remove everything afterwards, run `DROP CATALOG retail CASCADE;`.

**Tested so far:** the data generator and the plain-SQL listings were run on Apache Spark 3.5. The Databricks-only parts (metric views, dashboards, Genie, AI Functions, governance, system tables and MLflow) have not yet been run in a Databricks workspace. If something fails, please [open an issue](../../issues) with the file name and the error message.

## Enjoying the book?

If this book or its code helped you, please consider leaving a short, honest review on Amazon. Reviews help other engineers find the book and help keep the series up to date.

**[Write a review on Amazon](https://www.amazon.com/review/create-review?asin=B0HR22G39N)** · ⭐ Star this repository on GitHub

## On the website

- [Posts from this book](https://khokansarkar-books.github.io/books/databricks-ai-bi/#posts): short, practical fixes for real problems

## Also in The Databricks Data and AI Engineering Series

- [Databricks for Data Engineers](https://www.amazon.com/dp/B0HRVF55LK)
- [Mastering Databricks Lakeflow](https://www.amazon.com/dp/B0GZ46MK6C)
- [Mastering Databricks Unity Catalog](https://www.amazon.com/dp/B0HQQ1GY8Z)
- [Mastering Databricks Lakebase](https://www.amazon.com/dp/B0HV24RDYT)
- [The Data Architect's Guide to Databricks](https://www.amazon.com/dp/B0HCPJPNCR)
- [Databricks Genie & Ontology](https://www.amazon.com/dp/B0HSLNZZGW)
- [Building AI Agents on Databricks](https://www.amazon.com/dp/B0HRSRTC3T)
- [Building Production Agentic Solutions on Databricks](https://www.amazon.com/dp/B0HPWNDSDM)

[All books by Khokan Sarkar on Amazon](https://www.amazon.com/s?k=Khokan+Sarkar+Databricks)

## Licence

The code in this repository is under the [MIT licence](LICENSE). The book's text, diagrams, cover and the images in `docs/images` are copyright Khokan Sarkar, all rights reserved.

Databricks, Unity Catalog, Delta Lake, MLflow, AI/BI and Genie are trademarks of their respective owners. This repository and the book are independent and are not affiliated with or endorsed by Databricks, Inc. The retailer and all data in the lab are fictional.
