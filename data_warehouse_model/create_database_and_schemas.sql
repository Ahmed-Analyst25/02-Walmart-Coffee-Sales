
-- Step 01 : Build Database & Schemas

USE master;

GO
IF EXISTS(SELECT 1 FROM sys.databases WHERE name = 'WalmartDatabase')
BEGIN
	ALTER DATABASE WalmartDatabase SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
	DROP DATABASE WalmartDatabase;
END;

GO
CREATE DATABASE WalmartDatabase;

Go
USE WalmartDatabase;

GO
CREATE SCHEMA bronze;

GO
CREATE SCHEMA silver;

Go
CREATE SCHEMA gold;
