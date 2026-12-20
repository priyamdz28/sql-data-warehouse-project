-- Measures Exploration

-- Find the Total Sales
-- Find how many items are sold
-- Find the average selling price
-- Find the total number of orders
-- Find the total number of products
-- Find the total number of customers
-- Find the total number of customers that have placed an order

SELECT
	SUM(sales_amount) AS total_sales,
	SUM(quantity) AS items_sold,
	AVG(price) AS avg_selling_price,
	COUNT(DISTINCT order_number) AS total_orders
FROM gold.fact_sales;

SELECT
	COUNT(product_id) AS total_products
FROM gold.dim_products;

SELECT
	COUNT(customer_id) AS total_customers
FROM gold.dim_customer;

SELECT
COUNT(DISTINCT customer_key) AS total_customers
from gold.fact_sales;

-- Generate report that shows all key metrics of a business

SELECT 'Total Sales' AS measure_name, SUM(sales_amount) AS measure_value from gold.fact_sales
UNION ALL
SELECT 'Total Quantity' AS measure_name, SUM(quantity) AS measure_value from gold.fact_sales
UNION ALL
SELECT 'Average Price' AS measure_name, AVG(price) AS measure_value from gold.fact_sales
UNION ALL
SELECT 'Total Number of Orders' AS measure_name, COUNT(DISTINCT order_number) AS measure_value from gold.fact_sales
UNION ALL
SELECT 'Total Number of Products' AS measure_name, COUNT(DISTINCT product_key) AS measure_value from gold.dim_products
UNION ALL
SELECT 'Total Number of Customers' AS measure_name, COUNT(DISTINCT customer_key) AS measure_value from gold.dim_customer