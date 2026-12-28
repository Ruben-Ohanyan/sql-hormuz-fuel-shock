USE hormuz_to_pump;
GO

-- ============================================================================
-- Q5. HOME HEATING: In which EU countries did heating oil become much more expensive,
--     and where did the price double?
-- ============================================================================
SELECT
    country_name,
    baseline_price_eur_per_litre AS before_eur,
    peak_price_eur_per_litre     AS peak_eur,
    peak_date,
    CAST(peak_price_eur_per_litre - baseline_price_eur_per_litre
         AS DECIMAL(10,3))       AS difference_eur,
    peak_change_pct,
    latest_price_eur_per_litre   AS latest_eur,
    CASE WHEN peak_change_pct >= 100 THEN 'Yes' ELSE 'No' END AS price_doubled
FROM gold.agg_country_impact
WHERE fuel_name = 'Heating oil' AND is_aggregate = 0
ORDER BY peak_change_pct DESC;
GO
