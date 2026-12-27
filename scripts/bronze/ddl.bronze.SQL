/*
===============================================================================
DDL Script: Create Bronze Tables
===============================================================================
Script Purpose:
    This script creates tables in the 'bronze' schema, dropping existing tables
    if they already exist.
      Run this script to re-define the DDL structure of 'bronze' Tables
===============================================================================
*/

USE hormuz_to_pump;
GO

IF OBJECT_ID('bronze.portwatch_chokepoint_transits', 'U') IS NOT NULL
    DROP TABLE bronze.portwatch_chokepoint_transits;
GO

CREATE TABLE bronze.portwatch_chokepoint_transits (
    transit_date            NVARCHAR(50),
    year                    INT,
    month                   INT,
    day                     INT,
    portid                  NVARCHAR(50),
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
    ObjectId                INT
);
GO

IF OBJECT_ID('bronze.market_brent_prices', 'U') IS NOT NULL
    DROP TABLE bronze.market_brent_prices;
GO

CREATE TABLE bronze.market_brent_prices (
    price_date  NVARCHAR(50),
    price       DECIMAL(10, 2)
);
GO

IF OBJECT_ID('bronze.eu_oil_bulletin', 'U') IS NOT NULL
    DROP TABLE bronze.eu_oil_bulletin;
GO

CREATE TABLE bronze.eu_oil_bulletin (
    price_date           NVARCHAR(50),
    country              NVARCHAR(50),
    fuel_type            NVARCHAR(50),
    price_eur_per_litre  FLOAT
);
GO
