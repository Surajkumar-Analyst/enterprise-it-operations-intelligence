/*
===============================================================================
  File:        03_issues_snapshot.sql
  Layer:       Silver
  Source:      bronze.issues_snapshot
  Target:      silver.issues_snapshot
===============================================================================

  PURPOSE:
    To transform raw ticket snapshot data from the Bronze layer into a
    structured and standardized Silver table for IT operations analysis.

  OPERATIONS:
    1. Remove unwanted columns and rename the retained columns.
    2. Inspect source columns and validate their initial structure.
    3. Convert columns into appropriate SQL Server data types.
    4. Standardize TicketType, Priority, Status, and Resolution values.
    5. Validate standardization results.
    6. Analyse NULL values and investigate missing timestamps.
    7. Check duplicate records and SnapshotID uniqueness.
    8. Validate row counts and TicketID relationships.
    9. Create the permanent Silver table with primary and foreign keys.
   10. Insert cleaned records into the Silver layer.

  TARGET GRAIN:
    One row per ticket per processing turn.

  KEY COLUMNS:
    - SnapshotID: Primary key identifying each snapshot record.
    - TicketID: Foreign key referencing silver.issues.
    - ProcessingTurn: Identifies the processing turn of a ticket.

  NOTES:
    - The Bronze layer remains unchanged.
    - Unwanted workflow-state columns (wf_* and wfe_*) and processing_steps
      are excluded from the Silver table.
    - started and ended columns are excluded.
    - NULL AssigneeID values are preserved.
    - NULL Resolution and ResolutionDate values are preserved.
    - Missing LastUpdatedDate values are investigated against the source.
    - TotalWorkflowTime uses DECIMAL(18,2) to preserve decimal precision.
    - SnapshotID is used as the primary key.
    - TicketID references the parent ticket in silver.issues.
    - Source-level missing values are not replaced with invented values.

===============================================================================
*/


USE EnterpriseITOperationsDB;


-- ============================================================================
-- STEP 1: REMOVE UNWANTED COLUMNS AND RENAME COLUMNS
-- ============================================================================

SELECT 
    idx AS SnapshotID,
    id AS TicketID,
    issue_num AS TicketNumber,
    issue_proj AS ProjectID,
    issue_reporter AS ReporterID,
    issue_assignee AS AssigneeID,
    issue_contr_count AS ContributorCount,
    issue_type AS TicketType,
    issue_priority AS Priority,
    issue_created AS CreatedDate,
    issue_resolution_date AS ResolutionDate,
    issue_resolution AS Resolution,
    issue_status AS Status,
    issue_comments_count AS CommentCount,
    last_change_date AS LastUpdatedDate,
    turn AS ProcessingTurn,
    wf_total_time AS TotalWorkflowTime
INTO #CLEAN_TABLE1
FROM bronze.issues_snapshot;


-- VALIDATE SOURCE DATA

SELECT *
FROM #CLEAN_TABLE1;


-- ============================================================================
-- STEP 2: CHECK AND UPDATE DATA TYPES
-- ============================================================================

-- INSPECT INITIAL DATA TYPES

SELECT 
    COLUMN_NAME,
    DATA_TYPE,
    CHARACTER_MAXIMUM_LENGTH
FROM tempdb.INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME LIKE '#CLEAN_TABLE1%';


-- CHECK MAXIMUM TEXT LENGTH

SELECT
    MAX(LEN(ProjectID)) AS ProjectID_MaxLength,
    MAX(LEN(ReporterID)) AS ReporterID_MaxLength,
    MAX(LEN(AssigneeID)) AS AssigneeID_MaxLength,
    MAX(LEN(TicketType)) AS TicketType_MaxLength,
    MAX(LEN(Priority)) AS Priority_MaxLength,
    MAX(LEN(Resolution)) AS Resolution_MaxLength,
    MAX(LEN(Status)) AS Status_MaxLength
FROM #CLEAN_TABLE1;


-- UPDATE DATA TYPES

ALTER TABLE #CLEAN_TABLE1
ALTER COLUMN SnapshotID BIGINT;

ALTER TABLE #CLEAN_TABLE1
ALTER COLUMN TicketID BIGINT;

ALTER TABLE #CLEAN_TABLE1
ALTER COLUMN TicketNumber INT;

ALTER TABLE #CLEAN_TABLE1
ALTER COLUMN ProjectID VARCHAR(40);

ALTER TABLE #CLEAN_TABLE1
ALTER COLUMN ReporterID VARCHAR(40);

ALTER TABLE #CLEAN_TABLE1
ALTER COLUMN AssigneeID VARCHAR(40);

