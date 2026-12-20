--Check from nulls or Duplicates in Primary Key

Select cst_id, count(*) as Count_ 
from silver.crm_cst_info
group by cst_id
having count(*)>1 or cst_id is null;

--Check for unwanted spaces in all string values

Select cst_firstname
from silver.crm_cst_info
where cst_firstname != TRIM(cst_firstname);

Select cst_lastname
from silver.crm_cst_info
where cst_lastname != TRIM(cst_lastname);

Select cst_gndr
from silver.crm_cst_info
where cst_gndr != TRIM(cst_gndr);

-- Data Standardization and Consistency

Select distinct cst_material_status
from silver.crm_cst_info

Select * from silver.crm_cst_info