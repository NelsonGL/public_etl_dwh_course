# Step 2 — Load the files into the Lakehouse

**Goal:** three Delta tables in `lh_landing` (`employees`, `geography`, `sales`) and the four schemas in `wh_course`.
**Time:** 30 min. Replaces the SSIS Flat File connections.

## 2.1 Upload the files

1. Open `lh_landing`.
2. **Files** → `...` → **New subfolder** → `raw`.
3. `raw` → `...` → **Upload** → **Upload files** → select `data/Employees.txt`, `data/Geography.txt`, `data/Sales.csv` (not the `incremental/` files yet).

## 2.2 Turn each file into a table

For each file: `...` next to the file → **Load to Tables** → **New table**.

| File | Table name | Header | Separator |
|---|---|---|---|
| Employees.txt | `employees` | yes | `;` |
| Geography.txt | `geography` | yes | `\|` |
| Sales.csv | `sales` | yes | `;` |

Use exactly these lower-case names: the Bronze procedures read `lh_landing.dbo.employees`, `lh_landing.dbo.geography` and `lh_landing.dbo.sales`.

If your Fabric version does not offer the separator you need in **Load to Tables**, use a **Dataflow Gen2** instead: Get data → Text/CSV → OneLake file → choose the delimiter → destination = `lh_landing`, same table name.

## 2.3 Check the tables

Open the Lakehouse **SQL analytics endpoint** and run:

```sql
SELECT COUNT(*) FROM dbo.employees;   -- 17
SELECT COUNT(*) FROM dbo.geography;   -- 6
SELECT COUNT(*) FROM dbo.sales;       -- 3759
SELECT TOP 5 * FROM dbo.sales;        -- accents OK? "José", "François"
```

Check that the columns are split correctly (16 columns in `sales`) and that the accents are not broken.

## 2.4 Create the schemas in the Warehouse

1. Open `wh_course` → **New SQL query**.
2. Write `sql/00_setup/00_schemas_and_admin.sql` (the TODO in the file says what it must create) and run it.
3. Refresh the explorer: schemas `audit`, `bronze`, `gold`, `silver`; tables `audit.Rejects_Technical`, `audit.Rejects_Dataflow` and `audit.LoadLog`.

## Class discussion

- Why is the Lakehouse table not enough, why copy into Bronze?
- Optional demo: upload `data/original/Sales.csv` (Latin-1) and show the broken accents. Encoding is part of the source contract.
