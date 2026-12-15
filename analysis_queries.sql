-- Revenue by category
SELECT category, SUM(quantity*unit_price) AS revenue
FROM retail_sales GROUP BY category ORDER BY revenue DESC;

-- Monthly revenue trend
SELECT DATE_FORMAT(sale_date,'%Y-%m') AS month,
       SUM(quantity*unit_price) AS revenue
FROM retail_sales GROUP BY month ORDER BY month;

-- Top customers
SELECT customer_id, SUM(quantity*unit_price) AS lifetime_value
FROM retail_sales GROUP BY customer_id ORDER BY lifetime_value DESC LIMIT 10;

-- Rank products by revenue
SELECT product, SUM(quantity*unit_price) AS revenue,
       DENSE_RANK() OVER(ORDER BY SUM(quantity*unit_price) DESC) AS product_rank
FROM retail_sales GROUP BY product;
