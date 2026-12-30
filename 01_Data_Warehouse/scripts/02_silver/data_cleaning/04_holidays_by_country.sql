/*
===============================================================================
  File:        04_holidays_by_country.sql
  Layer:       Silver
  Source:      bronze.holidays_by_country
  Target:      silver.holidays_by_country
===============================================================================

  PURPOSE:
    To transform country-specific holiday records from the Bronze layer
    into a clean and structured Silver table.

  OPERATIONS:
    1. Select relevant columns and rename them.
    2. Inspect source data and column datatypes.
    3. Convert columns into appropriate SQL Server datatypes.
    4. Trim whitespace from country codes.
    5. Analyse NULL values.
    6. Check duplicate records and country-date combinations.
    7. Validate row counts and date values.
    8. Create the permanent Silver table.
    9. Insert cleaned records into the Silver layer.

  TARGET GRAIN:
    One row per country per holiday date.

  NOTES:
    - The Bronze layer remains unchanged.
    - Country codes are trimmed without changing their original values.
    - Holiday dates are preserved without modification.
    - No category standardization is required.
    - Duplicate country-date combinations are checked.
    - NULL values are preserved if discovered.

===============================================================================
*/


USE EnterpriseITOperationsDB;


-- ============================================================================
-- STEP 1: SELECT AND RENAME COLUMNS
-- ============================================================================

SELECT
    country AS CountryCode,
    [date] AS HolidayDate
INTO #CLEAN_TABLE4
FROM bronze.holidays_by_country;


-- VALIDATE SOURCE DATA

SELECT *
FROM #CLEAN_TABLE4;


-- ============================================================================
-- STEP 2: CHECK AND UPDATE DATA TYPES
-- ============================================================================

-- INSPECT INITIAL DATA TYPES

SELECT
    COLUMN_NAME,
    DATA_TYPE,
    CHARACTER_MAXIMUM_LENGTH
FROM tempdb.INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME LIKE '#CLEAN_TABLE4%';


-- UPDATE DATA TYPES

SELECT
    COLUMN_NAME,
    DATA_TYPE,
    CHARACTER_MAXIMUM_LENGTH
FROM tempdb.INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME LIKE '#CLEAN_TABLE4%'
ORDER BY ORDINAL_POSITION;


SELECT
    CAST(TRIM(CountryCode) AS VARCHAR(10)) AS CountryCode,

    DATEFROMPARTS(
        CAST(SUBSTRING(TRIM(HolidayDate), 7, 4) AS INT),
        CAST(SUBSTRING(TRIM(HolidayDate), 4, 2) AS INT),
        CAST(SUBSTRING(TRIM(HolidayDate), 1, 2) AS INT)
    ) AS HolidayDate

INTO #DATA_1
FROM #CLEAN_TABLE4;

-- ============================================================================
-- VALIDATE UPDATED DATA TYPES
-- ============================================================================

SELECT
    COLUMN_NAME,
    DATA_TYPE,
    CHARACTER_MAXIMUM_LENGTH
FROM tempdb.INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME LIKE '#DATA_1%'
ORDER BY ORDINAL_POSITION;
-- ============================================================================
-- STEP 3: STANDARDIZE COUNTRY CODES
-- ============================================================================

SELECT
    TRIM(CountryCode) AS CountryCode,
    HolidayDate
INTO #DATA_2
FROM #DATA_1;


-- ============================================================================
-- STEP 4: VALIDATE STANDARDIZATION
-- ============================================================================

-- CHECK LEADING AND TRAILING WHITESPACE

SELECT *
FROM #DATA_2
WHERE CountryCode <> TRIM(CountryCode);


-- CHECK DISTINCT COUNTRY CODES

SELECT
    CountryCode,
    COUNT(*) AS TotalRecords
FROM #DATA_2
GROUP BY CountryCode
ORDER BY CountryCode;


-- ============================================================================
-- STEP 5: NULL ANALYSIS
-- ============================================================================

SELECT
    COUNT(*) AS TotalRows,
    SUM(CASE WHEN CountryCode IS NULL THEN 1 ELSE 0 END)
        AS CountryCode_Null,
    SUM(CASE WHEN HolidayDate IS NULL THEN 1 ELSE 0 END)
        AS HolidayDate_Null
FROM #DATA_2;


-- ============================================================================
-- STEP 6: DUPLICATE ANALYSIS
-- ============================================================================

-- CHECK DUPLICATE COUNTRY-DATE COMBINATIONS

SELECT
    CountryCode,
    HolidayDate,
    COUNT(*) AS DuplicateCount
FROM #DATA_2
GROUP BY
    CountryCode,
    HolidayDate
HAVING COUNT(*) > 1;


-- CHECK COMPLETE DUPLICATE RECORDS

SELECT
    CountryCode,
    HolidayDate,
    COUNT(*) AS DuplicateCount
FROM #DATA_2
GROUP BY
    CountryCode,
    HolidayDate
HAVING COUNT(*) > 1;


-- ============================================================================
-- STEP 7: FINAL DATA VALIDATION
-- ============================================================================

-- COMPARE BRONZE AND CLEANED ROW COUNTS

SELECT
    (SELECT COUNT(*) FROM bronze.holidays_by_country) AS BronzeRows,
    (SELECT COUNT(*) FROM #DATA_2) AS CleanedRows;


-- CHECK COUNTRY CODE LENGTH

SELECT
    MAX(LEN(CountryCode)) AS MaximumCountryCodeLength
FROM #DATA_2;


-- CHECK DATE RANGE

SELECT
    MIN(HolidayDate) AS EarliestHolidayDate,
    MAX(HolidayDate) AS LatestHolidayDate
FROM #DATA_2;


-- CHECK INVALID OR UNEXPECTED DATE VALUES

SELECT *
FROM #DATA_2
WHERE HolidayDate IS NULL;


-- ============================================================================
-- STEP 8: CREATE PERMANENT SILVER TABLE
-- ============================================================================

CREATE TABLE silver.holidays_by_country
(
    CountryCode VARCHAR(10) NOT NULL,
    HolidayDate DATE        NOT NULL,

    CONSTRAINT PK_holidays_by_country
        PRIMARY KEY (CountryCode, HolidayDate)
);


-- ============================================================================
-- STEP 9: INSERT CLEANED DATA INTO SILVER
-- ============================================================================

INSERT INTO silver.holidays_by_country
(
    CountryCode,
    HolidayDate
)
SELECT
    CountryCode,
    HolidayDate
FROM #DATA_2;


-- ============================================================================
-- STEP 10: VERIFY SILVER TABLE
-- ============================================================================

SELECT *
FROM silver.holidays_by_country;


-- FINAL ROW COUNT VALIDATION

SELECT
    COUNT(*) AS TotalRows,
    COUNT(DISTINCT CountryCode) AS UniqueCountries,
    MIN(HolidayDate) AS EarliestHolidayDate,
    MAX(HolidayDate) AS LatestHolidayDate
FROM silver.holidays_by_country;


/*
===============================================================================
  END OF SCRIPT
===============================================================================
*/
