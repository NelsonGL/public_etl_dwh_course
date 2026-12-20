/* =====================================================================
   01_validation.sql  (run after each load)
   Expected values were computed from the files in /data.
   Column "Expected" = after the initial load (data/Sales.csv only).
   Column "After incremental" = after appending 2022, 2023 and 2024 (Step 8).
   ===================================================================== */

/* 1. Row counts per layer */
SELECT 'bronze.Employees'  AS TableName, COUNT(*) AS ActualRows, 17   AS Expected, 17   AS AfterIncremental FROM bronze.Employees
UNION ALL SELECT 'bronze.Geography',  COUNT(*), 6,    6    FROM bronze.Geography
UNION ALL SELECT 'bronze.Sales',      COUNT(*), 3759, 5109 FROM bronze.Sales
UNION ALL SELECT 'silver.Employees',  COUNT(*), 16,   16   FROM silver.Employees
UNION ALL SELECT 'silver.Customers',  COUNT(*), 627,  639  FROM silver.Customers
UNION ALL SELECT 'silver.Sales',      COUNT(*), 3756, 5106 FROM silver.Sales
UNION ALL SELECT 'gold.DimEmployee (incl. -1)', COUNT(*), 17,  17  FROM gold.DimEmployee
UNION ALL SELECT 'gold.DimCustomer (incl. -1)', COUNT(*), 628, 640 FROM gold.DimCustomer
UNION ALL SELECT 'gold.FactSales',  COUNT(*), 3756, 5106 FROM gold.FactSales;

/* 2. Technical rejects: 1 employee (E-288 BirthDate 36/03/1978)
      + 3 sales (O-1283 OrderDate, O-3009 SubTotal, O-4739 SubTotal) */
SELECT SourceTable, SourceKey, RejectColumn, RejectValue, RejectDescription
FROM audit.Rejects_Technical
ORDER BY SourceTable, SourceKey;

/* 3. Functional rejects: every sale of E-288 -> 130 rows (216 after incremental) */
SELECT * FROM gold.vw_RejectsSummary;

/* 4. Fact rows with an unknown member (expected: 130 / 216 with EmployeeKey = -1, 0 for the others) */
SELECT SUM(CASE WHEN EmployeeKey  = -1 THEN 1 ELSE 0 END) AS UnknownEmployee,
       SUM(CASE WHEN CustomerKey  = -1 THEN 1 ELSE 0 END) AS UnknownCustomer,
       SUM(CASE WHEN OrderDateKey = -1 THEN 1 ELSE 0 END) AS UnknownOrderDate,
       SUM(CASE WHEN ShipDateKey  = -1 THEN 1 ELSE 0 END) AS UnknownShipDate
FROM gold.FactSales;

/* 5. Reconciliation: SubTotal in the fact = SubTotal in Silver
      expected 79680856.9995 (113381017.7992 after incremental) */
SELECT (SELECT SUM(SubTotal) FROM silver.Sales)      AS OdsSubTotal,
       (SELECT SUM(SubTotal) FROM gold.FactSales)  AS FactSubTotal;

/* 6. Customers whose country is not in Geography (0 initially, 7 after
      incremental: IE, ES, IT) -> shown as 'Unknown' */
SELECT CountryCode, COUNT(*) AS Customers
FROM gold.DimCustomer
WHERE CountryName = 'Unknown' AND CustomerKey <> -1
GROUP BY CountryCode;

/* 7. Business keys must be unique in each dimension (expect no rows) */
SELECT 'DimEmployee' AS Dim, EmployeeID AS BusinessKey, COUNT(*) AS Cnt FROM gold.DimEmployee GROUP BY EmployeeID HAVING COUNT(*) > 1
UNION ALL
SELECT 'DimCustomer', CustomerAccountNumber, COUNT(*) FROM gold.DimCustomer GROUP BY CustomerAccountNumber HAVING COUNT(*) > 1;
