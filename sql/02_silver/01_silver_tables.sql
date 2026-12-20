/* =====================================================================
   01_silver_tables.sql  (Step 4 - Silver layer)
   Silver (= ODS in the SSIS edition) = cleaned, correctly typed and enriched data. Still one row per
   source entity, no surrogate keys yet.
   Column sizes come from profiling the files (see data/DATA_DICTIONARY.md).
   ===================================================================== */

DROP TABLE IF EXISTS silver.Employees;
CREATE TABLE silver.Employees (
    EmployeeID    VARCHAR(10)   NOT NULL,
    FirstName     VARCHAR(50),
    LastName      VARCHAR(50),
    EmailAddress  VARCHAR(110),          -- new attribute: firstname.lastname@adventure-works.com
    AddressLine   VARCHAR(100),
    City          VARCHAR(50),
    CountryCode   VARCHAR(2),
    CountryName   VARCHAR(50),           -- enrichment from Geography (= SSIS Lookup)
    Continent     VARCHAR(50),
    BirthDate     DATE,
    Salary        DECIMAL(18,2)
);

DROP TABLE IF EXISTS silver.Customers;
CREATE TABLE silver.Customers (
    CustomerAccountNumber VARCHAR(10) NOT NULL,
    FirstName     VARCHAR(50),
    LastName      VARCHAR(50),
    AddressLine   VARCHAR(100),
    City          VARCHAR(50),
    CountryCode   VARCHAR(2),
    CountryName   VARCHAR(50),
    Continent     VARCHAR(50)
);

DROP TABLE IF EXISTS silver.Sales;
CREATE TABLE silver.Sales (
    OrderNumber            VARCHAR(10) NOT NULL,
    OrderDate              DATE,
    ShipDate               DATE,
    DaysToShip             INT,          -- new attribute: DATEDIFF(day, OrderDate, ShipDate)
    EmployeeID             VARCHAR(10),
    CustomerAccountNumber  VARCHAR(10),
    SubTotal               DECIMAL(18,4),
    TotalCost              DECIMAL(18,4),
    TaxAmount              DECIMAL(18,4),
    FreightAmount          DECIMAL(18,4)
);
GO
