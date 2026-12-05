# SQL Data Modeling & Business Analysis.

This directory contains the relational database schema and multi-tier SQL analytical queries built on top of `data/cleaned/retail_orders_cleaned.csv`.

## Folder Structure

| File                              | Description                                                                                                                                                                                       |
|:----------------------------------|:--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| **`01_schema.sql`**               | Defines the `retail_orders_db` database, staging table (`stg_retail_orders`), normalized Star Schema (`dim_customers`, `dim_products`, `fact_orders`), foreign keys, and performance indexes.     |
| **`02_basic_queries.sql`**        | Computes headline KPIs, order status distributions, category revenue totals, payment method adoption, and top 10 products.                                                                        |
| **`03_intermediate_queries.sql`** | Analyzes discount tier margin erosion, state-level delivery SLAs, delivery speed vs. rating correlations, demographic brackets, and sub-category return rates.                                    |
| **`04_advanced_queries.sql`**     | Uses CTEs and Window Functions (`LAG`, `DENSE_RANK`, `NTILE`, running totals) for Month-over-Month growth, intra-category rankings, RFM customer segmentation, and 80/20 Pareto revenue analysis. |
| **`insights.md`**                 | Documented business findings and strategic recommendations derived from query outputs.                                                                                                            |

## Database Architecture

The flat cleaned CSV is normalized into a **Star Schema** to eliminate data redundancy and optimize analytical joins:
* **`fact_orders`:** Transactional metrics (`quantity`, `discount`, `gross_revenue`, `net_revenue`, `delivery_days`, `rating`, `order_status`).
* **`dim_customers`:** Customer attributes (`customer_name`, `age`, `gender`, `city`, `state`).
* **`dim_products`:** Product catalog hierarchy (`product_name`, `category`, `sub_category`, `unit_price`).

## Execution Order

1. Run `01_schema.sql` to create the database and tables.
2. Import `data/cleaned/retail_orders_cleaned.csv` into `stg_retail_orders` and run the `INSERT` statements at the bottom of `01_schema.sql`.
3. Execute `02_basic_queries.sql`, `03_intermediate_queries.sql`, and `04_advanced_queries.sql` sequentially.