USE hormuz_to_pump;
GO

-- ============================================================================
-- Q8. TODAY: How far have oil, EU fuel prices and Hormuz traffic moved
--     from their worst point?
-- ============================================================================
WITH traffic AS (
    SELECT f.week_start_date AS price_date, AVG(f.tanker_count * 1.0) AS value
    FROM gold.fact_chokepoint_transit AS f
    JOIN gold.dim_chokepoint AS c ON c.chokepoint_key = f.chokepoint_key
    JOIN gold.dim_date       AS d ON d.date_key       = f.date_key
    WHERE c.chokepoint_name = 'Strait of Hormuz' AND d.period IN ('Baseline', 'Shock')
    GROUP BY f.week_start_date
),
all_data AS (
    SELECT 'Hormuz tankers per day (weekly)' AS measure, price_date, value
    FROM traffic
    UNION ALL
    SELECT 'Brent oil, USD per barrel', f.price_date, f.price_usd_per_barrel
    FROM gold.fact_brent_price AS f
    JOIN gold.dim_date AS d ON d.date_key = f.date_key
    WHERE d.period IN ('Baseline', 'Shock')
    UNION ALL
    SELECT CONCAT('EU ', f.fuel_name, ', EUR per litre'), p.week_start_date, p.price_eur_per_litre
    FROM gold.fact_pump_price AS p
    JOIN gold.dim_date      AS d ON d.date_key      = p.date_key
    JOIN gold.dim_country   AS c ON c.country_key   = p.country_key
    JOIN gold.dim_fuel_type AS f ON f.fuel_type_key = p.fuel_type_key
    WHERE c.country_code = 'EU' AND f.fuel_name IN ('Diesel', 'Petrol 95')
      AND d.period IN ('Baseline', 'Shock')
),
ranked AS (
    SELECT
        *,
        ROW_NUMBER() OVER (PARTITION BY measure ORDER BY price_date DESC) AS latest_row,
        -- worst = fewest tankers, or highest price
        ROW_NUMBER() OVER (PARTITION BY measure
                           ORDER BY CASE WHEN measure LIKE 'Hormuz%' THEN value ELSE -value END,
                                    price_date) AS worst_row
    FROM all_data
)
SELECT
    l.measure,
    CAST(w.value AS DECIMAL(10,3)) AS worst_value,
    w.price_date AS worst_date,
    CAST(l.value AS DECIMAL(10,3)) AS latest_value,
    l.price_date AS latest_date,
    CAST(l.value - w.value AS DECIMAL(10,3)) AS difference_since_worst,
    CAST((l.value - w.value) / NULLIF(w.value, 0) * 100 AS DECIMAL(10,1)) AS change_pct
FROM ranked AS l
JOIN ranked AS w ON w.measure = l.measure AND w.worst_row = 1
WHERE l.latest_row = 1
ORDER BY l.measure;
GO
