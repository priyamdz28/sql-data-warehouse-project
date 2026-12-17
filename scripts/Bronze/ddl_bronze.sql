-- This script shows the DDL for creating table in bronze schema

-- Create the Table

IF OBJECT_ID ('bronze.crm_cst_info','U') IS NOT NULL
	DROP TABLE bronze.crm_cst_info;

CREATE TABLE bronze.crm_cst_info
(
	cst_id INT,
	cst_key NVARCHAR (50),
	cst_firstname NVARCHAR (50),
	cst_lastname NVARCHAR (50),
	cst_material_status NVARCHAR (50),
	cst_gndr NVARCHAR (50),
	cst_create_date DATE
);

IF OBJECT_ID ('bronze.crm_prd_info','U') IS NOT NULL
	DROP TABLE bronze.crm_prd_info;

CREATE TABLE bronze.crm_prd_info
(
	prd_id INT,
	prd_key NVARCHAR (50),
	prd_nm NVARCHAR (50),
	prd_cost INT,
	prd_line NVARCHAR (50),
	prd_start_dt DATETIME,
	prd_end_dt NVARCHAR (50)
);

IF OBJECT_ID ('bronze.crm_sales_details','U') IS NOT NULL
	DROP TABLE bronze.crm_sales_details;

CREATE TABLE bronze.crm_sales_details
(
	sls_order_num NVARCHAR (50),
	sls_prd_key NVARCHAR (50),
	sls_cust_id INT,
	sls_order_dt INT,
	sls_ship_dt INT,
	sls_due_dt INT,
	sls_sales INT,
	sls_quantity INT,
	sls_price INT
);

IF OBJECT_ID ('bronze.erp_cst','U') IS NOT NULL
	DROP TABLE bronze.erp_cst;

CREATE TABLE bronze.erp_cst
(
	cst_id NVARCHAR (50),
	cst_bdate NVARCHAR (50),
	cst_gen NVARCHAR (50)
);


IF OBJECT_ID ('bronze.erp_cst_loc','U') IS NOT NULL
	DROP TABLE bronze.erp_cst_loc;

CREATE TABLE bronze.erp_cst_loc
(
	cst_id NVARCHAR (50),
	cst_crty NVARCHAR (50)
);

IF OBJECT_ID ('bronze.erp_cst_cat','U') IS NOT NULL
	DROP TABLE bronze.erp_cst_cat;

CREATE TABLE bronze.erp_cst_cat
(
	cat_id NVARCHAR (50),
	cat_type NVARCHAR (50),
	cat_subcat NVARCHAR (50),
	cat_maintenance NVARCHAR (50)
);