ALTER TABLE #CLEAN_TABLE1
ALTER COLUMN ContributorCount INT;

ALTER TABLE #CLEAN_TABLE1
ALTER COLUMN TicketType VARCHAR(40);

ALTER TABLE #CLEAN_TABLE1
ALTER COLUMN Priority VARCHAR(40);

ALTER TABLE #CLEAN_TABLE1
ALTER COLUMN CreatedDate DATETIME2(0);

ALTER TABLE #CLEAN_TABLE1
ALTER COLUMN ResolutionDate DATETIME2(0);

ALTER TABLE #CLEAN_TABLE1
ALTER COLUMN Resolution VARCHAR(40);

ALTER TABLE #CLEAN_TABLE1
ALTER COLUMN Status VARCHAR(40);

ALTER TABLE #CLEAN_TABLE1
ALTER COLUMN CommentCount INT;

ALTER TABLE #CLEAN_TABLE1
ALTER COLUMN LastUpdatedDate DATETIME2(0);

ALTER TABLE #CLEAN_TABLE1
ALTER COLUMN ProcessingTurn INT;

ALTER TABLE #CLEAN_TABLE1
ALTER COLUMN TotalWorkflowTime DECIMAL(18,2);


-- VALIDATE UPDATED DATA TYPES

SELECT 
    COLUMN_NAME,
    DATA_TYPE,
    CHARACTER_MAXIMUM_LENGTH
FROM tempdb.INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME LIKE '#CLEAN_TABLE1%';


-- ============================================================================
-- STEP 3: STANDARDIZE DATA
-- ============================================================================

SELECT 
    SnapshotID,
    TicketID,
    TicketNumber,
    ProjectID,
    ReporterID,
    AssigneeID,
    ContributorCount,

    CASE
        WHEN TRIM(TicketType) IN ('Sub-task', 'Subtask')
            THEN 'Subtask'
        ELSE TRIM(TicketType)
    END AS TicketType,

    TRIM(Priority) AS Priority,

    CASE
        WHEN LOWER(TRIM(Status)) = 'approved' THEN 'Approved'
        WHEN LOWER(TRIM(Status)) = 'cancelled' THEN 'Cancelled'
        WHEN LOWER(TRIM(Status)) = 'closed' THEN 'Closed'
        WHEN LOWER(TRIM(Status)) = 'done' THEN 'Done'
        WHEN LOWER(TRIM(Status)) = 'in_progress' THEN 'In Progress'
        WHEN LOWER(TRIM(Status)) = 'in_review' THEN 'In Review'
        WHEN LOWER(TRIM(Status)) = 'open' THEN 'Open'
        WHEN LOWER(TRIM(Status)) = 'pending_deployment'
            THEN 'Pending Deployment'
        WHEN LOWER(TRIM(Status)) = 'reopened' THEN 'Reopened'
        WHEN LOWER(TRIM(Status)) = 'resolved' THEN 'Resolved'
        WHEN LOWER(TRIM(Status)) = 'resolved_under_monitoring'
            THEN 'Resolved Under Monitoring'
        WHEN LOWER(TRIM(Status)) = 'to_do' THEN 'To Do'
        WHEN LOWER(TRIM(Status)) = 'under_review' THEN 'Under Review'
        WHEN LOWER(TRIM(Status)) = 'validation' THEN 'Validation'
        WHEN LOWER(TRIM(Status)) = 'waiting' THEN 'Waiting'
        ELSE TRIM(Status)
    END AS Status,

    TRIM(Resolution) AS Resolution,
    CommentCount,
    ProcessingTurn,
    TotalWorkflowTime,
    CreatedDate,
    ResolutionDate,
    LastUpdatedDate

INTO #CLEAN_TABLE2
FROM #CLEAN_TABLE1;


-- ============================================================================
-- STEP 4: VALIDATE STANDARDIZATION
-- ============================================================================

-- CHECK TICKET TYPE STANDARDIZATION

SELECT
    TicketType,
    COUNT(*) AS TotalRecords
FROM #CLEAN_TABLE2
WHERE LOWER(TRIM(TicketType)) IN ('sub-task', 'subtask')
GROUP BY TicketType;


-- CHECK PRIORITY STANDARDIZATION

SELECT DISTINCT
    Priority
FROM #CLEAN_TABLE2
WHERE Priority <> TRIM(Priority)
   OR Priority <> UPPER(LEFT(Priority, 1))
                     + LOWER(SUBSTRING(Priority, 2, LEN(Priority)));


-- CHECK WHITESPACE IN STANDARDIZED COLUMNS

