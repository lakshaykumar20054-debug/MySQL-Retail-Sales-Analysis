-- MySQL 8.0+ schema for the official UCI Online Retail source
CREATE DATABASE IF NOT EXISTS retail_sales_db;
USE retail_sales_db;
CREATE TABLE IF NOT EXISTS retail_sales (
  row_id BIGINT AUTO_INCREMENT PRIMARY KEY,
  invoice_no VARCHAR(20),
  stock_code VARCHAR(30),
  description VARCHAR(255),
  quantity INT,
  invoice_date DATETIME,
  unit_price DECIMAL(12,2),
  customer_id BIGINT NULL,
  country VARCHAR(100),
  revenue DECIMAL(14,2) GENERATED ALWAYS AS (quantity * unit_price) STORED,
  INDEX idx_invoice_date (invoice_date),
  INDEX idx_customer (customer_id),
  INDEX idx_stock (stock_code),
  INDEX idx_country (country)
);
-- Prepare data with: python prepare_mysql_data.py
-- Import data/online_retail_mysql.csv into this table using MySQL Workbench.
-- Map source columns: InvoiceNo,StockCode,Description,Quantity,InvoiceDate,UnitPrice,CustomerID,Country.
