USE hormuz_to_pump;
GO

-- ============================================================================
-- Q3. THE SPEED: In which EU countries did diesel become 20% more expensive first?
--     (no date = it never did)
-- ============================================================================
-- The "before" price comes from gold.agg_country_impact.
WITH countries AS (
    SELECT country_name, baseline_price_eur_per_litre AS before_price
    FROM gold.agg_country_impact
    WHERE fuel_name = 'Diesel' AND is_aggregate = 0
),
crossed AS (
    SELECT
        n.country_name,
        p.week_start_date,
        p.price_eur_per_litre AS price,
        ROW_NUMBER() OVER (PARTITION BY n.country_name ORDER BY p.week_start_date) AS row_num
    FROM gold.fact_pump_price AS p
    JOIN gold.dim_date      AS d ON d.date_key      = p.date_key
    JOIN gold.dim_country   AS c ON c.country_key   = p.country_key
    JOIN gold.dim_fuel_type AS f ON f.fuel_type_key = p.fuel_type_key
    JOIN countries          AS n ON n.country_name  = c.country_name
    WHERE f.fuel_name = 'Diesel'
      AND d.period = 'Shock'
      AND p.price_eur_per_litre >= n.before_price * 1.20
)
SELECT
    n.country_name,
    CAST(n.before_price AS DECIMAL(10,3)) AS before_eur,
    x.week_start_date AS date_reached,
    x.price AS price_on_that_date_eur,
    CAST(x.price - n.before_price AS DECIMAL(10,3)) AS difference_eur,
    DATEDIFF(day, (SELECT shock_from FROM gold.ref_shock_dates), x.week_start_date) / 7 AS weeks_after_shock_start
FROM countries AS n
LEFT JOIN crossed AS x
    ON x.country_name = n.country_name AND x.row_num = 1
ORDER BY CASE WHEN x.week_start_date IS NULL THEN 1 ELSE 0 END,
         x.week_start_date, n.country_name;
GO
