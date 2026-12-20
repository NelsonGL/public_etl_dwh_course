# Step 6 — Orchestration with a Data Pipeline

**Goal:** one pipeline `pl_Load_All` that runs the whole load in the right order, on a schedule.
**Time:** 1 h. Replaces the SSIS Control Flow / master package.
**Script (plan B):** `sql/04_orchestration/01_usp_Load_All.sql`.

## 6.1 Create the pipeline

1. Workspace → **+ New item** → **Data pipeline** → name `pl_Load_All`.
2. Two kinds of activities:
   - **Stored procedure**: **Settings** → Warehouse `wh_course` → choose the procedure.
   - **Dataflow**: **Settings** → choose `df_Silver`. The activity refreshes the dataflow and waits for the end.

## 6.2 Activities and dependencies

Connect the activities with the green **On success** arrow:

```
bronze.usp_Load_Employees ┐                                   gold.usp_Load_DimDate     ┐
bronze.usp_Load_Geography ├─▶ silver.usp_Load_Employees ┐     gold.usp_Load_DimEmployee ├─▶ gold.usp_Load_FunctionalRejects ─▶ gold.usp_Load_FactSales
bronze.usp_Load_Sales     ┘   Dataflow df_Silver        ┴──▶  gold.usp_Load_DimCustomer ┘
```

- The 3 Bronze activities run in parallel (no arrow between them).
- `silver.usp_Load_Employees` and the Dataflow `df_Silver` start when **all three** Bronze activities have succeeded, and run in parallel.
- The Gold activities start when both Silver activities have succeeded.
- Simpler version, fine for the course: one straight chain of 10 activities.

The pipeline now mixes code (stored procedures) and low-code (dataflow): this is how most Fabric projects look.

## 6.3 Run and monitor

1. **Validate** → **Run**.
2. The **Output** tab shows each activity; the **Monitor** hub keeps the history.
3. Run your validation queries (`sql/05_tests/01_validation.sql`).

## 6.4 Schedule

**Schedule** → On → Daily, at 06:00 → **Apply**.

## 6.5 Error handling (optional)

Add a **Stored procedure** activity linked with the red **On failure** arrow from `gold.usp_Load_FactSales`, calling `audit.usp_Log` with the parameters `@ProcedureName = 'pl_Load_All'`, `@Status = 'Failed'`.

## Plan B: one procedure

The procedure cannot refresh a dataflow. It runs every SQL step and, for Silver Customers and Sales, calls their T-SQL version if you wrote it (advanced track, Step 4); otherwise it logs `Skipped` and Gold uses the result of the last `df_Silver` refresh.

```sql
EXEC audit.usp_Load_All;
SELECT * FROM audit.LoadLog ORDER BY LogDateTime DESC;
```

The same order, with a log row before and after each step and `TRY ... CATCH`. If a step fails, the log shows which one and the error message.
