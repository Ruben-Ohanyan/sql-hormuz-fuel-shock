USE hormuz_to_pump;
GO

-- ============================================================================
-- Q7. THE RECOVERY: In which EU countries has the diesel price come down the most?
--     Recovery % = price drop since the peak / total price rise * 100
-- ============================================================================
SELECT
    country_name,
    baseline_price_eur_per_litre AS before_eur,
    peak_date,
    peak_price_eur_per_litre     AS peak_eur,
    latest_price_eur_per_litre   AS latest_eur,
    CAST(peak_price_eur_per_litre - baseline_price_eur_per_litre AS DECIMAL(10,3)) AS total_rise_eur,
    CAST(peak_price_eur_per_litre - latest_price_eur_per_litre   AS DECIMAL(10,3)) AS given_back_eur,
    CAST((peak_price_eur_per_litre - latest_price_eur_per_litre)
         / NULLIF(peak_price_eur_per_litre - baseline_price_eur_per_litre, 0) * 100
         AS DECIMAL(10,1)) AS recovery_pct
FROM gold.agg_country_impact
WHERE fuel_name = 'Diesel' AND is_aggregate = 0
ORDER BY recovery_pct DESC;
GO
