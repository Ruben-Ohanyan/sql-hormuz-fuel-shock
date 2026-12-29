# Project Requirements

**From Hormuz to the Pump: Europe's 2026 Fuel Price Shock**

For a one-page summary, see [Project Requirements.pdf](Project%20Requirements.pdf).

## Part 1: Data Engineering (building the warehouse)

### Objective
Build a data warehouse in SQL Server that brings shipping, oil market and fuel price data together, so the 2026 disruption can be analysed from tanker to pump.

### Data sources

| Source | Content | Frequency |
|---|---|---|
| PortWatch | Tanker traffic through shipping chokepoints | Daily |
| Brent crude | Oil market price | Daily |
| EU Oil Bulletin | Pump prices in Europe | Weekly |

All three arrive as CSV files.

### Architecture

| Layer | Content | Object type |
|---|---|---|
| Bronze | Raw data, loaded as is | Tables |
| Silver | Cleaned and standardised data | Tables |
| Gold | Analysis-ready star schema | Dimension and reference tables, fact and aggregate views |

### Specifications
- **Data quality**: Clean, standardise and test the data before anyone analyses it.
- **Integration**: Model the three sources as one star schema, connected by date and week.
- **Scope**: Keep all available years, so 2026 can be compared with 1990 (oil only), 2008 and 2022. Each load replaces the previous one; row versions are not tracked.
- **Documentation**: Describe the data model, naming rules and data flow clearly enough for someone new to the project.

---

## Part 2: Data Analysis (analytics and reporting)

### Objective
Measure how fast and how unevenly the Hormuz disruption reached European fuel prices, and which countries recovered fastest.

### Periods

| Period | Weeks |
|---|---|
| Before the shock (baseline) | 5 January to 1 March 2026 |
| Shock | From 2 March 2026 |

### Questions

| # | Area | Question |
|---|---|---|
| 1 | Shipping | How many fewer tankers pass the Strait of Hormuz each day since the shock began? |
| 2 | Oil market | How high did the oil price go during the shock? |
| 3 | Speed | In which EU countries did diesel become 20% more expensive first? |
| 4 | Records | In which EU countries did diesel reach its highest price ever? |
| 5 | Home heating | In which EU countries did heating oil become much more expensive, and where did the price double? |
| 6 | Cost | How much extra does a 100-truck fleet pay per month in each EU country? (3,000 litres of diesel per truck) |
| 7 | Recovery | In which EU countries has the diesel price come down the most? |
| 8 | Today | How far have oil, EU fuel prices and Hormuz traffic moved from their worst point? |
| 9 | History | How does the 2026 shock compare with earlier crises for world oil and EU diesel prices? |
| 10 | Country report | What happened to fuel prices in one EU country in one year? |
| 11 | Two waves | How did oil and EU diesel prices move month by month in 2026? |
| 12 | The price gap | When oil fell back to its lowest, how much more expensive was EU diesel still? |
| 13 | Diesel and petrol | In which EU countries did diesel rise more than petrol? |

### Deliverables
Thirteen analysis queries, one function, one stored procedure and a short summary of findings.

### Limits
The data shows what happened and when. It does not prove why prices moved.
