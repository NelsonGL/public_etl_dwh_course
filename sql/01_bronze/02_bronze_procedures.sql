/* =====================================================================
   02_bronze_procedures.sql  (Step 3 - Bronze layer)
   One procedure per source = one SSIS package per source.
     TRUNCATE  = Execute SQL Task "Truncate STA table" (STA = Bronze)
     INSERT ... SELECT FROM lh_landing.dbo.<table>  = Flat File Source -> OLE DB Destination

   Prerequisite (Step 2): the files in /data were loaded as Delta tables
   in the Lakehouse  lh_landing  with the names  employees, geography, sales.
   The Warehouse reads them with a three-part name: lh_landing.dbo.<table>.

   Employees is the worked example (done together in class).
   Complete the TODOs for Geography (guided) and Sales (homework).
   ===================================================================== */

-- Worked example -------------------------------------------------------
CREATE OR ALTER PROCEDURE bronze.usp_Load_Employees AS
BEGIN
    TRUNCATE TABLE bronze.Employees;
    INSERT INTO bronze.Employees (EmployeeID, FirstName, LastName, AddressLine, City, CountryCode, BirthDate, Salary)
    SELECT CAST(EmployeeID  AS VARCHAR(255)), CAST(FirstName AS VARCHAR(255)), CAST(LastName AS VARCHAR(255)),
           CAST(AddressLine AS VARCHAR(255)), CAST(City      AS VARCHAR(255)), CAST(CountryCode AS VARCHAR(255)),
           CAST(BirthDate   AS VARCHAR(255)), CAST(Salary    AS VARCHAR(255))
    FROM lh_landing.dbo.employees;
END;
GO

-- Guided ---------------------------------------------------------------
CREATE OR ALTER PROCEDURE bronze.usp_Load_Geography AS
BEGIN
    -- TODO 1: empty bronze.Geography
    -- TODO 2: insert CountryCode, CountryName, Continent from lh_landing.dbo.geography
    --         (CAST every column to VARCHAR(255), as in the Employees example)
    SELECT 'TODO: bronze.usp_Load_Geography not written yet' AS Message;
END;
GO

-- Homework -------------------------------------------------------------
CREATE OR ALTER PROCEDURE bronze.usp_Load_Sales AS
BEGIN
    -- TODO: same pattern for the 16 columns of lh_landing.dbo.sales
    --       Expected after the load: 3759 rows in bronze.Sales
    SELECT 'TODO: bronze.usp_Load_Sales not written yet' AS Message;
END;
GO
