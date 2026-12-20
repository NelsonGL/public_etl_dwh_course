/* =====================================================================
   02_silver_procedures.sql  (Step 4 - Silver layer)

   SSIS component            ->  T-SQL equivalent to use here
   ------------------------------------------------------------------
   Derived Column            ->  expression in the SELECT (REPLACE, LOWER, DATEDIFF)
   Data Conversion           ->  TRY_CONVERT (returns NULL instead of failing)
   Error Output -> Rejects   ->  second INSERT with the rows where TRY_CONVERT is NULL
   Lookup (Geography)        ->  LEFT JOIN bronze.Geography
   Sort (remove duplicates)  ->  ROW_NUMBER() ... WHERE rn = 1

   Style 103 = dd/mm/yyyy (the format used in the source files).
   Each procedure first removes its own rejects from the previous run,
   so audit.Rejects_Technical always shows the rejects of the last load.

   Write each SELECT first, check the result, then turn it into an INSERT.
   Expected results are in docs/04_silver.md and sql/05_tests.
   ===================================================================== */

/* ---------------------------------------------------------------------
   Silver Employees (guided)
   --------------------------------------------------------------------- */
CREATE OR ALTER PROCEDURE silver.usp_Load_Employees AS
BEGIN
    DELETE FROM audit.Rejects_Technical WHERE SourceTable = 'bronze.Employees';
    TRUNCATE TABLE silver.Employees;

    -- TODO 1: INSERT INTO silver.Employees (all its columns) SELECT ... FROM bronze.Employees
    --   - Salary   '$92.000'    -> remove '$' and '.' -> TRY_CONVERT(DECIMAL(18,2), ...)
    --   - BirthDate '15/01/1980' -> TRY_CONVERT(DATE, BirthDate, 103)
    --   - EmailAddress = firstname.lastname@adventure-works.com
    --       hint: LOWER, REPLACE(' ', ''), and TRANSLATE to remove accents:
    --       TRANSLATE(x, 'áàâäéèêëíìîïóòôöúùûüçñ', 'aaaaeeeeiiiioooouuuucn')
    --   - CountryName, Continent: LEFT JOIN bronze.Geography, 'Unknown' when not found
    --   - keep only the rows where BirthDate AND Salary could be converted

    -- TODO 2: INSERT INTO audit.Rejects_Technical one row per value that could not be converted
    --   (ProcedureName 'silver.usp_Load_Employees', SourceTable 'bronze.Employees',
    --    SourceKey = EmployeeID, RejectColumn, RejectValue, RejectDescription)
    --   Expected: 1 reject (E-288, BirthDate 36/03/1978)
END;
GO

/* ---------------------------------------------------------------------
   Silver Customers (guided)
   There is no customer file: customers come from bronze.Sales.
   --------------------------------------------------------------------- */
CREATE OR ALTER PROCEDURE silver.usp_Load_Customers AS
BEGIN
    TRUNCATE TABLE silver.Customers;

    -- TODO: one row per CustomerAccountNumber, with the data of its most recent order
    --   hint: ROW_NUMBER() OVER (PARTITION BY CustomerAccountNumber
    --                            ORDER BY TRY_CONVERT(DATE, OrderDate, 103) DESC) ... WHERE rn = 1
    --   + LEFT JOIN bronze.Geography on CustomerCountry for CountryName and Continent ('Unknown' if missing)
    --   Expected: 627 customers
END;
GO

/* ---------------------------------------------------------------------
   Silver Sales (homework)
   --------------------------------------------------------------------- */
CREATE OR ALTER PROCEDURE silver.usp_Load_Sales AS
BEGIN
    DELETE FROM audit.Rejects_Technical WHERE SourceTable = 'bronze.Sales';
    TRUNCATE TABLE silver.Sales;

    -- TODO 1: INSERT INTO silver.Sales
    --   - OrderDate, ShipDate: dd/mm/yyyy -> DATE
    --   - SubTotal, TotalCost, TaxAmount, FreightAmount: decimal comma '19027,7038'
    --       -> REPLACE(x, ',', '.') -> TRY_CONVERT(DECIMAL(18,4), ...)
    --   - DaysToShip = DATEDIFF(DAY, OrderDate, ShipDate)
    --   - keep only the rows where every conversion worked
    --   Expected: 3756 rows

    -- TODO 2: technical rejects, one row per column that could not be converted
    --   Expected: 3 rejects (O-1283, O-3009, O-4739)
END;
GO
