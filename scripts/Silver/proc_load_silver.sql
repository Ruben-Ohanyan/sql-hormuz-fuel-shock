/*
===============================================================================
Stored Procedure: Load Silver Layer (Bronze -> Silver)
===============================================================================
Script Purpose:
    This stored procedure cleans the 'bronze' data and loads it into the
    'silver' schema. It performs the following actions:
    - Truncates the silver tables before loading data.
    - Converts text dates to DATE.
    - Adds week_start_date (the Monday of each week).
    - Trims text and standardises its letter case.
    - Flags the EU and EUR aggregates in the oil bulletin.
    The primary keys stop the load if a duplicate or a bad date appears.

    The load runs in one transaction. If a step fails or loads no rows,
    the previous data is kept and the error is raised.

Parameters:
    None.
      This stored procedure does not accept any parameters or return any values.

Usage Example:
    EXEC silver.load_silver;
===============================================================================
*/

USE hormuz_to_pump;
GO

CREATE OR ALTER PROCEDURE silver.load_silver AS
BEGIN
    DECLARE @start_time DATETIME, @end_time DATETIME, @batch_start_time DATETIME, @batch_end_time DATETIME;
    SET XACT_ABORT ON;    -- any error cancels the whole transaction

    BEGIN TRY
        SET @batch_start_time = GETDATE();
        BEGIN TRANSACTION;    -- all tables load, or none do

        PRINT '================================================';
        PRINT 'Loading Silver Layer';
        PRINT '================================================';

        -- PortWatch chokepoint transits
        SET @start_time = GETDATE();
        PRINT '>> Truncating Table: silver.portwatch_chokepoint_transits';
        TRUNCATE TABLE silver.portwatch_chokepoint_transits;
        PRINT '>> Inserting Data Into: silver.portwatch_chokepoint_transits';
        INSERT INTO silver.portwatch_chokepoint_transits (
            transit_date, week_start_date, portid, portname,
            n_container, n_dry_bulk, n_general_cargo, n_roro, n_tanker, n_cargo, n_total,
            capacity_container, capacity_dry_bulk, capacity_general_cargo, capacity_roro,
            capacity_tanker, capacity_cargo, capacity
        )
        SELECT
            d.transit_date,
            DATEADD(day, -(DATEDIFF(day, '19000101', d.transit_date) % 7), d.transit_date),
            LOWER(TRIM(b.portid)),
            TRIM(b.portname),
            b.n_container, b.n_dry_bulk, b.n_general_cargo, b.n_roro, b.n_tanker, b.n_cargo, b.n_total,
            b.capacity_container, b.capacity_dry_bulk, b.capacity_general_cargo, b.capacity_roro,
            b.capacity_tanker, b.capacity_cargo, b.capacity
        FROM bronze.portwatch_chokepoint_transits AS b
        CROSS APPLY (SELECT TRY_CONVERT(DATE, b.transit_date, 111) AS transit_date) AS d;  -- YYYY/MM/DD
        IF @@ROWCOUNT = 0
            THROW 50001, 'No rows loaded into silver.portwatch_chokepoint_transits.', 1;
        SET @end_time = GETDATE();
        PRINT '>> Load Duration: ' + CAST(DATEDIFF(second, @start_time, @end_time) AS NVARCHAR) + ' seconds';
        PRINT '>> -------------';

        -- Brent prices
        SET @start_time = GETDATE();
        PRINT '>> Truncating Table: silver.market_brent_prices';
        TRUNCATE TABLE silver.market_brent_prices;
        PRINT '>> Inserting Data Into: silver.market_brent_prices';
        INSERT INTO silver.market_brent_prices (price_date, week_start_date, price)
        SELECT
            d.price_date,
            DATEADD(day, -(DATEDIFF(day, '19000101', d.price_date) % 7), d.price_date),
            b.price
        FROM bronze.market_brent_prices AS b
        CROSS APPLY (SELECT TRY_CONVERT(DATE, b.price_date, 23) AS price_date) AS d;      -- YYYY-MM-DD
        IF @@ROWCOUNT = 0
            THROW 50001, 'No rows loaded into silver.market_brent_prices.', 1;
        SET @end_time = GETDATE();
        PRINT '>> Load Duration: ' + CAST(DATEDIFF(second, @start_time, @end_time) AS NVARCHAR) + ' seconds';
        PRINT '>> -------------';

        -- EU oil bulletin
        SET @start_time = GETDATE();
        PRINT '>> Truncating Table: silver.eu_oil_bulletin';
        TRUNCATE TABLE silver.eu_oil_bulletin;
        PRINT '>> Inserting Data Into: silver.eu_oil_bulletin';
        INSERT INTO silver.eu_oil_bulletin (
            price_date, week_start_date, country, is_aggregate, fuel_type, price_eur_per_litre
        )
        SELECT
            d.price_date,
            DATEADD(day, -(DATEDIFF(day, '19000101', d.price_date) % 7), d.price_date),
            UPPER(TRIM(b.country)),
            CASE WHEN UPPER(TRIM(b.country)) IN ('EU', 'EUR') THEN 1 ELSE 0 END,
            LOWER(TRIM(b.fuel_type)),
            b.price_eur_per_litre
        FROM bronze.eu_oil_bulletin AS b
        CROSS APPLY (SELECT TRY_CONVERT(DATE, b.price_date, 23) AS price_date) AS d;
        IF @@ROWCOUNT = 0
            THROW 50001, 'No rows loaded into silver.eu_oil_bulletin.', 1;
        SET @end_time = GETDATE();
        PRINT '>> Load Duration: ' + CAST(DATEDIFF(second, @start_time, @end_time) AS NVARCHAR) + ' seconds';
        PRINT '>> -------------';

        COMMIT TRANSACTION;

        SET @batch_end_time = GETDATE();
        PRINT '==========================================';
        PRINT 'Loading Silver Layer is Completed';
        PRINT '   - Total Load Duration: ' + CAST(DATEDIFF(SECOND, @batch_start_time, @batch_end_time) AS NVARCHAR) + ' seconds';
        PRINT '==========================================';
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;    -- keep the previous data

        PRINT '==========================================';
        PRINT 'ERROR OCCURRED DURING LOADING SILVER LAYER';
        PRINT 'Error Message: ' + ERROR_MESSAGE();
        PRINT 'Error Number: ' + CAST(ERROR_NUMBER() AS NVARCHAR);
        PRINT 'Error State: ' + CAST(ERROR_STATE() AS NVARCHAR);
        PRINT '==========================================';
        THROW;    -- report the failure to the caller
    END CATCH
END;
GO
