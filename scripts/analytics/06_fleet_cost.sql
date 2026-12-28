USE hormuz_to_pump;
GO

-- ============================================================================
-- Q6. THE COST: How much extra does a 100-truck fleet pay per month in each EU country?
--     (assumes 3,000 litres of diesel per truck per month)
-- ============================================================================
DECLARE @litres INT = 100 * 3000;

SELECT
    country_name,
    CAST(baseline_price_eur_per_litre * @litres AS DECIMAL(14,0)) AS month_cost_before_eur,
    CAST(latest_price_eur_per_litre * @litres AS DECIMAL(14,0)) AS month_cost_latest_eur,
    gold.fn_extra_cost(baseline_price_eur_per_litre,
                       latest_price_eur_per_litre, @litres) AS difference_per_month_eur
FROM gold.agg_country_impact
WHERE fuel_name = 'Diesel' AND is_aggregate = 0
ORDER BY difference_per_month_eur DESC;
GO
