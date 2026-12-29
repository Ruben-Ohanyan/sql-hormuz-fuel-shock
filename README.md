# From Hormuz to the Pump: Europe's 2026 Fuel Price Shock

**How did a shipping crisis thousands of kilometres away reach the fuel pump in Europe?**

This project uses SQL to follow the 2026 crisis from the Strait of Hormuz to Europe's fuel pumps.

![From Hormuz to the Pump: the 2026 shock in three steps](docs/hormuz_to_pump.png)

---

## Key findings

| | Finding |
|---|---|
| **Shipping** | Tanker traffic through Hormuz fell by 94%, from about 37 tankers a day to about 2. |
| **Oil** | Brent crude peaked at $138 a barrel on 7 April, double its level before the shock. |
| **Speed** | In 8 EU countries, diesel was 20% more expensive within the week starting 9 March. |
| **Records** | 24 of 27 EU countries paid their highest diesel price since at least 2005. |
| **Home heating** | Heating oil more than doubled in Lithuania, Belgium and Croatia. |
| **Cost** | A 100-truck fleet in Denmark pays about €229,000 more per month for diesel. |
| **Recovery** | Poland has recovered the most, giving back 43% of its diesel price rise. |
| **History** | EU diesel rose 42%, more than in 2008 (21%) or 2022 (34%). |
| **Two waves** | Oil jumped in spring, fell back in June and climbed again. |
| **Diesel lagged** | When oil was briefly back near $70, EU diesel was still 9% above its earlier level. Part of this may be delay. |
| **Diesel vs petrol** | Diesel rose more than petrol in 26 of 27 EU countries. |

*"Before the shock" means the average from 5 January to 1 March 2026. Tanker data runs to 20 December, oil data to 22 December and pump prices to 26 October 2026. The fleet example assumes 3,000 litres per truck per month and compares the latest price with the price before the shock.*

---

The full story behind each number is in the [findings](docs/findings.md). New to some of the terms? See the [glossary](docs/glossary.md).

## Why it matters

Fuel prices shape the cost of driving to work, heating a home and moving almost everything we buy. When supply is disrupted, not every country feels it equally. This project shows who was hit, how fast, and who is recovering.

## Background

The Strait of Hormuz is a narrow sea passage between Iran and Oman. In 2024, it carried the equivalent of [about 20% of the world's oil consumption](https://www.eia.gov/todayinenergy/detail.php?id=65504). After [Israel and the United States launched air strikes on Iran on 28 February 2026](https://commonslibrary.parliament.uk/research-briefings/cbp-10637/), Iran responded in part by closing the strait.

Europe felt it in everyday prices: in the countries that use the euro, [annual inflation reached 3.8% in September 2026](https://www.ecb.europa.eu/press/economic-bulletin/html/eb202607.en.html), mainly because energy had become more expensive.

To put 2026 in context, I compare it with three earlier shocks: the 1990 Gulf War, the 2008 oil price spike and Russia's invasion of Ukraine in 2022.

## The thirteen questions

| # | Question |
|---|---|
| 1 | How many fewer tankers pass the Strait of Hormuz each day? |
| 2 | How high did the oil price go? |
| 3 | In which EU countries did diesel become 20% more expensive first? |
| 4 | Where did diesel reach its highest price ever? |
| 5 | Where did heating oil become much more expensive, or even double? |
| 6 | How much extra does a 100-truck fleet pay per month? |
| 7 | Where has the diesel price come down the most? |
| 8 | How far have oil, fuel prices and traffic moved from their worst point? |
| 9 | How does 2026 compare with earlier crises? |
| 10 | What happened to fuel prices in one country in one year? |
| 11 | How did oil and EU diesel prices move month by month in 2026? |
| 12 | When oil fell back, how much more expensive was diesel still? |
| 13 | Where did diesel rise more than petrol? |

---

## How it works

The warehouse follows the medallion architecture in SQL Server.

![High-level architecture](docs/data_architecture.png)

| Layer | What happens there |
|---|---|
| **Bronze** | The raw CSV files are loaded as they are. |
| **Silver** | The data is cleaned, standardised and checked. |
| **Gold** | The data is modelled as a star schema: dimension tables, fact views and aggregate views. |

## Data

| Source | What it shows | Frequency | From |
|---|---|---|---|
| [IMF PortWatch](https://portwatch.imf.org) | Ship traffic through 28 chokepoints | Daily | 2019 |
| [Brent crude prices (U.S. EIA)](https://www.eia.gov/dnav/pet/hist/LeafHandler.ashx?n=pet&s=rbrte&f=d) | Oil price in US dollars | Trading days | 1987 |
| [EU Weekly Oil Bulletin](https://energy.ec.europa.eu/data-and-analysis/weekly-oil-bulletin_en) | Pump prices in euros | Weekly | 2005 |

## Documentation

- [Findings](docs/findings.md)
- [Project requirements](docs/Project%20Requirements.pdf)
- [Data flow](docs/data_flow.png) and [data integration](docs/data_integration.png)
- [Data model](docs/data_model.png) and [data layers](docs/data_layers.pdf)
- [Data catalog](docs/data_catalog.md) and [naming conventions](docs/naming_conventions.md)
- [Glossary](docs/glossary.md): plain-English explanations of the terms used here

## Repository structure

```
├── datasets/      Source CSV files
├── docs/          Requirements, diagrams, catalog and glossary
├── scripts/
│   ├── bronze/    Load the raw data
│   ├── silver/    Clean and standardise
│   ├── gold/      Build the star schema
│   └── analytics/ Answer the thirteen questions
└── tests/         Data quality checks
```

## Run it yourself

You need SQL Server and SQL Server Management Studio.

1. Run `scripts/init_database.sql`. **It drops and recreates the `hormuz_to_pump` database.**
2. In `proc_load_bronze.sql`, change the file paths to where you saved the CSV files.
3. Run the Bronze scripts, then `EXEC bronze.load_bronze;`
4. Run the Silver scripts, then `EXEC silver.load_silver;`
5. Run `ddl_gold.sql`.
6. Run the quality checks in `tests/`.
7. Run `00_setup.sql` in `scripts/analytics/`, then any question file.

## Who might find this useful

- **Fleet and logistics managers** tracking fuel costs
- **Energy and market analysts** studying how fast a shock travels
- **Policy and consumer groups** comparing the impact between countries

## Good to know

This analysis shows what happened and when. It does not prove why each price moved: taxes, exchange rates and government measures also play a part, and they are not in this data.

## Get in touch

Questions and feedback are very welcome. You can find me on [LinkedIn](https://www.linkedin.com/in/rubenohanyan).

## License

The code is available under the [MIT License](LICENSE). The datasets belong to their original publishers.

## About me

I'm Ruben Ohanyan, a data analyst who likes finding the story inside the numbers. I built this project to explore what data can tell us about a crisis we are living through.
