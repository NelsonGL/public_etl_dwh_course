/* =====================================================================
   00_schemas_and_admin.sql  (Step 2)
   Run in the Warehouse  wh_course.

   TODO
   1. Create the schemas  bronze, silver, gold, audit.
      The script must be re-runnable (no error if a schema already exists).

   2. Create  audit.Rejects_Technical  (one row per value that could not
      be converted in the Silver layer):
        RejectDateTime, ProcedureName, SourceTable, SourceKey,
        RejectColumn, RejectValue, RejectDescription

   3. Create  audit.Rejects_Dataflow  (rows rejected by the Dataflow
      df_Silver, Step 4):
        RejectDateTime, SourceTable, SourceKey, RejectDescription

   4. Create  audit.LoadLog  (one row per procedure run):
        LogDateTime, ProcedureName, Status, RowsAffected, Message

   Remember the Fabric Warehouse rules (README): VARCHAR, DATETIME2(6).
   ===================================================================== */
