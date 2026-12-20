/* =====================================================================
   01_usp_Load_All.sql  (Step 6 - Orchestration, plan B to the pipeline)

   TODO
   Create  audit.usp_Load_All  that runs the whole load in the right
   order (Bronze -> Silver -> Gold) and writes a row in audit.LoadLog
   when each step starts, succeeds or fails. If a step fails, the log
   must say which one and why, and the procedure must stop with an error.
   A procedure cannot refresh the Dataflow df_Silver: for Silver Customers
   and Sales, call their SQL version only if it exists (advanced track),
   otherwise log the step as 'Skipped'.
   ===================================================================== */
