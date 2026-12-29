/*
===============================================================================
Stored Procedure: Load Bronze Layer (Source -> Bronze)
===============================================================================
Script Purpose:
    This stored procedure loads data into the 'bronze' schema from external CSV files.
    It performs the following actions:
    - Truncates the bronze tables before loading data.
    - Uses the `BULK INSERT` command to load data from csv Files to bronze tables.

    The load runs in one transaction. If a step fails or loads no rows,
    the previous data is kept and the error is raised.

Parameters:
    None.
      This stored procedure does not accept any parameters or return any values.

Usage Example:
    EXEC bronze.load_bronze;

Note:
    The BULK INSERT paths point to 'D:\sql_project\'.
    Change them if you move the datasets.
===============================================================================
*/

USE hormuz_to_pump;
GO

CREATE OR ALTER PROCEDURE bronze.load_bronze AS
BEGIN
    DECLARE @start_time DATETIME, @end_time DATETIME, @batch_start_time DATETIME, @batch_end_time DATETIME;
    SET XACT_ABORT ON;    -- any error cancels the whole transaction

    BEGIN TRY
        SET @batch_start_time = GETDATE();
        BEGIN TRANSACTION;    -- all tables load, or none do

        PRINT '================================================';
        PRINT 'Loading Bronze Layer';
        PRINT '================================================';

        PRINT '------------------------------------------------';
        PRINT 'Loading PortWatch Tables';
        PRINT '------------------------------------------------';

        SET @start_time = GETDATE();
        PRINT '>> Truncating Table: bronze.portwatch_chokepoint_transits';
        TRUNCATE TABLE bronze.portwatch_chokepoint_transits;
        PRINT '>> Inserting Data Into: bronze.portwatch_chokepoint_transits';
        BULK INSERT bronze.portwatch_chokepoint_transits
        FROM 'D:\sql_project\Daily_Chokepoints_Data.csv'
        WITH (
            FIRSTROW = 2,
            FIELDTERMINATOR = ',',
            ROWTERMINATOR = '0x0a',      -- LF line endings
            CODEPAGE = '65001',          -- UTF-8
            TABLOCK
        );
        IF @@ROWCOUNT = 0
            THROW 50001, 'No rows loaded into bronze.portwatch_chokepoint_transits.', 1;
        SET @end_time = GETDATE();
        PRINT '>> Load Duration: ' + CAST(DATEDIFF(second, @start_time, @end_time) AS NVARCHAR) + ' seconds';
        PRINT '>> -------------';

        PRINT '------------------------------------------------';
        PRINT 'Loading Market Tables';
        PRINT '------------------------------------------------';

        SET @start_time = GETDATE();
        PRINT '>> Truncating Table: bronze.market_brent_prices';
        TRUNCATE TABLE bronze.market_brent_prices;
        PRINT '>> Inserting Data Into: bronze.market_brent_prices';
        BULK INSERT bronze.market_brent_prices
        FROM 'D:\sql_project\brent_daily.csv'
        WITH (
            FIRSTROW = 2,
            FIELDTERMINATOR = ',',
            ROWTERMINATOR = '0x0d0a',    -- CRLF line endings
            CODEPAGE = '65001',
            TABLOCK
        );
        IF @@ROWCOUNT = 0
            THROW 50001, 'No rows loaded into bronze.market_brent_prices.', 1;
        SET @end_time = GETDATE();
        PRINT '>> Load Duration: ' + CAST(DATEDIFF(second, @start_time, @end_time) AS NVARCHAR) + ' seconds';
        PRINT '>> -------------';

        PRINT '------------------------------------------------';
        PRINT 'Loading EU Tables';
        PRINT '------------------------------------------------';

        SET @start_time = GETDATE();
        PRINT '>> Truncating Table: bronze.eu_oil_bulletin';
        TRUNCATE TABLE bronze.eu_oil_bulletin;
        PRINT '>> Inserting Data Into: bronze.eu_oil_bulletin';
        BULK INSERT bronze.eu_oil_bulletin
        FROM 'D:\sql_project\eu_oil_bulletin.csv'
        WITH (
            FIRSTROW = 2,
            FIELDTERMINATOR = ',',
            ROWTERMINATOR = '0x0a',
            CODEPAGE = '65001',
            TABLOCK
        );
        IF @@ROWCOUNT = 0
            THROW 50001, 'No rows loaded into bronze.eu_oil_bulletin.', 1;
        SET @end_time = GETDATE();
        PRINT '>> Load Duration: ' + CAST(DATEDIFF(second, @start_time, @end_time) AS NVARCHAR) + ' seconds';
        PRINT '>> -------------';

        COMMIT TRANSACTION;

        SET @batch_end_time = GETDATE();
        PRINT '==========================================';
        PRINT 'Loading Bronze Layer is Completed';
        PRINT '   - Total Load Duration: ' + CAST(DATEDIFF(SECOND, @batch_start_time, @batch_end_time) AS NVARCHAR) + ' seconds';
        PRINT '==========================================';
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;    -- keep the previous data

        PRINT '==========================================';
        PRINT 'ERROR OCCURRED DURING LOADING BRONZE LAYER';
        PRINT 'Error Message: ' + ERROR_MESSAGE();
        PRINT 'Error Number: ' + CAST(ERROR_NUMBER() AS NVARCHAR);
        PRINT 'Error State: ' + CAST(ERROR_STATE() AS NVARCHAR);
        PRINT '==========================================';
        THROW;    -- report the failure to the caller
    END CATCH
END;
GO
