CREATE DATABASE IF NOT EXISTS retail_analytics;
USE retail_analytics;
CREATE TABLE IF NOT EXISTS retail_transactions (
 invoice_no VARCHAR(20), stock_code VARCHAR(30), description VARCHAR(255),
 quantity INT, invoice_date DATETIME, unit_price DECIMAL(12,2),
 customer_id VARCHAR(30), country VARCHAR(100),
 INDEX idx_date(invoice_date), INDEX idx_invoice(invoice_no)
);

-- Import the UCI CSV into retail_transactions using MySQL Workbench.
SELECT COUNT(*) AS rows_total,
 SUM(customer_id IS NULL OR customer_id='') AS missing_customer_ids,
 SUM(LEFT(invoice_no,1)='C') AS cancellation_lines
FROM retail_transactions;

SELECT DATE_FORMAT(invoice_date,'%Y-%m') AS sales_month,
 ROUND(SUM(quantity*unit_price),2) AS sales,
 COUNT(DISTINCT invoice_no) AS orders
FROM retail_transactions
WHERE LEFT(invoice_no,1)<>'C' AND quantity>0 AND unit_price>0
GROUP BY sales_month ORDER BY sales_month;

SELECT country, ROUND(SUM(quantity*unit_price),2) AS sales
FROM retail_transactions
WHERE LEFT(invoice_no,1)<>'C' AND quantity>0 AND unit_price>0
GROUP BY country ORDER BY sales DESC LIMIT 10;

SELECT stock_code, MAX(description) AS product, SUM(quantity) AS units
FROM retail_transactions
WHERE LEFT(invoice_no,1)<>'C' AND quantity>0 AND unit_price>0
GROUP BY stock_code ORDER BY units DESC LIMIT 10;

WITH order_totals AS (
 SELECT invoice_no, SUM(quantity*unit_price) AS order_value
 FROM retail_transactions
 WHERE LEFT(invoice_no,1)<>'C' AND quantity>0 AND unit_price>0
 GROUP BY invoice_no
)
SELECT ROUND(AVG(order_value),2) AS average_order_value FROM order_totals;