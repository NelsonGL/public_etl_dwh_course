/* =====================================================================
   01_bronze_tables.sql  (Step 3 - Bronze layer)
   Bronze tables (= STA in the SSIS edition) are an exact copy of the source files: same columns,
   everything VARCHAR(255). No business rules here.
   Why VARCHAR? So that NOTHING fails while loading: dirty values
   (36/10/2018, x4805,5328, $92.000) are kept as text and handled in Silver.
   ===================================================================== */

DROP TABLE IF EXISTS bronze.Employees;
CREATE TABLE bronze.Employees (
    EmployeeID   VARCHAR(255),
    FirstName    VARCHAR(255),
    LastName     VARCHAR(255),
    AddressLine  VARCHAR(255),
    City         VARCHAR(255),
    CountryCode  VARCHAR(255),
    BirthDate    VARCHAR(255),
    Salary       VARCHAR(255)
);

DROP TABLE IF EXISTS bronze.Geography;
CREATE TABLE bronze.Geography (
    CountryCode  VARCHAR(255),
    CountryName  VARCHAR(255),
    Continent    VARCHAR(255)
);

DROP TABLE IF EXISTS bronze.Sales;
CREATE TABLE bronze.Sales (
    OrderNumber            VARCHAR(255),
    OrderDate              VARCHAR(255),
    ShipDate               VARCHAR(255),
    EmployeeIdentifier     VARCHAR(255),
    EmployeeFirstName      VARCHAR(255),
    EmployeeLastName       VARCHAR(255),
    CustomerAccountNumber  VARCHAR(255),
    CustomerFirstName      VARCHAR(255),
    CustomerLastName       VARCHAR(255),
    CustomerAddr           VARCHAR(255),
    CustomerCity           VARCHAR(255),
    CustomerCountry        VARCHAR(255),
    SubTotal               VARCHAR(255),
    TotalCost              VARCHAR(255),
    TaxAmount              VARCHAR(255),
    FreightAmount          VARCHAR(255)
);
GO
