-- Date Exploration

-- Find the date of the first and last order (boundaries of the order date)

SELECT
	MIN(order_date) AS first_order_date,
	MAX(order_date) AS last_order_date,
	DATEDIFF(YEAR,MIN(order_date),MAX(order_date)) AS order_range_in_years,
	DATEDIFF(MONTH,MIN(order_date),MAX(order_date)) AS order_range_in_months
FROM gold.fact_sales;

-- Find the youngest and the oldest customers

SELECT 
	MAX(birthdate) AS youngest_customer,
	DATEDIFF(YEAR,MAX(birthdate),GETDATE()) AS youngest_age,
	MIN(birthdate) AS oldest_customer,
	DATEDIFF(YEAR,MIN(birthdate),GETDATE()) AS oldest_age
FROM gold.dim_customer;