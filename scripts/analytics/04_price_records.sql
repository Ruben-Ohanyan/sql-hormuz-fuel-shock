USE hormuz_to_pump;
GO

-- ============================================================================
-- Q4. THE RECORD: In which EU countries did diesel reach its highest price ever?
-- ============================================================================
WITH diesel AS (
    SELECT
        c.country_name,
        p.week_start_date,
        d.period,
        p.price_eur_per_litre AS price,
        AVG(CASE WHEN d.period = 'Baseline' THEN p.price_eur_per_litre END)
            OVER (PARTITION BY c.country_name) AS before_price
    FROM gold.fact_pump_price AS p
    JOIN gold.dim_date      AS d ON d.date_key      = p.date_key
    JOIN gold.dim_country   AS c ON c.country_key   = p.country_key
    JOIN gold.dim_fuel_type AS f ON f.fuel_type_key = p.fuel_type_key
    WHERE f.fuel_name = 'Diesel' AND c.is_aggregate = 0
),
split AS (
    SELECT
        *,
        CASE WHEN period = 'Shock' THEN 'Shock' ELSE 'Earlier' END AS era
    FROM diesel
),
highs AS (
    SELECT
        *,
        ROW_NUMBER() OVER (PARTITION BY country_name, era
                           ORDER BY price DESC, week_start_date) AS row_num
    FROM split
)
SELECT
    s.country_name,
    CAST(s.before_price AS DECIMAL(10,3)) AS before_eur,
    s.price           AS peak_2026_eur,
    s.week_start_date AS peak_2026_date,
    CAST((s.price - s.before_price) / s.before_price * 100 AS DECIMAL(10,1)) AS rise_pct,
    e.price           AS old_record_eur,
    YEAR(e.week_start_date) AS old_record_year,
    CAST(s.price - e.price AS DECIMAL(10,3)) AS difference_to_record_eur,
    CASE WHEN s.price > e.price THEN 'Yes' ELSE 'No' END AS new_record
FROM highs AS s
JOIN highs AS e
    ON e.country_name = s.country_name AND e.era = 'Earlier' AND e.row_num = 1
WHERE s.era = 'Shock' AND s.row_num = 1
ORDER BY rise_pct DESC;
GO