SELECT 'TicketType' AS ColumnName, COUNT(*) AS InvalidRows
FROM #CLEAN_TABLE2
WHERE TicketType <> TRIM(TicketType)

UNION ALL

SELECT 'Priority', COUNT(*)
FROM #CLEAN_TABLE2
WHERE Priority <> TRIM(Priority)

UNION ALL

SELECT 'Status', COUNT(*)
FROM #CLEAN_TABLE2
WHERE Status <> TRIM(Status)

UNION ALL

SELECT 'Resolution', COUNT(*)
FROM #CLEAN_TABLE2
WHERE Resolution <> TRIM(Resolution);


-- ============================================================================
-- STEP 5: ANALYSE NULL VALUES
-- ============================================================================

SELECT
    COUNT(*) AS TotalRows,
    SUM(CASE WHEN TicketID IS NULL THEN 1 ELSE 0 END) AS TicketID_Null,
    SUM(CASE WHEN TicketNumber IS NULL THEN 1 ELSE 0 END) AS TicketNumber_Null,
    SUM(CASE WHEN ProjectID IS NULL THEN 1 ELSE 0 END) AS ProjectID_Null,
    SUM(CASE WHEN ReporterID IS NULL THEN 1 ELSE 0 END) AS ReporterID_Null,
    SUM(CASE WHEN AssigneeID IS NULL THEN 1 ELSE 0 END) AS AssigneeID_Null,
    SUM(CASE WHEN TicketType IS NULL THEN 1 ELSE 0 END) AS TicketType_Null,
    SUM(CASE WHEN Priority IS NULL THEN 1 ELSE 0 END) AS Priority_Null,
    SUM(CASE WHEN Status IS NULL THEN 1 ELSE 0 END) AS Status_Null,
    SUM(CASE WHEN Resolution IS NULL THEN 1 ELSE 0 END) AS Resolution_Null,
    SUM(CASE WHEN CommentCount IS NULL THEN 1 ELSE 0 END) AS CommentCount_Null,
    SUM(CASE WHEN CreatedDate IS NULL THEN 1 ELSE 0 END) AS CreatedDate_Null,
    SUM(CASE WHEN ResolutionDate IS NULL THEN 1 ELSE 0 END) AS ResolutionDate_Null,
    SUM(CASE WHEN LastUpdatedDate IS NULL THEN 1 ELSE 0 END) AS LastUpdatedDate_Null,
    SUM(CASE WHEN ProcessingTurn IS NULL THEN 1 ELSE 0 END) AS ProcessingTurn_Null,
    SUM(CASE WHEN TotalWorkflowTime IS NULL THEN 1 ELSE 0 END) AS TotalWorkflowTime_Null

FROM #CLEAN_TABLE2;


-- CHECK NULL RELATIONSHIP BETWEEN RESOLUTION AND RESOLUTION DATE

SELECT
    COUNT(*) AS TotalRows,
    SUM(CASE
        WHEN Resolution IS NULL
         AND ResolutionDate IS NULL THEN 1 ELSE 0
    END) AS BothNull,
    SUM(CASE
        WHEN Resolution IS NULL
         AND ResolutionDate IS NOT NULL THEN 1 ELSE 0
    END) AS ResolutionOnlyNull,
    SUM(CASE
        WHEN Resolution IS NOT NULL
         AND ResolutionDate IS NULL THEN 1 ELSE 0
    END) AS ResolutionDateOnlyNull
FROM #CLEAN_TABLE2;


-- INVESTIGATE MISSING LAST UPDATED DATE

SELECT *
FROM #CLEAN_TABLE2
WHERE LastUpdatedDate IS NULL;


-- CHECK ORIGINAL BRONZE SNAPSHOT RECORD

SELECT *
FROM bronze.issues_snapshot
WHERE id = 1012294;


-- CHECK CORRESPONDING BRONZE TICKET RECORD

SELECT *
FROM bronze.issues
WHERE id = 1012294;


-- ============================================================================
-- STEP 6: CHECK DUPLICATE RECORDS
-- ============================================================================

-- CHECK SNAPSHOT ID UNIQUENESS

SELECT
    COUNT(*) AS TotalRows,
    COUNT(DISTINCT SnapshotID) AS UniqueTicketIDs
FROM #CLEAN_TABLE2;


-- CHECK COMPLETE DUPLICATE RECORDS

SELECT
    SnapshotID,
    TicketNumber,
    ProjectID,
    ReporterID,
    AssigneeID,
    TicketType,
    Priority,
    Status,
    Resolution,
    CommentCount,
    CreatedDate,
    ResolutionDate,
    LastUpdatedDate,
    ProcessingTurn,
    TotalWorkflowTime,
    COUNT(*) AS DuplicateCount
