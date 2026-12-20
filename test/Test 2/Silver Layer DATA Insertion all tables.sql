CREATE OR ALTER PROCEDURE silver.load_silver AS
BEGIN
	DECLARE @start_time DATETIME , @end_time DATETIME , @batch_start_time DATETIME , @batch_end_time DATETIME
	BEGIN TRY
		SET @batch_start_time = GETDATE();
		PRINT '==============================================================================';
		PRINT 'Loading Silver Layer';
		PRINT '==============================================================================';

		PRINT '------------------------------------------------------------------------------';
		PRINT 'Loading CRM Tables';
		PRINT '------------------------------------------------------------------------------';

		SET @start_time = GETDATE();
		PRINT '>> Truncating Table: silver.crm_cst_info';
		TRUNCATE TABLE silver.crm_cst_info;
		PRINT '>> Inserting Data into: silver.crm_cst_info';
		INSERT INTO silver.crm_cst_info (
			cst_id,
			cst_key,
			cst_firstname,
			cst_lastname,
			cst_material_status,
			cst_gndr,
			cst_create_date)

		SELECT
		cst_id,
		cst_key,
		TRIM(cst_firstname) as cst_firstname,
		TRIM(cst_lastname) as cst_lastname,
		CASE WHEN UPPER(TRIM(cst_material_status)) = 'S' THEN 'Single'
			 WHEN UPPER(TRIM(cst_material_status)) = 'M' THEN 'Married'
			 ELSE 'n/a'
		END cst_material_status,
		CASE WHEN UPPER(TRIM(cst_gndr)) = 'F' THEN 'Female'
			 WHEN UPPER(TRIM(cst_gndr)) = 'M' THEN 'Male'
			 ELSE 'n/a'
		END cst_gndr,
		CAST(cst_create_date AS DATE) as cst_create_date
		FROM (
		SELECT *,
		ROW_NUMBER () OVER (PARTITION BY cst_id ORDER BY cst_create_date DESC) AS Flag_last
		FROM bronze.crm_cst_info
		WHERE cst_id is not null) t
		WHERE Flag_last = 1;
		SET @end_time = GETDATE();
		PRINT 'Load Duration: ' + CAST(DATEDIFF(second,@start_time,@end_time)AS NVARCHAR) + ' seconds';
		PRINT '---------------------------------------------------';

		SET @start_time = GETDATE();
		PRINT '>> Truncating Table: silver.crm_prd_info';
		TRUNCATE TABLE silver.crm_prd_info;
		PRINT '>>Inserting Data Into: silver.crm_prd_info';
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
		FROM bronze.crm_prd_info;
		SET @end_time = GETDATE();
		PRINT 'Load Duration: ' + CAST(DATEDIFF(second,@start_time,@end_time)AS NVARCHAR) + ' seconds';
		PRINT '---------------------------------------------------';

		SET @start_time = GETDATE();
		PRINT '>> Truncating Table: silver.crm_sales_details';
		TRUNCATE TABLE silver.crm_sales_details;
		PRINT '>> Inserting Data Into: silver.crm_sales_details';
		INSERT INTO silver.crm_sales_details
		(
			sls_order_num,
			sls_prd_key,
			sls_cust_id,
			sls_order_dt,
			sls_ship_dt,
			sls_due_dt,
			sls_sales,
			sls_quantity,
			sls_price
		)

		SELECT 
		sls_order_num,
		sls_prd_key,
		sls_cust_id,
		CASE WHEN sls_order_dt = 0 OR LEN(sls_order_dt) != 8 THEN NULL
			 ELSE CAST(CAST(sls_order_dt AS VARCHAR) AS DATE)
		END AS sls_order_dt,
		CASE WHEN sls_ship_dt = 0 OR LEN(sls_ship_dt) != 8 THEN NULL
			 ELSE CAST(CAST(sls_ship_dt AS VARCHAR) AS DATE)
		END AS sls_ship_dt,
		CASE WHEN sls_due_dt = 0 OR LEN(sls_due_dt) != 8 THEN NULL
			 ELSE CAST(CAST(sls_due_dt AS VARCHAR) AS DATE)
		END AS sls_due_dt,
		CASE WHEN sls_sales IS NULL OR sls_sales <= 0 OR sls_sales != sls_quantity * sls_price
			 THEN ABS(sls_quantity) * ABS(sls_price)
			 ELSE sls_sales
		END AS sls_sales,
		sls_quantity,
		CASE WHEN sls_price IS NULL OR sls_price <= 0
			 THEN sls_sales/NULLIF(sls_quantity,0)
			 ELSE sls_price
		END AS sls_price
		FROM bronze.crm_sales_details;
		SET @end_time = GETDATE();
		PRINT 'Load Duration: ' + CAST(DATEDIFF(second,@start_time,@end_time)AS NVARCHAR) + ' seconds';
		PRINT '---------------------------------------------------';

		PRINT '------------------------------------------------------------------------------';
		PRINT 'Loading ERP Tables';
		PRINT '------------------------------------------------------------------------------';

		SET @start_time = GETDATE();
		PRINT '>> Truncating Table: silver.erp_cst';
		TRUNCATE TABLE silver.erp_cst;
		PRINT '>> Inserting Data Into: silver.erp_cst';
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
		FROM bronze.erp_cst;
		SET @end_time = GETDATE();
		PRINT 'Load Duration: ' + CAST(DATEDIFF(second,@start_time,@end_time)AS NVARCHAR) + ' seconds';
		PRINT '---------------------------------------------------';

		SET @start_time = GETDATE();
		PRINT '>> Truncating Table: silver.erp_cst_loc';
		TRUNCATE TABLE silver.erp_cst_loc;
		PRINT '>> Inserting Data Into: silver.erp_cst_loc';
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
		FROM bronze.erp_cst_loc;
		SET @end_time = GETDATE();
		PRINT 'Load Duration: ' + CAST(DATEDIFF(second,@start_time,@end_time)AS NVARCHAR) + ' seconds';
		PRINT '---------------------------------------------------';

		SET @start_time = GETDATE();
		PRINT '>>Truncating Table: silver.erp_cst_cat';
		TRUNCATE TABLE silver.erp_cst_cat;
		PRINT '>>Inserting Data Into: silver.erp_cst_cat';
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
		FROM bronze.erp_cst_cat;
		SET @end_time = GETDATE();
		PRINT 'Load Duration: ' + CAST(DATEDIFF(second,@start_time,@end_time)AS NVARCHAR) + ' seconds';
		PRINT '---------------------------------------------------';

		SET @batch_end_time = GETDATE();
		PRINT '=======================================================================================';
		PRINT 'Loading Silver Layer Successfully';
		PRINT 'Load Duration: ' + CAST(DATEDIFF(second,@batch_start_time,@batch_end_time)AS NVARCHAR) + ' seconds';
		PRINT '=======================================================================================';
	END TRY
	BEGIN CATCH
		PRINT '===============================================================';
		PRINT 'Error Occured During Loading of Silver Layer';
		PRINT 'Error Message: ' + ERROR_MESSAGE();
		PRINT 'Error Number: ' + CAST(ERROR_NUMBER() AS NVARCHAR);
		PRINT 'Error State: ' + CAST(ERROR_STATE() AS NVARCHAR);
		PRINT '===============================================================';
	END CATCH
END

EXEC silver.load_silver