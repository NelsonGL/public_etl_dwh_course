/* =====================================================================
   02_gold_procedures.sql  (Step 5 - Gold layer)

   SSIS component                           ->  T-SQL equivalent
   ------------------------------------------------------------------------
   Lookup (no match -> insert new row)      ->  INSERT ... WHERE NOT EXISTS
   Lookup (match, changed -> OLE DB Command) ->  UPDATE ... FROM ... JOIN
   Lookup on each dimension in the fact     ->  LEFT JOIN + COALESCE(key, -1)
   Union All + Aggregate (rejects summary)  ->  UNION ALL + view with GROUP BY

   Load order: DimDate, DimEmployee, DimCustomer, FunctionalRejects, FactSales
   ===================================================================== */

/* ---------------------------------------------------------------------
   DimDate: generated, not loaded from a file. 0..9999 days from a
   4 x CROSS JOIN of the digits 0-9 (about 27 years maximum).
   --------------------------------------------------------------------- */
CREATE OR ALTER PROCEDURE gold.usp_Load_DimDate @StartDate DATE = '2018-01-01', @EndDate DATE = '2025-12-31' AS
BEGIN
    TRUNCATE TABLE gold.DimDate;

    INSERT INTO gold.DimDate (DateKey, [Date], [Year], [Quarter], QuarterName, [Month], MonthName, YearMonth,
                             [Day], DayOfWeek, DayOfWeekName, IsWeekend)
    SELECT  YEAR(dt) * 10000 + MONTH(dt) * 100 + DAY(dt),
            dt,
            YEAR(dt),
            DATEPART(QUARTER, dt),
            'Q' + CAST(DATEPART(QUARTER, dt) AS VARCHAR(1)),
            MONTH(dt),
            DATENAME(MONTH, dt),
            CAST(YEAR(dt) AS VARCHAR(4)) + '-' + RIGHT('0' + CAST(MONTH(dt) AS VARCHAR(2)), 2),
            DAY(dt),
            DATEDIFF(DAY, '19000101', dt) % 7 + 1,          -- 1900-01-01 was a Monday -> 1 = Monday
            DATENAME(WEEKDAY, dt),
            CASE WHEN DATEDIFF(DAY, '19000101', dt) % 7 >= 5 THEN 1 ELSE 0 END
    FROM (
        SELECT DATEADD(DAY, n.n, @StartDate) AS dt
        FROM (
            SELECT a.d + 10 * b.d + 100 * c.d + 1000 * e.d AS n
            FROM       (VALUES (0),(1),(2),(3),(4),(5),(6),(7),(8),(9)) a(d)
            CROSS JOIN (VALUES (0),(1),(2),(3),(4),(5),(6),(7),(8),(9)) b(d)
            CROSS JOIN (VALUES (0),(1),(2),(3),(4),(5),(6),(7),(8),(9)) c(d)
            CROSS JOIN (VALUES (0),(1),(2),(3),(4),(5),(6),(7),(8),(9)) e(d)
        ) n
        WHERE n.n <= DATEDIFF(DAY, @StartDate, @EndDate)
    ) x;

    -- Unknown member
    INSERT INTO gold.DimDate (DateKey, [Date], [Year], QuarterName, MonthName, YearMonth, DayOfWeekName)
    VALUES (-1, '1900-01-01', 1900, 'NA', 'Unknown', 'Unknown', 'Unknown');
END;
GO

/* ---------------------------------------------------------------------
   DimEmployee - SCD Type 1 (overwrite changes, no history)   (guided)
   --------------------------------------------------------------------- */
CREATE OR ALTER PROCEDURE gold.usp_Load_DimEmployee AS
BEGIN
    -- TODO 1 (= Lookup match -> OLE DB Command): UPDATE the dimension rows whose attributes changed
    --   UPDATE d SET ... FROM gold.DimEmployee d JOIN silver.Employees s ON s.EmployeeID = d.EmployeeID
    --   WHERE EXISTS (SELECT s.<columns> EXCEPT SELECT d.<columns>)
    --   Why EXISTS ... EXCEPT and not a chain of <> ? (think about NULL)

    -- TODO 2 (= Lookup no match -> OLE DB Destination): INSERT the new employees
    --   ... WHERE NOT EXISTS (SELECT 1 FROM gold.DimEmployee d WHERE d.EmployeeID = s.EmployeeID)
    --   FullName = FirstName + ' ' + LastName, ValidFrom = today, ValidTo = '9999-12-31', IsCurrent = 1
    --   Expected: 16 employees + the -1 row
    SELECT 'TODO: gold.usp_Load_DimEmployee not written yet' AS Message;
END;
GO

/* ---------------------------------------------------------------------
   DimCustomer - SCD Type 1   (homework: same pattern as DimEmployee)
   --------------------------------------------------------------------- */
CREATE OR ALTER PROCEDURE gold.usp_Load_DimCustomer AS
BEGIN
    -- TODO: UPDATE changed customers, then INSERT new ones from silver.Customers
    --   Expected: 627 customers + the -1 row
    SELECT 'TODO: gold.usp_Load_DimCustomer not written yet' AS Message;
END;
GO

/* ---------------------------------------------------------------------
   Functional rejects   (guided)
   A sale whose EmployeeID or CustomerAccountNumber is not in the
   dimension is still loaded (with key -1) but logged here.
   --------------------------------------------------------------------- */
CREATE OR ALTER PROCEDURE gold.usp_Load_FunctionalRejects AS
BEGIN
    TRUNCATE TABLE gold.FunctionalRejects;

    -- TODO: INSERT INTO gold.FunctionalRejects one row per sale of silver.Sales
    --   - whose EmployeeID is not in gold.DimEmployee        (DimensionName 'DimEmployee')
    --   - whose CustomerAccountNumber is not in gold.DimCustomer (DimensionName 'DimCustomer')
    --   - whose OrderDate is not in gold.DimDate             (DimensionName 'DimDate')
    --   hint: three SELECT ... WHERE NOT EXISTS (...) joined with UNION ALL
    --   Expected: 130 rows, all for E-288. Why E-288?
END;
GO

CREATE OR ALTER VIEW gold.vw_RejectsSummary AS          -- = Aggregate COUNT(*)
SELECT DimensionName, OriginalBusinessKeyValue, RejectReason, COUNT(*) AS RejectedRows
FROM gold.FunctionalRejects
GROUP BY DimensionName, OriginalBusinessKeyValue, RejectReason;
GO

/* ---------------------------------------------------------------------
   FactSales   (guided)
   Each SSIS Lookup becomes a LEFT JOIN to a dimension;
   the "no match -> -1" path becomes COALESCE(key, -1).
   --------------------------------------------------------------------- */
CREATE OR ALTER PROCEDURE gold.usp_Load_FactSales AS
BEGIN
    TRUNCATE TABLE gold.FactSales;

    -- TODO: INSERT INTO gold.FactSales (OrderNumber, OrderDateKey, ShipDateKey, EmployeeKey, CustomerKey,
    --                                   DaysToShip, SubTotal, TotalCost, TaxAmount, FreightAmount)
    --   SELECT ... FROM silver.Sales s
    --   LEFT JOIN gold.DimEmployee (current version), gold.DimCustomer,
    --   and gold.DimDate TWICE (order date and ship date: role-playing dimension)
    --   Expected: 3756 rows, 130 with EmployeeKey = -1
END;
GO
