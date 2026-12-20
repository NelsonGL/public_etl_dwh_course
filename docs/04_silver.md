# Step 4 — Silver layer (cleaned and typed)

Silver = the ODS layer of the SSIS edition.

**Goal:** typed, cleaned and enriched data in `silver.Employees`, `silver.Customers`, `silver.Sales`; invalid rows logged as rejects.
**Time:** 3 h 30.
**Scripts:** `sql/02_silver/01_silver_tables.sql`, `sql/02_silver/02_silver_procedures.sql`.

**Split by entity.** The same rules are applied with two tools:

| Entity | Tool | Why |
|---|---|---|
| Employees | T-SQL procedure, written by hand | learn what a conversion, a reject and a lookup really are |
| Customers, Sales | Dataflow Gen2 `df_Silver` (Power Query, visual) | the same rules, now with boxes: the modern equivalent of the SSIS Data Flow |

Do Employees first. The Dataflow part only makes sense once you have written the logic yourself.

## 4.1 Tables

Write `01_silver_tables.sql` and run it. The Dataflow will write into the existing `silver.Customers` and `silver.Sales`, so the column types are decided here, in SQL.

## 4.2 Silver Employees in T-SQL (guided)

| SSIS | T-SQL |
|---|---|
| Derived Column (remove `$`, build email) | `REPLACE`, `LOWER`, `TRANSLATE` in the `SELECT` |
| Data Conversion | `TRY_CONVERT(type, value, style)` → `NULL` if it fails |
| Error Output → Union All → TechnicalRejects | second `INSERT` with the rows where `TRY_CONVERT` is `NULL` |
| Lookup on Geography | `LEFT JOIN bronze.Geography` + `COALESCE(..., 'Unknown')` |

`CAST` fails the whole statement on the first bad value; `TRY_CONVERT` returns `NULL`. That `NULL` is our "error output".

Build it in this order, testing each `SELECT` before turning it into an `INSERT`:

1. `Salary`: `'$92.000'` → `REPLACE` `$` and `.` → `TRY_CONVERT(DECIMAL(18,2), ...)` → `92000.00`.
2. `BirthDate`: `TRY_CONVERT(DATE, BirthDate, 103)`. Style 103 = dd/mm/yyyy. What does style 101 give?
3. `EmailAddress`: `firstname.lastname@adventure-works.com`; `TRANSLATE` removes the accents of José and Hélène.
4. Lookup: `LEFT JOIN bronze.Geography` for `CountryName` and `Continent`.
5. Rejects: the rows where step 1 or 2 returned `NULL`, into `audit.Rejects_Technical`.

Write `silver.usp_Load_Employees` in `02_silver_procedures.sql`, run it, then:

```sql
EXEC silver.usp_Load_Employees;
SELECT COUNT(*) FROM silver.Employees;        -- 16 (E-288 rejected)
SELECT * FROM audit.Rejects_Technical;        -- 1 row: E-288, BirthDate 36/03/1978
```

## 4.3 Dataflow Gen2 df_Silver

Workspace → **+ New item** → **Dataflow Gen2** → name `df_Silver`.

| SSIS Data Flow | Power Query (Dataflow Gen2) |
|---|---|
| OLE DB Source | Get data → Warehouse `wh_course` → table |
| Data Conversion | Change type (with **Using locale** for dates and decimals) |
| Derived Column | Add column → Custom column |
| Lookup | Merge queries (Left outer) |
| Sort → remove duplicates | Remove duplicates |
| Error output → rejects | **Keep errors** on a referenced query |
| OLE DB Destination | Data destination → Warehouse → existing table → **Replace** |

### Sources

1. **Get data** → **Warehouse** → `wh_course` → select `bronze.Sales` and `bronze.Geography` → **Create**.
2. Rename the two queries `Sales` and `Geography`. Leave **Enable staging** on: loading into a Warehouse requires it.

### Query Customers (guided)

