/* =====================================================================
   01_silver_tables.sql  (Step 4 - Silver layer)

   TODO
   Create  silver.Employees, silver.Customers, silver.Sales  with the
   correct data types (dates, amounts, sizes from data/DATA_DICTIONARY.md).

   silver.Employees : EmployeeID, FirstName, LastName, EmailAddress,
                      AddressLine, City, CountryCode, CountryName,
                      Continent, BirthDate, Salary
   silver.Customers : CustomerAccountNumber, FirstName, LastName,
                      AddressLine, City, CountryCode, CountryName, Continent
   silver.Sales     : OrderNumber, OrderDate, ShipDate, DaysToShip,
                      EmployeeID, CustomerAccountNumber,
                      SubTotal, TotalCost, TaxAmount, FreightAmount
   ===================================================================== */
