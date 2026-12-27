/*
===============================================================================
Create Database and Schemas
===============================================================================
Purpose:
    Creates the 'hormuz_to_pump' database with three schemas:
    bronze, silver and gold.

WARNING:
    If 'hormuz_to_pump' already exists, this script DROPS it and all its data
    is permanently deleted. Make sure you have a backup before running it.
===============================================================================
*/

USE master;
GO

-- Drop the database if it already exists
IF DB_ID(N'hormuz_to_pump') IS NOT NULL
BEGIN
    ALTER DATABASE hormuz_to_pump SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE hormuz_to_pump;
END;
GO

-- Create the database
CREATE DATABASE hormuz_to_pump;
GO

USE hormuz_to_pump;
GO

-- Create the schemas
CREATE SCHEMA bronze;
GO

CREATE SCHEMA silver;
GO

CREATE SCHEMA gold;
GO
