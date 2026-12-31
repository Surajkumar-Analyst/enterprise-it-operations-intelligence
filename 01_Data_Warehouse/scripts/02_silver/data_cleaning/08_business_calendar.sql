
-- ============================================================================
-- TABLE: silver.business_calendar
-- PURPOSE: Clean and validate business calendar configuration.
-- SOURCE: bronze.business_calendar
-- GRAIN: One record per day of the week.
-- ============================================================================

USE EnterpriseITOperationsDB;
GO

-- ============================================================================
-- STEP 1: INSPECT SOURCE DATA
-- ============================================================================

SELECT *
FROM bronze.business_calendar;

SELECT
    COUNT(*) AS TotalRows
FROM bronze.business_calendar;


-- ============================================================================
-- STEP 2: INSPECT COLUMN NAMES AND DATATYPES
-- ============================================================================

SELECT
    COLUMN_NAME,
    DATA_TYPE,
    CHARACTER_MAXIMUM_LENGTH
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = 'bronze'
  AND TABLE_NAME = 'business_calendar'
ORDER BY ORDINAL_POSITION;


-- ============================================================================
-- STEP 3: CHECK SOURCE VALUES
-- ============================================================================

SELECT
    DayOfWeek,
    IsWorkingDay,
    StartTime,
    EndTime,
    TimeZoneAssumption,
    IsSynthetic
FROM bronze.business_calendar
ORDER BY
    CASE TRIM(DayOfWeek)
        WHEN 'Monday' THEN 1
        WHEN 'Tuesday' THEN 2
        WHEN 'Wednesday' THEN 3
        WHEN 'Thursday' THEN 4
        WHEN 'Friday' THEN 5
        WHEN 'Saturday' THEN 6
        WHEN 'Sunday' THEN 7
        ELSE 8
    END;


-- ============================================================================
-- STEP 4: CHECK NULL VALUES
-- ============================================================================

SELECT
    COUNT(*) AS TotalRows,
    SUM(CASE WHEN DayOfWeek IS NULL THEN 1 ELSE 0 END) AS Null_DayOfWeek,
    SUM(CASE WHEN IsWorkingDay IS NULL THEN 1 ELSE 0 END) AS Null_IsWorkingDay,
    SUM(CASE WHEN StartTime IS NULL THEN 1 ELSE 0 END) AS Null_StartTime,
    SUM(CASE WHEN EndTime IS NULL THEN 1 ELSE 0 END) AS Null_EndTime,
    SUM(CASE WHEN TimeZoneAssumption IS NULL THEN 1 ELSE 0 END) AS Null_TimeZoneAssumption,
    SUM(CASE WHEN IsSynthetic IS NULL THEN 1 ELSE 0 END) AS Null_IsSynthetic
FROM bronze.business_calendar;


-- ============================================================================
-- STEP 5: CHECK DUPLICATES
-- ============================================================================

SELECT
    TRIM(DayOfWeek) AS DayOfWeek,
    COUNT(*) AS DuplicateCount
FROM bronze.business_calendar
GROUP BY TRIM(DayOfWeek)
HAVING COUNT(*) > 1;


-- ============================================================================
-- STEP 6: CHECK STANDARDIZATION
-- ============================================================================

SELECT DISTINCT
    DayOfWeek
FROM bronze.business_calendar;

SELECT DISTINCT
    TimeZoneAssumption
FROM bronze.business_calendar;

SELECT DISTINCT
    IsWorkingDay,
    IsSynthetic
FROM bronze.business_calendar;


-- ============================================================================
-- STEP 7: CHECK DATATYPE CONVERSION
-- ============================================================================

SELECT
    DayOfWeek,
    TRY_CONVERT(VARCHAR(20), TRIM(DayOfWeek)) AS CleanDayOfWeek,

    TRY_CONVERT(BIT, IsWorkingDay) AS CleanIsWorkingDay,

    TRY_CONVERT(TIME(0), StartTime) AS CleanStartTime,

    TRY_CONVERT(TIME(0), EndTime) AS CleanEndTime,

    TRY_CONVERT(VARCHAR(10), TRIM(TimeZoneAssumption)) AS CleanTimeZone,

    TRY_CONVERT(BIT,
        REPLACE(
            REPLACE(
                REPLACE(TRIM(CONVERT(VARCHAR(20), IsSynthetic)), CHAR(13), ''),
            CHAR(10), ''),
        CHAR(9), '')
    ) AS CleanIsSynthetic

FROM bronze.business_calendar;

-- ============================================================================
-- STEP 8: CREATE CLEAN TEMPORARY TABLE
-- ============================================================================

DROP TABLE IF EXISTS #CLEAN_TABLE;

SELECT
    CAST(TRIM(DayOfWeek) AS VARCHAR(20)) AS DayOfWeek,

    TRY_CONVERT(BIT, IsWorkingDay) AS IsWorkingDay,

    TRY_CONVERT(TIME(0), StartTime) AS StartTime,

    TRY_CONVERT(TIME(0), EndTime) AS EndTime,

    CAST(TRIM(TimeZoneAssumption) AS VARCHAR(10)) AS TimeZoneAssumption,

    TRY_CONVERT(BIT,
        REPLACE(
            REPLACE(
                REPLACE(TRIM(CONVERT(VARCHAR(20), IsSynthetic)), CHAR(13), ''),
            CHAR(10), ''),
        CHAR(9), '')
    ) AS IsSynthetic

