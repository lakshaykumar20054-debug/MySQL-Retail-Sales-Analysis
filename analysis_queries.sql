USE retail_sales_db;
-- 1. Data quality profile
SELECT COUNT(*) AS total_rows, SUM(customer_id IS NULL) AS rows_without_customer,
       SUM(quantity <= 0) AS non_positive_quantity, SUM(unit_price <= 0) AS non_positive_price
FROM retail_sales;
-- 2. Sales KPIs: exclude cancellations and non-positive lines
SELECT ROUND(SUM(quantity*unit_price),2) AS total_revenue,
       COUNT(DISTINCT invoice_no) AS unique_orders,
       COUNT(DISTINCT customer_id) AS unique_customers, SUM(quantity) AS units_sold
FROM retail_sales WHERE invoice_no NOT LIKE 'C%' AND quantity > 0 AND unit_price > 0;
-- 3. Monthly revenue trend
SELECT DATE_FORMAT(invoice_date,'%Y-%m') AS sales_month,
       ROUND(SUM(quantity*unit_price),2) AS revenue, COUNT(DISTINCT invoice_no) AS orders
FROM retail_sales WHERE invoice_no NOT LIKE 'C%' AND quantity > 0 AND unit_price > 0
GROUP BY DATE_FORMAT(invoice_date,'%Y-%m') ORDER BY sales_month;
-- 4. Top 10 countries
SELECT country, ROUND(SUM(quantity*unit_price),2) AS revenue
FROM retail_sales WHERE invoice_no NOT LIKE 'C%' AND quantity > 0 AND unit_price > 0
GROUP BY country ORDER BY revenue DESC LIMIT 10;
-- 5. Top 10 products
SELECT stock_code, MAX(description) AS product, ROUND(SUM(quantity*unit_price),2) AS revenue,
       SUM(quantity) AS units_sold
FROM retail_sales WHERE invoice_no NOT LIKE 'C%' AND quantity > 0 AND unit_price > 0
GROUP BY stock_code ORDER BY revenue DESC LIMIT 10;
-- 6. Customer lifetime revenue
SELECT customer_id, ROUND(SUM(quantity*unit_price),2) AS lifetime_revenue,
       COUNT(DISTINCT invoice_no) AS order_count
FROM retail_sales WHERE customer_id IS NOT NULL AND invoice_no NOT LIKE 'C%'
  AND quantity > 0 AND unit_price > 0
GROUP BY customer_id ORDER BY lifetime_revenue DESC LIMIT 20;
-- 7. Revenue by weekday
SELECT DAYNAME(invoice_date) AS weekday, ROUND(SUM(quantity*unit_price),2) AS revenue
FROM retail_sales WHERE invoice_no NOT LIKE 'C%' AND quantity > 0 AND unit_price > 0
GROUP BY DAYOFWEEK(invoice_date), DAYNAME(invoice_date) ORDER BY DAYOFWEEK(invoice_date);
-- Revenue is not profit: the source dataset has no product cost.
