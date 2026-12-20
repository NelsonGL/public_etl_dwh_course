# Step 6 — Orchestration with a Data Pipeline

**Goal:** one pipeline `pl_Load_All` that runs the whole load in the right order, on a schedule.
**Time:** 1 h. Replaces the SSIS Control Flow / master package.
**Script (plan B):** `sql/04_orchestration/01_usp_Load_All.sql`.

## 6.1 Create the pipeline

1. Workspace → **+ New item** → **Data pipeline** → name `pl_Load_All`.
2. **Activities** → **Stored procedure**. For each activity: **Settings** → Warehouse `wh_course` → choose the procedure.

## 6.2 Activities and dependencies

Connect the activities with the green **On success** arrow:

```
bronze.usp_Load_Employees ┐
bronze.usp_Load_Geography ├──▶ silver.usp_Load_Employees ┐
bronze.usp_Load_Sales     ┘    silver.usp_Load_Customers ├──▶ gold.usp_Load_DimDate     ┐
                            silver.usp_Load_Sales     ┘    gold.usp_Load_DimEmployee ├──▶ gold.usp_Load_FunctionalRejects ──▶ gold.usp_Load_FactSales
                                                        gold.usp_Load_DimCustomer ┘
```

- The 3 Bronze activities run in parallel (no arrow between them).
- Each Silver activity starts when **all three** Bronze activities have succeeded: draw an arrow from each Bronze activity to each Silver activity, or group them in containers.
- Simpler version, fine for the course: one straight chain of 11 activities.

## 6.3 Run and monitor

1. **Validate** → **Run**.
2. The **Output** tab shows each activity; the **Monitor** hub keeps the history.
3. Run your validation queries (`sql/05_tests/01_validation.sql`).

## 6.4 Schedule

**Schedule** → On → Daily, at 06:00 → **Apply**.

## 6.5 Error handling (optional)

Add a **Stored procedure** activity linked with the red **On failure** arrow from `gold.usp_Load_FactSales`, calling `audit.usp_Log` with the parameters `@ProcedureName = 'pl_Load_All'`, `@Status = 'Failed'`.

## Plan B: one procedure

```sql
EXEC audit.usp_Load_All;
SELECT * FROM audit.LoadLog ORDER BY LogDateTime DESC;
```

The same order, with a log row before and after each step and `TRY ... CATCH`. If a step fails, the log shows which one and the error message.
