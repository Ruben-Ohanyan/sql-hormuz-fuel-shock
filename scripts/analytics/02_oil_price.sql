USE hormuz_to_pump;
GO

-- ============================================================================
-- Q2. THE OIL MARKET: How high did the oil price go during the shock?
-- ============================================================================
WITH normal AS (
    SELECT AVG(f.price_usd_per_barrel) AS before_usd
    FROM gold.fact_brent_price AS f
    JOIN gold.dim_date AS d ON d.date_key = f.date_key
    WHERE d.period = 'Baseline'
),
peak AS (
    SELECT TOP (1) f.price_date, f.price_usd_per_barrel AS peak_usd
    FROM gold.fact_brent_price AS f
    JOIN gold.dim_date AS d ON d.date_key = f.date_key
    WHERE d.period = 'Shock'
    ORDER BY f.price_usd_per_barrel DESC, f.price_date
)
SELECT
    CAST(n.before_usd AS DECIMAL(10,2)) AS before_usd,
    p.peak_usd,
    p.price_date AS peak_date,
    CAST(p.peak_usd - n.before_usd AS DECIMAL(10,2)) AS difference_usd,
    CAST((p.peak_usd - n.before_usd) / n.before_usd * 100 AS DECIMAL(10,1)) AS rise_pct
FROM normal AS n
CROSS JOIN peak AS p;
GO
