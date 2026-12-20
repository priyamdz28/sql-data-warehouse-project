INSERT INTO silver.erp_cst
(
cst_id,
cst_bdate,
cst_gen
)

SELECT
CASE WHEN cst_id LIKE 'NAS%' THEN SUBSTRING(cst_id,4,LEN(cst_id))
	 ELSE cst_id
END AS cst_id,
CASE WHEN TRY_CONVERT(DATE,cst_bdate,105) > CAST(GETDATE() AS DATE) THEN NULL
	 ELSE TRY_CONVERT(DATE,cst_bdate,105)
END AS cst_bdate,
CASE WHEN UPPER(TRIM(cst_gen)) IN ('F' , 'FEMALE') THEN 'Female' 
	 WHEN UPPER(TRIM(cst_gen)) IN ('M' , 'MALE') THEN 'Male'
	 ELSE 'n/a'
END AS cst_gen
FROM bronze.erp_cst

Select * from silver.erp_cst