
/*
===============================================================================
PROJECT   : Enterprise IT Operations Intelligence & Automation Platform
DATABASE  : EnterpriseITOperationsDB
LAYER     : SILVER
TABLE     : assignee_agent_mapping
SOURCE    : bronze.assignee_agent_mapping

PURPOSE
-------
Clean and transform the source-assignee mapping records into a structured
Silver table that connects original source assignee IDs with agent and
employee identifiers.

KEY OBJECTIVES
--------------
1. Inspect source columns and datatypes.
2. Convert AgentID and EmployeeID into INT.
3. Convert IsSynthetic into BIT.
4. Preserve original source IDs and mapping information.
5. Validate NULL values, duplicate records and data conversions.
6. Validate AgentID references against silver.agents.
7. Load the cleaned records into silver.assignee_agent_mapping.

TRANSFORMATION NOTES
--------------------
- Original column names are retained.
- No category standardization is required.
- OriginalSourceAssigneeID is retained as text because it may be alphanumeric.
- MappingNotes is preserved without modification.
- Hidden newline characters are removed from IsSynthetic before conversion.
- EmployeeID foreign key is deferred until silver.employees is available.

===============================================================================
*/

USE EnterpriseITOperationsDB;
GO

-- ============================================================================
-- STEP 1: LOAD SOURCE DATA
-- ============================================================================

SELECT *
INTO #MAPPING_RAW
FROM bronze.assignee_agent_mapping;

-- ============================================================================
-- STEP 2: INSPECT SOURCE DATATYPES AND LENGTHS
-- ============================================================================

SELECT
    COLUMN_NAME,
    DATA_TYPE,
    CHARACTER_MAXIMUM_LENGTH
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = 'bronze'
  AND TABLE_NAME = 'assignee_agent_mapping';

-- Check maximum source text lengths.

SELECT
    MAX(LEN(OriginalSourceAssigneeID)) AS OriginalSourceAssigneeID,
    MAX(LEN(AgentID)) AS AgentID,
    MAX(LEN(EmployeeID)) AS EmployeeID,
    MAX(LEN(MappingType)) AS MappingType,
    MAX(LEN(IsSynthetic)) AS IsSynthetic,
    MAX(LEN(MappingNotes)) AS MappingNotes
FROM #MAPPING_RAW;

-- ============================================================================
-- STEP 3: DATA TYPE CONVERSION
-- ============================================================================

SELECT
    NULLIF(TRIM(OriginalSourceAssigneeID), '')
        AS OriginalSourceAssigneeID,

    TRY_CONVERT(INT, NULLIF(TRIM(AgentID), ''))
        AS AgentID,

    TRY_CONVERT(INT, NULLIF(TRIM(EmployeeID), ''))
        AS EmployeeID,

    MappingType,

    TRY_CONVERT(
        BIT,
        NULLIF(
            TRIM(
                REPLACE(
                    REPLACE(
                        REPLACE(IsSynthetic, CHAR(13), ''),
                        CHAR(10), ''
                    ),
                    CHAR(9), ''
                )
            ),
            ''
        )
    ) AS IsSynthetic,

    MappingNotes

INTO #CLEAN_TABLE1
FROM #MAPPING_RAW;

-- ============================================================================
-- STEP 4: VALIDATE DATATYPE CONVERSIONS
-- ============================================================================

-- Check the converted temporary table datatypes.

SELECT
    COLUMN_NAME,
    DATA_TYPE,
    CHARACTER_MAXIMUM_LENGTH
FROM tempdb.INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME LIKE '#CLEAN_TABLE1%';

-- Check invalid AgentID conversions.

SELECT *
FROM #MAPPING_RAW
WHERE NULLIF(TRIM(AgentID), '') IS NOT NULL
  AND TRY_CONVERT(INT, TRIM(AgentID)) IS NULL;

-- Check invalid EmployeeID conversions.

