/* =====================================================================
   01_usp_Load_All.sql  (Step 6 - Orchestration, plan B to the pipeline)

   TODO
   Create  audit.usp_Load_All  that runs the whole load in the right
   order (Bronze -> Silver -> Gold) and writes a row in audit.LoadLog
   when each step starts, succeeds or fails. If a step fails, the log
   must say which one and why, and the procedure must stop with an error.
   ===================================================================== */
