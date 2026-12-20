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