FROM #CLEAN_TABLE2
GROUP BY
    SnapshotID,
    TicketNumber,
    ProjectID,
    ReporterID,
    AssigneeID,
    TicketType,
    Priority,
    Status,
    Resolution,
    CommentCount,
    CreatedDate,
    ResolutionDate,
    LastUpdatedDate,
    ProcessingTurn,
    TotalWorkflowTime
HAVING COUNT(*) > 1;


-- ============================================================================
-- STEP 7: FINAL DATA VALIDATION
-- ============================================================================

-- COMPARE BRONZE AND CLEANED ROW COUNTS

SELECT
    (SELECT COUNT(*) FROM bronze.issues_snapshot) AS BronzeRows,
    (SELECT COUNT(*) FROM #CLEAN_TABLE2) AS CleanedRows;


-- VALIDATE SNAPSHOT ID UNIQUENESS

SELECT
    COUNT(*) AS TotalRows,
    COUNT(DISTINCT SnapshotID) AS UniqueSnapshotIDs
FROM #CLEAN_TABLE2;


-- VALIDATE TICKET ID RELATIONSHIP

SELECT COUNT(*) AS UnmatchedTicketIDs
FROM #CLEAN_TABLE2 s
LEFT JOIN silver.issues i
    ON s.TicketID = i.TicketID
WHERE i.TicketID IS NULL;


-- CHECK DATE CONSISTENCY

SELECT *
FROM #CLEAN_TABLE2
WHERE CreatedDate > LastUpdatedDate
   OR (ResolutionDate IS NOT NULL
       AND ResolutionDate < CreatedDate);


-- ============================================================================
-- STEP 8: CREATE PERMANENT SILVER TABLE
-- ============================================================================

CREATE TABLE silver.issues_snapshot
(
    SnapshotID        BIGINT         NOT NULL,
    TicketID          BIGINT         NOT NULL,
    TicketNumber      INT            NOT NULL,
    ProjectID         VARCHAR(40)    NOT NULL,
    ReporterID        VARCHAR(40)    NOT NULL,
    AssigneeID        VARCHAR(40)    NULL,
    ContributorCount  INT            NOT NULL,
    TicketType        VARCHAR(40)    NOT NULL,
    Priority          VARCHAR(40)    NOT NULL,
    Status            VARCHAR(40)    NOT NULL,
    Resolution        VARCHAR(40)    NULL,
    CommentCount      INT            NOT NULL,
    ProcessingTurn    INT            NOT NULL,
    TotalWorkflowTime DECIMAL(18,2)  NULL,
    CreatedDate       DATETIME2(0)   NOT NULL,
    ResolutionDate    DATETIME2(0)   NULL,
    LastUpdatedDate   DATETIME2(0)   NULL,

    CONSTRAINT PK_issues_snapshot
        PRIMARY KEY (SnapshotID),

    CONSTRAINT FK_issues_snapshot_issues
        FOREIGN KEY (TicketID)
        REFERENCES silver.issues(TicketID)
);


-- ============================================================================
-- STEP 9: INSERT CLEANED DATA INTO SILVER
-- ============================================================================

INSERT INTO silver.issues_snapshot
(
    SnapshotID,
    TicketID,
    TicketNumber,
    ProjectID,
    ReporterID,
    AssigneeID,
    ContributorCount,
    TicketType,
    Priority,
    Status,
    Resolution,
    CommentCount,
    ProcessingTurn,
    TotalWorkflowTime,
    CreatedDate,
    ResolutionDate,
    LastUpdatedDate
)
SELECT
    SnapshotID,
    TicketID,
    TicketNumber,
    ProjectID,
    ReporterID,
    AssigneeID,
    ContributorCount,
    TicketType,
    Priority,
    Status,
    Resolution,
    CommentCount,
    ProcessingTurn,
    TotalWorkflowTime,
    CreatedDate,
    ResolutionDate,
    LastUpdatedDate
FROM #CLEAN_TABLE2;


-- ============================================================================
-- STEP 10: VERIFY SILVER TABLE
-- ============================================================================

SELECT *
FROM silver.issues_snapshot;


-- FINAL ROW COUNT AND SNAPSHOT VALIDATION

SELECT
    COUNT(*) AS TotalRows,
    COUNT(DISTINCT SnapshotID) AS UniqueSnapshotIDs,
    COUNT(DISTINCT TicketID) AS UniqueTickets,
    MIN(ProcessingTurn) AS MinimumTurn,
    MAX(ProcessingTurn) AS MaximumTurn
FROM silver.issues_snapshot;


/*
===============================================================================
  END OF SCRIPT
===============================================================================
*/
