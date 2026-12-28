USE WalmartDatabase;

IF OBJECT_ID ('silver.index_1', 'U') IS NOT NULL
	DROP TABLE silver.index_1;

CREATE TABLE silver.index_1 (
	order_date DATE,
	order_datetime DATETIME,
	cash_type NVARCHAR(100),
	card_num NVARCHAR(100),
	order_cost FLOAT,
	coffee_name NVARCHAR(100),
    dwh_create_date DATETIME DEFAULT GETDATE()
);

IF OBJECT_ID ('silver.index_2', 'U') IS NOT NULL
	DROP TABLE silver.index_2;

CREATE TABLE silver.index_2 (
	order_date DATE,
	order_datetime DATETIME,
	cash_type NVARCHAR(100),
	card_num NVARCHAR(100),
	order_cost FLOAT,
	coffee_name NVARCHAR(100),
    dwh_create_date DATETIME DEFAULT GETDATE()
);
