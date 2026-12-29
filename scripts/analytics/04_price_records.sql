USE hormuz_to_pump;
GO

-- ============================================================================
-- Q4. THE RECORD: In which EU countries did diesel reach its highest price ever?
-- ============================================================================
-- The "before" price and the 2026 peak come from gold.agg_country_impact.
WITH earlier AS (
    SELECT
        c.country_name,
        p.week_start_date,
        p.price_eur_per_litre AS price,
        ROW_NUMBER() OVER (PARTITION BY c.country_name
                           ORDER BY p.price_eur_per_litre DESC, p.week_start_date) AS row_num
    FROM gold.fact_pump_price AS p
    JOIN gold.dim_date      AS d ON d.date_key      = p.date_key
    JOIN gold.dim_country   AS c ON c.country_key   = p.country_key
    JOIN gold.dim_fuel_type AS f ON f.fuel_type_key = p.fuel_type_key
    WHERE f.fuel_name = 'Diesel' AND d.period <> 'Shock'
)
SELECT
    a.country_name,
    CAST(a.baseline_price_eur_per_litre AS DECIMAL(10,3)) AS before_eur,
    a.peak_price_eur_per_litre AS peak_2026_eur,
    a.peak_date                AS peak_2026_date,
    CAST((a.peak_price_eur_per_litre / a.baseline_price_eur_per_litre - 1) * 100 AS DECIMAL(10,1)) AS rise_pct,
    e.price                    AS old_record_eur,
    YEAR(e.week_start_date)    AS old_record_year,
    CAST(a.peak_price_eur_per_litre - e.price AS DECIMAL(10,3)) AS difference_to_record_eur,
    CASE WHEN a.peak_price_eur_per_litre > e.price THEN 'Yes' ELSE 'No' END AS new_record
FROM gold.agg_country_impact AS a
JOIN earlier AS e
    ON e.country_name = a.country_name AND e.row_num = 1
WHERE a.fuel_name = 'Diesel' AND a.is_aggregate = 0
ORDER BY a.peak_change_pct DESC;
GO
