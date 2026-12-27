# From Hormuz to the Pump: Europe's 2026 Fuel Price Shock

A SQL Server data warehouse and analytics project on how the 2026 Strait of Hormuz disruption reached European fuel prices.

> **Status:** 🚧 In progress. Findings and visuals will be added as the project develops.

---

## The question

How did the collapse in Strait of Hormuz tanker traffic show up in oil prices, and then in what European drivers paid at the pump?

---

## Data architecture

The warehouse follows the medallion architecture:

```
CSV files  →  Bronze  →  Silver  →  Gold  →  Power BI / SQL analysis
```

| Layer | Object type | Purpose |
| --- | --- | --- |
| **Bronze** | Tables | Raw data, loaded as is from the CSV files |
| **Silver** | Tables | Cleaned and standardised data |
| **Gold** | Views | Star schema and aggregate views for reporting |

---

## Datasets

| File | Content | Frequency | Coverage |
| --- | --- | --- | --- |
| `Daily_Chokepoints_Data.csv` | Vessel traffic at 28 maritime chokepoints | Daily | 2019 to 2026 |
| `brent_daily.csv` | Brent crude price | Trading days | 1987 to 2026 |
| `eu_oil_bulletin.csv` | European fuel pump prices | Weekly | 2005 to 2026 |

---

## Project scope

### Data engineering

- Load the three CSV files into SQL Server
- Clean and standardise the data
- Integrate the sources into a star schema
- Test data quality
- Document the data model and data catalog

### Data analysis

- **Shipping disruption:** how far did Hormuz tanker traffic fall, and has it recovered?
- **Oil market:** how much and how fast did Brent rise?
- **Pump prices:** which countries and fuels rose most?
- **Transmission:** how long did Brent moves take to reach the pump?
- **History:** how does 2026 compare with the 2008 and 2022 price spikes?

---

## Key findings

_To be added after the analysis._

---

## Repository structure

```
hormuz-to-pump/
├── datasets/           # Source CSV files
├── docs/               # Requirements, diagrams and data catalog
├── scripts/
│   ├── bronze/         # Load raw data
│   ├── silver/         # Clean and transform
│   ├── gold/           # Build the analytical model
│   └── analytics/      # Analysis queries
├── tests/              # Data quality checks
└── README.md
```

---

## Tools

- SQL Server and SQL Server Management Studio
- Power BI
- Git and GitHub

---

## Limitations

Timing and correlation do not prove cause. Pump prices also reflect taxes, exchange rates and government measures, which these datasets do not include.

---

## About me

Hi, I'm **Ruben**. I'm building this project to practise data warehousing and analytics with SQL.
