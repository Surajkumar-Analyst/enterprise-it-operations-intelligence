
```sql
/*
=====================================================
Stored Procedure: Load Bronze Layer
=====================================================

Script Purpose:
    -- This stored procedure loads raw data from all source CSV files into their respective Bronze tables using BULK INSERT.
    -- It truncates the existing Bronze tables before loading fresh data and displays the loading duration for each table.

WARNING:
    -- Running this procedure will permanently remove all existing data from the Bronze tables before reloading them.
    -- Ensure that all CSV file paths are accessible to SQL Server and that the source CSV column order matches the destination table definitions.
    -- Execute this procedure only when a full Bronze layer reload is intentionally required.

=====================================================
  
=====================================================
Execution:
=====================================================
  Execute the stored procedure using:
        EXEC bronze.load_bronze;
*/
```

CREATE OR ALTER PROCEDURE bronze.load_bronze
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY

        DECLARE
            @st_time DATETIME,
            @et_time DATETIME,
            @batch_st_time DATETIME,
            @batch_et_time DATETIME,
            @TableName SYSNAME,
            @FilePath NVARCHAR(4000),
            @SQL NVARCHAR(MAX);

        DECLARE @LoadFiles TABLE
        (
            ID INT IDENTITY(1,1),
            TableName SYSNAME,
            FilePath NVARCHAR(4000)
        );

        SET @batch_st_time = GETDATE();

        INSERT INTO @LoadFiles (TableName, FilePath)
        VALUES

        -- Original dataset
        ('issues',
         'C:\Users\Suraj\Documents\MY  peronal\enterprise-it-operations-intelligence\datasets\Enterprise_IT_Operations_Data\original_data\issues.csv'),

        ('issues_snapshot',
         'C:\Users\Suraj\Documents\MY  peronal\enterprise-it-operations-intelligence\datasets\Enterprise_IT_Operations_Data\original_data\issues_snapshot.csv'),

        ('issue_change_history',
         'C:\Users\Suraj\Documents\MY  peronal\enterprise-it-operations-intelligence\datasets\Enterprise_IT_Operations_Data\original_data\issues_change_history.csv'),

        ('sample_utterances',
         'C:\Users\Suraj\Documents\MY  peronal\enterprise-it-operations-intelligence\datasets\Enterprise_IT_Operations_Data\original_data\sample_utterances.csv'),

        ('holidays_by_country',
         'C:\Users\Suraj\Documents\MY  peronal\enterprise-it-operations-intelligence\datasets\Enterprise_IT_Operations_Data\original_data\holidays_by_country.csv'),

        -- Supplementary dataset
        ('agents',
         'C:\Users\Suraj\Documents\MY  peronal\enterprise-it-operations-intelligence\datasets\Enterprise_IT_Operations_Data\supplementary_data\agents.csv'),

        ('assignee_agent_mapping',
         'C:\Users\Suraj\Documents\MY  peronal\enterprise-it-operations-intelligence\datasets\Enterprise_IT_Operations_Data\supplementary_data\assignee_agent_mapping.csv'),

        ('business_calendar',
         'C:\Users\Suraj\Documents\MY  peronal\enterprise-it-operations-intelligence\datasets\Enterprise_IT_Operations_Data\supplementary_data\business_calendar.csv'),

        ('category_mapping',
         'C:\Users\Suraj\Documents\MY  peronal\enterprise-it-operations-intelligence\datasets\Enterprise_IT_Operations_Data\supplementary_data\category_mapping.csv'),

        ('departments',
         'C:\Users\Suraj\Documents\MY  peronal\enterprise-it-operations-intelligence\datasets\Enterprise_IT_Operations_Data\supplementary_data\departments.csv'),

        ('employees',
         'C:\Users\Suraj\Documents\MY  peronal\enterprise-it-operations-intelligence\datasets\Enterprise_IT_Operations_Data\supplementary_data\employees.csv'),

        ('locations',
         'C:\Users\Suraj\Documents\MY  peronal\enterprise-it-operations-intelligence\datasets\Enterprise_IT_Operations_Data\supplementary_data\locations.csv'),

        ('reporter_employee_mapping',
         'C:\Users\Suraj\Documents\MY  peronal\enterprise-it-operations-intelligence\datasets\Enterprise_IT_Operations_Data\supplementary_data\reporter_employee_mapping.csv'),

        ('service_categories',
         'C:\Users\Suraj\Documents\MY  peronal\enterprise-it-operations-intelligence\datasets\Enterprise_IT_Operations_Data\supplementary_data\service_categories.csv'),

        ('sla_rules',
         'C:\Users\Suraj\Documents\MY  peronal\enterprise-it-operations-intelligence\datasets\Enterprise_IT_Operations_Data\supplementary_data\sla_rules.csv'),

        ('support_teams',
         'C:\Users\Suraj\Documents\MY  peronal\enterprise-it-operations-intelligence\datasets\Enterprise_IT_Operations_Data\supplementary_data\support_teams.csv'),

        ('ticket_sla_mapping',
         'C:\Users\Suraj\Documents\MY  peronal\enterprise-it-operations-intelligence\datasets\Enterprise_IT_Operations_Data\supplementary_data\ticket_sla_mapping.csv');

        PRINT '==============================================';
        PRINT '          LOADING BRONZE LAYER';
        PRINT '==============================================';

        BEGIN TRANSACTION;

        DECLARE LoadCursor CURSOR LOCAL FAST_FORWARD FOR
            SELECT TableName, FilePath
            FROM @LoadFiles
            ORDER BY ID;

        OPEN LoadCursor;

        FETCH NEXT FROM LoadCursor
        INTO @TableName, @FilePath;

        WHILE @@FETCH_STATUS = 0
        BEGIN

            PRINT '==============================================';
            PRINT 'Loading Table: bronze.' + @TableName;
            PRINT '==============================================';

            SET @st_time = GETDATE();

            PRINT '>> Truncating Table: bronze.' + @TableName;

            SET @SQL =
                N'TRUNCATE TABLE bronze.' + QUOTENAME(@TableName) + N';';

            EXEC sp_executesql @SQL;

            PRINT '>> Inserting Data into: bronze.' + @TableName;

            SET @SQL =
                N'BULK INSERT bronze.' + QUOTENAME(@TableName) +
                N' FROM ''' + @FilePath + N'''
                WITH
                (
                    FORMAT = ''CSV'',
                    FIRSTROW = 2,
                    FIELDQUOTE = ''"'',
                    CODEPAGE = ''65001'',
                    TABLOCK
                );';

            EXEC sp_executesql @SQL;

            SET @et_time = GETDATE();

            PRINT '>> Load Duration: '
                + CAST(DATEDIFF(SECOND, @st_time, @et_time) AS NVARCHAR(20))
                + ' Seconds';

            PRINT '>> Successfully Loaded: bronze.' + @TableName;

            FETCH NEXT FROM LoadCursor
            INTO @TableName, @FilePath;

        END;

        CLOSE LoadCursor;
        DEALLOCATE LoadCursor;

        COMMIT TRANSACTION;

        SET @batch_et_time = GETDATE();

        PRINT '==============================================';
        PRINT '       BRONZE LAYER LOADING COMPLETED';
        PRINT '==============================================';

        PRINT 'Total Load Duration: '
            + CAST(DATEDIFF(SECOND, @batch_st_time, @batch_et_time) AS NVARCHAR(20))
            + ' Seconds';

    END TRY

    BEGIN CATCH

        IF CURSOR_STATUS('local', 'LoadCursor') >= 0
            CLOSE LoadCursor;

        IF CURSOR_STATUS('local', 'LoadCursor') >= -1
            DEALLOCATE LoadCursor;

        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        PRINT '==============================================';
        PRINT 'ERROR OCCURRED DURING BRONZE LOADING';
        PRINT ERROR_MESSAGE();
        PRINT '==============================================';

        THROW;

    END CATCH;

END;
GO
