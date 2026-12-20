/* =====================================================================
   02_bronze_procedures.sql  (Step 3 - Bronze layer)
   One procedure per source (= one SSIS package per source).

   TODO
   Create  bronze.usp_Load_Employees, bronze.usp_Load_Geography,
   bronze.usp_Load_Sales.
   - Source: the lakehouse tables  lh_landing.dbo.employees / geography / sales
   - Full reload: running a procedure twice must give the same result.

   Expected after running the three procedures:
     bronze.Employees 17 rows, bronze.Geography 6 rows, bronze.Sales 3759 rows
   ===================================================================== */