1. Right-click `Sales` → **Reference** → rename the new query `Customers`.
2. **Choose columns**: `CustomerAccountNumber`, `CustomerFirstName`, `CustomerLastName`, `CustomerAddr`, `CustomerCity`, `CustomerCountry`.
3. **Remove duplicates** on all six columns. (In this dataset a customer always has the same attributes on every order. With real data you would keep the most recent order: that is what the advanced-track SQL version does with `ROW_NUMBER`.)
4. **Merge queries** → second table `Geography`, `CustomerCountry` = `CountryCode`, join kind **Left outer** → expand `CountryName`, `Continent`.
5. **Replace values**: `null` → `Unknown` in `CountryName` and `Continent`.
6. **Rename** the columns to match `silver.Customers`: `FirstName`, `LastName`, `AddressLine`, `City`, `CountryCode`.
7. **Data destination** → Warehouse `wh_course` → **Existing table** `silver.Customers` → update method **Replace** → check the column mapping.

Expected: 627 rows.

### Query Sales (homework, with the help below)

1. Right-click `Sales` → **Reference** → rename `Sales_Converted`.
2. **Choose columns**: `OrderNumber`, `OrderDate`, `ShipDate`, `EmployeeIdentifier`, `CustomerAccountNumber`, `SubTotal`, `TotalCost`, `TaxAmount`, `FreightAmount`. Rename `EmployeeIdentifier` → `EmployeeID`.
3. **Change type → Using locale**, locale **French (France)**: `OrderDate`, `ShipDate` → Date; the four amounts → Decimal number. The French locale reads dd/mm/yyyy and the decimal comma. Look at the `Error` cells that appear: they are the dirty rows.
4. Right-click `Sales_Converted` → **Reference** → rename `Sales_Clean`:
   - **Remove errors** (Home → Remove rows → Remove errors).
   - **Add column → Custom column** `DaysToShip` = `Duration.Days([ShipDate] - [OrderDate])`, type Whole number.
   - **Data destination** → existing table `silver.Sales` → **Replace**.
5. Right-click `Sales_Converted` → **Reference** → rename `Sales_Rejects`:
   - **Keep errors** (Home → Keep rows → Keep errors).
   - **Choose columns**: `OrderNumber` only (the error cells cannot be written to a table) → rename it `SourceKey`.
   - **Custom columns**: `RejectDateTime` = `DateTime.LocalNow()`, `SourceTable` = `"bronze.Sales"`, `RejectDescription` = `"Date or amount could not be converted"`.
   - **Data destination** → existing table `audit.Rejects_Dataflow` → **Replace**.
6. Disable the data destination of the source queries (`Sales`, `Geography`, `Sales_Converted`): only `Customers`, `Sales_Clean` and `Sales_Rejects` are written.

**Publish**, then **Refresh now**. Check:

```sql
SELECT COUNT(*) FROM silver.Customers;     -- 627
SELECT COUNT(*) FROM silver.Sales;         -- 3756
SELECT * FROM audit.Rejects_Dataflow;      -- 3 rows: O-1283, O-3009, O-4739
```

If a dirty row is not rejected, look at its value in `Sales_Converted`: the locale decides what is an error. Note it for the class discussion.

## Class discussion

- Technical reject vs functional reject: a technical reject cannot be converted (36/10/2018); a functional reject is valid data that breaks a business rule (a sale whose employee does not exist). Functional rejects come in Step 5.
- SQL vs Dataflow for the same rule: which one is easier to read, to test, to version in Git, to debug? Which one tells you *which column* failed?
- Why `LEFT JOIN` / **Left outer** and not an inner join to Geography? Think about Step 8.

## Advanced track

Rewrite `df_Silver` as two T-SQL procedures, `silver.usp_Load_Customers` (keep the most recent order with `ROW_NUMBER`) and `silver.usp_Load_Sales` (one reject row per wrong value). The validation results must be identical.
