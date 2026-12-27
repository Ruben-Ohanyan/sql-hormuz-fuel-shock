/*
===============================================================================
Quality Checks
===============================================================================
Script Purpose:
    This script performs quality checks for data consistency, accuracy,
    and standardization across the Silver Layer. It includes checks for:
    - NULL or duplicate primary keys.
    - Unwanted spaces in string fields.
    - Data standardization and consistency.
    - Invalid date ranges.
    - Data consistency between related fields.

Usage Notes:
    - Run these checks after loading the Silver Layer.
    - Investigate and resolve any discrepancies found during the checks.
===============================================================================
*/

USE hormuz_to_pump;
GO

-- ====================================================================
-- Checking 'silver.portwatch_chokepoint_transits'
-- ====================================================================
-- Check for NULLs or Duplicates in Primary Key
-- Expectation: No results
SELECT
    transit_date, portid,
    COUNT(*) AS duplicate_count
FROM silver.portwatch_chokepoint_transits
GROUP BY transit_date, portid
HAVING COUNT(*) > 1 OR transit_date IS NULL OR portid IS NULL;

-- Check for Unwanted Spaces
-- Expectation: No results
SELECT portid, portname
FROM silver.portwatch_chokepoint_transits
WHERE DATALENGTH(portid) != DATALENGTH(TRIM(portid))
   OR DATALENGTH(portname) != DATALENGTH(TRIM(portname));

-- Data Standardization & Consistency
-- Expectation: 28 chokepoints, one name for each ID
SELECT DISTINCT portid, portname
FROM silver.portwatch_chokepoint_transits
ORDER BY portid, portname;

-- Check for Invalid Date Ranges
-- Expectation: No results (dates between 2019-01-01 and today)
SELECT transit_date
FROM silver.portwatch_chokepoint_transits
WHERE transit_date < '2019-01-01' OR transit_date > CAST(GETDATE() AS DATE);

-- Check Week Start Date (a Monday, 0 to 6 days before the date)
-- Expectation: No results
SELECT transit_date, week_start_date
FROM silver.portwatch_chokepoint_transits
WHERE week_start_date IS NULL
   OR DATEDIFF(day, '19000101', week_start_date) % 7 != 0
   OR DATEDIFF(day, week_start_date, transit_date) NOT BETWEEN 0 AND 6;

-- Check for NULLs or Negative Values
-- Expectation: No results
SELECT transit_date, portid, n_tanker, n_total, capacity_tanker
FROM silver.portwatch_chokepoint_transits
WHERE n_tanker IS NULL OR n_tanker < 0
   OR n_total IS NULL OR n_total < 0
   OR capacity_tanker IS NULL OR capacity_tanker < 0;

-- Check Data Consistency: Cargo and Total Vessel Counts
-- Expectation: No results
SELECT transit_date, portid, n_cargo, n_tanker, n_total
FROM silver.portwatch_chokepoint_transits
WHERE n_cargo != n_container + n_dry_bulk + n_general_cargo + n_roro
   OR n_total != n_cargo + n_tanker;

-- ====================================================================
-- Checking 'silver.market_brent_prices'
-- ====================================================================
-- Check for NULLs or Duplicates in Primary Key
-- Expectation: No results
SELECT
    price_date,
    COUNT(*) AS duplicate_count
FROM silver.market_brent_prices
GROUP BY price_date
HAVING COUNT(*) > 1 OR price_date IS NULL;

-- Check for Invalid Date Ranges
-- Expectation: No results (dates between 1987-05-20 and today)
SELECT price_date
FROM silver.market_brent_prices
WHERE price_date < '1987-05-20' OR price_date > CAST(GETDATE() AS DATE);

-- Check Week Start Date (a Monday, 0 to 6 days before the date)
-- Expectation: No results
SELECT price_date, week_start_date
FROM silver.market_brent_prices
WHERE week_start_date IS NULL
   OR DATEDIFF(day, '19000101', week_start_date) % 7 != 0
   OR DATEDIFF(day, week_start_date, price_date) NOT BETWEEN 0 AND 6;

-- Check for NULLs or Invalid Prices
-- Expectation: No results
SELECT price_date, price
FROM silver.market_brent_prices
WHERE price IS NULL OR price <= 0;

-- ====================================================================
-- Checking 'silver.eu_oil_bulletin'
-- ====================================================================
-- Check for NULLs or Duplicates in Primary Key
-- Expectation: No results
SELECT
    price_date, country, fuel_type,
    COUNT(*) AS duplicate_count
FROM silver.eu_oil_bulletin
GROUP BY price_date, country, fuel_type
HAVING COUNT(*) > 1 OR price_date IS NULL OR country IS NULL OR fuel_type IS NULL;

-- Check for Unwanted Spaces
-- Expectation: No results
SELECT country, fuel_type
FROM silver.eu_oil_bulletin
WHERE DATALENGTH(country) != DATALENGTH(TRIM(country))
   OR DATALENGTH(fuel_type) != DATALENGTH(TRIM(fuel_type));

-- Data Standardization & Consistency
-- Expectation: 30 codes; is_aggregate = 1 only for EU and EUR
SELECT DISTINCT country, is_aggregate
FROM silver.eu_oil_bulletin
ORDER BY country, is_aggregate;

-- Data Standardization & Consistency
-- Expectation: diesel, fuel_oil, heating_oil, lpg, petrol_95
SELECT DISTINCT fuel_type
FROM silver.eu_oil_bulletin
ORDER BY fuel_type;

-- Check for Invalid Date Ranges
-- Expectation: No results (dates between 2005-01-03 and today)
SELECT price_date
FROM silver.eu_oil_bulletin
WHERE price_date < '2005-01-03' OR price_date > CAST(GETDATE() AS DATE);

-- Check Week Start Date (a Monday, 0 to 6 days before the date)
-- Expectation: No results
SELECT price_date, week_start_date
FROM silver.eu_oil_bulletin
WHERE week_start_date IS NULL
   OR DATEDIFF(day, '19000101', week_start_date) % 7 != 0
   OR DATEDIFF(day, week_start_date, price_date) NOT BETWEEN 0 AND 6;

-- Check for NULLs or Invalid Prices
-- Expectation: No results
SELECT price_date, country, fuel_type, price_eur_per_litre
FROM silver.eu_oil_bulletin
WHERE price_eur_per_litre IS NULL OR price_eur_per_litre <= 0;
