/*
===============================================================================
  File:        01_issues.sql
  Layer:       Silver
  Source:      bronze.issues
  Target:      silver.issues
===============================================================================

  PURPOSE:
  Transform raw ITSM ticket data from the Bronze layer into a cleaned,
  standardized, and validated Silver-layer table.

  OPERATIONS:
    1. Inspect source data.
    2. Select required columns and rename columns.
    3. Convert data types.
    4. Standardize categorical values.
    5. Analyze NULL values.
    6. Check duplicate records.
    7. Validate date and timestamp consistency.
    8. Investigate timestamp discrepancies.
    9. Load transformed records into silver.issues.

  TARGET GRAIN:
  One row per ticket.

  NOTES:
    - Bronze data remains unchanged.
    - Valid NULL values are preserved.
    - Source timestamp discrepancies are investigated, not silently corrected.
    - Temporary tables are used for intermediate transformations.

===============================================================================
*/


USE EnterpriseITOperationsDB;


-- ============================================================================
-- STEP 1: INSPECT SOURCE DATA
-- ============================================================================

SELECT 
    COUNT(*) AS total_rows,
    COUNT(DISTINCT id) AS unique_rows,
    COUNT(*) - COUNT(DISTINCT id) AS duplicate_rows
FROM bronze.issues;


-- ============================================================================
-- STEP 2: SELECT REQUIRED COLUMNS AND RENAME COLUMNS
-- ============================================================================

SELECT 
    id AS TicketID,
    issue_num AS TicketNumber,
    issue_proj AS ProjectID,
    issue_reporter AS ReporterID,
    issue_assignee AS AssigneeID,
    issue_type AS TicketType,
    issue_priority AS Priority,
    issue_created AS CreatedDate,
    issue_resolution_date AS ResolutionDate,
    issue_resolution AS Resolution,
    issue_status AS Status,
    issue_comments_count AS CommentCount,
    last_change_date AS LastUpdatedDate
INTO #clean_table1
FROM bronze.issues;


SELECT *
FROM #clean_table1;


-- ============================================================================
-- STEP 3: CONVERT DATA TYPES
-- ============================================================================

ALTER TABLE #clean_table1
ALTER COLUMN TicketID BIGINT;

ALTER TABLE #clean_table1
ALTER COLUMN TicketNumber INT;

ALTER TABLE #clean_table1
ALTER COLUMN ProjectID VARCHAR(40);

ALTER TABLE #clean_table1
ALTER COLUMN ReporterID VARCHAR(40);

ALTER TABLE #clean_table1
ALTER COLUMN AssigneeID VARCHAR(40);

ALTER TABLE #clean_table1
ALTER COLUMN TicketType VARCHAR(50);

ALTER TABLE #clean_table1
ALTER COLUMN Priority VARCHAR(50);

ALTER TABLE #clean_table1
ALTER COLUMN CreatedDate DATETIME2(0);

ALTER TABLE #clean_table1
ALTER COLUMN ResolutionDate DATETIME2(0);

ALTER TABLE #clean_table1
ALTER COLUMN LastUpdatedDate DATETIME2(0);

ALTER TABLE #clean_table1
ALTER COLUMN Resolution VARCHAR(40);

ALTER TABLE #clean_table1
ALTER COLUMN Status VARCHAR(40);

ALTER TABLE #clean_table1
ALTER COLUMN CommentCount INT;


-- Verify converted data types

SELECT
    COLUMN_NAME,
    DATA_TYPE
FROM tempdb.INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME LIKE '#clean_table1%';


-- ============================================================================
-- STEP 4: STANDARDIZE TEXT VALUES
-- ============================================================================

-- Check distinct TicketType values

SELECT DISTINCT TicketType
FROM #clean_table1
ORDER BY TicketType;


-- Check distinct Priority values

SELECT DISTINCT Priority
FROM #clean_table1
ORDER BY Priority;


-- Check distinct Status values

SELECT DISTINCT Status
FROM #clean_table1
ORDER BY Status;


-- Check distinct Resolution values

SELECT DISTINCT Resolution
FROM #clean_table1
ORDER BY Resolution;


-- Apply standardization and create the second temporary table

