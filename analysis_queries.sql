USE retail_sales_db;
-- Raw rows remain intact; this view defines the valid sales population.
CREATE OR REPLACE VIEW v_valid_sales AS
SELECT row_id, invoice_no, stock_code, description, quantity, invoice_date,
       unit_price, customer_id, country, line_revenue
FROM retail_sales
WHERE invoice_date IS NOT NULL AND invoice_no NOT LIKE 'C%'
  AND quantity > 0 AND unit_price > 0;

-- 1. Executive KPIs
SELECT ROUND(SUM(line_revenue),2) AS gross_revenue_gbp,
       COUNT(DISTINCT invoice_no) AS unique_orders,
       COUNT(DISTINCT customer_id) AS identified_customers,
       SUM(quantity) AS units_sold, COUNT(*) AS valid_sales_lines
FROM v_valid_sales;

-- 2. Monthly revenue and order trend
SELECT DATE_FORMAT(invoice_date,'%Y-%m') AS sales_month,
       ROUND(SUM(line_revenue),2) AS revenue_gbp,
       COUNT(DISTINCT invoice_no) AS orders, SUM(quantity) AS units_sold
FROM v_valid_sales GROUP BY DATE_FORMAT(invoice_date,'%Y-%m') ORDER BY sales_month;

-- 3. Month-over-month revenue change using LAG
WITH monthly AS (
  SELECT DATE_FORMAT(invoice_date,'%Y-%m') AS sales_month, SUM(line_revenue) AS revenue
  FROM v_valid_sales GROUP BY DATE_FORMAT(invoice_date,'%Y-%m')
), compared AS (
  SELECT sales_month, revenue, LAG(revenue) OVER (ORDER BY sales_month) AS previous_month_revenue
  FROM monthly
)
SELECT sales_month, ROUND(revenue,2) AS revenue_gbp,
       ROUND(previous_month_revenue,2) AS previous_month_gbp,
       ROUND(100*(revenue-previous_month_revenue)/NULLIF(previous_month_revenue,0),2) AS mom_change_pct
FROM compared ORDER BY sales_month;

-- 4. Top countries
SELECT country, ROUND(SUM(line_revenue),2) AS revenue_gbp,
       COUNT(DISTINCT invoice_no) AS orders
FROM v_valid_sales GROUP BY country ORDER BY revenue_gbp DESC LIMIT 10;

-- 5. Top products
SELECT stock_code, MAX(description) AS product,
       ROUND(SUM(line_revenue),2) AS revenue_gbp, SUM(quantity) AS units_sold
FROM v_valid_sales GROUP BY stock_code ORDER BY revenue_gbp DESC LIMIT 10;

-- 6. Customer lifetime revenue
SELECT customer_id, ROUND(SUM(line_revenue),2) AS lifetime_revenue_gbp,
       COUNT(DISTINCT invoice_no) AS order_count, MAX(invoice_date) AS most_recent_order
FROM v_valid_sales WHERE customer_id IS NOT NULL AND customer_id<>''
GROUP BY customer_id ORDER BY lifetime_revenue_gbp DESC LIMIT 20;

-- 7. Average order value
WITH order_totals AS (
  SELECT invoice_no, SUM(line_revenue) AS order_revenue
  FROM v_valid_sales GROUP BY invoice_no
)
SELECT ROUND(AVG(order_revenue),2) AS average_order_value_gbp,
       ROUND(MIN(order_revenue),2) AS smallest_order_gbp,
       ROUND(MAX(order_revenue),2) AS largest_order_gbp, COUNT(*) AS orders
FROM order_totals;

-- 8. Weekday performance
SELECT DAYNAME(invoice_date) AS weekday, DAYOFWEEK(invoice_date) AS weekday_number,
       ROUND(SUM(line_revenue),2) AS revenue_gbp, COUNT(DISTINCT invoice_no) AS orders
FROM v_valid_sales GROUP BY DAYOFWEEK(invoice_date),DAYNAME(invoice_date)
ORDER BY weekday_number;

-- 9. Cancellations and returns, reported separately
SELECT COUNT(*) AS cancellation_lines, COUNT(DISTINCT invoice_no) AS cancellation_invoices,
       SUM(ABS(quantity)) AS units_cancelled,
       ROUND(SUM(ABS(quantity*unit_price)),2) AS cancellation_value_gbp
FROM retail_sales WHERE invoice_no LIKE 'C%';

-- 10. Data-quality profile
SELECT COUNT(*) AS raw_rows,
       SUM(customer_id IS NULL OR customer_id='') AS missing_customer_ids,
       SUM(invoice_date IS NULL) AS missing_invoice_dates,
       SUM(quantity<=0) AS non_positive_quantity_lines,
       SUM(unit_price<=0) AS non_positive_price_lines,
       SUM(invoice_no LIKE 'C%') AS cancellation_lines
FROM retail_sales;

-- 11. One-time vs repeat customer segmentation
WITH customer_orders AS (
  SELECT customer_id, COUNT(DISTINCT invoice_no) AS order_count,
         SUM(line_revenue) AS customer_revenue
  FROM v_valid_sales WHERE customer_id IS NOT NULL AND customer_id<>''
  GROUP BY customer_id
)
SELECT CASE WHEN order_count=1 THEN 'One-time' ELSE 'Repeat' END AS customer_segment,
       COUNT(*) AS customers, ROUND(SUM(customer_revenue),2) AS revenue_gbp,
       ROUND(AVG(customer_revenue),2) AS average_customer_revenue_gbp
FROM customer_orders GROUP BY customer_segment ORDER BY customers DESC;

-- The source has no product cost or operating expenses: revenue is not profit or margin.
