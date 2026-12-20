# Step 3 — Bronze layer (staging)

Bronze = the STA layer of the SSIS edition.

**Goal:** `bronze.Employees`, `bronze.Geography`, `bronze.Sales` loaded by three stored procedures.
**Time:** 1 h 30 (Employees guided, Geography guided, Sales = homework).
**Scripts:** `sql/01_bronze/01_bronze_tables.sql`, `sql/01_bronze/02_bronze_procedures.sql`.

## The pattern

| SSIS (one package per file) | Fabric (one procedure per file) |
|---|---|
| Execute SQL Task "Truncate" | `TRUNCATE TABLE bronze.X;` |
| Flat File Source | `FROM lh_landing.dbo.x` |
| OLE DB Destination | `INSERT INTO bronze.X` |
| Column mapping | the column list of the `INSERT` |

Every Bronze column is `VARCHAR(255)`: nothing must fail at this stage. Dates, amounts and codes stay as text.

## 3.1 Tables

Run `01_bronze_tables.sql` in `wh_course`.

## 3.2 Procedures

Open `02_bronze_procedures.sql`. `bronze.usp_Load_Employees` is the worked example; complete the TODOs of Geography (guided) and Sales (homework), run the file, then:

```sql
EXEC bronze.usp_Load_Employees;
EXEC bronze.usp_Load_Geography;
EXEC bronze.usp_Load_Sales;

SELECT COUNT(*) FROM bronze.Employees;   -- 17
SELECT COUNT(*) FROM bronze.Geography;   -- 6
SELECT COUNT(*) FROM bronze.Sales;       -- 3759
```

Run the procedures twice: the counts do not change (the `TRUNCATE` makes the load re-runnable).

## 3.3 Look at the dirty data

```sql
SELECT * FROM bronze.Employees WHERE EmployeeID = 'E-288';                 -- BirthDate 36/03/1978
SELECT * FROM bronze.Sales WHERE OrderNumber IN ('O-1283','O-3009','O-4739');
```

These rows load fine in Bronze because everything is text. Silver will catch them.

## Teaching variant

Load `bronze.Geography` with a **Dataflow Gen2** (Get data → Lakehouse → `geography` → destination `wh_course`, table `bronze.Geography`, update method **Replace**). Students see the visual, drag-and-drop way next to the T-SQL way.

## Homework

Write `bronze.usp_Load_Sales` following the Employees pattern.
