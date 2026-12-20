# Step 5 — Gold layer (star schema)

Gold = the DWH layer of the SSIS edition.

**Goal:** `DimDate`, `DimEmployee`, `DimCustomer`, `FactSales` and `FunctionalRejects` loaded.
**Time:** 4 h.
**Scripts:** `sql/03_gold/01_gold_tables.sql`, `sql/03_gold/02_gold_procedures.sql`.

## The model

```
               DimDate ── (OrderDateKey, ShipDateKey)
                  │
DimEmployee ── FactSales ── DimCustomer
```

- **Grain:** one row per order. `OrderNumber` stays in the fact as a degenerate dimension.
- **Measures:** `SubTotal`, `TotalCost`, `TaxAmount`, `FreightAmount`, `DaysToShip`.
- **Role-playing dimension:** `DimDate` is used twice (order date and ship date).
- **Surrogate keys:** `BIGINT IDENTITY`; the business keys (`EmployeeID`, `CustomerAccountNumber`) stay as attributes.
- **Unknown member:** a `-1` row in every dimension, inserted with `SET IDENTITY_INSERT ... ON`.

## 5.1 Tables

Run `01_gold_tables.sql`. It also inserts the `-1` rows.

```sql
SELECT * FROM gold.DimEmployee;   -- 1 row: EmployeeKey -1
SELECT * FROM gold.DimCustomer;   -- 1 row: CustomerKey -1
```

## 5.2 Procedures

Complete the TODOs in `02_gold_procedures.sql` (`gold.usp_Load_DimDate` is given), run it, then in this order:

```sql
EXEC gold.usp_Load_DimDate;            -- 2018-01-01 .. 2025-12-31 + -1
EXEC gold.usp_Load_DimEmployee;
EXEC gold.usp_Load_DimCustomer;
EXEC gold.usp_Load_FunctionalRejects;
EXEC gold.usp_Load_FactSales;
```

Why this order? The fact needs the dimensions; the functional rejects are computed against the dimensions before the fact load.

## 5.3 Dimensions: SCD Type 1

| SSIS | T-SQL |
|---|---|
| Lookup no match → OLE DB Destination | `INSERT ... WHERE NOT EXISTS` |
| Lookup match → Conditional Split (changed?) → OLE DB Command | `UPDATE ... FROM ... JOIN ... WHERE EXISTS (SELECT ... EXCEPT SELECT ...)` |

Test SCD1: change the salary of one employee in `silver.Employees` with an `UPDATE`, run `gold.usp_Load_DimEmployee` and check that the dimension row was overwritten, with no new row.

## 5.4 Fact: lookups become LEFT JOINs

Each SSIS Lookup in the fact package becomes a `LEFT JOIN` to a dimension, and the "no match → -1" path becomes `COALESCE(key, -1)`. No sale is lost.

## 5.5 The E-288 story

1. Step 4 rejected Rachel Valdez (E-288) because of her birth date `36/03/1978`.
2. She is not in `DimEmployee`.
3. Her 130 sales are loaded with `EmployeeKey = -1` and logged in `gold.FunctionalRejects`.

```sql
SELECT * FROM gold.vw_RejectsSummary;
SELECT COUNT(*) FROM gold.FactSales WHERE EmployeeKey = -1;   -- 130
```

Exercise: fix the birth date in `data/Employees.txt` (for example 26/03/1978), reload the file in the Lakehouse (Load to Tables → Overwrite), run the whole chain again. The `-1` rows disappear.

## 5.6 Validate

Run `sql/05_tests/01_validation.sql` and compare with the "Expected" column.

## Optional

- Write `gold.usp_Load_DimEmployee_SCD2`: keep the history of City and CountryCode (expire the current row with `ValidTo` and `IsCurrent = 0`, insert a new version).
- Rewrite `gold.usp_Load_DimCustomer` with one `MERGE` instead of `UPDATE` + `INSERT`.
