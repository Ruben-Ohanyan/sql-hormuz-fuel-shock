USE hormuz_to_pump;
GO

-- ============================================================================
-- Q9. HISTORY: How does the 2026 shock compare with earlier crises
--     for world oil and EU diesel prices?
-- ============================================================================
WITH events AS (
    SELECT *
    FROM (VALUES
        ('1990 Gulf War',     'Iraq invaded Kuwait',
         CAST('1990-07-01' AS DATE), CAST('1990-07-31' AS DATE),
         CAST('1990-08-02' AS DATE), CAST('1991-01-31' AS DATE)),
        ('2008 oil spike',    'Record oil price, then the global financial crisis',
         '2008-01-01', '2008-01-31', '2008-02-01', '2008-12-31'),
        ('2022 Ukraine war',  'Russia launched a full-scale invasion of Ukraine',
         '2022-01-01', '2022-01-31', '2022-02-24', '2022-12-31')
    ) AS e (event_name, what_happened, before_from, before_to, event_from, event_to)

    UNION ALL

    -- 2026 dates come from the shared table
    SELECT '2026 Hormuz shock', 'Tanker traffic through the Strait of Hormuz collapsed',
           baseline_from, baseline_to, shock_from, CAST('2026-12-31' AS DATE)
    FROM gold.ref_shock_dates
),
oil AS (
    SELECT
        e.event_name,
        AVG(CASE WHEN f.price_date <= e.before_to  THEN f.price_usd_per_barrel END) AS oil_before,
        MAX(CASE WHEN f.price_date >= e.event_from THEN f.price_usd_per_barrel END) AS oil_peak
    FROM events AS e
    JOIN gold.fact_brent_price AS f
        ON f.price_date BETWEEN e.before_from AND e.event_to
    GROUP BY e.event_name
),
diesel AS (
    SELECT
        e.event_name,
        AVG(CASE WHEN p.week_start_date <= e.before_to  THEN p.price_eur_per_litre END) AS diesel_before,
        MAX(CASE WHEN p.week_start_date >= e.event_from THEN p.price_eur_per_litre END) AS diesel_peak
    FROM events AS e
    JOIN gold.fact_pump_price AS p
        ON p.week_start_date BETWEEN e.before_from AND e.event_to
    JOIN gold.dim_country   AS c ON c.country_key   = p.country_key
    JOIN gold.dim_fuel_type AS t ON t.fuel_type_key = p.fuel_type_key
    WHERE c.country_code = 'EU' AND t.fuel_name = 'Diesel'
    GROUP BY e.event_name
)
SELECT
    e.event_name,
    e.what_happened,
    CAST(o.oil_before AS DECIMAL(10,2)) AS oil_before_usd,
    o.oil_peak AS oil_peak_usd,
    CAST(o.oil_peak - o.oil_before AS DECIMAL(10,2)) AS oil_difference_usd,
    CAST((o.oil_peak - o.oil_before) / o.oil_before * 100 AS DECIMAL(10,1)) AS oil_rise_pct,
    CAST(d.diesel_before AS DECIMAL(10,3)) AS eu_diesel_before_eur,
    d.diesel_peak AS eu_diesel_peak_eur,
    CAST(d.diesel_peak - d.diesel_before AS DECIMAL(10,3)) AS diesel_difference_eur,
    CAST((d.diesel_peak - d.diesel_before) / d.diesel_before * 100 AS DECIMAL(10,1)) AS diesel_rise_pct
FROM events AS e
JOIN oil AS o ON o.event_name = e.event_name
LEFT JOIN diesel AS d ON d.event_name = e.event_name
ORDER BY e.event_from;
GO
