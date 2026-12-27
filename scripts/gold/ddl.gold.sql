/*
===============================================================================
DDL Script: Create Gold Layer
===============================================================================
Script Purpose:
    This script creates the objects in the 'gold' schema, dropping existing ones
    if they already exist. Dimensions are tables; facts and aggregates are views.
    Re-run this script after reloading Silver. The Gold layer is a star schema built from Silver:
      Dimensions : dim_date, dim_country, dim_fuel_type, dim_chokepoint
      Facts      : fact_pump_price, fact_brent_price, fact_chokepoint_transit
      Aggregates : agg_weekly_shock, agg_country_impact

Period rule (by week, Monday start):
    Baseline = weeks of 2026-01-05 to 2026-02-23
    Shock    = weeks from 2026-03-02 onwards
===============================================================================
*/

USE hormuz_to_pump;
GO

-- ============================================================================
-- Dimension: gold.dim_date  (a TABLE: one row per calendar day)
-- ============================================================================
-- Stored as a table so the calendar is built once, not on every query.
-- Re-run this script after loading newer data.
IF OBJECT_ID('gold.dim_date', 'V') IS NOT NULL
    DROP VIEW gold.dim_date;
IF OBJECT_ID('gold.dim_date', 'U') IS NOT NULL
    DROP TABLE gold.dim_date;
GO

CREATE TABLE gold.dim_date (
    date_key         INT          NOT NULL PRIMARY KEY,
    full_date        DATE         NOT NULL UNIQUE,
    week_start_date  DATE         NOT NULL,
    year_number      INT          NOT NULL,
    month_number     INT          NOT NULL,
    period           VARCHAR(20)  NOT NULL
);
GO

WITH bounds AS (
    SELECT MIN(d) AS first_date, MAX(d) AS last_date
    FROM (
        SELECT transit_date AS d FROM silver.portwatch_chokepoint_transits
        UNION ALL
        SELECT price_date FROM silver.market_brent_prices
        UNION ALL
        SELECT price_date FROM silver.eu_oil_bulletin
    ) AS all_dates
),
digits AS (
    SELECT n FROM (VALUES (0),(1),(2),(3),(4),(5),(6),(7),(8),(9)) AS v(n)
),
numbers AS (
    SELECT a.n + 10 * b.n + 100 * c.n + 1000 * d.n + 10000 * e.n AS n
    FROM digits a CROSS JOIN digits b CROSS JOIN digits c
    CROSS JOIN digits d CROSS JOIN digits e
),
calendar AS (
    SELECT CAST(DATEADD(day, numbers.n, bounds.first_date) AS DATE) AS full_date
    FROM bounds
    CROSS JOIN numbers
    WHERE numbers.n <= DATEDIFF(day, bounds.first_date, bounds.last_date)
),
weeks AS (
    SELECT
        full_date,
        CAST(DATEADD(day, -(DATEDIFF(day, '19000101', full_date) % 7), full_date) AS DATE) AS week_start_date
    FROM calendar
)
INSERT INTO gold.dim_date (date_key, full_date, week_start_date, year_number, month_number, period)
SELECT
    YEAR(full_date) * 10000 + MONTH(full_date) * 100 + DAY(full_date) AS date_key,
    full_date,
    week_start_date,
    YEAR(full_date)  AS year_number,
    MONTH(full_date) AS month_number,
    CASE
        WHEN week_start_date BETWEEN '2026-01-05' AND '2026-02-23' THEN 'Baseline'
        WHEN week_start_date >= '2026-03-02' THEN 'Shock'
        ELSE 'Before baseline'
    END AS period
FROM weeks;
GO

-- ============================================================================
-- Dimension: gold.dim_country  (a TABLE, so fact views can join to it quickly)
-- ============================================================================
IF OBJECT_ID('gold.dim_country', 'V') IS NOT NULL
    DROP VIEW gold.dim_country;
IF OBJECT_ID('gold.dim_country', 'U') IS NOT NULL
    DROP TABLE gold.dim_country;
GO

