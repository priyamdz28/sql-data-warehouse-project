-- Joining all the customer related information tables from crm and erp
-- Joining silver.erp_cst_info with silver.erp_cst and silver.erp_cst_loc
-- All the data in gold will be inserted in a virtual table (views) and not in real table

CREATE VIEW gold.dim_customer AS 
SELECT
	ROW_NUMBER () OVER (ORDER BY ci.cst_id) AS customer_key, --This is a surrogate key that is used to connect the tables
	ci.cst_id AS customer_id,
	ci.cst_key AS customer_number,
	ci.cst_firstname AS firstname,
	ci.cst_lastname AS lastname,
	la.cst_crty AS country,
	ci.cst_material_status AS marital_status,
	CASE WHEN ci.cst_gndr != 'n/a' THEN ci.cst_gndr
	ELSE COALESCE(ca.cst_gen,'n/a')
	END AS gender,
	ca.cst_bdate AS birthdate,
	ci.cst_create_date AS create_date
FROM silver.crm_cst_info ci
LEFT JOIN silver.erp_cst ca
ON	ci.cst_key = ca.cst_id
LEFT JOIN silver.erp_cst_loc la
ON	ci.cst_key = la.cst_id

-- Joining all the product related information tables from crm and erp
-- Joining silver.erp_prd_info with silver.erp_cst_cat
-- All the data in gold will be inserted in a virtual table (views) and not in real table

CREATE VIEW gold.dim_products AS
SELECT
	ROW_NUMBER () OVER (ORDER BY pn.prd_start_dt, pn.prd_key) AS product_key,
	pn.prd_id AS product_id,
	pn.prd_key AS product_number,
	pn.prd_nm AS product_name,
	pn.cat_id AS category_id,
	pc.cat_type AS category_type,
	pc.cat_subcat AS subcategory,
	pc.cat_maintenance as maintenance,
	pn.prd_cost as product_cost,
	pn.prd_line as product_line,
	pn.prd_start_dt as start_date
FROM silver.crm_prd_info pn
LEFT JOIN silver.erp_cst_cat pc
ON pn.cat_id = pc.cat_id
WHERE prd_end_dt IS NULL --Filter out all Historical Data

-- Gold layer for the data in silver.crm_sales_details
-- Use the dimension suroggate keys instead of IDs to easily connect Facts with dimensions

CREATE VIEW gold.fact_sales AS
SELECT
	sd.sls_order_num AS order_number,
	pr.product_key,
	cu.customer_key,
	sd.sls_order_dt AS order_date,
	sd.sls_ship_dt AS shipping_date,
	sd.sls_due_dt AS due_date,
	sd.sls_sales AS sales_amount,
	sd.sls_quantity AS quantity,
	sd.sls_price AS price
FROM silver.crm_sales_details sd
LEFT JOIN gold.dim_customer cu
ON sd.sls_cust_id = cu.customer_id
LEFT JOIN gold.dim_products pr
ON sd.sls_prd_key = pr.product_number