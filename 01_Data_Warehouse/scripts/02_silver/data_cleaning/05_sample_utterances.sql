/*
============================================================================
FILE: 05_sample_utterances.sql
LAYER: Silver
SOURCE: bronze.sample_utterances
TARGET: silver.sample_utterances

PURPOSE:
    Clean and transform sample utterance data from Bronze to Silver.

OPERATIONS:
    1. Inspect source data types.
    2. Inspect source data.
    3. Rename columns.
    4. Convert data types.
    5. Analyze NULL values.
    6. Check duplicate records.
    7. Validate transformed data.
    8. Compare Bronze and Silver staging row counts.
    9. Create and populate the Silver table.

TARGET GRAIN:
    One row per utterance.

NOTES:
    - All 9 source columns are retained.
    - No category standardization is performed.
    - NULL ActionBody values are preserved.
    - Bronze source data remains unchanged.
============================================================================
*/

USE EnterpriseITOperationsDB;

-- ============================================================================
-- STEP 1: INSPECT SOURCE DATA TYPES
-- ============================================================================

SELECT
    COLUMN_NAME,
    DATA_TYPE,
    CHARACTER_MAXIMUM_LENGTH,
    IS_NULLABLE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = 'bronze'
  AND TABLE_NAME = 'sample_utterances'
ORDER BY ORDINAL_POSITION;


-- ============================================================================
-- STEP 2: INSPECT SOURCE DATA
-- ============================================================================

SELECT TOP 20 *
FROM bronze.sample_utterances;


-- ============================================================================
-- STEP 3: CREATE TEMPORARY TABLE WITH RENAMED COLUMNS AND DATA TYPES
-- ============================================================================

SELECT
    TRY_CONVERT(BIGINT, issueid) AS TicketID,
    TRY_CONVERT(BIGINT, id) AS UtteranceID,
    TRY_CONVERT(INT, comment_seq) AS CommentSequence,
    TRY_CONVERT(INT, utr_seq) AS UtteranceSequence,
    CAST(author AS NVARCHAR(255)) AS Author,
    TRY_CONVERT(DATETIME2(0), created) AS CreatedDate,
    TRY_CONVERT(BIT, is_private) AS IsPrivate,
    CAST(actionbody AS NVARCHAR(MAX)) AS ActionBody,
    CAST(author_role AS NVARCHAR(50)) AS AuthorRole

INTO #DATA_1
FROM bronze.sample_utterances;


-- ============================================================================
-- STEP 4: VALIDATE UPDATED DATA TYPES
-- ============================================================================

SELECT
    COLUMN_NAME,
    DATA_TYPE,
    CHARACTER_MAXIMUM_LENGTH,
    IS_NULLABLE
FROM tempdb.INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME LIKE '#DATA_1%'
ORDER BY ORDINAL_POSITION;


-- ============================================================================
-- STEP 5: NULL ANALYSIS
-- ============================================================================

SELECT
    COUNT(*) AS TotalRows,

    SUM(CASE WHEN TicketID IS NULL
        THEN 1 ELSE 0 END) AS NullTicketID,

    SUM(CASE WHEN UtteranceID IS NULL
        THEN 1 ELSE 0 END) AS NullUtteranceID,

    SUM(CASE WHEN CommentSequence IS NULL
        THEN 1 ELSE 0 END) AS NullCommentSequence,

    SUM(CASE WHEN UtteranceSequence IS NULL
        THEN 1 ELSE 0 END) AS NullUtteranceSequence,

    SUM(CASE WHEN Author IS NULL
        THEN 1 ELSE 0 END) AS NullAuthor,

    SUM(CASE WHEN CreatedDate IS NULL
        THEN 1 ELSE 0 END) AS NullCreatedDate,

    SUM(CASE WHEN IsPrivate IS NULL
        THEN 1 ELSE 0 END) AS NullIsPrivate,

    SUM(CASE WHEN ActionBody IS NULL
        THEN 1 ELSE 0 END) AS NullActionBody,

    SUM(CASE WHEN AuthorRole IS NULL
        THEN 1 ELSE 0 END) AS NullAuthorRole

FROM #DATA_1;


-- ============================================================================
-- STEP 6: CHECK DUPLICATE UTTERANCE IDs
-- ============================================================================

SELECT
    UtteranceID,
    COUNT(*) AS DuplicateCount
FROM #DATA_1
GROUP BY UtteranceID
HAVING COUNT(*) > 1;


-- ============================================================================
-- STEP 7: CHECK DUPLICATE RECORDS
-- ============================================================================

SELECT
    TicketID,
    UtteranceID,
    CommentSequence,
    UtteranceSequence,
    Author,
    CreatedDate,
    IsPrivate,
    ActionBody,
    AuthorRole,
    COUNT(*) AS DuplicateCount
FROM #DATA_1
GROUP BY
    TicketID,
    UtteranceID,
    CommentSequence,
    UtteranceSequence,
    Author,
    CreatedDate,
    IsPrivate,
    ActionBody,
    AuthorRole
