# Errata and notes

Corrections to listings printed in the January 2027 edition of *Databricks AI/BI and Advanced Analytics*, and the places where the runnable lab differs from them. The files in [`chapters/`](chapters/) match the book as corrected on 26 December 2026. The corrections below are kept here for readers with copies printed or downloaded before that date.

## Corrections to printed listings

All three are fixed in copies of the January 2027 edition built on or after 26 December 2026.

### 9.6 Drafting the operations brief: `ORDER BY` and `LIMIT` apply to the whole union

In the first part of listing 9.6, `ORDER BY COUNT(*) DESC LIMIT 1` is meant to pick the most frequent theme, but in SQL it applies to the result of the whole `UNION ALL`, so the statement fails. Put the second query in parentheses:

```sql
UNION ALL
(SELECT 'top_theme', extract.theme,
        'Most frequent accepted incident theme, last trading week'
 FROM retail.analytics.incident_extract_status
 WHERE status = 'accepted'
   AND note_date BETWEEN :week_start AND :week_end
 GROUP BY extract.theme
 ORDER BY COUNT(*) DESC
 LIMIT 1);
```

### 10.4 and 10.7: `order_lines` has no `loyalty_id` column (now added to listing 2.3)

Listing 10.4 masks `retail.gold.order_lines.loyalty_id`, and listing 10.7 reads it, but the table definition in listing 2.3 has no such column. Add it before running Chapter 10:

```sql
ALTER TABLE retail.gold.order_lines ADD COLUMN loyalty_id STRING
  COMMENT 'Loyalty card number; masked in Chapter 10';
```

The lab's `01_tables.sql` includes the column from the start.

### 11.4 Genie usage query

In the first build of the January 2027 edition, the query that tracks Genie usage (after "set a Genie budget before the pilot expands") was printed as running text instead of a code listing. It is [`chapters/ch11/11.4-2-measuring-the-effect-on-latency-and-spend.sql`](chapters/ch11/11.4-2-measuring-the-effect-on-latency-and-spend.sql).

## Things the book describes but does not print

- **`retail.analytics` schema:** in copies built before 26 December 2026, listing 2.1 creates bronze, silver and gold only, but Chapters 7 to 9 write to `retail.analytics`. The corrected listing 2.1 creates it; `retail-lab/00_setup.sql` creates it along with `retail.validation`.
- **Tables:** `dim_date`, `dim_store`, `dim_product`, `returns`, `silver.product_ranging`, `silver.store_incident_notes`, `validation.test_results` and `stockout_risk_daily` are described in the text only. Their definitions are in `retail-lab/01_tables.sql` and `03_forecast_and_risk.sql`.
- **Forecast table:** the placeholder in listing 2.7-3 has one forecast date and no `forecast_origin_date`, which listing 8.4 needs. `retail-lab/03_forecast_and_risk.sql` builds one forecast per day with its origin date.
- **Listing 8.5** is a fragment: `X_train`, `y_train`, `X_test` and `y_test` come from the training view in listing 8.4.

## Placeholders to replace

- `retail-ops-llm` (listings 9.3-2 and 9.6): the name of a chat model serving endpoint in your workspace.
- `<analytics-warehouse-id>` (listing 11.1): your SQL warehouse's ID.
- Group names in listings 4.7 and 10.2 to 10.4: see `retail-lab/06_governance_groups.md`.

## Notes

- **Listing 6.2** uses a column `DEFAULT`. If your workspace reports that column defaults are not enabled, add `TBLPROPERTIES ('delta.feature.allowColumnDefaults' = 'supported')`, as the lab does.
- **Listings 4.7 and 10.3** are two versions of the same idea; use one or the other (see `retail-lab/06_governance_groups.md`).

## Not included

Dashboards, Genie Agent configuration and model serving endpoints are built in the Databricks UI as the book describes; they are not stored in this repository.
