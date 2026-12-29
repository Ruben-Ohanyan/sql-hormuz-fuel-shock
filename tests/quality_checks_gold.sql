/*
===============================================================================
Quality Checks: Gold Layer
===============================================================================
Script Purpose:
    Checks the Gold Layer and returns one row per check:
    check_name, bad_rows and result (PASS or FAIL).
    It covers unique keys and links between facts and dimensions.

Usage Notes:
    - Run after loading the Gold Layer.
    - All checks should return PASS. Failed checks are listed first.
===============================================================================
*/

USE hormuz_to_pump;
GO

WITH checks AS (
    SELECT 'gold.dim_date: table has rows' AS check_name,
    (
        SELECT CASE WHEN EXISTS (SELECT 1 FROM gold.dim_date) THEN 0 ELSE 1 END
    ) AS bad_rows
    UNION ALL
    SELECT 'gold.dim_date: unique key' AS check_name,
    (
        SELECT COUNT(*) FROM (
            SELECT date_key FROM gold.dim_date
            GROUP BY date_key
            HAVING COUNT(*) > 1 OR date_key IS NULL
        ) AS x
    ) AS bad_rows
    UNION ALL
    SELECT 'gold.dim_country: table has rows' AS check_name,
    (
        SELECT CASE WHEN EXISTS (SELECT 1 FROM gold.dim_country) THEN 0 ELSE 1 END
    ) AS bad_rows
    UNION ALL
    SELECT 'gold.dim_country: unique key' AS check_name,
    (
        SELECT COUNT(*) FROM (
            SELECT country_key FROM gold.dim_country
            GROUP BY country_key
            HAVING COUNT(*) > 1 OR country_key IS NULL
        ) AS x
    ) AS bad_rows
    UNION ALL
    SELECT 'gold.dim_fuel_type: table has rows' AS check_name,
    (
        SELECT CASE WHEN EXISTS (SELECT 1 FROM gold.dim_fuel_type) THEN 0 ELSE 1 END
    ) AS bad_rows
    UNION ALL
    SELECT 'gold.dim_fuel_type: unique key' AS check_name,
    (
        SELECT COUNT(*) FROM (
            SELECT fuel_type_key FROM gold.dim_fuel_type
            GROUP BY fuel_type_key
            HAVING COUNT(*) > 1 OR fuel_type_key IS NULL
        ) AS x
    ) AS bad_rows
    UNION ALL
    SELECT 'gold.dim_chokepoint: table has rows' AS check_name,
    (
        SELECT CASE WHEN EXISTS (SELECT 1 FROM gold.dim_chokepoint) THEN 0 ELSE 1 END
    ) AS bad_rows
    UNION ALL
    SELECT 'gold.dim_chokepoint: unique key' AS check_name,
    (
        SELECT COUNT(*) FROM (
            SELECT chokepoint_key FROM gold.dim_chokepoint
            GROUP BY chokepoint_key
            HAVING COUNT(*) > 1 OR chokepoint_key IS NULL
        ) AS x
    ) AS bad_rows
    UNION ALL
    SELECT 'gold.fact_pump_price: table has rows' AS check_name,
    (
        SELECT CASE WHEN EXISTS (SELECT 1 FROM gold.fact_pump_price) THEN 0 ELSE 1 END
    ) AS bad_rows
    UNION ALL
    SELECT 'gold.fact_pump_price: links to dim_date' AS check_name,
    (
        SELECT COUNT(*) FROM gold.fact_pump_price AS f
        LEFT JOIN gold.dim_date AS d ON d.date_key = f.date_key
        WHERE d.date_key IS NULL
    ) AS bad_rows
    UNION ALL
    SELECT 'gold.fact_pump_price: links to dim_country' AS check_name,
    (
        SELECT COUNT(*) FROM gold.fact_pump_price AS f
        LEFT JOIN gold.dim_country AS d ON d.country_key = f.country_key
        WHERE d.country_key IS NULL
    ) AS bad_rows
    UNION ALL
    SELECT 'gold.fact_pump_price: links to dim_fuel_type' AS check_name,
    (
        SELECT COUNT(*) FROM gold.fact_pump_price AS f
        LEFT JOIN gold.dim_fuel_type AS d ON d.fuel_type_key = f.fuel_type_key
        WHERE d.fuel_type_key IS NULL
    ) AS bad_rows
    UNION ALL
    SELECT 'gold.fact_brent_price: table has rows' AS check_name,
    (
        SELECT CASE WHEN EXISTS (SELECT 1 FROM gold.fact_brent_price) THEN 0 ELSE 1 END
    ) AS bad_rows
    UNION ALL
    SELECT 'gold.fact_brent_price: links to dim_date' AS check_name,
    (
        SELECT COUNT(*) FROM gold.fact_brent_price AS f
        LEFT JOIN gold.dim_date AS d ON d.date_key = f.date_key
        WHERE d.date_key IS NULL
    ) AS bad_rows
    UNION ALL
    SELECT 'gold.fact_chokepoint_transit: table has rows' AS check_name,
    (
        SELECT CASE WHEN EXISTS (SELECT 1 FROM gold.fact_chokepoint_transit) THEN 0 ELSE 1 END
    ) AS bad_rows
    UNION ALL
    SELECT 'gold.fact_chokepoint_transit: links to dim_date' AS check_name,
    (
        SELECT COUNT(*) FROM gold.fact_chokepoint_transit AS f
        LEFT JOIN gold.dim_date AS d ON d.date_key = f.date_key
        WHERE d.date_key IS NULL
    ) AS bad_rows
    UNION ALL
    SELECT 'gold.fact_chokepoint_transit: links to dim_chokepoint' AS check_name,
    (
        SELECT COUNT(*) FROM gold.fact_chokepoint_transit AS f
        LEFT JOIN gold.dim_chokepoint AS d ON d.chokepoint_key = f.chokepoint_key
        WHERE d.chokepoint_key IS NULL
    ) AS bad_rows
)
SELECT
    check_name,
    bad_rows,
    CASE WHEN bad_rows = 0 THEN 'PASS' ELSE 'FAIL' END AS result
FROM checks
ORDER BY result, check_name;