SELECT *
FROM #MAPPING_RAW
WHERE NULLIF(TRIM(EmployeeID), '') IS NOT NULL
  AND TRY_CONVERT(INT, TRIM(EmployeeID)) IS NULL;

-- Check invalid IsSynthetic conversions.

SELECT DISTINCT
    IsSynthetic AS InvalidIsSyntheticValue
FROM #MAPPING_RAW
WHERE NULLIF(
    TRIM(
        REPLACE(
            REPLACE(
                REPLACE(IsSynthetic, CHAR(13), ''),
                CHAR(10), ''
            ),
            CHAR(9), ''
        )
    ),
    ''
) IS NOT NULL
AND TRY_CONVERT(
    BIT,
    TRIM(
        REPLACE(
            REPLACE(
                REPLACE(IsSynthetic, CHAR(13), ''),
                CHAR(10), ''
            ),
            CHAR(9), ''
        )
    )
) IS NULL;

-- ============================================================================
-- STEP 5: NULL ANALYSIS
-- ============================================================================

SELECT
    COUNT(*) AS TotalRecords,

    SUM(CASE WHEN OriginalSourceAssigneeID IS NULL
        THEN 1 ELSE 0 END) AS NullOriginalSourceAssigneeID,

    SUM(CASE WHEN AgentID IS NULL
        THEN 1 ELSE 0 END) AS NullAgentID,

    SUM(CASE WHEN EmployeeID IS NULL
        THEN 1 ELSE 0 END) AS NullEmployeeID,

    SUM(CASE WHEN MappingType IS NULL
        THEN 1 ELSE 0 END) AS NullMappingType,

    SUM(CASE WHEN IsSynthetic IS NULL
        THEN 1 ELSE 0 END) AS NullIsSynthetic,

    SUM(CASE WHEN MappingNotes IS NULL
        THEN 1 ELSE 0 END) AS NullMappingNotes

FROM #CLEAN_TABLE1;

-- ============================================================================
-- STEP 6: DUPLICATE VALIDATION
-- ============================================================================

-- Check duplicate OriginalSourceAssigneeID.

SELECT
    OriginalSourceAssigneeID,
    COUNT(*) AS DuplicateCount
FROM #CLEAN_TABLE
GROUP BY OriginalSourceAssigneeID
HAVING COUNT(*) > 1;

-- Check duplicate AgentID.

SELECT
    AgentID,
    COUNT(*) AS DuplicateCount
FROM #CLEAN_TABLE1
GROUP BY AgentID
HAVING COUNT(*) > 1;

-- Check complete duplicate records.

SELECT
    OriginalSourceAssigneeID,
    AgentID,
    EmployeeID,
    MappingType,
    IsSynthetic,
    MappingNotes,
    COUNT(*) AS DuplicateCount
FROM #CLEAN_TABLE1
GROUP BY
    OriginalSourceAssigneeID,
    AgentID,
    EmployeeID,
    MappingType,
    IsSynthetic,
    MappingNotes
HAVING COUNT(*) > 1;

-- ============================================================================
-- STEP 7: CATEGORY AND BOOLEAN VALIDATION
-- ============================================================================

-- Inspect MappingType values without changing them.

SELECT DISTINCT MappingType
FROM #CLEAN_TABLE1
ORDER BY MappingType;

-- Validate IsSynthetic values.

SELECT
    IsSynthetic,
    COUNT(*) AS TotalRecords
FROM #CLEAN_TABLE1
GROUP BY IsSynthetic;

-- ============================================================================
-- STEP 8: AGENT REFERENCE VALIDATION
-- ============================================================================

-- Check whether mapped AgentIDs exist in silver.agents.

SELECT
    M.OriginalSourceAssigneeID,
    M.AgentID
FROM #CLEAN_TABLE1 M
LEFT JOIN silver.agents A
    ON M.AgentID = A.AgentID
WHERE M.AgentID IS NOT NULL
  AND A.AgentID IS NULL;

