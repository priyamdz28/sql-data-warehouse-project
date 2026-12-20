-- Joining all the product related information tables from crm and erp
-- Joining silver.erp_prd_info with silver.erp_cst_cat
-- All the data in gold will be inserted in a virtual table (views) and not in real table

DROP VIEW IF EXISTS gold.dim_products;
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
