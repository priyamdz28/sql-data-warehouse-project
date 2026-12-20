/*
===============================================================================
Product Report
===============================================================================
Purpose:
    - This report consolidates key product metrics and behaviors.

Highlights:
    1. Gathers essential fields such as product name, category, subcategory, and cost.
    2. Segments products by revenue to identify High-Performers, Mid-Range, or Low-Performers.
    3. Aggregates product-level metrics:
       - total orders
       - total sales
       - total quantity sold
       - total customers (unique)
       - lifespan (in months)
    4. Calculates valuable KPIs:
       - recency (months since last sale)
       - average order revenue (AOR)
       - average monthly revenue
*/


WITH sales_data AS (
SELECT
f.product_key,
p.product_name,
p.category_type,
p.subcategory,
p.product_cost,
COUNT (f.order_number) as total_orders,
SUM (f.sales_amount) AS total_sales,
SUM (f.quantity) AS total_quantity_sold,
COUNT (DISTINCT customer_key) AS total_unique_customers,
MAX(f.order_date) AS last_order,
DATEDIFF(MONTH,MIN(f.order_date),MAX(f.order_date)) AS lifespan
FROM gold.fact_sales f
LEFT JOIN gold.dim_products p
ON p.product_key = f.product_key
WHERE f.order_date IS NOT NULL
GROUP BY
f.product_key,
p.product_name,
p.category_type,
p.subcategory,
p.product_cost)

SELECT
product_key,
product_name,
category_type,
subcategory,
product_cost,
total_orders,
total_sales,
    CASE WHEN total_sales BETWEEN 0 AND 4000 THEN 'Low Performer'
         WHEN total_sales BETWEEN 4001 AND 8000 THEN 'Mid Range'
         ELSE 'High Performers'
    END AS product_segment,
total_quantity_sold,
total_unique_customers,
lifespan,
-- recency (months since last sale)
DATEDIFF(MONTH,last_order,GETDATE()) AS month_since_last_order,
--average order revenue (AOR)
CASE WHEN total_orders = 0 THEN 0
     ELSE total_sales/total_orders
END AS average_order_value,
--average monthly revenue
CASE WHEN lifespan = 0 THEN total_sales
     ELSE total_sales/lifespan
END AS average_monthly_revenue
FROM sales_data