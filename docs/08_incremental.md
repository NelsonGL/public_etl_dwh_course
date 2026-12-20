# Step 8 — New data arrives: 2022, 2023, 2024

**Goal:** add three years of sales and check that the warehouse follows.
**Time:** 1 h.

## 8.1 Append the files to the Lakehouse table

1. Upload `data/incremental/Sales_2022.csv`, `Sales_2023.csv`, `Sales_2024.csv` to `lh_landing` → Files → `raw`.
2. For each file: **Load to Tables** → **Existing table** → `sales` → mode **Append** → separator `;`.
3. Check in the SQL analytics endpoint: `SELECT COUNT(*) FROM dbo.sales;` → 5109.

## 8.2 Reload

Run `pl_Load_All` (or `EXEC audit.usp_Load_All;`).

## 8.3 Validate

Run your validation queries (`sql/05_tests/01_validation.sql`) and compare with the "After Step 8" column:

| Check | Expected |
|---|---|
| bronze.Sales / silver.Sales / FactSales | 5109 / 5106 / 5106 |
| silver.Customers | 639 |
| Fact rows with EmployeeKey -1 | 216 |
| Customers with CountryName 'Unknown' | 7 (IE, ES, IT) |

## 8.4 What happened

- Bronze and Silver are full reloads (`TRUNCATE` + `INSERT` in SQL, **Replace** in the dataflow), so they simply contain all the years.
- The dimensions are **not** truncated: SCD1 inserts the 12 new customers and updates nothing else. The existing surrogate keys do not change, so reports and bookmarks stay valid.
- The fact is rebuilt from Silver with the current keys.
- New countries (IE, ES, IT) are not in `Geography.txt`: the `LEFT JOIN` keeps the customers with `CountryName = 'Unknown'`.

## Exercises

1. Add IE (Ireland), ES (Spain) and IT (Italy) to `Geography.txt`, reload it in the Lakehouse (Overwrite) and run the pipeline. The 7 customers get their country (SCD1 update).
2. The fact is rebuilt every time. Write a version of `gold.usp_Load_FactSales` that only inserts the orders not yet in the fact (`WHERE NOT EXISTS` on `OrderNumber`). When is a full reload still necessary?
3. If you wrote the SCD2 version of `DimEmployee` (Step 5, optional), move an employee to another city and check which sales keep the old version.
