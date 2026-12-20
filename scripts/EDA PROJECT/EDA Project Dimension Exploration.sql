-- Dimension Explorations

-- Explore All the Countries our customers comes from

SELECT DISTINCT country FROM gold.dim_customer;

-- Explore All categories 'The major Divisions'

SELECT DISTINCT category_type, subcategory, product_name FROM gold.dim_products
ORDER BY 1,2,3;