SELECT
    ROW_NUMBER() OVER (ORDER BY country) AS country_key,
    country AS country_code,
    CASE country
        WHEN 'AT' THEN 'Austria'        WHEN 'BE' THEN 'Belgium'
        WHEN 'BG' THEN 'Bulgaria'       WHEN 'CY' THEN 'Cyprus'
        WHEN 'CZ' THEN 'Czechia'        WHEN 'DE' THEN 'Germany'
        WHEN 'DK' THEN 'Denmark'        WHEN 'EE' THEN 'Estonia'
        WHEN 'ES' THEN 'Spain'          WHEN 'EU' THEN 'European Union'
        WHEN 'EUR' THEN 'Euro area'     WHEN 'FI' THEN 'Finland'
        WHEN 'FR' THEN 'France'         WHEN 'GR' THEN 'Greece'
        WHEN 'HR' THEN 'Croatia'        WHEN 'HU' THEN 'Hungary'
        WHEN 'IE' THEN 'Ireland'        WHEN 'IT' THEN 'Italy'
        WHEN 'LT' THEN 'Lithuania'      WHEN 'LU' THEN 'Luxembourg'
        WHEN 'LV' THEN 'Latvia'         WHEN 'MT' THEN 'Malta'
        WHEN 'NL' THEN 'Netherlands'    WHEN 'PL' THEN 'Poland'
        WHEN 'PT' THEN 'Portugal'       WHEN 'RO' THEN 'Romania'
        WHEN 'SE' THEN 'Sweden'         WHEN 'SI' THEN 'Slovenia'
        WHEN 'SK' THEN 'Slovakia'       WHEN 'UK' THEN 'United Kingdom'
        ELSE 'Unknown'
    END AS country_name,
    is_aggregate
INTO gold.dim_country
FROM (SELECT DISTINCT country, is_aggregate FROM silver.eu_oil_bulletin) AS c;

CREATE UNIQUE CLUSTERED INDEX ux_dim_country ON gold.dim_country (country_key);
GO

-- ============================================================================
-- Dimension: gold.dim_fuel_type  (a TABLE, so fact views can join to it quickly)
-- ============================================================================
IF OBJECT_ID('gold.dim_fuel_type', 'V') IS NOT NULL
    DROP VIEW gold.dim_fuel_type;
IF OBJECT_ID('gold.dim_fuel_type', 'U') IS NOT NULL
    DROP TABLE gold.dim_fuel_type;
GO

SELECT
    ROW_NUMBER() OVER (ORDER BY fuel_type) AS fuel_type_key,
    fuel_type AS fuel_code,
    CASE fuel_type
        WHEN 'diesel'      THEN 'Diesel'
        WHEN 'petrol_95'   THEN 'Petrol 95'
        WHEN 'heating_oil' THEN 'Heating oil'
        WHEN 'fuel_oil'    THEN 'Fuel oil'
        WHEN 'lpg'         THEN 'LPG'
        ELSE 'Unknown'
    END AS fuel_name
INTO gold.dim_fuel_type
FROM (SELECT DISTINCT fuel_type FROM silver.eu_oil_bulletin) AS f;

CREATE UNIQUE CLUSTERED INDEX ux_dim_fuel_type ON gold.dim_fuel_type (fuel_type_key);
GO

-- ============================================================================
-- Dimension: gold.dim_chokepoint  (a TABLE, so fact views can join to it quickly)
-- ============================================================================
IF OBJECT_ID('gold.dim_chokepoint', 'V') IS NOT NULL
    DROP VIEW gold.dim_chokepoint;
IF OBJECT_ID('gold.dim_chokepoint', 'U') IS NOT NULL
    DROP TABLE gold.dim_chokepoint;
GO

SELECT
    ROW_NUMBER() OVER (ORDER BY portid) AS chokepoint_key,
    portid   AS chokepoint_id,
    portname AS chokepoint_name
INTO gold.dim_chokepoint
FROM (SELECT DISTINCT portid, portname FROM silver.portwatch_chokepoint_transits) AS p;

CREATE UNIQUE CLUSTERED INDEX ux_dim_chokepoint ON gold.dim_chokepoint (chokepoint_key);
GO

