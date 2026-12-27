/*
===============================================================================
DDL Script: Create Silver Tables
===============================================================================
Script Purpose:
    This script creates tables in the 'silver' schema, dropping existing tables
    if they already exist.
      Run this script to re-define the DDL structure of 'silver' Tables
===============================================================================
*/

USE hormuz_to_pump;
GO

IF OBJECT_ID('silver.portwatch_chokepoint_transits', 'U') IS NOT NULL
    DROP TABLE silver.portwatch_chokepoint_transits;
GO

CREATE TABLE silver.portwatch_chokepoint_transits (
    transit_date            DATE          NOT NULL,
    week_start_date         DATE          NOT NULL,
    portid                  NVARCHAR(50)  NOT NULL,
    portname                NVARCHAR(50),
    n_container             INT,
    n_dry_bulk              INT,
    n_general_cargo         INT,
    n_roro                  INT,
    n_tanker                INT,
    n_cargo                 INT,
    n_total                 INT,
    capacity_container      BIGINT,
    capacity_dry_bulk       BIGINT,
    capacity_general_cargo  BIGINT,
    capacity_roro           BIGINT,
    capacity_tanker         BIGINT,
    capacity_cargo          BIGINT,
    capacity                BIGINT,
    dwh_load_date           DATETIME2     DEFAULT GETDATE(),
    PRIMARY KEY (transit_date, portid)
);
GO

IF OBJECT_ID('silver.market_brent_prices', 'U') IS NOT NULL
    DROP TABLE silver.market_brent_prices;
GO

CREATE TABLE silver.market_brent_prices (
    price_date       DATE          NOT NULL,
    week_start_date  DATE          NOT NULL,
    price            DECIMAL(10, 2),
    dwh_load_date    DATETIME2     DEFAULT GETDATE(),
    PRIMARY KEY (price_date)
);
GO

IF OBJECT_ID('silver.eu_oil_bulletin', 'U') IS NOT NULL
    DROP TABLE silver.eu_oil_bulletin;
GO

CREATE TABLE silver.eu_oil_bulletin (
    price_date           DATE          NOT NULL,
    week_start_date      DATE          NOT NULL,
    country              NVARCHAR(10)  NOT NULL,
    is_aggregate         BIT           NOT NULL,
    fuel_type            NVARCHAR(50)  NOT NULL,
    price_eur_per_litre  DECIMAL(10, 5),
    dwh_load_date        DATETIME2     DEFAULT GETDATE(),
    PRIMARY KEY (price_date, country, fuel_type)
);
GO
