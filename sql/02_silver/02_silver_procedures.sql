/* =====================================================================
   02_silver_procedures.sql  (Step 4 - Silver layer)

   Split by entity: Employees is written here in T-SQL.
   Customers and Sales are built with the Dataflow Gen2 df_Silver
   (docs/04_silver.md).

   TODO
   Create  silver.usp_Load_Employees  from bronze.Employees.

   Rules
   - Convert every column to its Silver type. A row with a value that
     cannot be converted is NOT loaded: it goes to audit.Rejects_Technical
     (one reject row per wrong value) and the load continues.
   - New attribute EmailAddress = firstname.lastname@adventure-works.com
     (lower case, without spaces or accents).
   - CountryName and Continent from Geography ('Unknown' when the country
     is not found).
   - Re-runnable, and audit.Rejects_Technical shows only the rejects of
     the last run.

   Expected
     silver.Employees 16 rows, audit.Rejects_Technical 1 row

   Advanced track (optional): write silver.usp_Load_Customers and
   silver.usp_Load_Sales with the same results as df_Silver.
   ===================================================================== */
