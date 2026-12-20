/* =====================================================================
   02_silver_procedures.sql  (Step 4 - Silver layer)

   TODO
   Create  silver.usp_Load_Employees, silver.usp_Load_Customers,
   silver.usp_Load_Sales  from the Bronze tables.

   Rules
   - Convert every column to its Silver type. A row with a value that
     cannot be converted is NOT loaded: it goes to audit.Rejects_Technical
     (one reject row per wrong value) and the load continues.
   - Employees: new attribute EmailAddress = firstname.lastname@adventure-works.com
     (lower case, without spaces or accents); CountryName and Continent
     from Geography ('Unknown' when the country is not found).
   - Customers: there is no customer file, build them from the sales.
     One row per CustomerAccountNumber, with the data of the customer's
     most recent order; CountryName and Continent from Geography.
   - Sales: new attribute DaysToShip (days between order and shipping).
   - Every procedure must be re-runnable, and audit.Rejects_Technical must
     show only the rejects of the last run.

   Expected
     silver.Employees 16, silver.Customers 627, silver.Sales 3756
     audit.Rejects_Technical: 4 rows (1 employee, 3 sales)
   ===================================================================== */
