/*
===============================================================================
  File:        02_issue_change_history.sql
  Layer:       Silver
  Source:      bronze.issue_change_history
  Target:      silver.issue_change_history
===============================================================================

  PURPOSE:
  Transform raw ITSM issue change-history data from the Bronze layer into
  a cleaned, standardized, and validated Silver-layer table.

  OPERATIONS:
    1. Inspect source data.
    2. Select required columns and rename columns.
    3. Convert data types.
    4. Standardize text values.
    5. Analyze NULL values.
    6. Check duplicate records.
    7. Validate data and ChangeGroupID distribution.
    8. Create and load transformed records into silver.issue_change_history.

  TARGET GRAIN:
  One row per ticket field-change event.

  NOTES:
    - Bronze data remains unchanged.
    - ChangeID uniquely identifies each change-history event.
    - TicketID can appear multiple times because a ticket can have
      multiple field-change events.
    - ChangeGroupID can appear multiple times because one change group
      can contain multiple field changes.
    - NULL values in ChangedValue are preserved.
    - ChangedField values are standardized as Assignee and Status.
    - Temporary tables are used for intermediate transformations.

===============================================================================
*/


USE EnterpriseITOperationsDB;


-- ============================================================================
-- STEP 1: INSPECT SOURCE DATA
-- ============================================================================

SELECT *
FROM bronze.issue_change_history;


-- ============================================================================
-- STEP 2: SELECT REQUIRED COLUMNS AND RENAME COLUMNS
-- ============================================================================

/*
    Source Column       Target Column
    ---------------------------------
    id                  ChangeID
    issueid             TicketID
    field               ChangedField
    value               ChangedValue
    created             ChangeDate
    change_group_id     ChangeGroupID
*/

SELECT
    id AS ChangeID,
    issueid AS TicketID,
    field AS ChangedField,
    value AS ChangedValue,
    created AS ChangeDate,
    change_group_id AS ChangeGroupID
INTO #clean_table1
FROM bronze.issue_change_history;


SELECT *
FROM #clean_table1;


-- ============================================================================
-- STEP 3: CONVERT DATA TYPES
-- ============================================================================

-- Check original Bronze column data types.

SELECT
    COLUMN_NAME,
    DATA_TYPE,
    CHARACTER_MAXIMUM_LENGTH
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = 'bronze'
    AND TABLE_NAME = 'issue_change_history'
ORDER BY ORDINAL_POSITION;


-- Inspect ChangeGroupID data type in temporary table.

SELECT
    DATA_TYPE,
    CHARACTER_MAXIMUM_LENGTH
FROM tempdb.INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME LIKE '#clean_table1%'
    AND COLUMN_NAME = 'ChangeGroupID';


-- Convert columns into appropriate data types.

ALTER TABLE #clean_table1
ALTER COLUMN ChangeID BIGINT;

ALTER TABLE #clean_table1
ALTER COLUMN TicketID BIGINT;

ALTER TABLE #clean_table1
ALTER COLUMN ChangedField VARCHAR(40);

ALTER TABLE #clean_table1
ALTER COLUMN ChangedValue VARCHAR(40);

ALTER TABLE #clean_table1
ALTER COLUMN ChangeGroupID BIGINT;

ALTER TABLE #clean_table1
ALTER COLUMN ChangeDate DATETIME2(0);


-- Verify converted data types.

SELECT
    COLUMN_NAME,
    DATA_TYPE
FROM tempdb.INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME LIKE '#clean_table1%';


-- ============================================================================
-- STEP 4: STANDARDIZE TEXT VALUES
-- ============================================================================

-- Check distinct ChangedValue values.

SELECT DISTINCT
    ChangedValue AS UNIQUE_VALUES
FROM #clean_table1
ORDER BY ChangedValue;


-- Check distinct ChangedField values.

SELECT DISTINCT
    ChangedField AS UNIQUE_FIELD
FROM #clean_table1
ORDER BY ChangedField;


-- Apply standardization and create the second temporary table.

SELECT
    ChangeID,
    TicketID,
    ChangeGroupID,

    CASE
        WHEN TRIM(ChangedField) = 'assignee' THEN 'Assignee'
        WHEN TRIM(ChangedField) = 'status' THEN 'Status'
        ELSE TRIM(ChangedField)
    END AS ChangedField,

    TRIM(ChangedValue) AS ChangedValue,
    ChangeDate

INTO #clean_table2
FROM #clean_table1;


-- Validate standardized ChangedField values.

SELECT
    ChangedField,
    COUNT(*) AS TotalChanges
FROM #clean_table2
GROUP BY ChangedField
ORDER BY TotalChanges DESC;


-- Check for untrimmed text values.

SELECT *
FROM #clean_table2
WHERE ChangedField <> TRIM(ChangedField)
    OR ChangedValue <> TRIM(ChangedValue);


-- ============================================================================
-- STEP 5: ANALYZE NULL VALUES
-- ============================================================================

