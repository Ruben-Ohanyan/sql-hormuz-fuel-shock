USE hormuz_to_pump;
GO

-- ============================================================================
-- Q12.  THE GAP: When oil fell back to its lowest, how much more expensive
--       was EU diesel still?
--       Same-week comparison: it does not separate a delay from a "sticky" price.
-- ============================================================================
WITH normal AS (
    SELECT
        AVG(brent_avg_usd_per_barrel) AS oil_before,
        AVG(eu_diesel_eur_per_litre)  AS diesel_before
    FROM gold.agg_weekly_shock
    WHERE period = 'Baseline'
),
oil_low AS (
    SELECT TOP (1)
        week_start_date,
        brent_avg_usd_per_barrel AS oil_low,
        eu_diesel_eur_per_litre  AS diesel_then
    FROM gold.agg_weekly_shock
    WHERE period = 'Shock'
      AND eu_diesel_eur_per_litre IS NOT NULL
    ORDER BY brent_avg_usd_per_barrel
)
SELECT
    o.week_start_date,
    CAST(n.oil_before AS DECIMAL(10,2)) AS oil_before_usd,
    o.oil_low AS oil_low_usd,
    CAST(n.diesel_before AS DECIMAL(10,3)) AS diesel_before_eur,
    o.diesel_then AS diesel_then_eur,
    CAST((o.diesel_then - n.diesel_before) / n.diesel_before * 100 AS DECIMAL(10,1)) AS diesel_still_higher_pct
FROM normal AS n
CROSS JOIN oil_low AS o;
GO
