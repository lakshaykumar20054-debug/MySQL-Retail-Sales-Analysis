-- Retail Sales Database & Business Analysis; MySQL 8.0+
CREATE DATABASE IF NOT EXISTS retail_sales_db CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
USE retail_sales_db;
CREATE TABLE IF NOT EXISTS retail_sales (
  row_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  invoice_no VARCHAR(20) NOT NULL,
  stock_code VARCHAR(30) NOT NULL,
  description VARCHAR(255) NULL,
  quantity INT NOT NULL,
  invoice_date DATETIME NULL,
  unit_price DECIMAL(12,2) NOT NULL,
  customer_id VARCHAR(20) NULL,
  country VARCHAR(100) NOT NULL,
  line_revenue DECIMAL(14,2) GENERATED ALWAYS AS (quantity * unit_price) STORED,
  PRIMARY KEY (row_id),
  INDEX idx_invoice_date (invoice_date),
  INDEX idx_customer_id (customer_id),
  INDEX idx_stock_code (stock_code),
  INDEX idx_country (country),
  INDEX idx_invoice_no (invoice_no)
) ENGINE=InnoDB;

-- Import data/online_retail_mysql.csv with MySQL Workbench Table Data Import Wizard.
-- Map the eight CSV columns in order: InvoiceNo, StockCode, Description, Quantity,
-- InvoiceDate, UnitPrice, CustomerID, Country. Do not map row_id or line_revenue.
