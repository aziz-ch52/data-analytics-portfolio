-- ============================================================================
-- File: 01_schema.sql
-- Purpose: Create database, normalized star-schema tables, and staging table
--          for retail_orders_cleaned.csv (MySQL 8.0+)
-- ============================================================================

CREATE DATABASE IF NOT EXISTS retail_orders_db;
USE retail_orders_db;

-- 1. Staging table matching data/cleaned/retail_orders_cleaned.csv (25 columns)
DROP TABLE IF EXISTS stg_retail_orders;
CREATE TABLE stg_retail_orders (
    order_id        VARCHAR(20) PRIMARY KEY,
    order_date      DATE,
    ship_date       DATE NULL,
    customer_id     VARCHAR(20),
    customer_name   VARCHAR(100),
    email           VARCHAR(120),
    phone           VARCHAR(20),
    age             INT NULL,
    gender          VARCHAR(20),
    city            VARCHAR(60),
    state           VARCHAR(60),
    product_id      VARCHAR(20),
    product_name    VARCHAR(150),
    category        VARCHAR(60),
    sub_category    VARCHAR(60),
    unit_price      DECIMAL(10, 2),
    quantity        INT,
    discount        DECIMAL(4, 2),
    payment_method  VARCHAR(40),
    order_status    VARCHAR(30),
    rating          INT,
    delivery_days   INT,
    gross_revenue   DECIMAL(12, 2),
    net_revenue     DECIMAL(12, 2),
    order_month     VARCHAR(7)
);

-- 2. Normalized Dimension & Fact Tables
DROP TABLE IF EXISTS fact_orders;
DROP TABLE IF EXISTS dim_customers;
DROP TABLE IF EXISTS dim_products;

CREATE TABLE dim_customers (
    customer_id     VARCHAR(20) PRIMARY KEY,
    customer_name   VARCHAR(100) NOT NULL,
    email           VARCHAR(120),
    phone           VARCHAR(20),
    age             INT NULL,
    gender          VARCHAR(20),
    city            VARCHAR(60),
    state           VARCHAR(60)
);

CREATE TABLE dim_products (
    product_id      VARCHAR(20) PRIMARY KEY,
    product_name    VARCHAR(150) NOT NULL,
    category        VARCHAR(60) NOT NULL,
    sub_category    VARCHAR(60),
    unit_price      DECIMAL(10, 2) NOT NULL
);

CREATE TABLE fact_orders (
    order_id        VARCHAR(20) PRIMARY KEY,
    order_date      DATE NOT NULL,
    ship_date       DATE NULL,
    customer_id     VARCHAR(20) NOT NULL,
    product_id      VARCHAR(20) NOT NULL,
    quantity        INT NOT NULL,
    discount        DECIMAL(4, 2) NOT NULL,
    payment_method  VARCHAR(40),
    order_status    VARCHAR(30),
    rating          INT,
    delivery_days   INT,
    gross_revenue   DECIMAL(12, 2) NOT NULL,
    net_revenue     DECIMAL(12, 2) NOT NULL,
    order_month     VARCHAR(7),
    CONSTRAINT fk_customer FOREIGN KEY (customer_id) REFERENCES dim_customers(customer_id),
    CONSTRAINT fk_product  FOREIGN KEY (product_id)  REFERENCES dim_products(product_id)
);

-- Indexes for analytical query performance
CREATE INDEX idx_orders_date     ON fact_orders(order_date);
CREATE INDEX idx_orders_month    ON fact_orders(order_month);
CREATE INDEX idx_orders_status   ON fact_orders(order_status);
CREATE INDEX idx_products_cat    ON dim_products(category);
CREATE INDEX idx_customers_state ON dim_customers(state);

-- 3. Populate Dimension & Fact Tables from Staging
INSERT IGNORE INTO dim_customers (customer_id, customer_name, email, phone, age, gender, city, state)
SELECT DISTINCT customer_id, customer_name, email, phone, age, gender, city, state
FROM stg_retail_orders
WHERE customer_id IS NOT NULL;

INSERT IGNORE INTO dim_products (product_id, product_name, category, sub_category, unit_price)
SELECT DISTINCT product_id, product_name, category, sub_category, unit_price
FROM stg_retail_orders
WHERE product_id IS NOT NULL;

INSERT INTO fact_orders (
    order_id, order_date, ship_date, customer_id, product_id,
    quantity, discount, payment_method, order_status, rating,
    delivery_days, gross_revenue, net_revenue, order_month
)
SELECT
    order_id, order_date, ship_date, customer_id, product_id,
    quantity, discount, payment_method, order_status, rating,
    delivery_days, gross_revenue, net_revenue, order_month
FROM stg_retail_orders;