-- ============================================================================
-- STEP 9: EMPLOYEE REFERENCE VALIDATION
-- ============================================================================

-- Check employee IDs against the existing agent mapping.
-- The silver.employees table will be used for a direct FK validation later.

SELECT
    M.OriginalSourceAssigneeID,
    M.EmployeeID
FROM #CLEAN_TABLE1 M
LEFT JOIN silver.agents A
    ON M.EmployeeID = A.EmployeeID
WHERE M.EmployeeID IS NOT NULL
  AND A.EmployeeID IS NULL;

-- ============================================================================
-- STEP 10: FINAL TEMPORARY TABLE VALIDATION
-- ============================================================================

SELECT COUNT(*) AS TotalCleanRecords
FROM #CLEAN_TABLE1;

-- ============================================================================
-- STEP 11: CREATE SILVER TABLE
-- ============================================================================

IF OBJECT_ID('silver.assignee_agent_mapping', 'U') IS NOT NULL
    DROP TABLE silver.assignee_agent_mapping;
GO

CREATE TABLE silver.assignee_agent_mapping
(
    OriginalSourceAssigneeID VARCHAR(100) NOT NULL,
    AgentID INT NOT NULL,
    EmployeeID INT NOT NULL,
    MappingType NVARCHAR(100) NULL,
    IsSynthetic BIT NULL,
    MappingNotes NVARCHAR(MAX) NULL,

    CONSTRAINT PK_silver_assignee_agent_mapping
        PRIMARY KEY (OriginalSourceAssigneeID),

    CONSTRAINT FK_assignee_mapping_agents
        FOREIGN KEY (AgentID)
        REFERENCES silver.agents(AgentID)
);
GO

-- ============================================================================
-- STEP 12: INSERT CLEANED DATA INTO SILVER
-- ============================================================================

INSERT INTO silver.assignee_agent_mapping
(
    OriginalSourceAssigneeID,
    AgentID,
    EmployeeID,
    MappingType,
    IsSynthetic,
    MappingNotes
)
SELECT
    OriginalSourceAssigneeID,
    AgentID,
    EmployeeID,
    MappingType,
    IsSynthetic,
    MappingNotes
FROM #CLEAN_TABLE1;
GO

-- ============================================================================
-- STEP 13: FINAL SILVER TABLE VALIDATION
-- ============================================================================

-- Check total records.

SELECT COUNT(*) AS SilverMappingCount
FROM silver.assignee_agent_mapping;

-- Inspect loaded records.

SELECT *
FROM silver.assignee_agent_mapping
ORDER BY AgentID;

-- Check duplicate source assignee IDs.

SELECT
    OriginalSourceAssigneeID,
    COUNT(*) AS DuplicateCount
FROM silver.assignee_agent_mapping
GROUP BY OriginalSourceAssigneeID
HAVING COUNT(*) > 1;

-- Check NULL values.

SELECT
    COUNT(*) AS TotalRecords,
    SUM(CASE WHEN OriginalSourceAssigneeID IS NULL THEN 1 ELSE 0 END)
        AS NullOriginalSourceAssigneeID,
    SUM(CASE WHEN AgentID IS NULL THEN 1 ELSE 0 END)
        AS NullAgentID,
    SUM(CASE WHEN EmployeeID IS NULL THEN 1 ELSE 0 END)
        AS NullEmployeeID,
    SUM(CASE WHEN MappingType IS NULL THEN 1 ELSE 0 END)
        AS NullMappingType,
    SUM(CASE WHEN IsSynthetic IS NULL THEN 1 ELSE 0 END)
        AS NullIsSynthetic,
    SUM(CASE WHEN MappingNotes IS NULL THEN 1 ELSE 0 END)
        AS NullMappingNotes
FROM silver.assignee_agent_mapping;

-- ============================================================================
-- END OF SILVER.ASSIGNEE_AGENT_MAPPING TRANSFORMATION
-- ============================================================================
