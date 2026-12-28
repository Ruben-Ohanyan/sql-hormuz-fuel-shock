USE hormuz_to_pump;
GO

-- ============================================================================
-- Q3. THE SPEED: In which EU countries did diesel become 20% more expensive first?
--     (no date = it never did)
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
crossed AS (
    SELECT
        *,
        ROW_NUMBER() OVER (PARTITION BY country_name ORDER BY week_start_date) AS row_num
    FROM diesel
    WHERE period = 'Shock'
      AND price >= before_price * 1.20
),
countries AS (
    SELECT DISTINCT country_name, before_price
    FROM diesel
    WHERE before_price IS NOT NULL
)
SELECT
    n.country_name,
    CAST(n.before_price AS DECIMAL(10,3)) AS before_eur,
    x.week_start_date AS date_reached,
    x.price AS price_on_that_date_eur,
    CAST(x.price - n.before_price AS DECIMAL(10,3)) AS difference_eur,
    DATEDIFF(day, '2026-03-02', x.week_start_date) / 7 AS weeks_after_shock_start
FROM countries AS n
LEFT JOIN crossed AS x
    ON x.country_name = n.country_name AND x.row_num = 1
ORDER BY CASE WHEN x.week_start_date IS NULL THEN 1 ELSE 0 END,
         x.week_start_date, n.country_name;
GO
