
/*
===============================================================================
PROJECT   : Enterprise IT Operations Intelligence & Automation Platform
DATABASE  : EnterpriseITOperationsDB
LAYER     : SILVER
TABLE     : agents
SOURCE    : bronze.agents

PURPOSE
-------
Clean and transform raw agent records from the Bronze layer into a
structured Silver table.

KEY OBJECTIVES
--------------
1. Inspect source columns and data quality.
2. Convert raw text columns into appropriate SQL Server data types.
3. Standardize text values and remove unwanted whitespace characters.
4. Analyze NULL values and preserve legitimate missing information.
5. Identify duplicate records and validate agent identifiers.
6. Validate manager references.
7. Load the cleaned records into silver.agents.
8. Validate the final Silver table.

IMPORTANT NOTES
---------------
- NULL values are preserved; no missing values are artificially populated.
- AgentID is the primary key.
- Manager relationships are self-referencing.
- Employee and support-team foreign keys will be added after their
  respective Silver tables are created and validated.
- Synthetic agent attributes are generated supplementary data and
  should not be interpreted as verified organizational facts.

USAGE
-----
Run this script in SQL Server Management Studio.
The temporary tables exist only for the current SQL session.

===============================================================================
*/

USE EnterpriseITOperationsDB;
GO

-- ============================================================================
-- STEP 1: LOAD SOURCE DATA INTO A TEMPORARY TABLE
-- ============================================================================

SELECT *
INTO #AGENT_RAW
FROM bronze.agents;

-- Inspect source structure.

SELECT
    COLUMN_NAME,
    DATA_TYPE,
    CHARACTER_MAXIMUM_LENGTH
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = 'bronze'
  AND TABLE_NAME = 'agents';

-- Inspect maximum source text lengths.

SELECT
    MAX(LEN(AgentID)) AS AgentID,
    MAX(LEN(EmployeeID)) AS EmployeeID,
    MAX(LEN(SourceAssigneeID)) AS SourceAssigneeID,
    MAX(LEN(SyntheticAgentName)) AS SyntheticAgentName,
    MAX(LEN(SyntheticSupportTeamID)) AS SyntheticSupportTeamID,
    MAX(LEN(SyntheticSupportLevel)) AS SyntheticSupportLevel,
    MAX(LEN(SyntheticSpecialization)) AS SyntheticSpecialization,
    MAX(LEN(SyntheticJoiningDate)) AS SyntheticJoiningDate,
    MAX(LEN(SyntheticEmploymentStatus)) AS SyntheticEmploymentStatus,
    MAX(LEN(SyntheticManagerAgentID)) AS SyntheticManagerAgentID,
    MAX(LEN(AccountType)) AS AccountType,
    MAX(LEN(IncludeInProductivityRanking)) AS IncludeInProductivityRanking,
    MAX(LEN(IsSynthetic)) AS IsSynthetic
FROM #AGENT_RAW;

-- ============================================================================
-- STEP 2: DATA TYPE CONVERSION AND INITIAL CLEANING
-- ============================================================================

SELECT
    TRY_CONVERT(INT, NULLIF(TRIM(AgentID), '')) AS AgentID,

    TRY_CONVERT(INT, NULLIF(TRIM(EmployeeID), '')) AS EmployeeID,

    NULLIF(
        TRIM(REPLACE(REPLACE(REPLACE(SourceAssigneeID,
            CHAR(13), ''), CHAR(10), ''), CHAR(9), '')),
        ''
    ) AS SourceAssigneeID,

    NULLIF(
        TRIM(REPLACE(REPLACE(REPLACE(SyntheticAgentName,
            CHAR(13), ''), CHAR(10), ''), CHAR(9), '')),
        ''
    ) AS SyntheticAgentName,

    TRY_CONVERT(INT,
        NULLIF(TRIM(SyntheticSupportTeamID), '')
    ) AS SyntheticSupportTeamID,

    NULLIF(
        TRIM(REPLACE(REPLACE(REPLACE(SyntheticSupportLevel,
            CHAR(13), ''), CHAR(10), ''), CHAR(9), '')),
        ''
    ) AS SyntheticSupportLevel,

    NULLIF(
        TRIM(REPLACE(REPLACE(REPLACE(SyntheticSpecialization,
            CHAR(13), ''), CHAR(10), ''), CHAR(9), '')),
        ''
    ) AS SyntheticSpecialization,

    TRY_CONVERT(
        DATE,
        NULLIF(
            TRIM(REPLACE(REPLACE(REPLACE(SyntheticJoiningDate,
                CHAR(13), ''), CHAR(10), ''), CHAR(9), '')),
            ''
        ),
        105
    ) AS SyntheticJoiningDate,

    NULLIF(
        TRIM(REPLACE(REPLACE(REPLACE(SyntheticEmploymentStatus,
            CHAR(13), ''), CHAR(10), ''), CHAR(9), '')),
        ''
    ) AS SyntheticEmploymentStatus,

    TRY_CONVERT(INT,
        NULLIF(
            TRIM(REPLACE(REPLACE(REPLACE(SyntheticManagerAgentID,
                CHAR(13), ''), CHAR(10), ''), CHAR(9), '')),
            ''
        )
    ) AS SyntheticManagerAgentID,

    NULLIF(
        TRIM(REPLACE(REPLACE(REPLACE(AccountType,
            CHAR(13), ''), CHAR(10), ''), CHAR(9), '')),
        ''
    ) AS AccountType,

    TRY_CONVERT(BIT,
        NULLIF(
            TRIM(REPLACE(REPLACE(REPLACE(IncludeInProductivityRanking,
                CHAR(13), ''), CHAR(10), ''), CHAR(9), '')),
            ''
        )
    ) AS IncludeInProductivityRanking,

    TRY_CONVERT(BIT,
        NULLIF(
            TRIM(REPLACE(REPLACE(REPLACE(IsSynthetic,
                CHAR(13), ''), CHAR(10), ''), CHAR(9), '')),
            ''
        )
    ) AS IsSynthetic

