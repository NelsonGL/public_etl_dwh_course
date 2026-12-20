/* =====================================================================
   00_schemas_and_admin.sql
   Run once in the Warehouse  wh_course  (Step 2).
   Creates the four schemas and the two admin tables used by every layer.

   Fabric Warehouse reminders (differences with SQL Server):
     - no NVARCHAR  -> use VARCHAR
     - no DATETIME  -> use DATETIME2(6)
     - PK / FK are NOT ENFORCED: the ETL guarantees integrity
     - IDENTITY only on BIGINT, no seed/increment, values have gaps
   ===================================================================== */

IF NOT EXISTS (SELECT 1 FROM sys.schemas WHERE name = 'bronze')   EXEC('CREATE SCHEMA bronze');
IF NOT EXISTS (SELECT 1 FROM sys.schemas WHERE name = 'silver')   EXEC('CREATE SCHEMA silver');
IF NOT EXISTS (SELECT 1 FROM sys.schemas WHERE name = 'gold')   EXEC('CREATE SCHEMA gold');
IF NOT EXISTS (SELECT 1 FROM sys.schemas WHERE name = 'audit') EXEC('CREATE SCHEMA audit');
GO

/* Technical rejects = rows that cannot be converted (bad date, bad number).
   Replaces the SSIS Data Conversion "error output" + ADM TechnicalRejects table. */
DROP TABLE IF EXISTS audit.Rejects_Technical;
CREATE TABLE audit.Rejects_Technical (
    RejectDateTime   DATETIME2(6)  NOT NULL,
    ProcedureName    VARCHAR(100)  NOT NULL,   -- = System::PackageName + TaskName
    SourceTable      VARCHAR(100)  NOT NULL,
    SourceKey        VARCHAR(50)   NULL,       -- business key of the rejected row
    RejectColumn     VARCHAR(100)  NULL,
    RejectValue      VARCHAR(255)  NULL,
    RejectDescription VARCHAR(500) NULL
);
GO

/* Load log written by the orchestration (one row per procedure run). */
DROP TABLE IF EXISTS audit.LoadLog;
CREATE TABLE audit.LoadLog (
    LogDateTime    DATETIME2(6) NOT NULL,
    ProcedureName  VARCHAR(100) NOT NULL,
    Status         VARCHAR(20)  NOT NULL,      -- Started / Succeeded / Failed
    RowsAffected   BIGINT       NULL,
    Message        VARCHAR(4000) NULL
);
GO
