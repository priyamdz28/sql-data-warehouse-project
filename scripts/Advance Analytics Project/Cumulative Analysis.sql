-- Calculate total sales per month and the running total of sales over time

SELECT
order_date,
total_sales,
SUM (total_sales) OVER (PARTITION BY order_date ORDER BY order_date) AS running_total_sales,
AVG (avg_price) OVER (PARTITION BY order_date ORDER BY order_date) AS moving_avg_price
FROM 
(
SELECT
DATETRUNC(MONTH,order_date) as order_date,
SUM(sales_amount) as total_sales,
AVG (price) as avg_price
FROM gold.fact_sales
WHERE order_date IS NOT NULL
GROUP BY DATETRUNC(MONTH,order_date)
) t