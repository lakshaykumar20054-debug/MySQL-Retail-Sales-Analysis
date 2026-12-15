CREATE DATABASE IF NOT EXISTS portfolio_analysis;
USE portfolio_analysis;
CREATE TABLE IF NOT EXISTS retail_sales (
 sale_id INT PRIMARY KEY,
 sale_date DATE,
 customer_id VARCHAR(20),
 product VARCHAR(100),
 category VARCHAR(50),
 quantity INT,
 unit_price DECIMAL(12,2),
 region VARCHAR(30)
);
-- Import retail_sales.csv into this table.
