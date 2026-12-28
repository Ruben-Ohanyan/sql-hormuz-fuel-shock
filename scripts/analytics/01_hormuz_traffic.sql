USE hormuz_to_pump;
GO

-- ============================================================================
-- Q1. THE TRIGGER: How many fewer tankers pass the Strait of Hormuz each day
--     since the shock began?
-- ============================================================================
WITH traffic AS (
    SELECT
        AVG(CASE WHEN d.period = 'Baseline' THEN f.tanker_count * 1.0 END) AS before_avg,
        AVG(CASE WHEN d.period = 'Shock'    THEN f.tanker_count * 1.0 END) AS shock_avg,
        MAX(CASE WHEN d.period = 'Shock'    THEN f.transit_date END)       AS latest_date
    FROM gold.fact_chokepoint_transit AS f
    JOIN gold.dim_chokepoint AS c ON c.chokepoint_key = f.chokepoint_key
    JOIN gold.dim_date       AS d ON d.date_key       = f.date_key
    WHERE c.chokepoint_name = 'Strait of Hormuz'
)
SELECT
    CAST(before_avg AS DECIMAL(10,1)) AS before_tankers_per_day,
    CAST(shock_avg AS DECIMAL(10,1)) AS shock_tankers_per_day,
    CAST(shock_avg - before_avg AS DECIMAL(10,1)) AS difference_per_day,
    CAST((shock_avg - before_avg) / before_avg * 100 AS DECIMAL(10,1)) AS change_pct,
    latest_date AS data_until
FROM traffic;
GO
