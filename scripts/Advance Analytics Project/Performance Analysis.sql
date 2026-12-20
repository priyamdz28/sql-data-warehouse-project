-- Performance Analysis

-- Analyze the yearly performance of products by comparing each product's sales to both
-- its average sales performance and the previous year's sales


WITH yearly_product_sales AS 
(
SELECT
YEAR(sa.order_date) AS order_year,
pd.product_name,
SUM(sa.sales_amount) as current_sales
FROM gold.fact_sales sa
LEFT JOIN gold.dim_products pd
ON sa.product_key = pd.product_key
WHERE YEAR(sa.order_date) IS NOT NULL
GROUP BY YEAR(sa.order_date),pd.product_name
)

SELECT
order_year,
product_name,
current_sales,
AVG(current_sales) OVER (PARTITION BY product_name) AS avg_sales,
current_sales - AVG(current_sales) OVER (PARTITION BY product_name) AS diff_in_avg,
CASE WHEN current_sales - AVG(current_sales) OVER (PARTITION BY product_name) > 0 THEN 'Above Avg'
	 WHEN current_sales - AVG(current_sales) OVER (PARTITION BY product_name) < 0 THEN 'Below Avg'
	 ELSE 'Avg'
END AS avg_change,
LAG (current_sales) OVER (PARTITION BY product_name ORDER BY order_year) AS pervious_year_sale,
current_sales - LAG (current_sales) OVER (PARTITION BY product_name ORDER BY order_year) AS diff_with_previous_year,
CASE WHEN current_sales - LAG (current_sales) OVER (PARTITION BY product_name ORDER BY order_year) > 0 THEN 'Increase'
	 WHEN current_sales - LAG (current_sales) OVER (PARTITION BY product_name ORDER BY order_year) < 0 THEN 'Decrease'
	 ELSE 'No Change'
END AS previous_year_change
FROM yearly_product_sales
ORDER BY product_name, order_year