-- ============================================================================
-- Fact: gold.fact_pump_price  (one row per week, country and fuel)
-- ============================================================================
IF OBJECT_ID('gold.fact_pump_price', 'V') IS NOT NULL
    DROP VIEW gold.fact_pump_price;
IF OBJECT_ID('gold.fact_pump_price', 'U') IS NOT NULL
    DROP TABLE gold.fact_pump_price;
GO

CREATE VIEW gold.fact_pump_price AS
SELECT
    d.date_key,
    s.price_date,
    s.week_start_date,
    c.country_key,
    f.fuel_type_key,
    s.price_eur_per_litre
FROM silver.eu_oil_bulletin AS s
LEFT JOIN gold.dim_date      AS d ON d.full_date    = s.price_date
LEFT JOIN gold.dim_country   AS c ON c.country_code = s.country
LEFT JOIN gold.dim_fuel_type AS f ON f.fuel_code    = s.fuel_type;
GO

-- ============================================================================
-- Fact: gold.fact_brent_price  (one row per trading day)
-- ============================================================================
IF OBJECT_ID('gold.fact_brent_price', 'V') IS NOT NULL
    DROP VIEW gold.fact_brent_price;
IF OBJECT_ID('gold.fact_brent_price', 'U') IS NOT NULL
    DROP TABLE gold.fact_brent_price;
GO

CREATE VIEW gold.fact_brent_price AS
SELECT
    d.date_key,
    s.price_date,
    s.week_start_date,
    s.price AS price_usd_per_barrel
FROM silver.market_brent_prices AS s
LEFT JOIN gold.dim_date AS d ON d.full_date = s.price_date;
GO

-- ============================================================================
-- Fact: gold.fact_chokepoint_transit  (one row per day and chokepoint)
-- ============================================================================
IF OBJECT_ID('gold.fact_chokepoint_transit', 'V') IS NOT NULL
    DROP VIEW gold.fact_chokepoint_transit;
IF OBJECT_ID('gold.fact_chokepoint_transit', 'U') IS NOT NULL
    DROP TABLE gold.fact_chokepoint_transit;
GO

CREATE VIEW gold.fact_chokepoint_transit AS
SELECT
    d.date_key,
    p.chokepoint_key,
    s.transit_date,
    s.week_start_date,
    s.n_tanker        AS tanker_count,
    s.n_total         AS total_count,
    s.capacity_tanker AS tanker_capacity
FROM silver.portwatch_chokepoint_transits AS s
LEFT JOIN gold.dim_date       AS d ON d.full_date     = s.transit_date
LEFT JOIN gold.dim_chokepoint AS p ON p.chokepoint_id = s.portid;
GO

-- ============================================================================
-- Aggregate: gold.agg_weekly_shock  (one row per week from 2019)
-- ============================================================================
IF OBJECT_ID('gold.agg_weekly_shock', 'V') IS NOT NULL
    DROP VIEW gold.agg_weekly_shock;
IF OBJECT_ID('gold.agg_weekly_shock', 'U') IS NOT NULL
    DROP TABLE gold.agg_weekly_shock;
GO

CREATE VIEW gold.agg_weekly_shock AS
WITH weeks AS (
    SELECT DISTINCT week_start_date, period
    FROM gold.dim_date
    WHERE week_start_date >= '2019-01-07'
),
hormuz AS (
    SELECT
        t.week_start_date,
        COUNT(*) AS transit_day_count,
        CAST(AVG(t.tanker_count * 1.0) AS DECIMAL(10, 2)) AS avg_daily_tanker_count
    FROM gold.fact_chokepoint_transit AS t
    JOIN gold.dim_chokepoint AS p ON p.chokepoint_key = t.chokepoint_key
    WHERE p.chokepoint_name = 'Strait of Hormuz'
    GROUP BY t.week_start_date
),
brent AS (
    SELECT
        week_start_date,
        COUNT(*) AS trading_day_count,
        CAST(AVG(price_usd_per_barrel) AS DECIMAL(10, 2)) AS avg_price_usd_per_barrel
    FROM gold.fact_brent_price
    GROUP BY week_start_date
),
pump AS (
    SELECT
        s.week_start_date,
        MAX(CASE WHEN f.fuel_code = 'petrol_95' THEN s.price_eur_per_litre END) AS eu_petrol_95_price,
        MAX(CASE WHEN f.fuel_code = 'diesel'    THEN s.price_eur_per_litre END) AS eu_diesel_price
    FROM gold.fact_pump_price AS s
    JOIN gold.dim_country   AS c ON c.country_key   = s.country_key
    JOIN gold.dim_fuel_type AS f ON f.fuel_type_key = s.fuel_type_key
    WHERE c.country_code = 'EU'
    GROUP BY s.week_start_date
)
SELECT
    w.week_start_date,
    w.period,
    h.transit_day_count,
    h.avg_daily_tanker_count AS hormuz_avg_daily_tanker_count,
    b.trading_day_count,
    b.avg_price_usd_per_barrel AS brent_avg_usd_per_barrel,
    LAG(b.avg_price_usd_per_barrel) OVER (ORDER BY w.week_start_date) AS brent_prev_week_avg_usd_per_barrel,
    p.eu_petrol_95_price AS eu_petrol_95_eur_per_litre,
    p.eu_diesel_price    AS eu_diesel_eur_per_litre
