/*
=====================================================
DDL Script: Initialize Data Warehouse
=====================================================

Script Purpose:
    -- This script creates the 'EnterpriseITOperationsDB' database and its required schemas.
    -- If the database already exists, it will be dropped and recreated.

WARNING:
    -- Running this script will permanently delete the existing database and all its database 
    -- Use this script only when a complete database reset is intentionally required.
=====================================================
*/

USE master;
GO

\-- Drop database if it already exists
IF EXISTS(SELECT 1 FROM sys.databases WHERE name = 'EnterpriseITOperationsDB')
BEGIN
	ALTER DATABASE EnterpriseITOperationsDB SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
	DROP DATABASE EnterpriseITOperationsDB;
END;
GO

--- CREATE DATABASE 'EnterpriseITOperationsDB' ---
CREATE DATABASE EnterpriseITOperationsDB;
GO

--- Switch to the newly created database ---
USE EnterpriseITOperationsDB;
GO


--- Create warehouse schemas ---
CREATE SCHEMA bronze;
GO

CREATE SCHEMA silver;
GO 

CREATE SCHEMA gold;
GO
