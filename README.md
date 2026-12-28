<div align="center">

<img src="coffee-hero.gif" width="100%" alt="Walmart Coffee Sales Intelligence: animated coffee illustration, 3,636 orders, 115.43K revenue in original units, and four report pages."/>

![SQL Server](https://img.shields.io/badge/SQL%20SERVER-Bronze%20%7C%20Silver%20%7C%20Gold-A66B48?style=for-the-badge)
![T-SQL](https://img.shields.io/badge/T--SQL-Data%20Warehouse-493124?style=for-the-badge)
![Power BI](https://img.shields.io/badge/Power%20BI-Analytics-F2C811?style=for-the-badge&logo=powerbi&logoColor=171717)

**Every cup tells a story.**

Coffee sales analytics with SQL Server, a three-layer data warehouse and Power BI.

[Insights](#01--analysis-highlights) · [Report experience](#02--report-experience) · [Warehouse](#03--warehouse-architecture) · [Reproduce](#04--reproduce-the-analysis)

[**Power BI report**](walmart_project.pbix) &nbsp; | &nbsp; [**Video walkthrough**](walmart_project%20-%20Power%20BI.mp4) &nbsp; | &nbsp; [**SQL scripts**](data_warehouse_model/) &nbsp; | &nbsp; [**Architecture diagram**](system_structure.drawio)

</div>

---

## 01 / Analysis highlights

Which drink sells most, which earns the most, and when is demand highest? This project follows coffee transactions from two CSV files through a three-layer SQL Server warehouse to a four-page Power BI report.

**Analysis period:** March 1, 2024 to March 23, 2025 · original monetary units (no currency specified).

<img src="coffee-insight-tour.gif" width="100%" alt="Animated data-verified insight tour of overview, products, customers and payments, and demand timing."/>

The figures in this animated guide were recalculated from the included index_1.csv dataset. The report screenshots below show the original report design.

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

## 02 / Report experience

Select a preview to see the full page, or download the PBIX and open it in Power BI Desktop to interact with the filters.

### Executive overview

[![Executive overview showing revenue, order mix and monthly trends](docs/overview.png)](docs/overview.png)

### Detailed report pages

| Products | Customers & payments | Time series |
| --- | --- | --- |
| [![Product rankings](docs/products.png)](docs/products.png) | [![Payment mix and customer activity](docs/customers.png)](docs/customers.png) | [![Demand by day and hour](docs/time.png)](docs/time.png) |
| Compare drink popularity and revenue. | Explore repeat activity by card ID. | Find peak hours and compare weekdays. |

<details>
<summary><b>Report display notes</b></summary>

The original report screenshots and PBIX are preserved as supplied. The time page appears to show the peak-hour order and revenue labels reversed: the source records 349 orders and 10,994.52 in revenue during the busiest hour (10 AM). The displayed repeat-customer percentage also needs formatting review; the source cannot identify individual cash customers. Use the source-verified values in the analysis above rather than treating every displayed card as independently validated.

</details>

## 03 / Warehouse architecture

The project follows a Bronze, Silver and Gold SQL Server architecture. Bronze preserves the staged inputs; Silver applies transformation and timestamp deduplication; Gold exposes the transaction-level view used for analysis.

```mermaid
flowchart LR
    A["CSV / index_1"] --> B["Bronze / index_1"]
    C["CSV / index_2"] --> D["Bronze / index_2"]
    B --> E["Silver / index_1"]
    D --> F["Silver / index_2"]
    E --> G["Gold / index_1"]
    F -.->|Left join: no matching timestamps| G
    G --> H["Power BI report"]
```

| Layer | Transformation | Output |
| --- | --- | --- |
| [Bronze](data_warehouse_model/loading_data_to_bronze.sql) | Bulk-load both CSV files into separate staging tables. | 3,636 and 262 rows |
| [Silver](data_warehouse_model/loading_data_to_silver.sql) | Trim text, label missing cards, filter invalid or future timestamps and keep one row per timestamp per file. | 3,636 and 254 rows |
| [Gold](data_warehouse_model/ddl_gold_layer.sql) | Left-join on the transaction timestamp, select fields from the first table and assign an order key. | 3,636 rows in `gold.index_1` |

**Data scope.** The figures above come from [index_1.csv](datasets/index_1.csv). No timestamps match across the two files, so [index_2.csv](datasets/index_2.csv) contributes no additional orders to the Gold view. Eight rows in the second file share timestamps with other rows. A transaction ID would help distinguish simultaneous purchases from duplicates before combining sales. The CSVs specify neither currency nor retailer, so monetary values use the source units. Walmart is the portfolio project name, not independently verified retailer provenance.

## 04 / Reproduce the analysis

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

The first query should return **3,636** orders, **3,636** distinct timestamps, **115,431.58** revenue and **31.75** average order value. These expected figures were reconciled against the source CSV; the original SQL scripts and PBIX are not modified by this README update.

## 05 / Project files

| Resource | Open |
| :--- | :--- |
| Raw datasets | [index_1.csv](datasets/index_1.csv) · [index_2.csv](datasets/index_2.csv) |
| Warehouse scripts | [data_warehouse_model](data_warehouse_model/) |
| Architecture model | [system_structure.drawio](system_structure.drawio) |
| Editable dashboard | [walmart_project.pbix](walmart_project.pbix) |
| Report walkthrough | [Power BI video](walmart_project%20-%20Power%20BI.mp4) |
| Original report images | [docs](docs/) |
| Original artwork | [assets](assets/) |

---

<div align="center">

**Ahmed Saleh** · Data Analytics Portfolio

SQL Server · T-SQL · Power BI

[GitHub profile](https://github.com/Ahmed-Analyst25)

</div>
