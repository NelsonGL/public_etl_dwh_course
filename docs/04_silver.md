# Step 4 — Silver layer (cleaned and typed)

Silver = the ODS layer of the SSIS edition.

**Goal:** typed, cleaned and enriched data in `silver.Employees`, `silver.Customers`, `silver.Sales`; invalid rows in `audit.Rejects_Technical`.
**Time:** 3 h.
**Scripts:** `sql/02_silver/01_silver_tables.sql`, `sql/02_silver/02_silver_procedures.sql`.

## The pattern

| SSIS | T-SQL |
|---|---|
| Derived Column (remove `$`, build email) | `REPLACE`, `LOWER`, `TRANSLATE` in the `SELECT` |
| Data Conversion | `TRY_CONVERT(type, value, style)` → `NULL` if it fails |
| Error Output → Union All → TechnicalRejects | second `INSERT` with the rows where `TRY_CONVERT` is `NULL` |
| Lookup on Geography | `LEFT JOIN bronze.Geography` + `COALESCE(..., 'Unknown')` |
| Sort → remove duplicates | `ROW_NUMBER() OVER (PARTITION BY ...)` + `WHERE rn = 1` |

`CAST` fails the whole statement on the first bad value; `TRY_CONVERT` returns `NULL`. That `NULL` is our "error output".

## 4.1 Tables and procedures

Run `01_silver_tables.sql`. Then complete the TODOs in `02_silver_procedures.sql` (Employees and Customers in class, Sales as homework), run it, then:

```sql
EXEC silver.usp_Load_Employees;
EXEC silver.usp_Load_Customers;
EXEC silver.usp_Load_Sales;

SELECT COUNT(*) FROM silver.Employees;   -- 16 (E-288 rejected)
SELECT COUNT(*) FROM silver.Customers;   -- 627
SELECT COUNT(*) FROM silver.Sales;       -- 3756 (3 rejected)
SELECT * FROM audit.Rejects_Technical; -- 4 rows
```

## 4.2 Silver Employees (guided)

Build it in this order, testing each `SELECT` before turning it into an `INSERT`:

1. `Salary`: `'$92.000'` → `REPLACE` `$` and `.` → `TRY_CONVERT(DECIMAL(18,2), ...)` → `92000.00`.
2. `BirthDate`: `TRY_CONVERT(DATE, BirthDate, 103)`. Style 103 = dd/mm/yyyy. What does style 101 give?
3. `EmailAddress`: `firstname.lastname@adventure-works.com`; `TRANSLATE` removes the accents of José and Hélène.
4. Lookup: `LEFT JOIN bronze.Geography` for `CountryName` and `Continent`.
5. Rejects: the rows where step 1 or 2 returned `NULL`.

## 4.3 Silver Customers (guided)

There is no customer file: customers are extracted from `bronze.Sales`. A customer appears on many orders, so we keep one row per `CustomerAccountNumber` (the most recent order).

Question: why `LEFT JOIN` and not `JOIN` to Geography? Think about Step 8.

## 4.4 Silver Sales (homework)

- Dates dd/mm/yyyy, amounts with a decimal comma: `REPLACE(SubTotal, ',', '.')`.
- New attribute `DaysToShip`.
- Expected rejects: `O-1283` (OrderDate), `O-3009` and `O-4739` (SubTotal).

## Class discussion

Technical reject vs functional reject: a technical reject cannot be converted (36/10/2018); a functional reject is valid data that breaks a business rule (a sale whose employee does not exist). Functional rejects come in Step 5.
