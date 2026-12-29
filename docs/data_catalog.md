# Data Catalog for Gold Layer

## Overview
The Gold Layer is the business-level data representation, structured to support analysis of how the 2026 Strait of Hormuz disruption reached European fuel prices. It consists of **dimension tables**, **fact views** and **aggregate views**, built by `ddl_gold.sql`.

| Category | Stored as | Objects |
|---|---|---|
| Dimensions | Tables | `dim_date`, `dim_country`, `dim_fuel_type`, `dim_chokepoint` |
| Facts | Views | `fact_pump_price`, `fact_brent_price`, `fact_chokepoint_transit` |
| Aggregates | Views | `agg_weekly_shock`, `agg_country_impact` |

---

### 1. **gold.dim_date**
- **Object type:** Table
- **Purpose:** A calendar with one row per day, used to group data by week, month, year and period.
- **Columns:**

| Column Name | Data Type | Description |
|---|---|---|
| date_key | INT | Unique key for each day, in YYYYMMDD format (e.g., 20260302). |
| full_date | DATE | The calendar date. |
| week_start_date | DATE | Monday of the week the date falls in. |
| year_number | INT | Calendar year (e.g., 2026). |
| month_number | INT | Calendar month, 1 to 12. |
| period | VARCHAR(20) | 'Baseline' (weeks of 2026-01-05 to 2026-02-23), 'Shock' (weeks from 2026-03-02) or 'Before baseline' (all earlier weeks). |

---

### 2. **gold.dim_country**
- **Object type:** Table
- **Purpose:** Lists the countries and EU totals found in the fuel price data.
- **Columns:**

| Column Name | Data Type | Description |
|---|---|---|
| country_key | BIGINT | Surrogate key uniquely identifying each row. |
| country_code | NVARCHAR(10) | Country code (e.g., 'DE'), including 'EU' and 'EUR'. |
| country_name | VARCHAR(14) | Full name (e.g., 'Germany', 'European Union', 'Euro area'). |
| is_aggregate | BIT | 1 for the EU and Euro area totals, 0 for a single country. |

---

### 3. **gold.dim_fuel_type**
- **Object type:** Table
- **Purpose:** Lists the fuel types.
- **Columns:**

| Column Name | Data Type | Description |
|---|---|---|
| fuel_type_key | BIGINT | Surrogate key uniquely identifying each fuel type. |
| fuel_code | NVARCHAR(50) | Source code: 'diesel', 'petrol_95', 'heating_oil', 'fuel_oil' or 'lpg'. |
| fuel_name | VARCHAR(11) | Fuel name (e.g., 'Diesel', 'Petrol 95'). |

---

### 4. **gold.dim_chokepoint**
- **Object type:** Table
- **Purpose:** Lists the 28 shipping chokepoints.
- **Columns:**

| Column Name | Data Type | Description |
|---|---|---|
| chokepoint_key | BIGINT | Surrogate key uniquely identifying each chokepoint. |
| chokepoint_id | NVARCHAR(50) | Source identifier from PortWatch (e.g., 'chokepoint6'). |
| chokepoint_name | NVARCHAR(50) | Name of the chokepoint (e.g., 'Strait of Hormuz'). |

---

### 5. **gold.fact_pump_price**
- **Object type:** View
- **Purpose:** Weekly fuel prices. One row per week, country and fuel type.
- **Columns:**

| Column Name | Data Type | Description |
|---|---|---|
| date_key | INT | Links to gold.dim_date (format YYYYMMDD). |
| price_date | DATE | Date the price was recorded (a Monday). |
| week_start_date | DATE | Monday of the week the date falls in. |
| country_key | BIGINT | Surrogate key linking to gold.dim_country. |
| fuel_type_key | BIGINT | Surrogate key linking to gold.dim_fuel_type. |
| price_eur_per_litre | DECIMAL(10,5) | Fuel price in euros per litre. |

---

### 6. **gold.fact_brent_price**
- **Object type:** View
- **Purpose:** Daily Brent crude prices. One row per trading day.
- **Columns:**

