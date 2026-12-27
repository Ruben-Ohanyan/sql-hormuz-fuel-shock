# Project Requirements

**From Hormuz to the Pump: Europe's 2026 Fuel Price Shock**

For a one-page summary, see [Project Requirements.pdf](Project%20Requirements.pdf).

## Part 1: Data Engineering (building the warehouse)

### Objective
Build a data warehouse in SQL Server that brings shipping, oil market and fuel price data together, so the 2026 disruption can be analysed from tanker to pump.

### Specifications
- **Data sources**: Load three CSV files: daily tanker traffic (PortWatch), daily Brent crude prices and weekly EU pump prices (Oil Bulletin).
- **Data quality**: Clean, standardise and test the data before anyone analyses it.
- **Integration**: Model the three sources as one star schema, connected by date and week.
- **History**: Keep all available years, so 2026 can be compared with the 2008 and 2022 price spikes. Each load replaces the previous one; row versions are not tracked.
- **Documentation**: Describe the data model, naming rules and data flow clearly enough for someone new to the project.

---

## Part 2: Data Analysis (analytics and reporting)

### Objective
Use SQL to measure how fast and how unevenly the disruption reached European fuel prices, by answering these questions:

- **Shipping disruption**: How far did tanker traffic through the Strait of Hormuz fall?
- **Oil market**: How did Brent crude react, and how quickly?
- **Pump prices**: How much did petrol and diesel rise, and which countries were hit hardest?
- **Transmission**: How long did the shock take to reach drivers?
- **Recovery and history**: Which countries recovered fastest, and how does 2026 compare with earlier spikes?

The answers show where and when the shock was felt, which helps compare how exposed each country was.
