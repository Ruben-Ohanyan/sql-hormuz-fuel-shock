/*
===============================================================================
Quality Checks
===============================================================================
Script Purpose:
    This script performs quality checks to validate the integrity, consistency,
    and accuracy of the Gold Layer. These checks ensure:
    - Uniqueness of surrogate keys in dimension tables.
    - Referential integrity between fact and dimension tables.
    - Validation of relationships in the data model for analytical purposes.

Usage Notes:
    - Investigate and resolve any discrepancies found during the checks.
===============================================================================
*/

USE hormuz_to_pump;
GO

-- ====================================================================
-- Checking 'gold.dim_date'
-- ====================================================================
-- Check for Uniqueness of Date Key in gold.dim_date
-- Expectation: No results
SELECT
    date_key,
    COUNT(*) AS duplicate_count
FROM gold.dim_date
GROUP BY date_key
HAVING COUNT(*) > 1;

-- ====================================================================
-- Checking 'gold.dim_country'
-- ====================================================================
-- Check for Uniqueness of Country Key in gold.dim_country
-- Expectation: No results
SELECT
    country_key,
    COUNT(*) AS duplicate_count
FROM gold.dim_country
GROUP BY country_key
HAVING COUNT(*) > 1;

-- ====================================================================
-- Checking 'gold.dim_fuel_type'
-- ====================================================================
-- Check for Uniqueness of Fuel Type Key in gold.dim_fuel_type
-- Expectation: No results
SELECT
    fuel_type_key,
    COUNT(*) AS duplicate_count
FROM gold.dim_fuel_type
GROUP BY fuel_type_key
HAVING COUNT(*) > 1;

-- ====================================================================
-- Checking 'gold.dim_chokepoint'
-- ====================================================================
-- Check for Uniqueness of Chokepoint Key in gold.dim_chokepoint
-- Expectation: No results
SELECT
    chokepoint_key,
    COUNT(*) AS duplicate_count
FROM gold.dim_chokepoint
GROUP BY chokepoint_key
HAVING COUNT(*) > 1;

-- ====================================================================
-- Checking 'gold.fact_pump_price'
-- ====================================================================
-- Check the data model connectivity between fact and dimensions
-- Expectation: No results
SELECT *
FROM gold.fact_pump_price f
LEFT JOIN gold.dim_date d
ON d.date_key = f.date_key
LEFT JOIN gold.dim_country c
ON c.country_key = f.country_key
LEFT JOIN gold.dim_fuel_type ft
ON ft.fuel_type_key = f.fuel_type_key
WHERE d.date_key IS NULL OR c.country_key IS NULL OR ft.fuel_type_key IS NULL;

-- ====================================================================
-- Checking 'gold.fact_brent_price'
-- ====================================================================
-- Check the data model connectivity between fact and dimensions
-- Expectation: No results
SELECT *
FROM gold.fact_brent_price f
LEFT JOIN gold.dim_date d
ON d.date_key = f.date_key
WHERE d.date_key IS NULL;

-- ====================================================================
-- Checking 'gold.fact_chokepoint_transit'
-- ====================================================================
-- Check the data model connectivity between fact and dimensions
-- Expectation: No results
SELECT *
FROM gold.fact_chokepoint_transit f
LEFT JOIN gold.dim_date d
ON d.date_key = f.date_key
LEFT JOIN gold.dim_chokepoint cp
ON cp.chokepoint_key = f.chokepoint_key
WHERE d.date_key IS NULL OR cp.chokepoint_key IS NULL;
