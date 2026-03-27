-- MySQL Database Setup & Data Ingestion
-- This script creates the relational schema and loads the data from the CSV files.
-- Execute this script in your MySQL Workbench to automate the pipeline for Power BI.

CREATE DATABASE IF NOT EXISTS ecommerce_analytics;
USE ecommerce_analytics;

-- 1. Create Customers Table
CREATE TABLE IF NOT EXISTS customers (
    customer_id VARCHAR(20) PRIMARY KEY,
    customer_name VARCHAR(100),
    customer_state VARCHAR(50),
    signup_date DATE
);

-- 2. Create Products Table
CREATE TABLE IF NOT EXISTS products (
    product_id VARCHAR(20) PRIMARY KEY,
    product_category_name VARCHAR(50),
    price DECIMAL(10, 2),
    inventory_count INT
);

-- 3. Create Orders Table
CREATE TABLE IF NOT EXISTS orders (
    order_id VARCHAR(20) PRIMARY KEY,
    customer_id VARCHAR(20),
    order_purchase_timestamp DATETIME,
    order_status VARCHAR(20),
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);

-- 4. Create Order Items Table
CREATE TABLE IF NOT EXISTS order_items (
    order_id VARCHAR(20),
    product_id VARCHAR(20),
    price DECIMAL(10, 2),
    FOREIGN KEY (order_id) REFERENCES orders(order_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);

-- 5. Create Order Payments Table
CREATE TABLE IF NOT EXISTS order_payments (
    order_id VARCHAR(20),
    payment_method VARCHAR(50),
    payment_value DECIMAL(10, 2),
    FOREIGN KEY (order_id) REFERENCES orders(order_id)
);

-- Note: Ensure local_infile is enabled in MySQL to load files directly
-- SET GLOBAL local_infile=1;

-- Load Data Commands (Update file paths based on your system)
LOAD DATA LOCAL INFILE 'C:/Users/jainp.DESKTOP-RV3OPHJ/Desktop/e-commerce_project/data/customers.csv'
INTO TABLE customers
FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

LOAD DATA LOCAL INFILE 'C:/Users/jainp.DESKTOP-RV3OPHJ/Desktop/e-commerce_project/data/products.csv'
INTO TABLE products
FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

LOAD DATA LOCAL INFILE 'C:/Users/jainp.DESKTOP-RV3OPHJ/Desktop/e-commerce_project/data/orders.csv'
INTO TABLE orders
FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

LOAD DATA LOCAL INFILE 'C:/Users/jainp.DESKTOP-RV3OPHJ/Desktop/e-commerce_project/data/order_items.csv'
INTO TABLE order_items
FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

LOAD DATA LOCAL INFILE 'C:/Users/jainp.DESKTOP-RV3OPHJ/Desktop/e-commerce_project/data/order_payments.csv'
INTO TABLE order_payments
FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\n'
IGNORE 1 ROWS;