INTO #CLEAN_TABLE
FROM #AGENT_RAW;

-- ============================================================================
-- STEP 3: VALIDATE DATA TYPE CONVERSIONS
-- ============================================================================

-- Check the cleaned temporary table data types.

SELECT
    COLUMN_NAME,
    DATA_TYPE,
    CHARACTER_MAXIMUM_LENGTH
FROM tempdb.INFORMATION_SCHEMA.COLUMNS
WHERE OBJECT_ID = OBJECT_ID('tempdb..#CLEAN_TABLE');

-- Identify invalid numeric, date and BIT conversions.
-- These checks distinguish invalid source values from genuine NULLs.

SELECT *
FROM #AGENT_RAW
WHERE
    (
        NULLIF(TRIM(AgentID), '') IS NOT NULL
        AND TRY_CONVERT(INT, TRIM(AgentID)) IS NULL
    )
    OR
    (
        NULLIF(TRIM(EmployeeID), '') IS NOT NULL
        AND TRY_CONVERT(INT, TRIM(EmployeeID)) IS NULL
    )
    OR
    (
        NULLIF(TRIM(SyntheticSupportTeamID), '') IS NOT NULL
        AND TRY_CONVERT(INT, TRIM(SyntheticSupportTeamID)) IS NULL
    )
    OR
    (
        NULLIF(TRIM(SyntheticManagerAgentID), '') IS NOT NULL
        AND TRY_CONVERT(INT,
            NULLIF(TRIM(REPLACE(REPLACE(REPLACE(
                SyntheticManagerAgentID,
                CHAR(13), ''), CHAR(10), ''), CHAR(9), '')), '')
        ) IS NULL
    )
    OR
    (
        NULLIF(TRIM(SyntheticJoiningDate), '') IS NOT NULL
        AND TRY_CONVERT(DATE, TRIM(SyntheticJoiningDate), 105) IS NULL
    );

-- ============================================================================
-- STEP 4: STANDARDIZATION
-- ============================================================================

-- Inspect distinct categorical values.

SELECT DISTINCT SyntheticSupportLevel
FROM #CLEAN_TABLE
ORDER BY SyntheticSupportLevel;

SELECT DISTINCT SyntheticSpecialization
FROM #CLEAN_TABLE
ORDER BY SyntheticSpecialization;

SELECT DISTINCT SyntheticEmploymentStatus
FROM #CLEAN_TABLE
ORDER BY SyntheticEmploymentStatus;

SELECT DISTINCT AccountType
FROM #CLEAN_TABLE
ORDER BY AccountType;

-- ============================================================================
-- STEP 5: NULL ANALYSIS
-- ============================================================================

