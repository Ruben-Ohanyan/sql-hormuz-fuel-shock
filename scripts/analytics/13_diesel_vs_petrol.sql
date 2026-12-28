USE hormuz_to_pump;
GO

-- ============================================================================
-- Q13. THE FUEL: In which EU countries did diesel rise more than petrol?
-- ============================================================================
SELECT
    d.country_name,
    d.peak_change_pct AS diesel_rise_pct,
    p.peak_change_pct AS petrol_rise_pct,
    d.peak_change_pct - p.peak_change_pct AS difference_points
FROM gold.agg_country_impact AS d
JOIN gold.agg_country_impact AS p
    ON p.country_code = d.country_code
   AND p.fuel_name = 'Petrol 95'
WHERE d.fuel_name = 'Diesel'
  AND d.is_aggregate = 0
ORDER BY difference_points DESC;
GO
