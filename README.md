# Data Warehousing & ETL with Microsoft Fabric

Course project of the **Data Warehousing & ETL** course (Data Science Tech Institute).
You build a small data warehouse end to end: CSV files → Lakehouse (landing) → **Bronze** (staging) → **Silver** (cleaned, typed) → **Gold** (star schema) → Power BI.
In the SSIS edition these layers were called STA, ODS and DWH: Bronze = STA, Silver = ODS, Gold = DWH.
It is the same project as the SSIS edition of the course. The logic is first written by hand in T-SQL (Bronze, Silver Employees, Gold), then the same Silver rules are built visually with a Dataflow Gen2 (Silver Customers and Sales), the modern equivalent of the SSIS Data Flow. A Data Pipeline replaces the SSIS Control Flow.

## Architecture

```
data/*.csv ──upload──▶ Lakehouse lh_landing (Files → Delta tables)
                                │  three-part name: lh_landing.dbo.<table>
                                ▼
                      Warehouse wh_course
              ┌──────────────┬──────────────┬───────────────────┐
              │ bronze       │ silver       │ gold              │
              │ T-SQL        │ T-SQL +      │ T-SQL             │
              │              │ Dataflow Gen2│                   │
              │ raw copy,    │ typed,       │ star schema,      │
              │ all VARCHAR  │ cleaned,     │ surrogate keys,   │
              │              │ enriched     │ unknown member -1 │
              └──────────────┴──────────────┴───────────────────┘
                     audit: technical rejects + load log
                                │
                                ▼
               Semantic model (Direct Lake) → Power BI report

Orchestration: Data Pipeline pl_Load_All (or EXEC audit.usp_Load_All)
End to end (Step 9): file dropped → OneLake event → pl_End_to_End (Copy → pl_Load_All)
```

Star schema: `FactSales` (one row per order) with `DimDate` (order date and ship date), `DimEmployee` and `DimCustomer`.

## Repository content

| Folder | What is inside |
|---|---|
| `data/` | Source files in UTF-8, `incremental/` for Step 8, `original/` raw files, [DATA_DICTIONARY.md](data/DATA_DICTIONARY.md) |
| `sql/00_setup` | Schemas `bronze`, `silver`, `gold`, `audit` and the admin tables |
| `sql/01_bronze` | Bronze tables (raw copy) and load procedures |
| `sql/02_silver` | Silver tables and the Employees procedure (Customers and Sales are built with the Dataflow `df_Silver`) |
| `sql/03_gold` | Gold: star schema, dimensions (SCD1), functional rejects, fact |
| `sql/04_orchestration` | `audit.usp_Load_All`: the whole load in one call |
| `sql/05_tests` | Validation queries with the expected results |
| `notebooks/` | `nb_ingest.py`: PySpark alternative to the Copy activities (Step 9) |
| `docs/` | Step-by-step instructions |

## How to use this repository

1. Fork or download it.
2. Follow the steps below in order.
3. Every SQL file under `sql/` is a `TODO`: it says what to build and what result to expect, and you write the code. Some parts are done together in class, the others are homework.
4. After each step, compare your results with the expected values in the docs and in `sql/05_tests/01_validation.sql`.

## Steps

| Step | Doc | Scripts | SSIS lesson it replaces |
|---|---|---|---|
| 1 | [Set up Fabric](docs/01_setup_fabric.md) | — | Install Visual Studio + SSIS |
| 2 | [Load the files into the Lakehouse](docs/02_lakehouse.md) | `00_setup` | Flat File connections |
| 3 | [Bronze layer](docs/03_bronze.md) | `01_bronze` | Staging Area Employees / Geography / Sales |
| 4 | [Silver layer](docs/04_silver.md) | `02_silver` + Dataflow `df_Silver` | ODS Area, technical rejects |
| 5 | [Gold layer](docs/05_gold.md) | `03_gold` | Dimensions, SCD, -1 key, FactSales |
| 6 | [Pipeline](docs/06_pipeline.md) | `04_orchestration` | Control Flow / master package |
| 7 | [Power BI](docs/07_powerbi.md) | — | Report on the Gold layer |
| 8 | [Incremental load](docs/08_incremental.md) | `05_tests` | — |
| 9 | [Automate end to end](docs/09_automation.md) | `notebooks/nb_ingest.py` | SQL Server Agent job |

`sql/05_tests/01_validation.sql` lists the expected value of every check after Steps 5 and 8: write the queries and compare.

## Fabric Warehouse vs SQL Server

- No `NVARCHAR`: use `VARCHAR` (the warehouse is UTF-8).
- No `DATETIME`: use `DATETIME2(6)`.
- Primary and foreign keys are `NOT ENFORCED`: the ETL is responsible for integrity, which is why every dimension has a `-1` row.
- `IDENTITY` only on `BIGINT`, without seed or increment; values have gaps.
- The default collation is case-sensitive (`Latin1_General_100_BIN2_UTF8`): `'us'` ≠ `'US'`.

## Prerequisites

- A Fabric capacity (the 60-day trial is enough) and a workspace.
- Power BI Desktop (Windows) or the Power BI web editor.
- Basic T-SQL.
