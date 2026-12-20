
INSERT INTO silver.crm_prd_info (
	prd_id,
	cat_id,
	prd_key,
	prd_nm,
	prd_cost,
	prd_line,
	prd_start_dt,
	prd_end_dt
	)

SELECT 
prd_id,
REPLACE(SUBSTRING(prd_key,1,5),'-','_') AS cat_id,
SUBSTRING (prd_key,7,LEN(prd_key)) AS prd_key,
TRIM(prd_nm) AS prd_nm,
COALESCE(prd_cost,0) AS prd_cost,
CASE WHEN UPPER(TRIM(prd_line)) = 'M' THEN 'Mountain'
	 WHEN UPPER(TRIM(prd_line)) = 'R' THEN 'Road'
	 WHEN UPPER(TRIM(prd_line)) = 'T' THEN 'Touring'
	 WHEN UPPER(TRIM(prd_line)) = 'S' THEN 'Other Sales'
	 ELSE 'n/a'
END AS prd_line,
CAST(prd_start_dt AS DATE) as prd_start_dt,
DATEADD(DAY,-1,LEAD (CAST(prd_start_dt AS DATE)) OVER (PARTITION BY prd_key ORDER BY CAST(prd_start_dt AS DATE))) AS prd_end_dt
FROM bronze.crm_prd_info