HAVING COUNT(*) > 1;

SELECT
    SUM(CASE WHEN TicketID IS NULL THEN 1 ELSE 0 END) AS NullTicketID,
    SUM(CASE WHEN UtteranceID IS NULL THEN 1 ELSE 0 END) AS NullUtteranceID,
    SUM(CASE WHEN CommentSequence IS NULL THEN 1 ELSE 0 END) AS NullCommentSequence,
    SUM(CASE WHEN UtteranceSequence IS NULL THEN 1 ELSE 0 END) AS NullUtteranceSequence
FROM #DATA_1;

-- ============================================================================
-- STEP 8: VALIDATE DATA CONVERSION
-- ============================================================================

SELECT
    COUNT(*) AS TotalRows,

    SUM(CASE WHEN issueid IS NOT NULL
                  AND TRY_CONVERT(BIGINT, issueid) IS NULL
        THEN 1 ELSE 0 END) AS InvalidTicketID,

    SUM(CASE WHEN id IS NOT NULL
                  AND TRY_CONVERT(BIGINT, id) IS NULL
        THEN 1 ELSE 0 END) AS InvalidUtteranceID,

    SUM(CASE WHEN comment_seq IS NOT NULL
                  AND TRY_CONVERT(INT, comment_seq) IS NULL
        THEN 1 ELSE 0 END) AS InvalidCommentSequence,

    SUM(CASE WHEN utr_seq IS NOT NULL
                  AND TRY_CONVERT(INT, utr_seq) IS NULL
        THEN 1 ELSE 0 END) AS InvalidUtteranceSequence,

    SUM(CASE WHEN created IS NOT NULL
                  AND TRY_CONVERT(DATETIME2(0), created) IS NULL
        THEN 1 ELSE 0 END) AS InvalidCreatedDate,

    SUM(CASE WHEN is_private IS NOT NULL
                  AND TRY_CONVERT(BIT, is_private) IS NULL
        THEN 1 ELSE 0 END) AS InvalidIsPrivate

FROM bronze.sample_utterances;


-- ============================================================================
-- STEP 9: VALIDATE TICKET REFERENCES
-- ============================================================================

SELECT
    COUNT(*) AS UnmatchedTicketIDs
FROM #DATA_1 AS S
LEFT JOIN silver.issues AS I
    ON S.TicketID = I.TicketID
WHERE I.TicketID IS NULL;


-- ============================================================================
-- STEP 10: VALIDATE ROW COUNTS
-- ============================================================================

SELECT
    (SELECT COUNT(*)
     FROM bronze.sample_utterances) AS BronzeRows,

    (SELECT COUNT(*)
     FROM #DATA_1) AS SilverStagingRows;


-- ============================================================================
-- STEP 11: INSPECT TRANSFORMED DATA
-- ============================================================================

SELECT TOP 20 *
FROM #DATA_1
ORDER BY UtteranceID;


-- ============================================================================
-- STEP 12: CREATE SILVER TABLE
-- ============================================================================

CREATE TABLE silver.sample_utterances
(
    TicketID BIGINT NOT NULL,
    UtteranceID BIGINT NOT NULL,
    CommentSequence INT NOT NULL,
    UtteranceSequence INT NOT NULL,
    Author NVARCHAR(255) NULL,
    CreatedDate DATETIME2(0) NOT NULL,
    IsPrivate BIT NOT NULL,
    ActionBody NVARCHAR(MAX) NULL,
    AuthorRole NVARCHAR(50) NULL,

    CONSTRAINT PK_sample_utterances
        PRIMARY KEY
        (
            TicketID,
            UtteranceID,
            CommentSequence,
            UtteranceSequence
        ),

    CONSTRAINT FK_sample_utterances_issues
        FOREIGN KEY (TicketID)
        REFERENCES silver.issues(TicketID)
);


-- ============================================================================
-- STEP 13: INSERT INTO SILVER TABLE
-- ============================================================================

INSERT INTO silver.sample_utterances
(
    TicketID,
    UtteranceID,
    CommentSequence,
    UtteranceSequence,
    Author,
    CreatedDate,
    IsPrivate,
    ActionBody,
    AuthorRole
)
SELECT
    TicketID,
    UtteranceID,
    CommentSequence,
    UtteranceSequence,
    Author,
    CreatedDate,
    IsPrivate,
    ActionBody,
    AuthorRole
FROM #DATA_1;


-- ============================================================================
-- STEP 14: FINAL VALIDATION
-- ============================================================================

SELECT
    (SELECT COUNT(*)
     FROM bronze.sample_utterances) AS BronzeRows,

    (SELECT COUNT(*)
     FROM #DATA_1) AS StagingRows,

    (SELECT COUNT(*)
     FROM silver.sample_utterances) AS SilverRows;


SELECT TOP 20 *
FROM silver.sample_utterances;
```