SELECT
    COUNT(*) AS TotalAgents,
    SUM(CASE WHEN AgentID IS NULL THEN 1 ELSE 0 END) AS NullAgentID,
    SUM(CASE WHEN EmployeeID IS NULL THEN 1 ELSE 0 END) AS NullEmployeeID,
    SUM(CASE WHEN SourceAssigneeID IS NULL THEN 1 ELSE 0 END) AS NullSourceAssigneeID,
    SUM(CASE WHEN SyntheticAgentName IS NULL THEN 1 ELSE 0 END) AS NullAgentName,
    SUM(CASE WHEN SyntheticSupportTeamID IS NULL THEN 1 ELSE 0 END) AS NullSupportTeam,
    SUM(CASE WHEN SyntheticSupportLevel IS NULL THEN 1 ELSE 0 END) AS NullSupportLevel,
    SUM(CASE WHEN SyntheticSpecialization IS NULL THEN 1 ELSE 0 END) AS NullSpecialization,
    SUM(CASE WHEN SyntheticJoiningDate IS NULL THEN 1 ELSE 0 END) AS NullJoiningDate,
    SUM(CASE WHEN SyntheticEmploymentStatus IS NULL THEN 1 ELSE 0 END) AS NullEmploymentStatus,
    SUM(CASE WHEN SyntheticManagerAgentID IS NULL THEN 1 ELSE 0 END) AS NullManager,
    SUM(CASE WHEN AccountType IS NULL THEN 1 ELSE 0 END) AS NullAccountType,
    SUM(CASE WHEN IncludeInProductivityRanking IS NULL THEN 1 ELSE 0 END) AS NullRankingFlag,
    SUM(CASE WHEN IsSynthetic IS NULL THEN 1 ELSE 0 END) AS NullIsSynthetic
FROM #CLEAN_TABLE;

-- Inspect records with missing supplementary information.

SELECT *
FROM #CLEAN_TABLE
WHERE SyntheticSupportTeamID IS NULL
   OR SyntheticSupportLevel IS NULL
   OR SyntheticSpecialization IS NULL
   OR SyntheticJoiningDate IS NULL
   OR SyntheticManagerAgentID IS NULL;

-- ============================================================================
-- STEP 6: DUPLICATE VALIDATION
-- ============================================================================

-- Check duplicate AgentID values.

SELECT
    AgentID,
    COUNT(*) AS DuplicateCount
FROM #CLEAN_TABLE
GROUP BY AgentID
HAVING COUNT(*) > 1;

-- Check duplicate EmployeeID values.

SELECT
    EmployeeID,
    COUNT(*) AS DuplicateCount
FROM #CLEAN_TABLE
GROUP BY EmployeeID
HAVING COUNT(*) > 1;

-- Check duplicate SourceAssigneeID values.

SELECT
    SourceAssigneeID,
    COUNT(*) AS DuplicateCount
FROM #CLEAN_TABLE
WHERE SourceAssigneeID IS NOT NULL
GROUP BY SourceAssigneeID
HAVING COUNT(*) > 1;

-- Check completely duplicated records.

SELECT
    AgentID,
    EmployeeID,
    SourceAssigneeID,
    SyntheticAgentName,
    SyntheticSupportTeamID,
    SyntheticSupportLevel,
    SyntheticSpecialization,
    SyntheticJoiningDate,
    SyntheticEmploymentStatus,
    SyntheticManagerAgentID,
    AccountType,
    IncludeInProductivityRanking,
    IsSynthetic,
    COUNT(*) AS DuplicateCount
FROM #CLEAN_TABLE
GROUP BY
    AgentID,
    EmployeeID,
    SourceAssigneeID,
    SyntheticAgentName,
    SyntheticSupportTeamID,
    SyntheticSupportLevel,
    SyntheticSpecialization,
    SyntheticJoiningDate,
    SyntheticEmploymentStatus,
    SyntheticManagerAgentID,
    AccountType,
    IncludeInProductivityRanking,
    IsSynthetic
HAVING COUNT(*) > 1;

-- ============================================================================
-- STEP 7: BOOLEAN VALUE VALIDATION
-- ============================================================================

SELECT DISTINCT IncludeInProductivityRanking
FROM #CLEAN_TABLE;

SELECT DISTINCT IsSynthetic
FROM #CLEAN_TABLE;

-- ============================================================================
-- STEP 8: MANAGER REFERENCE VALIDATION
-- ============================================================================

-- Check whether every assigned manager exists in the agents table.

SELECT
    A.AgentID,
    A.SyntheticManagerAgentID
FROM #CLEAN_TABLE A
LEFT JOIN #CLEAN_TABLE M
    ON A.SyntheticManagerAgentID = M.AgentID
WHERE A.SyntheticManagerAgentID IS NOT NULL
  AND M.AgentID IS NULL;

-- Check whether an agent is assigned as their own manager.

SELECT *
FROM #CLEAN_TABLE
WHERE AgentID = SyntheticManagerAgentID;

-- ============================================================================
-- STEP 9: JOINING DATE VALIDATION
-- ============================================================================

-- Identify future joining dates.

