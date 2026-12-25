# Groups for Chapters 4 and 10

The row filters, masks and grants in listings 4.7 and 10.2 to 10.4 check account group membership. Create these account groups (Account console → User management → Groups) and add one test user to each before you run those listings:

| Group | Used in | Purpose |
| --- | --- | --- |
| `ops_all_regions` | 4.7, 10.3 | Sees every region |
| `ops_managers_north` | 4.7, 10.3 | North regional managers |
| `ops_managers_south` | 4.7, 10.3 | South regional managers |
| `retail_business_users` | 10.2 | Metric views and dimensions only |
| `retail_analysts` | 10.2, 10.3 | All of `retail.gold`, read-only |
| `retail_privacy_approved` | 10.4 | Sees unmasked `loyalty_id` |
| `retail_store_ops` | 10.4 | Sees unmasked incident note text |

Listings 4.7 and 10.3 are two versions of the same idea: 4.7 filters `dim_store` by region for the dashboard chapter, and 10.3 replaces it with one rule on every table that has a `store_id`. Use one or the other, not both, or a North manager's `store_access` lookup on `dim_store` will itself be filtered.

To remove a filter or mask again:

```sql
ALTER TABLE retail.gold.dim_store DROP ROW FILTER;
ALTER TABLE retail.gold.inventory_daily DROP ROW FILTER;
ALTER TABLE retail.gold.order_lines DROP ROW FILTER;
ALTER TABLE retail.gold.stockout_risk_daily DROP ROW FILTER;
ALTER TABLE retail.gold.order_lines ALTER COLUMN loyalty_id DROP MASK;
ALTER TABLE retail.silver.store_incident_notes ALTER COLUMN note_text DROP MASK;
```
