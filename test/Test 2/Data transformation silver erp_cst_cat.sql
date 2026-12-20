INSERT INTO silver.erp_cst_cat
(
	cat_id,
	cat_type,
	cat_subcat,
	cat_maintenance
)
SELECT
cat_id,
cat_type,
cat_subcat,
cat_maintenance
FROM bronze.erp_cst_cat

SELECT * FROM silver.erp_cst_cat