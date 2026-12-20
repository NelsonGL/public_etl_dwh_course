/* =====================================================================
   01_usp_Load_All.sql  (Step 6 - Orchestration)

   In the course the orchestration is the Data Pipeline  pl_Load_All
   (docs/06_pipeline.md) = the new "Control Flow".
   This procedure runs the same chain from a SQL query. Use it to test
   the whole load quickly, or as plan B if the pipeline gives problems.

   Order:  Bronze (3)  ->  Silver (3)  ->  DimDate, DimEmployee, DimCustomer
           ->  FunctionalRejects  ->  FactSales
   ===================================================================== */

CREATE OR ALTER PROCEDURE audit.usp_Log @ProcedureName VARCHAR(100), @Status VARCHAR(20), @Message VARCHAR(4000) = NULL AS
BEGIN
    INSERT INTO audit.LoadLog (LogDateTime, ProcedureName, Status, Message)
    VALUES (SYSDATETIME(), @ProcedureName, @Status, @Message);
END;
GO

CREATE OR ALTER PROCEDURE audit.usp_Load_All AS
BEGIN
    DECLARE @step VARCHAR(100);
    BEGIN TRY
        SET @step = 'bronze.usp_Load_Employees';     EXEC audit.usp_Log @step, 'Started'; EXEC bronze.usp_Load_Employees;     EXEC audit.usp_Log @step, 'Succeeded';
        SET @step = 'bronze.usp_Load_Geography';     EXEC audit.usp_Log @step, 'Started'; EXEC bronze.usp_Load_Geography;     EXEC audit.usp_Log @step, 'Succeeded';
        SET @step = 'bronze.usp_Load_Sales';         EXEC audit.usp_Log @step, 'Started'; EXEC bronze.usp_Load_Sales;         EXEC audit.usp_Log @step, 'Succeeded';

        SET @step = 'silver.usp_Load_Employees';     EXEC audit.usp_Log @step, 'Started'; EXEC silver.usp_Load_Employees;     EXEC audit.usp_Log @step, 'Succeeded';
        SET @step = 'silver.usp_Load_Customers';     EXEC audit.usp_Log @step, 'Started'; EXEC silver.usp_Load_Customers;     EXEC audit.usp_Log @step, 'Succeeded';
        SET @step = 'silver.usp_Load_Sales';         EXEC audit.usp_Log @step, 'Started'; EXEC silver.usp_Load_Sales;         EXEC audit.usp_Log @step, 'Succeeded';

        SET @step = 'gold.usp_Load_DimDate';       EXEC audit.usp_Log @step, 'Started'; EXEC gold.usp_Load_DimDate;       EXEC audit.usp_Log @step, 'Succeeded';
        SET @step = 'gold.usp_Load_DimEmployee';   EXEC audit.usp_Log @step, 'Started'; EXEC gold.usp_Load_DimEmployee;   EXEC audit.usp_Log @step, 'Succeeded';
        SET @step = 'gold.usp_Load_DimCustomer';   EXEC audit.usp_Log @step, 'Started'; EXEC gold.usp_Load_DimCustomer;   EXEC audit.usp_Log @step, 'Succeeded';
        SET @step = 'gold.usp_Load_FunctionalRejects'; EXEC audit.usp_Log @step, 'Started'; EXEC gold.usp_Load_FunctionalRejects; EXEC audit.usp_Log @step, 'Succeeded';
        SET @step = 'gold.usp_Load_FactSales';     EXEC audit.usp_Log @step, 'Started'; EXEC gold.usp_Load_FactSales;     EXEC audit.usp_Log @step, 'Succeeded';
    END TRY
    BEGIN CATCH
        DECLARE @msg VARCHAR(4000) = ERROR_MESSAGE();
        EXEC audit.usp_Log @step, 'Failed', @msg;
        THROW;
    END CATCH
END;
GO

/* Run the whole load:
   EXEC audit.usp_Load_All;
   SELECT * FROM audit.LoadLog ORDER BY LogDateTime DESC;
*/
