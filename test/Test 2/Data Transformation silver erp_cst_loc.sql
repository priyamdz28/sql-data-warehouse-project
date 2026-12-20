INSERT INTO silver.erp_cst_loc
(
	cst_id,
	cst_crty
)
SELECT
REPLACE(cst_id,'-','') AS cst_id,
CASE WHEN UPPER(TRIM(cst_crty)) = 'DE' THEN 'Germany'
	 WHEN UPPER(TRIM(cst_crty)) IN ('US','USA') THEN 'United States'
	 WHEN TRIM(cst_crty) IS NULL OR TRIM(cst_crty) = '' THEN 'n/a'
	 ELSE TRIM(cst_crty)
END AS cst_crty
FROM bronze.erp_cst_loc

--SELECT * FROM silver.erp_cst_loc