FROM weeks AS w
LEFT JOIN hormuz AS h ON h.week_start_date = w.week_start_date
LEFT JOIN brent  AS b ON b.week_start_date = w.week_start_date
LEFT JOIN pump   AS p ON p.week_start_date = w.week_start_date;
GO

-- ============================================================================
-- Aggregate: gold.agg_country_impact  (one row per country and fuel)
-- ============================================================================
IF OBJECT_ID('gold.agg_country_impact', 'V') IS NOT NULL
    DROP VIEW gold.agg_country_impact;
IF OBJECT_ID('gold.agg_country_impact', 'U') IS NOT NULL
    DROP TABLE gold.agg_country_impact;
GO

CREATE VIEW gold.agg_country_impact AS
WITH prices AS (
    SELECT s.country_key, s.fuel_type_key, s.price_date, s.price_eur_per_litre, d.period
    FROM gold.fact_pump_price AS s
    JOIN gold.dim_date AS d ON d.date_key = s.date_key
),
baseline AS (
    SELECT
        country_key, fuel_type_key,
        COUNT(*) AS baseline_week_count,
        AVG(price_eur_per_litre) AS baseline_price
    FROM prices
    WHERE period = 'Baseline'
    GROUP BY country_key, fuel_type_key
),
ranked AS (
    SELECT
        country_key, fuel_type_key, price_date, price_eur_per_litre,
        ROW_NUMBER() OVER (PARTITION BY country_key, fuel_type_key
                           ORDER BY price_eur_per_litre DESC, price_date) AS peak_rank,
        ROW_NUMBER() OVER (PARTITION BY country_key, fuel_type_key
                           ORDER BY price_date DESC) AS latest_rank
    FROM prices
    WHERE period = 'Shock'
)
SELECT
    c.country_code,
    c.country_name,
    c.is_aggregate,
    f.fuel_name,
    b.baseline_week_count,
    CAST(b.baseline_price AS DECIMAL(10, 5)) AS baseline_price_eur_per_litre,
    pk.price_eur_per_litre AS peak_price_eur_per_litre,
    pk.price_date          AS peak_date,
    lt.price_eur_per_litre AS latest_price_eur_per_litre,
    lt.price_date          AS latest_date,
    CAST((pk.price_eur_per_litre / b.baseline_price - 1) * 100 AS DECIMAL(10, 2)) AS peak_change_pct,
    CAST((lt.price_eur_per_litre / b.baseline_price - 1) * 100 AS DECIMAL(10, 2)) AS latest_change_pct
FROM baseline AS b
JOIN ranked AS pk
    ON pk.country_key = b.country_key AND pk.fuel_type_key = b.fuel_type_key AND pk.peak_rank = 1
JOIN ranked AS lt
    ON lt.country_key = b.country_key AND lt.fuel_type_key = b.fuel_type_key AND lt.latest_rank = 1
JOIN gold.dim_country   AS c ON c.country_key   = b.country_key
JOIN gold.dim_fuel_type AS f ON f.fuel_type_key = b.fuel_type_key;
GO
