-- Data Segmentation 2

/* Group customers into three segments based on their spending behavior:
    - VIP: Customers with at least 12 months of history and spending more than €5,000.
    - Regular: Customers with at least 12 months of history but spending €5,000 or less.
    - New: Customers with a lifespan less than 12 months.

And find the total number of customers by each group */

WITH customer_spending AS (
SELECT
ca.customer_key,
SUM (sa.sales_amount) AS total_spending,
MIN(sa.order_date) AS first_order,
MAX(sa.order_date) AS last_order,
DATEDIFF(MONTH,MIN(sa.order_date),MAX(sa.order_date)) AS lifespan
FROM gold.fact_sales sa
LEFT JOIN gold.dim_customer ca
ON sa.customer_key = ca.customer_key
GROUP BY ca.customer_key)

SELECT
customer_segment,
COUNT(customer_key) AS total_customers
FROM (
    SELECT
    customer_key,
    CASE WHEN lifespan >= 12 AND total_spending > 5000 THEN 'VIP Customer'
         WHEN lifespan >= 12 AND total_spending < 5000 THEN 'Regular Customer'
         ELSE 'New Customer'
    END AS customer_segment
    FROM customer_spending) t
GROUP BY customer_segment
ORDER BY total_customers DESC;