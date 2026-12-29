/*
===============================================================================
Quality Checks: Silver Layer
===============================================================================
Script Purpose:
    Checks the Silver Layer and returns one row per check:
    check_name, bad_rows and result (PASS or FAIL).
    It covers keys, spaces, standard values, dates and numbers.

Usage Notes:
    - Run after loading the Silver Layer.
    - All checks should return PASS. Failed checks are listed first.
===============================================================================
*/

USE hormuz_to_pump;
GO

WITH checks AS (
    SELECT 'silver.portwatch_chokepoint_transits: table has rows' AS check_name,
    (
        SELECT CASE WHEN EXISTS (SELECT 1 FROM silver.portwatch_chokepoint_transits) THEN 0 ELSE 1 END
    ) AS bad_rows
    UNION ALL
    SELECT 'silver.portwatch_chokepoint_transits: unique key' AS check_name,
    (
        SELECT COUNT(*) FROM (
            SELECT transit_date, portid FROM silver.portwatch_chokepoint_transits
            GROUP BY transit_date, portid
            HAVING COUNT(*) > 1 OR transit_date IS NULL OR portid IS NULL
        ) AS x
    ) AS bad_rows
    UNION ALL
    SELECT 'silver.portwatch_chokepoint_transits: no extra spaces' AS check_name,
    (
        SELECT COUNT(*) FROM silver.portwatch_chokepoint_transits
        WHERE DATALENGTH(portid) != DATALENGTH(TRIM(portid))
           OR DATALENGTH(portname) != DATALENGTH(TRIM(portname))
    ) AS bad_rows
    UNION ALL
    SELECT 'silver.portwatch_chokepoint_transits: 28 chokepoints' AS check_name,
    (
        SELECT CASE WHEN COUNT(DISTINCT portid) = 28 THEN 0 ELSE 1 END
        FROM silver.portwatch_chokepoint_transits
    ) AS bad_rows
    UNION ALL
    SELECT 'silver.portwatch_chokepoint_transits: one name per ID' AS check_name,
    (
        SELECT COUNT(*) FROM (
            SELECT portid FROM silver.portwatch_chokepoint_transits
            GROUP BY portid
            HAVING COUNT(DISTINCT portname) > 1
        ) AS x
    ) AS bad_rows
    UNION ALL
    SELECT 'silver.portwatch_chokepoint_transits: dates in range' AS check_name,
    (
        SELECT COUNT(*) FROM silver.portwatch_chokepoint_transits
        WHERE transit_date < '2019-01-01' OR transit_date > CAST(GETDATE() AS DATE)
    ) AS bad_rows
    UNION ALL
    SELECT 'silver.portwatch_chokepoint_transits: week_start_date is correct' AS check_name,
    (
        SELECT COUNT(*) FROM silver.portwatch_chokepoint_transits
        WHERE week_start_date IS NULL
           OR DATEDIFF(day, '19000101', week_start_date) % 7 != 0
           OR DATEDIFF(day, week_start_date, transit_date) NOT BETWEEN 0 AND 6
    ) AS bad_rows
    UNION ALL
    SELECT 'silver.portwatch_chokepoint_transits: no missing or negative values' AS check_name,
    (
        SELECT COUNT(*) FROM silver.portwatch_chokepoint_transits
        WHERE n_tanker IS NULL OR n_tanker < 0
           OR n_total IS NULL OR n_total < 0
           OR capacity_tanker IS NULL OR capacity_tanker < 0
    ) AS bad_rows
    UNION ALL
    SELECT 'silver.portwatch_chokepoint_transits: vessel totals add up' AS check_name,
    (
        SELECT COUNT(*) FROM silver.portwatch_chokepoint_transits
        WHERE n_cargo != n_container + n_dry_bulk + n_general_cargo + n_roro
           OR n_total != n_cargo + n_tanker
    ) AS bad_rows
    UNION ALL
    SELECT 'silver.market_brent_prices: table has rows' AS check_name,
    (
        SELECT CASE WHEN EXISTS (SELECT 1 FROM silver.market_brent_prices) THEN 0 ELSE 1 END
    ) AS bad_rows
    UNION ALL
    SELECT 'silver.market_brent_prices: unique key' AS check_name,
    (
        SELECT COUNT(*) FROM (
            SELECT price_date FROM silver.market_brent_prices
            GROUP BY price_date
            HAVING COUNT(*) > 1 OR price_date IS NULL
        ) AS x
    ) AS bad_rows
    UNION ALL
    SELECT 'silver.market_brent_prices: dates in range' AS check_name,
    (
        SELECT COUNT(*) FROM silver.market_brent_prices
        WHERE price_date < '1987-05-20' OR price_date > CAST(GETDATE() AS DATE)
    ) AS bad_rows
    UNION ALL
    SELECT 'silver.market_brent_prices: week_start_date is correct' AS check_name,
    (
        SELECT COUNT(*) FROM silver.market_brent_prices
        WHERE week_start_date IS NULL
           OR DATEDIFF(day, '19000101', week_start_date) % 7 != 0
           OR DATEDIFF(day, week_start_date, price_date) NOT BETWEEN 0 AND 6
    ) AS bad_rows
    UNION ALL
    SELECT 'silver.market_brent_prices: valid prices' AS check_name,
    (
        SELECT COUNT(*) FROM silver.market_brent_prices
        WHERE price IS NULL OR price <= 0
    ) AS bad_rows
    UNION ALL
    SELECT 'silver.eu_oil_bulletin: table has rows' AS check_name,
    (
        SELECT CASE WHEN EXISTS (SELECT 1 FROM silver.eu_oil_bulletin) THEN 0 ELSE 1 END
    ) AS bad_rows
    UNION ALL
    SELECT 'silver.eu_oil_bulletin: unique key' AS check_name,
    (
        SELECT COUNT(*) FROM (
            SELECT price_date, country, fuel_type FROM silver.eu_oil_bulletin
            GROUP BY price_date, country, fuel_type
            HAVING COUNT(*) > 1 OR price_date IS NULL OR country IS NULL OR fuel_type IS NULL
        ) AS x
    ) AS bad_rows
    UNION ALL
    SELECT 'silver.eu_oil_bulletin: no extra spaces' AS check_name,
    (
        SELECT COUNT(*) FROM silver.eu_oil_bulletin
        WHERE DATALENGTH(country) != DATALENGTH(TRIM(country))
           OR DATALENGTH(fuel_type) != DATALENGTH(TRIM(fuel_type))
    ) AS bad_rows
    UNION ALL
    SELECT 'silver.eu_oil_bulletin: 30 country codes' AS check_name,
    (
        SELECT CASE WHEN COUNT(DISTINCT country) = 30 THEN 0 ELSE 1 END
        FROM silver.eu_oil_bulletin
    ) AS bad_rows
    UNION ALL
    SELECT 'silver.eu_oil_bulletin: only EU and EUR are totals' AS check_name,
    (
        SELECT COUNT(*) FROM silver.eu_oil_bulletin
        WHERE is_aggregate != CASE WHEN country IN ('EU', 'EUR') THEN 1 ELSE 0 END
    ) AS bad_rows
    UNION ALL
    SELECT 'silver.eu_oil_bulletin: known fuel types' AS check_name,
    (
        SELECT COUNT(*) FROM silver.eu_oil_bulletin
        WHERE fuel_type NOT IN ('diesel', 'fuel_oil', 'heating_oil', 'lpg', 'petrol_95')
    ) AS bad_rows
    UNION ALL
    SELECT 'silver.eu_oil_bulletin: dates in range' AS check_name,
    (
        SELECT COUNT(*) FROM silver.eu_oil_bulletin
        WHERE price_date < '2005-01-03' OR price_date > CAST(GETDATE() AS DATE)
    ) AS bad_rows
    UNION ALL
    SELECT 'silver.eu_oil_bulletin: week_start_date is correct' AS check_name,
    (
        SELECT COUNT(*) FROM silver.eu_oil_bulletin
        WHERE week_start_date IS NULL
           OR DATEDIFF(day, '19000101', week_start_date) % 7 != 0
           OR DATEDIFF(day, week_start_date, price_date) NOT BETWEEN 0 AND 6
    ) AS bad_rows
    UNION ALL
    SELECT 'silver.eu_oil_bulletin: valid prices' AS check_name,
    (
        SELECT COUNT(*) FROM silver.eu_oil_bulletin
        WHERE price_eur_per_litre IS NULL OR price_eur_per_litre <= 0
    ) AS bad_rows
)
SELECT
    check_name,
    bad_rows,
    CASE WHEN bad_rows = 0 THEN 'PASS' ELSE 'FAIL' END AS result
FROM checks
ORDER BY result, check_name;
