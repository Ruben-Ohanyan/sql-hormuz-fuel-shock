# Naming Conventions

How schemas, tables, views, columns, procedures and functions are named in the **From Hormuz to the Pump** warehouse.

## Contents
1. [Ground rules](#ground-rules)
2. [Tables and views](#tables-and-views)
3. [Columns](#columns)
4. [Stored procedures](#stored-procedures)
5. [Functions](#functions)

---

## Ground rules

| Rule | What it means |
|---|---|
| snake_case | Lowercase words joined by underscores, such as `week_start_date` |
| English only | Every object and column has an English name |
| No reserved words | SQL keywords such as `date` or `order` are not used as names in Silver and Gold |

Bronze is the one exception for column names: it keeps them close to the source files.

---

## Tables and views

### Bronze and Silver: where the data came from

Pattern: **`<source>_<entity>`**

A name starts with the source and ends with what the data describes. A table keeps the same name in Bronze and Silver, so it is easy to follow from one layer to the next.

| Table | Source | Content |
|---|---|---|
| `portwatch_chokepoint_transits` | PortWatch | Daily ship traffic through chokepoints |
| `market_brent_prices` | Oil market | Daily Brent crude prices |
| `eu_oil_bulletin` | EU Oil Bulletin | Weekly fuel prices in Europe |

### Gold: what the data is used for

Pattern: **`<category>_<entity>`**

Gold names drop the source and use business terms. The prefix tells you the role of the object.

| Prefix | Role | Examples |
|---|---|---|
| `dim_` | Dimension: describes things | `dim_date`, `dim_country` |
| `fact_` | Fact: holds measurable events | `fact_pump_price`, `fact_brent_price` |
| `agg_` | Aggregate: summarised results | `agg_weekly_shock`, `agg_country_impact` |
| `ref_` | Reference: fixed values used by other objects | `ref_shock_dates` |

---

## Columns

| Type of column | Pattern | Example |
|---|---|---|
| Surrogate key | `<entity>_key` | `country_key` |
| Date | `<event>_date` | `price_date`, `transit_date` |
| Price | `price_<currency>_per_<unit>` | `price_eur_per_litre` |
| Count | `<entity>_count` | `tanker_count` |
| True or false flag | `is_<condition>` | `is_aggregate` |
| System column | `dwh_<name>` | `dwh_load_date` |

- **Surrogate keys** identify rows in dimension tables. Fact views use the same names to link to them.
- **System columns** are added by the warehouse, not taken from a source.
- **Silver** keeps the source column names where they are clear. Gold renames them using the patterns above.

---

## Stored procedures

Pattern: **`load_<layer>`**, stored in the schema of the layer it loads.

| Procedure | What it does |
|---|---|
| `bronze.load_bronze` | Loads the CSV files into Bronze |
| `silver.load_silver` | Cleans Bronze data and loads it into Silver |

Gold has no load procedure. Its script, `ddl_gold.sql`, creates the dimension tables and the views.

An analysis procedure follows the pattern **`get_<question>`** and lives in the Gold schema, such as `gold.get_country_report`.

---

## Functions

Pattern: **`fn_<result>`**, named after the value it returns.

| Function | What it returns |
|---|---|
| `gold.fn_extra_cost` | Extra cost of buying the same litres after the shock |
