/*
===============================================================================
DDL Script: Create Gold Views
===============================================================================
Script Purpose:
    This script creates the objects in the 'gold' schema, dropping existing ones
    if they already exist. Dimensions, facts and aggregates are views.
    Re-run this script after reloading Silver. The Gold layer is a star schema built from Silver:
      Dimensions : dim_date, dim_country, dim_fuel_type, dim_chokepoint
      Facts      : fact_pump_price, fact_brent_price, fact_chokepoint_transit
      Aggregates : agg_weekly_shock, agg_country_impact

Period rule (by week, Monday start):
    Baseline = weeks of 2026-01-05 to 2026-02-23
    Shock    = weeks from 2026-03-02 onwards
Usage:
    - These views can be queried directly for analytics and reporting.
===============================================================================
*/

USE hormuz_to_pump;
GO

-- =============================================================================
-- Create Dimension: gold.dim_date
-- =============================================================================
IF OBJECT_ID('gold.dim_date', 'V') IS NOT NULL
    DROP VIEW gold.dim_date;
GO

CREATE VIEW gold.dim_date AS
WITH bounds AS (
    SELECT MIN(first_date) AS first_date, MAX(last_date) AS last_date
    FROM (VALUES
        ((SELECT MIN(transit_date) FROM silver.portwatch_chokepoint_transits),
         (SELECT MAX(transit_date) FROM silver.portwatch_chokepoint_transits)),
        ((SELECT MIN(price_date) FROM silver.market_brent_prices),
         (SELECT MAX(price_date) FROM silver.market_brent_prices)),
        ((SELECT MIN(price_date) FROM silver.eu_oil_bulletin),
         (SELECT MAX(price_date) FROM silver.eu_oil_bulletin))
    ) AS v (first_date, last_date)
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
SELECT
    YEAR(full_date) * 10000 + MONTH(full_date) * 100 + DAY(full_date) AS date_key,    -- Key: YYYYMMDD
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

-- =============================================================================
-- Create Dimension: gold.dim_country
-- =============================================================================
IF OBJECT_ID('gold.dim_country', 'V') IS NOT NULL
    DROP VIEW gold.dim_country;
GO

CREATE VIEW gold.dim_country AS
SELECT
    country_key,      -- Surrogate key
    country_code,
    country_name,
    CAST(is_aggregate AS BIT) AS is_aggregate    -- 1 = EU or Euro area total
FROM (VALUES
    (1, 'AT', 'Austria', 0),
    (2, 'BE', 'Belgium', 0),
    (3, 'BG', 'Bulgaria', 0),
    (4, 'CY', 'Cyprus', 0),
    (5, 'CZ', 'Czechia', 0),
    (6, 'DE', 'Germany', 0),
    (7, 'DK', 'Denmark', 0),
    (8, 'EE', 'Estonia', 0),
    (9, 'ES', 'Spain', 0),
    (10, 'EU', 'European Union', 1),
    (11, 'EUR', 'Euro area', 1),
    (12, 'FI', 'Finland', 0),
    (13, 'FR', 'France', 0),
    (14, 'GR', 'Greece', 0),
    (15, 'HR', 'Croatia', 0),
    (16, 'HU', 'Hungary', 0),
    (17, 'IE', 'Ireland', 0),
    (18, 'IT', 'Italy', 0),
    (19, 'LT', 'Lithuania', 0),
    (20, 'LU', 'Luxembourg', 0),
    (21, 'LV', 'Latvia', 0),
    (22, 'MT', 'Malta', 0),
    (23, 'NL', 'Netherlands', 0),
    (24, 'PL', 'Poland', 0),
    (25, 'PT', 'Portugal', 0),
    (26, 'RO', 'Romania', 0),
    (27, 'SE', 'Sweden', 0),
    (28, 'SI', 'Slovenia', 0),
    (29, 'SK', 'Slovakia', 0),
    (30, 'UK', 'United Kingdom', 0)
) AS c (country_key, country_code, country_name, is_aggregate);
GO

-- =============================================================================
-- Create Dimension: gold.dim_fuel_type
-- =============================================================================
IF OBJECT_ID('gold.dim_fuel_type', 'V') IS NOT NULL
    DROP VIEW gold.dim_fuel_type;
GO

CREATE VIEW gold.dim_fuel_type AS
SELECT
    fuel_type_key,    -- Surrogate key
    fuel_code,
    fuel_name
FROM (VALUES
    (1, 'diesel',      'Diesel'),
    (2, 'fuel_oil',    'Fuel oil'),
    (3, 'heating_oil', 'Heating oil'),
    (4, 'lpg',         'LPG'),
    (5, 'petrol_95',   'Petrol 95')
) AS f (fuel_type_key, fuel_code, fuel_name);
GO

-- =============================================================================
-- Create Dimension: gold.dim_chokepoint
-- =============================================================================
IF OBJECT_ID('gold.dim_chokepoint', 'V') IS NOT NULL
    DROP VIEW gold.dim_chokepoint;
GO

CREATE VIEW gold.dim_chokepoint AS
SELECT
    ROW_NUMBER() OVER (ORDER BY portid) AS chokepoint_key,    -- Surrogate key
    portid   AS chokepoint_id,
    portname AS chokepoint_name
FROM silver.portwatch_chokepoint_transits
WHERE transit_date = (SELECT MAX(transit_date)
                      FROM silver.portwatch_chokepoint_transits); -- One day lists every chokepoint
GO

-- =============================================================================
-- Create Fact Table: gold.fact_pump_price
-- =============================================================================
IF OBJECT_ID('gold.fact_pump_price', 'V') IS NOT NULL
    DROP VIEW gold.fact_pump_price;
GO

CREATE VIEW gold.fact_pump_price AS
SELECT
    YEAR(s.price_date) * 10000 + MONTH(s.price_date) * 100 + DAY(s.price_date) AS date_key,
    s.price_date,
    s.week_start_date,
    c.country_key,
    f.fuel_type_key,
    s.price_eur_per_litre
FROM silver.eu_oil_bulletin AS s
LEFT JOIN gold.dim_country   AS c ON c.country_code = s.country
LEFT JOIN gold.dim_fuel_type AS f ON f.fuel_code    = s.fuel_type;
GO

-- =============================================================================
-- Create Fact Table: gold.fact_brent_price
-- =============================================================================
IF OBJECT_ID('gold.fact_brent_price', 'V') IS NOT NULL
    DROP VIEW gold.fact_brent_price;
GO

CREATE VIEW gold.fact_brent_price AS
SELECT
    YEAR(s.price_date) * 10000 + MONTH(s.price_date) * 100 + DAY(s.price_date) AS date_key,
    s.price_date,
    s.week_start_date,
    s.price AS price_usd_per_barrel
FROM silver.market_brent_prices AS s;
GO

-- =============================================================================
-- Create Fact Table: gold.fact_chokepoint_transit
-- =============================================================================
IF OBJECT_ID('gold.fact_chokepoint_transit', 'V') IS NOT NULL
    DROP VIEW gold.fact_chokepoint_transit;
GO

CREATE VIEW gold.fact_chokepoint_transit AS
SELECT
    YEAR(s.transit_date) * 10000 + MONTH(s.transit_date) * 100 + DAY(s.transit_date) AS date_key,
    p.chokepoint_key,
    s.transit_date,
    s.week_start_date,
    s.n_tanker        AS tanker_count,
    s.n_total         AS total_count,
    s.capacity_tanker AS tanker_capacity
FROM silver.portwatch_chokepoint_transits AS s
LEFT JOIN gold.dim_chokepoint AS p ON p.chokepoint_id = s.portid;
GO

-- =============================================================================
-- Create Aggregate: gold.agg_weekly_shock
-- =============================================================================
IF OBJECT_ID('gold.agg_weekly_shock', 'V') IS NOT NULL
    DROP VIEW gold.agg_weekly_shock;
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

-- =============================================================================
-- Create Aggregate: gold.agg_country_impact
-- =============================================================================
IF OBJECT_ID('gold.agg_country_impact', 'V') IS NOT NULL
    DROP VIEW gold.agg_country_impact;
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