SELECT
    COUNT(*) AS TotalRows,
    SUM(CASE WHEN ChangeID IS NULL THEN 1 ELSE 0 END) AS NullChangeID,
    SUM(CASE WHEN TicketID IS NULL THEN 1 ELSE 0 END) AS NullTicketID,
    SUM(CASE WHEN ChangeGroupID IS NULL THEN 1 ELSE 0 END) AS NullChangeGroupID,
    SUM(CASE WHEN ChangedField IS NULL THEN 1 ELSE 0 END) AS NullChangedField,
    SUM(CASE WHEN ChangedValue IS NULL THEN 1 ELSE 0 END) AS NullChangedValue,
    SUM(CASE WHEN ChangeDate IS NULL THEN 1 ELSE 0 END) AS NullChangeDate
FROM #clean_table2;


-- Inspect records containing NULL values.

SELECT *
FROM #clean_table2
WHERE ChangeID IS NULL
    OR TicketID IS NULL
    OR ChangeGroupID IS NULL
    OR ChangedField IS NULL
    OR ChangedValue IS NULL
    OR ChangeDate IS NULL;


-- Analyze NULL ChangedValue records by ChangedField.

SELECT
    ChangedField,
    COUNT(*) AS NullValueCount
FROM #clean_table2
WHERE ChangedValue IS NULL
GROUP BY ChangedField
ORDER BY NullValueCount DESC;


-- ============================================================================
-- STEP 6: CHECK DUPLICATE RECORDS
-- ============================================================================

-- Check ChangeID uniqueness.

SELECT
    ChangeID,
    COUNT(*) AS TOTAL_DUPLICATE
FROM #clean_table2
GROUP BY ChangeID
HAVING COUNT(*) > 1;


-- Check duplicate complete records.

SELECT
    ChangeID,
    TicketID,
    ChangeGroupID,
    ChangedField,
    ChangedValue,
    ChangeDate,
    COUNT(*) AS DuplicateCount
FROM #clean_table2
GROUP BY
    ChangeID,
    TicketID,
    ChangeGroupID,
    ChangedField,
    ChangedValue,
    ChangeDate
HAVING COUNT(*) > 1;


-- ============================================================================
-- STEP 7: VALIDATE DATA
-- ============================================================================

-- Validate ChangeDate conversion.

SELECT
    COUNT(*) AS TotalRows,
    SUM(CASE WHEN ChangeDate IS NULL THEN 1 ELSE 0 END) AS NullDates,
    SUM(CASE WHEN TRY_CONVERT(DATETIME2(0), ChangeDate) IS NULL
             AND ChangeDate IS NOT NULL THEN 1 ELSE 0 END) AS InvalidDates
FROM #clean_table2;


-- Validate ChangeGroupID distribution.

SELECT
    COUNT(*) AS TotalRows,
    COUNT(DISTINCT ChangeGroupID) AS DistinctGroups,
    SUM(CASE WHEN ChangeGroupID IS NULL THEN 1 ELSE 0 END) AS NullGroups
FROM #clean_table2;


-- Inspect events per ChangeGroupID.

SELECT TOP 20
    ChangeGroupID,
    COUNT(*) AS EventsPerGroup
FROM #clean_table2
GROUP BY ChangeGroupID
ORDER BY EventsPerGroup DESC;


-- Validate ChangedField distribution.

SELECT
    ChangedField,
    COUNT(*) AS TotalEvents
FROM #clean_table2
GROUP BY ChangedField
ORDER BY TotalEvents DESC;


-- Analyze repeated ChangeGroupID values.

SELECT
    COUNT(*) AS RepeatedGroups,
    SUM(EventCount) AS RecordsInRepeatedGroups,
    SUM(EventCount - 1) AS AdditionalOccurrences
FROM
(
    SELECT
        ChangeGroupID,
        COUNT(*) AS EventCount
    FROM #clean_table2
    GROUP BY ChangeGroupID
    HAVING COUNT(*) > 1
) AS GroupCounts;


-- ============================================================================
-- STEP 8: CREATE AND LOAD DATA INTO SILVER LAYER
-- ============================================================================

-- Create the permanent Silver table.

CREATE TABLE silver.issue_change_history
(
    ChangeID       BIGINT       NOT NULL,
    TicketID       BIGINT       NOT NULL,
    ChangeGroupID  BIGINT       NOT NULL,
    ChangedField   VARCHAR(40)  NOT NULL,
    ChangedValue   VARCHAR(40)  NULL,
    ChangeDate     DATETIME2(0) NOT NULL,

    CONSTRAINT PK_silver_issue_change_history
        PRIMARY KEY (ChangeID),

    CONSTRAINT FK_issue_change_history_issues
        FOREIGN KEY (TicketID)
        REFERENCES silver.issues(TicketID)
);


-- Insert cleaned and standardized records.

INSERT INTO silver.issue_change_history
(
    ChangeID,
    TicketID,
    ChangeGroupID,
    ChangedField,
    ChangedValue,
    ChangeDate
)
SELECT
    ChangeID,
    TicketID,
    ChangeGroupID,
    ChangedField,
    ChangedValue,
    ChangeDate
FROM #clean_table2;


-- ============================================================================
-- STEP 9: VERIFY SILVER TABLE
-- ============================================================================

SELECT *
FROM silver.issue_change_history;


/*
===============================================================================
  END OF SCRIPT: 02_issue_change_history.sql
===============================================================================
*/
