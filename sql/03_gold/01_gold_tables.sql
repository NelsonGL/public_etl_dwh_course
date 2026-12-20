/* =====================================================================
   01_gold_tables.sql  (Step 5 - Gold layer: star schema)

            DimDate (x2: order date, ship date)
                 |
   DimEmployee - FactSales - DimCustomer

   - Surrogate keys: BIGINT IDENTITY (Fabric: no seed/increment, gaps are normal)
   - Unknown member -1 in every dimension (= "-1 Technical Key" lesson):
     a fact row never loses its sale because a dimension row is missing.
   - PK / FK are declared NOT ENFORCED: documentation for Power BI and
     for the students; the ETL guarantees integrity.
   ===================================================================== */

DROP TABLE IF EXISTS gold.FactSales;
DROP TABLE IF EXISTS gold.DimDate;
DROP TABLE IF EXISTS gold.DimEmployee;
DROP TABLE IF EXISTS gold.DimCustomer;
DROP TABLE IF EXISTS gold.FunctionalRejects;
GO

CREATE TABLE gold.DimDate (
    DateKey        INT          NOT NULL,   -- yyyymmdd, -1 = unknown
    [Date]         DATE         NOT NULL,
    [Year]         INT          NOT NULL,
    [Quarter]      INT          NULL,
    QuarterName    VARCHAR(2)   NULL,       -- Q1..Q4
    [Month]        INT          NULL,
    MonthName      VARCHAR(20)  NULL,
    YearMonth      VARCHAR(7)   NULL,       -- 2024-03 (sorts correctly as text)
    [Day]          INT          NULL,
    DayOfWeek      INT          NULL,       -- 1 = Monday ... 7 = Sunday
    DayOfWeekName  VARCHAR(20)  NULL,
    IsWeekend      BIT          NULL
);
ALTER TABLE gold.DimDate ADD CONSTRAINT PK_DimDate PRIMARY KEY NONCLUSTERED (DateKey) NOT ENFORCED;

CREATE TABLE gold.DimEmployee (
    EmployeeKey    BIGINT IDENTITY,
    EmployeeID     VARCHAR(10)   NOT NULL,  -- business key
    FirstName      VARCHAR(50),
    LastName       VARCHAR(50),
    FullName       VARCHAR(101),
    EmailAddress   VARCHAR(110),
    AddressLine    VARCHAR(100),
    City           VARCHAR(50),
    CountryCode    VARCHAR(2),
    CountryName    VARCHAR(50),
    Continent      VARCHAR(50),
    BirthDate      DATE,
    Salary         DECIMAL(18,2),
    ValidFrom      DATE,                    -- used only by the SCD2 exercise (Step 5, optional)
    ValidTo        DATE,
    IsCurrent      BIT
);
ALTER TABLE gold.DimEmployee ADD CONSTRAINT PK_DimEmployee PRIMARY KEY NONCLUSTERED (EmployeeKey) NOT ENFORCED;

CREATE TABLE gold.DimCustomer (
    CustomerKey            BIGINT IDENTITY,
    CustomerAccountNumber  VARCHAR(10) NOT NULL,   -- business key
    FirstName              VARCHAR(50),
    LastName               VARCHAR(50),
    FullName               VARCHAR(101),
    AddressLine            VARCHAR(100),
    City                   VARCHAR(50),
    CountryCode            VARCHAR(2),
    CountryName            VARCHAR(50),
    Continent              VARCHAR(50)
);
ALTER TABLE gold.DimCustomer ADD CONSTRAINT PK_DimCustomer PRIMARY KEY NONCLUSTERED (CustomerKey) NOT ENFORCED;

/* Grain: one row per order (OrderNumber = degenerate dimension). */
CREATE TABLE gold.FactSales (
    OrderNumber    VARCHAR(10)   NOT NULL,
    OrderDateKey   INT           NOT NULL,
    ShipDateKey    INT           NOT NULL,
    EmployeeKey    BIGINT        NOT NULL,
    CustomerKey    BIGINT        NOT NULL,
    DaysToShip     INT,
    SubTotal       DECIMAL(18,4),
    TotalCost      DECIMAL(18,4),
    TaxAmount      DECIMAL(18,4),
    FreightAmount  DECIMAL(18,4)
);
ALTER TABLE gold.FactSales ADD CONSTRAINT FK_FactSales_OrderDate FOREIGN KEY (OrderDateKey) REFERENCES gold.DimDate (DateKey) NOT ENFORCED;
ALTER TABLE gold.FactSales ADD CONSTRAINT FK_FactSales_ShipDate  FOREIGN KEY (ShipDateKey)  REFERENCES gold.DimDate (DateKey) NOT ENFORCED;
ALTER TABLE gold.FactSales ADD CONSTRAINT FK_FactSales_Employee  FOREIGN KEY (EmployeeKey)  REFERENCES gold.DimEmployee (EmployeeKey) NOT ENFORCED;
ALTER TABLE gold.FactSales ADD CONSTRAINT FK_FactSales_Customer  FOREIGN KEY (CustomerKey)  REFERENCES gold.DimCustomer (CustomerKey) NOT ENFORCED;

/* Functional rejects = rows that are technically valid but break a
   business rule (here: the sale points to an employee or customer that
   does not exist in the dimension). The sale IS loaded with key -1. */
CREATE TABLE gold.FunctionalRejects (
    RejectDateTime            DATETIME2(6) NOT NULL,
    ProcedureName             VARCHAR(100) NOT NULL,
    SourceRowIdentifier       VARCHAR(50),       -- OrderNumber
    DimensionName             VARCHAR(50),
    OriginalBusinessKeyValue  VARCHAR(50),
    RejectReason              VARCHAR(200)
);
GO

/* Unknown members (-1). IDENTITY_INSERT lets us write the -1 explicitly. */
SET IDENTITY_INSERT gold.DimEmployee ON;
INSERT INTO gold.DimEmployee (EmployeeKey, EmployeeID, FirstName, LastName, FullName, CountryName, Continent, ValidFrom, ValidTo, IsCurrent)
VALUES (-1, 'N/A', 'Unknown', 'Unknown', 'Unknown', 'Unknown', 'Unknown', '1900-01-01', '9999-12-31', 1);
SET IDENTITY_INSERT gold.DimEmployee OFF;

SET IDENTITY_INSERT gold.DimCustomer ON;
INSERT INTO gold.DimCustomer (CustomerKey, CustomerAccountNumber, FirstName, LastName, FullName, CountryName, Continent)
VALUES (-1, 'N/A', 'Unknown', 'Unknown', 'Unknown', 'Unknown', 'Unknown');
SET IDENTITY_INSERT gold.DimCustomer OFF;
GO