| Column Name | Data Type | Description |
|---|---|---|
| date_key | INT | Links to gold.dim_date (format YYYYMMDD). |
| price_date | DATE | Trading date. |
| week_start_date | DATE | Monday of the week the date falls in. |
| price_usd_per_barrel | DECIMAL(10,2) | Brent crude price in US dollars per barrel. |

---

### 7. **gold.fact_chokepoint_transit**
- **Object type:** View
- **Purpose:** Daily ship traffic. One row per day and chokepoint.
- **Columns:**

| Column Name | Data Type | Description |
|---|---|---|
| date_key | INT | Links to gold.dim_date (format YYYYMMDD). |
| chokepoint_key | BIGINT | Surrogate key linking to gold.dim_chokepoint. |
| transit_date | DATE | Date of the transits. |
| week_start_date | DATE | Monday of the week the date falls in. |
| tanker_count | INT | Number of tankers that passed that day. |
| total_count | INT | Number of ships of all types that passed that day. |
| tanker_capacity | BIGINT | Estimated carrying capacity of those tankers, as reported by PortWatch. |

---

### 8. **gold.agg_weekly_shock**
- **Object type:** View
- **Purpose:** Puts shipping, oil and EU fuel prices side by side. One row per week from 2019-01-07.
- **Columns:**

| Column Name | Data Type | Description |
|---|---|---|
| week_start_date | DATE | Monday of the week the date falls in. |
| period | VARCHAR(20) | Same values as in gold.dim_date. |
| transit_day_count | INT | Days of Hormuz traffic data in the week. |
| hormuz_avg_daily_tanker_count | DECIMAL(10,2) | Average tankers per day through the Strait of Hormuz. |
| trading_day_count | INT | Days of Brent price data in the week. |
| brent_avg_usd_per_barrel | DECIMAL(10,2) | Average Brent price for the week. |
| brent_prev_week_avg_usd_per_barrel | DECIMAL(10,2) | Average Brent price for the previous week. |
| eu_petrol_95_eur_per_litre | DECIMAL(10,5) | EU petrol 95 price for the week. |
| eu_diesel_eur_per_litre | DECIMAL(10,5) | EU diesel price for the week. |

---

### 9. **gold.agg_country_impact**
- **Object type:** View
- **Purpose:** Summarises the price change for each country and fuel type.
- **Columns:**

| Column Name | Data Type | Description |
|---|---|---|
| country_code | NVARCHAR(10) | Country code (e.g., 'DE'), including 'EU' and 'EUR'. |
| country_name | VARCHAR(14) | Full name (e.g., 'Germany', 'European Union', 'Euro area'). |
| is_aggregate | BIT | 1 for the EU and Euro area totals, 0 for a single country. |
| fuel_name | VARCHAR(11) | Fuel name (e.g., 'Diesel', 'Petrol 95'). |
| baseline_week_count | INT | Number of baseline weeks used. |
| baseline_price_eur_per_litre | DECIMAL(10,5) | Average price during the baseline period. |
| peak_price_eur_per_litre | DECIMAL(10,5) | Highest price during the shock period. |
| peak_date | DATE | First date the peak price was reached. |
| latest_price_eur_per_litre | DECIMAL(10,5) | Most recent price in the shock period. |
| latest_date | DATE | Date of the most recent price. |
| peak_change_pct | DECIMAL(10,2) | Change from baseline to peak, in percent. |
| latest_change_pct | DECIMAL(10,2) | Change from baseline to latest price, in percent. |

---

## gold.ref_shock_dates

One row with the dates used to compare prices before and during the shock.

| Column | Type | Description |
|---|---|---|
| baseline_from | DATE | First day of the normal period (2026-01-05). |
| baseline_to | DATE | Last day of the normal period (2026-03-01). |
| shock_from | DATE | First day of the shock (2026-03-02). |

---

## Known data issues

Hungary's heating oil price is the same as its diesel price in all 43 weeks of 2026, and in almost every week since 2005. The same values are in the source file, so the loading scripts did not create them. Treat Hungary's heating oil figures as diesel prices, not as a separate heating oil market.
