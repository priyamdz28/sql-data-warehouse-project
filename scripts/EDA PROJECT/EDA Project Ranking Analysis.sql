-- Which 5 products generated the highest revenue

SELECT TOP 5
pd.product_name,
SUM(sa.sales_amount) AS sales
FROM gold.fact_sales sa
LEFT JOIN gold.dim_products pd
ON sa.product_key = pd.product_key
GROUP BY product_name
ORDER BY SUM(sa.sales_amount) DESC;

-- Which 5 products generated the highest revenue (by window function)

SELECT * FROM (
SELECT
pd.product_name,
SUM(sa.sales_amount) AS sales,
RANK() OVER (ORDER BY SUM(sa.sales_amount) DESC) AS rank_products
FROM gold.fact_sales sa
LEFT JOIN gold.dim_products pd
ON sa.product_key = pd.product_key
GROUP BY product_name)t
WHERE rank_products <= 5

-- What are the worst performing products in terms of sale

SELECT TOP 5
pd.product_name,
SUM(sa.sales_amount) AS sales
FROM gold.fact_sales sa
LEFT JOIN gold.dim_products pd
ON sa.product_key = pd.product_key
GROUP BY product_name
ORDER BY SUM(sa.sales_amount);

-- Find the top 10 customers with the highest revenue

SELECT TOP 10
ca.customer_key,
ca.firstname,
ca.lastname,
SUM(sa.sales_amount) AS total_sales
FROM gold.fact_sales sa
LEFT JOIN gold.dim_customer ca
ON sa.customer_key = ca.customer_key
GROUP BY 
ca.customer_key,
ca.firstname,
ca.lastname
ORDER BY SUM(sa.sales_amount) DESC;

-- Find the 3 customers with the fewest order placed

SELECT TOP 3
ca.customer_key,
ca.firstname,
ca.lastname,
COUNT(DISTINCT sa.order_number) AS total_orders
FROM gold.fact_sales sa
LEFT JOIN gold.dim_customer ca
ON sa.customer_key = ca.customer_key
GROUP BY 
ca.customer_key,
ca.firstname,
ca.lastname
ORDER BY total_orders;
