# Video Game Sales: Medallion Pipeline (Databricks)

A small SQL pipeline that loads a video game sales CSV, cleans it, and summarises sales by publisher.

```
CSV -> Volume -> Bronze (raw) -> Silver (clean) -> Gold (summary)
```

## Requirements

- A Databricks workspace with a catalog named `workspace`
- A SQL warehouse or notebook
- A sales CSV with a header row and these columns: `Rank, Name, Platform, Year, Genre, Publisher, NA_Sales, EU_Sales, JP_Sales, Other_Sales, Global_Sales`

## How to run

1. **Set up:** create the `bronze`, `silver` and `gold` schemas and the `bronze.landing` volume.
2. **Upload:** in Catalog Explorer, open `bronze.landing`, create a folder named `sales` and upload the CSV.
3. **Bronze:** run the `CREATE TABLE` and `COPY INTO` statements.
4. **Silver:** run the `CREATE OR REPLACE TABLE silver.sales` statement.
5. **Gold:** run the `CREATE OR REPLACE TABLE gold.sales` statement.

Run `USE CATALOG workspace;` first in each new session, because the script uses short table names.

## Tables

| Table | Contents |
|---|---|
| `bronze.sales` | Data as loaded from the CSV |
| `silver.sales` | Typed columns, with zero or missing sales filled with the column median |
| `gold.sales` | Total NA, EU, JP and Other sales per publisher |

## Cleaning rules (silver)

- `try_cast` converts each column to its type. Values that cannot be converted become `NULL`.
- `Year` is stored as a date (for example, `2006` becomes `2006-01-01`).
- In each sales column, `0` and `NULL` are replaced with the median of the non-zero values.

## Check the results

```sql
SELECT count(*) FROM bronze.sales;
SELECT count(*) FROM silver.sales;   -- should match bronze
SELECT * FROM gold.sales ORDER BY NA_Sales DESC LIMIT 10;
```

## Known limitations

- A `0` may mean no sales rather than missing data. Filling it with the median can inflate the gold totals.
- `Global_Sales` is filled on its own, so it may not equal the sum of the regional columns.
- `gold.sales` does not include `Global_Sales`.
- Silver and gold are rebuilt in full on every run (not incremental).
- Duplicate rows are not removed.
