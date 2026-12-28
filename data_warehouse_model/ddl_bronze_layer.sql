USE WalmartDatabase;

-- Step 02 : DDL for bronze layer

IF OBJECT_ID ('bronze.index_1', 'U') IS NOT NULL
	DROP TABLE bronze.index_1;
CREATE TABLE bronze.index_1 (
	order_date DATE,
	order_datetime DATETIME,
	cash_type NVARCHAR(100),
	card_num NVARCHAR(100),
	order_cost FLOAT,
	coffee_name NVARCHAR(100)
);

IF OBJECT_ID ('bronze.index_2', 'U') IS NOT NULL
	DROP TABLE bronze.index_2;
CREATE TABLE bronze.index_2 (
	order_date DATE,
	order_datetime DATETIME,
	cash_type NVARCHAR(100),
	card_num NVARCHAR(100),
	order_cost FLOAT,
	coffee_name NVARCHAR(100)
);


