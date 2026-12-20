/* =====================================================================
   02_gold_procedures.sql  (Step 5 - Gold layer)

   TODO
   Create
     gold.usp_Load_DimDate            every day from 2018-01-01 to 2025-12-31
     gold.usp_Load_DimEmployee        SCD Type 1 from silver.Employees
     gold.usp_Load_DimCustomer        SCD Type 1 from silver.Customers
     gold.usp_Load_FunctionalRejects  sales whose employee, customer or
                                      order date is not in its dimension
     gold.usp_Load_FactSales          from silver.Sales
     gold.vw_RejectsSummary           number of functional rejects per
                                      dimension and business key

   Rules
   - SCD Type 1: a changed attribute overwrites the dimension row; a new
     business key adds a row. Existing surrogate keys never change.
   - No sale may be lost: if a dimension row is missing, the fact row
     uses the key -1 and the sale is logged as a functional reject.
   - Every procedure must be re-runnable.

   Expected
     DimEmployee 17 rows (with -1), DimCustomer 628 rows (with -1)
     FactSales 3756 rows, 130 of them with the Unknown employee
     FunctionalRejects 130 rows. Explain why.
   ===================================================================== */
