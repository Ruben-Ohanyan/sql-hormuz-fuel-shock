USE hormuz_to_pump;
GO

-- ============================================================================
-- Q11. THE TWO WAVES: How did oil and EU diesel prices move month by month in 2026?
-- ============================================================================
SELECT
    MONTH(week_start_date) AS month_number,
    CAST(AVG(brent_avg_usd_per_barrel) AS DECIMAL(10,2)) AS oil_usd,
    CAST(AVG(eu_diesel_eur_per_litre) AS DECIMAL(10,3))  AS eu_diesel_eur
FROM gold.agg_weekly_shock
WHERE week_start_date >= (SELECT baseline_from FROM gold.ref_shock_dates)
GROUP BY MONTH(week_start_date)
ORDER BY month_number;
GO