SELECT *
FROM #CLEAN_TABLE
WHERE SyntheticJoiningDate > CAST(GETDATE() AS DATE);

-- ============================================================================
-- STEP 10: FINAL TEMPORARY TABLE VALIDATION
-- ============================================================================

SELECT COUNT(*) AS TotalCleanAgents
FROM #CLEAN_TABLE;

-- ============================================================================
-- STEP 11: CREATE SILVER TABLE
-- ============================================================================

-- WARNING:
-- If silver.agents already exists, review and back up its data before
-- replacing it. This script drops the existing table.

IF OBJECT_ID('silver.agents', 'U') IS NOT NULL
    DROP TABLE silver.agents;
GO

CREATE TABLE silver.agents
(
    AgentID INT NOT NULL,
    EmployeeID INT NOT NULL,
    SourceAssigneeID VARCHAR(40) NULL,
    SyntheticAgentName NVARCHAR(100) NULL,
    SyntheticSupportTeamID INT NULL,
    SyntheticSupportLevel VARCHAR(20) NULL,
    SyntheticSpecialization NVARCHAR(100) NULL,
    SyntheticJoiningDate DATE NULL,
    SyntheticEmploymentStatus NVARCHAR(30) NULL,
    SyntheticManagerAgentID INT NULL,
    AccountType NVARCHAR(30) NULL,
    IncludeInProductivityRanking BIT NULL,
    IsSynthetic BIT NULL,

    CONSTRAINT PK_silver_agents
        PRIMARY KEY (AgentID)
);
GO

-- ============================================================================
-- STEP 12: INSERT CLEANED DATA INTO SILVER
-- ============================================================================

INSERT INTO silver.agents
(
    AgentID,
    EmployeeID,
    SourceAssigneeID,
    SyntheticAgentName,
    SyntheticSupportTeamID,
    SyntheticSupportLevel,
    SyntheticSpecialization,
    SyntheticJoiningDate,
    SyntheticEmploymentStatus,
    SyntheticManagerAgentID,
    AccountType,
    IncludeInProductivityRanking,
    IsSynthetic
)
SELECT
    AgentID,
    EmployeeID,
    SourceAssigneeID,
    SyntheticAgentName,
    SyntheticSupportTeamID,
    SyntheticSupportLevel,
    SyntheticSpecialization,
    SyntheticJoiningDate,
    SyntheticEmploymentStatus,
    SyntheticManagerAgentID,
    AccountType,
    IncludeInProductivityRanking,
    IsSynthetic
FROM #CLEAN_TABLE;
GO

-- ============================================================================
-- STEP 13: ADD SELF-REFERENCING MANAGER FOREIGN KEY
-- ============================================================================

-- Add the constraint only when all non-NULL manager references are valid.

IF NOT EXISTS
(
    SELECT 1
    FROM silver.agents A
    LEFT JOIN silver.agents M
        ON A.SyntheticManagerAgentID = M.AgentID
    WHERE A.SyntheticManagerAgentID IS NOT NULL
      AND M.AgentID IS NULL
)
BEGIN
    ALTER TABLE silver.agents
    ADD CONSTRAINT FK_agents_manager
        FOREIGN KEY (SyntheticManagerAgentID)
        REFERENCES silver.agents(AgentID);
END;
GO

-- ============================================================================
-- STEP 14: FINAL SILVER TABLE VALIDATION
-- ============================================================================

-- Check total records.

SELECT COUNT(*) AS SilverAgentCount
FROM silver.agents;

-- Inspect loaded records.

SELECT *
FROM silver.agents
ORDER BY AgentID;

-- Check duplicate AgentID values.

SELECT
    AgentID,
    COUNT(*) AS DuplicateCount
FROM silver.agents
GROUP BY AgentID
HAVING COUNT(*) > 1;

-- Check final NULL distribution.

SELECT
    COUNT(*) AS TotalAgents,
    SUM(CASE WHEN SyntheticSupportTeamID IS NULL THEN 1 ELSE 0 END) AS NullSupportTeam,
    SUM(CASE WHEN SyntheticSupportLevel IS NULL THEN 1 ELSE 0 END) AS NullSupportLevel,
    SUM(CASE WHEN SyntheticSpecialization IS NULL THEN 1 ELSE 0 END) AS NullSpecialization,
    SUM(CASE WHEN SyntheticJoiningDate IS NULL THEN 1 ELSE 0 END) AS NullJoiningDate,
    SUM(CASE WHEN SyntheticManagerAgentID IS NULL THEN 1 ELSE 0 END) AS NullManager
FROM silver.agents;

-- ============================================================================
-- END OF SILVER.AGENTS TRANSFORMATION
-- ============================================================================
