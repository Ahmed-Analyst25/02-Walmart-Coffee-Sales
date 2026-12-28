# Walmart Coffee Sales Analysis

**SQL Server · T-SQL · Power BI** &nbsp; | &nbsp; March 1, 2024 – March 23, 2025

Which drink sells most, which earns the most, and when is demand highest? This project follows coffee transactions from two CSV files through a three-layer SQL Server warehouse to a four-page Power BI report.

[Power BI report](walmart_project.pbix) · [Video walkthrough](walmart_project%20-%20Power%20BI.mp4) · [SQL scripts](data_warehouse_model/) · [Architecture diagram](system_structure.drawio)

![Executive overview showing revenue, order mix and monthly trends](docs/overview.png)

## What the orders reveal

| Orders | Revenue | Average order value | Card payments |
| ---: | ---: | ---: | ---: |
| 3,636 | 115,431.58 | 31.75 | 97.55% |

**Americano with Milk leads on volume. Latte leads on revenue.** Latte sold 42 fewer orders but generated 2,597.18 more in sales. For inventory planning, track units alongside revenue so the higher-priced drink does not obscure demand for the bestseller.

| Drink | Orders | Revenue | Revenue per order |
| --- | ---: | ---: | ---: |
| Americano with Milk | 824 | 25,269.12 | 30.67 |
| Latte | 782 | 27,866.30 | 35.63 |
| Cappuccino | 501 | 18,034.14 | 36.00 |

**The busiest hour starts at 10 a.m.** Across the full period, 349 orders fell between 10:00 and 10:59. The next busiest hours started at 11 a.m. (294) and 4 p.m. (282). These are useful windows to check stock and schedule refills.

**Card payments dominate.** Of 3,636 orders, 3,547 used a card and 89 used cash. The data contains 1,316 distinct anonymous card IDs. The report displays 1,317 customers because the shared missing-card category adds one identifier. Individual cash buyers cannot be counted from these records.

## Explore the report

Select a preview to see the full page, or download the PBIX and open it in Power BI Desktop to interact with the filters.

| Products | Customers & payments | Time series |
| --- | --- | --- |
| [![Product rankings](docs/products.png)](docs/products.png) | [![Payment mix and customer activity](docs/customers.png)](docs/customers.png) | [![Demand by day and hour](docs/time.png)](docs/time.png) |
| Compare drink popularity and revenue. | Explore repeat activity by card ID. | Find peak hours and compare weekdays. |

## How the warehouse works

| Layer | Transformation | Output |
| --- | --- | --- |
| [Bronze](data_warehouse_model/loading_data_to_bronze.sql) | Bulk-load both CSV files into separate staging tables. | 3,636 and 262 rows |
| [Silver](data_warehouse_model/loading_data_to_silver.sql) | Trim text, label missing cards, filter invalid or future timestamps and keep one row per timestamp per file. | 3,636 and 254 rows |
| [Gold](data_warehouse_model/ddl_gold_layer.sql) | Left-join on the transaction timestamp, select fields from the first table and assign an order key. | 3,636 rows in `gold.index_1` |

**Data scope.** The figures above come from [index_1.csv](datasets/index_1.csv). No timestamps match across the two files, so [index_2.csv](datasets/index_2.csv) contributes no additional orders to the Gold view. Eight rows in the second file share timestamps with other rows. A transaction ID would help distinguish simultaneous purchases from duplicates before combining sales. The CSVs specify neither currency nor retailer, so monetary values use the original units. Walmart is the project name.

## Reproduce the analysis

Use SQL Server 2017 or later and a SQL client that supports `GO`, such as SQL Server Management Studio.

> [!WARNING]
> The setup script disconnects users and drops an existing `WalmartDatabase`. Use a disposable instance with no database of that name. The load procedures also truncate their target tables.

1. Run [create_database_and_schemas.sql](data_warehouse_model/create_database_and_schemas.sql), then the [Bronze](data_warehouse_model/ddl_bronze_layer.sql) and [Silver](data_warehouse_model/ddl_silver_layer.sql) table definitions.
2. In the Bronze loader, replace both `D:\walmart\datasets\` paths with locations readable by the SQL Server service account. Use `SET DATEFORMAT mdy` in the loading session for the source dates.
3. In each loader, insert a line containing `GO` immediately before the final `EXEC` so the call runs outside the procedure definition. Run Bronze first, then Silver. Check the Bronze messages for import errors before continuing.
4. In the Gold script, add `GO` immediately before the duplicate-check comment to separate the view definition from the test query. Run the script once, then verify the totals below.
5. To refresh the PBIX, review **Transform data → Data source settings** in Power BI Desktop. Update the server and credentials for your environment and check that the `walmart_sales_data` query maps to `gold.index_1` before refreshing.

### Verify the results

```sql
USE WalmartDatabase;

SELECT COUNT(*) AS orders,
       COUNT(DISTINCT order_datetime) AS distinct_timestamps,
       SUM(CAST(order_cost AS decimal(12,2))) AS revenue,
       CAST(AVG(CAST(order_cost AS decimal(12,2))) AS decimal(12,2)) AS avg_order_value
FROM gold.index_1;

SELECT coffee_name, COUNT(*) AS orders,
       SUM(CAST(order_cost AS decimal(12,2))) AS revenue
FROM gold.index_1
GROUP BY coffee_name
ORDER BY orders DESC;
```

The first query should return **3,636** orders, **3,636** distinct timestamps, **115,431.58** revenue and **31.75** average order value.
