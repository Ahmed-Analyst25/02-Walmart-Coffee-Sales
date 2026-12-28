USE WalmartDatabase;

GO
CREATE OR ALTER PROCEDURE silver.load_silver AS
BEGIN

    PRINT '>> Truncating Table : silver.index_1';

    TRUNCATE TABLE silver.index_1;
    INSERT INTO silver.index_1 (
        order_date,
        order_datetime,
        cash_type,
        card_num,
        order_cost,
        coffee_name
    )

    SELECT
        order_date,
        order_datetime,
        TRIM(cash_type),
        CASE 
            WHEN card_num IS NULL THEN 'Not Provided'
            ELSE TRIM(card_num)
        END AS card_num,
        order_cost,
        TRIM(coffee_name)

    FROM (
        SELECT *,
            ROW_NUMBER() OVER (
                PARTITION BY order_datetime
                ORDER BY order_datetime DESC
            ) AS flag_last

        FROM bronze.index_1

        WHERE order_datetime IS NOT NULL
          AND order_datetime <= GETDATE()

    ) t

    WHERE flag_last = 1;


    PRINT '>> Truncating Table : silver.index_2';

    TRUNCATE TABLE silver.index_2;
    INSERT INTO silver.index_2 (
        order_date,
        order_datetime,
        cash_type,
        card_num,
        order_cost,
        coffee_name
    )

    SELECT
        order_date,
        order_datetime,
        TRIM(cash_type),
        CASE 
            WHEN card_num IS NULL OR card_num = 'NULL' THEN 'Not Provided'
            ELSE TRIM(card_num)
        END AS card_num,
        order_cost,
        TRIM(coffee_name)

    FROM (
        SELECT *,
            ROW_NUMBER() OVER (
                PARTITION BY order_datetime
                ORDER BY order_datetime DESC
            ) AS flag_last

        FROM bronze.index_2

        WHERE order_datetime IS NOT NULL
          AND order_datetime <= GETDATE()

    ) t

    WHERE flag_last = 1;

END

EXEC silver.load_silver;

SELECT * FROM silver.index_2
