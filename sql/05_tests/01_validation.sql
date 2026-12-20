/* =====================================================================
   01_validation.sql  (after Steps 5 and 8)

   TODO
   Write the queries that check your load. Expected values:

   Check                                   Initial load   After Step 8
   --------------------------------------  ------------   ------------
   bronze.Employees / Geography / Sales    17 / 6 / 3759  17 / 6 / 5109
   silver.Employees / Customers / Sales    16 / 627 / 3756   16 / 639 / 5106
   gold.DimEmployee / DimCustomer (+ -1)   17 / 628       17 / 640
   gold.FactSales                          3756           5106
   audit.Rejects_Technical                 1              1
   audit.Rejects_Dataflow                  3              3
   Functional rejects                      130            216
   Fact rows with an Unknown employee      130            216
   Fact rows with another Unknown key      0              0
   SUM(SubTotal) silver = gold             79680856.9995  113381017.7992
   Customers with an Unknown country       0              7
   Duplicate business keys in a dimension  0              0
   ===================================================================== */