INTO #CLEAN_TABLE
FROM bronze.business_calendar;

-- ============================================================================
-- STEP 9: VALIDATE CLEANED DATATYPES
-- ============================================================================
SELECT *
FROM #CLEAN_TABLE;

SELECT
    COLUMN_NAME,
    DATA_TYPE,
    CHARACTER_MAXIMUM_LENGTH
FROM tempdb.INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME LIKE '#CLEAN_TABLE%';


-- ============================================================================
-- STEP 10: VALIDATE CONVERSION FAILURES
-- ============================================================================

SELECT *
FROM #CLEAN_TABLE
WHERE
    DayOfWeek IS NULL
    OR IsWorkingDay IS NULL
    OR TimeZoneAssumption IS NULL
    OR IsSynthetic IS NULL;


-- ============================================================================
-- STEP 11: VALIDATE BUSINESS RULES
-- ============================================================================

-- Working days must have start and end times.
SELECT *
FROM #CLEAN_TABLE
WHERE IsWorkingDay = 1
  AND (StartTime IS NULL OR EndTime IS NULL);

-- Non-working days must not have working hours.
SELECT *
FROM #CLEAN_TABLE
WHERE IsWorkingDay = 0
  AND (StartTime IS NOT NULL OR EndTime IS NOT NULL);

-- End time must be later than start time.
SELECT *
FROM #CLEAN_TABLE
WHERE IsWorkingDay = 1
  AND EndTime <= StartTime;

-- Validate weekday names.
SELECT *
FROM #CLEAN_TABLE
WHERE DayOfWeek NOT IN (
    'Monday', 'Tuesday', 'Wednesday',
    'Thursday', 'Friday', 'Saturday', 'Sunday'
);


-- ============================================================================
-- STEP 12: FINAL DUPLICATE VALIDATION
-- ============================================================================

SELECT
    DayOfWeek,
    COUNT(*) AS DuplicateCount
FROM #CLEAN_TABLE
GROUP BY DayOfWeek
HAVING COUNT(*) > 1;


-- ============================================================================
-- STEP 13: REVIEW CLEANED DATA
-- ============================================================================

SELECT *
FROM #CLEAN_TABLE
ORDER BY
    CASE DayOfWeek
        WHEN 'Monday' THEN 1
        WHEN 'Tuesday' THEN 2
        WHEN 'Wednesday' THEN 3
        WHEN 'Thursday' THEN 4
        WHEN 'Friday' THEN 5
        WHEN 'Saturday' THEN 6
        WHEN 'Sunday' THEN 7
    END;


-- ============================================================================
-- STEP 14: CREATE SILVER TABLE
-- ============================================================================

DROP TABLE IF EXISTS silver.business_calendar;

CREATE TABLE silver.business_calendar
(
    DayOfWeek VARCHAR(20) NOT NULL,
    IsWorkingDay BIT NOT NULL,
    StartTime TIME(0) NULL,
    EndTime TIME(0) NULL,
    TimeZoneAssumption VARCHAR(10) NOT NULL,
    IsSynthetic BIT NOT NULL,

    CONSTRAINT PK_silver_business_calendar
        PRIMARY KEY (DayOfWeek)
);


-- ============================================================================
-- STEP 15: INSERT CLEANED DATA
-- ============================================================================

INSERT INTO silver.business_calendar
(
    DayOfWeek,
    IsWorkingDay,
    StartTime,
    EndTime,
    TimeZoneAssumption,
    IsSynthetic
)
SELECT
    DayOfWeek,
    IsWorkingDay,
    StartTime,
    EndTime,
    TimeZoneAssumption,
    IsSynthetic
FROM #CLEAN_TABLE;


-- ============================================================================
-- STEP 16: FINAL SILVER VALIDATION
-- ============================================================================

SELECT *
FROM silver.business_calendar
ORDER BY
    CASE DayOfWeek
        WHEN 'Monday' THEN 1
        WHEN 'Tuesday' THEN 2
        WHEN 'Wednesday' THEN 3
        WHEN 'Thursday' THEN 4
        WHEN 'Friday' THEN 5
        WHEN 'Saturday' THEN 6
        WHEN 'Sunday' THEN 7
    END;

SELECT
    COUNT(*) AS TotalRows,
    COUNT(DISTINCT DayOfWeek) AS UniqueDays,
    SUM(CASE WHEN IsWorkingDay = 1 THEN 1 ELSE 0 END) AS WorkingDays,
    SUM(CASE WHEN IsWorkingDay = 0 THEN 1 ELSE 0 END) AS NonWorkingDays,
    SUM(CASE WHEN IsSynthetic = 1 THEN 1 ELSE 0 END) AS SyntheticRecords
FROM silver.business_calendar;

GO