SELECT 
    TicketID,
    TicketNumber,
    ProjectID,
    ReporterID,
    AssigneeID,

    CASE
        WHEN TRIM(TicketType) IN ('Sub-task', 'Subtask')
            THEN 'Subtask'
        ELSE TRIM(TicketType)
    END AS TicketType,

    TRIM(Priority) AS Priority,

    CASE
        WHEN Status = 'approved' THEN 'Approved'
        WHEN Status = 'cancelled' THEN 'Cancelled'
        WHEN Status = 'closed' THEN 'Closed'
        WHEN Status = 'done' THEN 'Done'
        WHEN Status = 'in_progress' THEN 'In Progress'
        WHEN Status = 'in_review' THEN 'In Review'
        WHEN Status = 'open' THEN 'Open'
        WHEN Status = 'pending_deployment' THEN 'Pending Deployment'
        WHEN Status = 'reopened' THEN 'Reopened'
        WHEN Status = 'resolved' THEN 'Resolved'
        WHEN Status = 'resolved_under_monitoring'
            THEN 'Resolved Under Monitoring'
        WHEN Status = 'to_do' THEN 'To Do'
        WHEN Status = 'under_review' THEN 'Under Review'
        WHEN Status = 'validation' THEN 'Validation'
        WHEN Status = 'waiting' THEN 'Waiting'
        ELSE TRIM(Status)
    END AS Status,

    TRIM(Resolution) AS Resolution,
    CommentCount,
    CreatedDate,
    ResolutionDate,
    LastUpdatedDate

INTO #clean_table2
FROM #clean_table1;


-- ============================================================================
-- STEP 5: VALIDATE STANDARDIZED VALUES
-- ============================================================================

-- Verify standardized TicketType values

SELECT DISTINCT TicketType
FROM #clean_table2
ORDER BY TicketType;


-- Verify standardized Status values

SELECT DISTINCT Status
FROM #clean_table2
ORDER BY Status;


-- Check for untrimmed TicketType values

SELECT
    COUNT(*) AS UntrimmedTicketTypes
FROM #clean_table2
WHERE TicketType <> TRIM(TicketType);


-- ============================================================================
-- STEP 6: ANALYZE NULL VALUES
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
    SUM(CASE WHEN LastUpdatedDate IS NULL THEN 1 ELSE 0 END) AS LastUpdatedDate_Null
FROM #clean_table2;


-- Analyze tickets with missing Resolution and ResolutionDate

SELECT
    Status,
    COUNT(*) AS TotalTickets
FROM #clean_table2
WHERE Resolution IS NULL
  AND ResolutionDate IS NULL
GROUP BY Status
ORDER BY TotalTickets DESC;


-- ============================================================================
-- STEP 7: CHECK DUPLICATE RECORDS
-- ============================================================================

-- Check TicketID uniqueness

SELECT
    COUNT(*) AS TotalRows,
    COUNT(DISTINCT TicketID) AS UniqueTicketIDs
FROM #clean_table2;


-- Check duplicate business records

SELECT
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
    COUNT(*) AS DuplicateCount
FROM #clean_table2
GROUP BY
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
    LastUpdatedDate
HAVING COUNT(*) > 1;


-- ============================================================================
-- STEP 8: VALIDATE DATE AND TIMESTAMP CONSISTENCY
-- ============================================================================

SELECT
    COUNT(*) AS TotalRows,

    SUM(CASE
        WHEN ResolutionDate < CreatedDate
        THEN 1 ELSE 0
    END) AS ResolutionBeforeCreation,

    SUM(CASE
        WHEN LastUpdatedDate < CreatedDate
        THEN 1 ELSE 0
    END) AS LastUpdateBeforeCreation,

    SUM(CASE
        WHEN ResolutionDate > LastUpdatedDate
        THEN 1 ELSE 0
    END) AS ResolutionAfterLastUpdate

FROM #clean_table2;


-- ============================================================================
-- STEP 9: INVESTIGATE TIMESTAMP DISCREPANCIES
-- ============================================================================

SELECT
    TicketID,
    TicketNumber,
    ResolutionDate,
    LastUpdatedDate,
    DATEDIFF(
        MINUTE,
        LastUpdatedDate,
        ResolutionDate
    ) AS DifferenceMinutes
FROM #clean_table2
WHERE ResolutionDate > LastUpdatedDate
ORDER BY DifferenceMinutes DESC;


-- Verify the original timestamp values in the Bronze layer

SELECT
    id,
    issue_num,
    issue_status,
    issue_created,
    issue_resolution_date,
    last_change_date
FROM bronze.issues
WHERE id IN (
    '1002220',
    '1002199',
    '1012315',
    '1002442',
    '1002867',
    '1002268',
    '1003638',
    '1001095',
    '1003706'
);


-- ============================================================================
-- STEP 10: FINAL VALIDATION
-- ============================================================================

SELECT
    COUNT(*) AS TotalRows,
    COUNT(DISTINCT TicketID) AS UniqueTicketIDs,
    COUNT(*) - COUNT(DISTINCT TicketID) AS DuplicateTicketIDs
FROM #clean_table2;


-- ============================================================================
-- STEP 11: LOAD DATA INTO SILVER LAYER
-- ============================================================================

INSERT INTO silver.issues
(
    TicketID,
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
    LastUpdatedDate
)
SELECT
    TicketID,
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
    LastUpdatedDate
FROM #clean_table2;


-- ============================================================================
-- STEP 12: VERIFY SILVER TABLE
-- ============================================================================

SELECT *
FROM silver.issues;


/*
===============================================================================
  END OF SCRIPT: 01_issues.sql
===============================================================================
*/
