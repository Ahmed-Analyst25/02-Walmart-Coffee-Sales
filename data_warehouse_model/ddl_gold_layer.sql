USE WalmartDatabase;

GO
CREATE VIEW gold.index_1 AS
SELECT
    ROW_NUMBER() OVER (ORDER BY index_1.order_datetime) AS order_key,
    index_1.order_date,
    index_1.order_datetime,
    index_1.cash_type,
    index_1.card_num,
    index_1.order_cost,
    index_1.coffee_name
FROM silver.index_1 AS index_1
LEFT JOIN silver.index_2 AS index_2 ON index_1.order_datetime = index_2.order_datetime;


-- Check for duplicates on final records
SELECT
order_key, COUNT(*)
FROM(
    SELECT
        ROW_NUMBER() OVER (ORDER BY index_1.order_datetime) AS order_key,
        index_1.order_date,
        index_1.order_datetime,
        index_1.cash_type,
        index_1.card_num,
        index_1.order_cost,
        index_1.coffee_name
    FROM silver.index_1 AS index_1
    LEFT JOIN silver.index_2 AS index_2 ON index_1.order_datetime = index_2.order_datetime
    )t
GROUP BY order_key
HAVING COUNT(*) > 1
