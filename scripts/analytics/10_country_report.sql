USE hormuz_to_pump;
GO

-- ============================================================================
-- Q10. COUNTRY REPORT: What happened to fuel prices in one EU country in one year?
--     Change the country code and the year
-- ============================================================================
EXEC gold.get_country_report @country = 'DE', @year = 2026;
EXEC gold.get_country_report @country = 'DE', @year = 2022;
GO
