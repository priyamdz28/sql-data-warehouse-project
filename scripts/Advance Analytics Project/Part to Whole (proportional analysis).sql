-- Part to whole (Proportional Analysis)

-- Which categories contribute to the most overall sale

WITH category_sale AS (
SELECT
pd.category_type,
SUM(sa.sales_amount) AS total_sales
FROM gold.fact_sales sa
LEFT JOIN gold.dim_products pd
ON sa.product_key = pd.product_key
GROUP BY pd.category_type)

SELECT
category_type,
total_sales,
SUM(total_sales) OVER () AS overall_sales,
CONCAT(ROUND((CAST(total_sales AS FLOAT)/SUM(total_sales) OVER ())*100,2), '%') AS percentage_of_total
FROM category_sale
ORDER BY percentage_of_total DESC;