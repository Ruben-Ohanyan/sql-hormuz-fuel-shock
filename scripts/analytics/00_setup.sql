/*
Run this file once, before the question files.
It creates gold.fn_extra_cost and gold.get_country_report.
*/

USE hormuz_to_pump;
GO

-- ============================================================================
-- SETUP 1: Function - extra cost of buying the same litres after the shock
-- ============================================================================
CREATE OR ALTER FUNCTION gold.fn_extra_cost
    (@price_before DECIMAL(10,5), @price_now DECIMAL(10,5), @litres INT)
RETURNS DECIMAL(14,2)
AS
BEGIN
    RETURN (@price_now - @price_before) * @litres;
END;
GO

-- ============================================================================
-- SETUP 2: Stored procedure - one country's fuel report for any year
-- Every fuel: January average, highest, lowest and last price of the year
-- ============================================================================
CREATE OR ALTER PROCEDURE gold.get_country_report
    @country NVARCHAR(10), @year INT = 2026
AS
BEGIN
    WITH prices AS (
        SELECT
            c.country_name,
            f.fuel_name,
            d.month_number,
            p.week_start_date,
            p.price_eur_per_litre AS price,
            ROW_NUMBER() OVER (PARTITION BY f.fuel_name
                               ORDER BY p.price_eur_per_litre DESC, p.week_start_date) AS high_row,
            ROW_NUMBER() OVER (PARTITION BY f.fuel_name
                               ORDER BY p.week_start_date DESC) AS last_row
        FROM gold.fact_pump_price AS p
        JOIN gold.dim_date      AS d ON d.date_key      = p.date_key
        JOIN gold.dim_country   AS c ON c.country_key   = p.country_key
        JOIN gold.dim_fuel_type AS f ON f.fuel_type_key = p.fuel_type_key
        WHERE c.country_code = @country AND d.year_number = @year
    ),
    summary AS (
        SELECT
            country_name,
            fuel_name,
            AVG(CASE WHEN month_number = 1 THEN price END)        AS january_eur,
            MAX(CASE WHEN high_row = 1 THEN price END)            AS highest_eur,
            MAX(CASE WHEN high_row = 1 THEN week_start_date END)  AS highest_date,
            MIN(price)                                            AS lowest_eur,
            MAX(CASE WHEN last_row = 1 THEN price END)            AS last_eur,
            MAX(week_start_date)                                  AS last_date
        FROM prices
        GROUP BY country_name, fuel_name
    )
    SELECT
        country_name,
        @year AS report_year,
        fuel_name,
        CAST(january_eur AS DECIMAL(10,3)) AS january_avg_eur,
        highest_eur,
        highest_date,
        CAST(highest_eur - january_eur AS DECIMAL(10,3)) AS highest_minus_january_eur,
        lowest_eur,
        last_eur,
        last_date,
        CAST(last_eur - january_eur AS DECIMAL(10,3)) AS last_minus_january_eur,
        CAST((last_eur - january_eur) / january_eur * 100 AS DECIMAL(10,1)) AS change_pct,
        gold.fn_extra_cost(january_eur, last_eur, 50) AS difference_per_50_litres_eur
    FROM summary
    ORDER BY fuel_name;
END;
GO
