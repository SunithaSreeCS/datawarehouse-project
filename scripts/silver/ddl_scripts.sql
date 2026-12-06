---building silver layer

if object_id('silver.crm_cust_info ','U') is not null
   drop table silver.crm_cust_info;
create table silver.crm_cust_info 
(cst_id int,
cst_key nvarchar(50),
cst_firstname nvarchar(20),
cst_lastname nvarchar(50),
cst_marital_status nvarchar(50),
cst_gndr nvarchar(50),
cst_created_date date,
dwh_created_date datetime2 default getdate());
go
if object_id('silver.crm_prd_info ','U') is not null
   drop table silver.crm_prd_info;
create table silver.crm_prd_info(prd_id int,prd_key nvarchar(50),
prd_nm nvarchar(50),prd_cost int,prd_line nvarchar(50),prd_start_dt datetime,
prd_end_date datetime,dwh_created_date datetime2 default getdate());
go
if object_id('silver.crm_sales_details ','U') is not null
   drop table silver.crm_sales_details;
create table silver.crm_sales_details(sls_ord_num nvarchar(20),
sls_prd_key nvarchar(20),sls_cust_id int,sls_order_dt date,sls_ship_dt date,
sls_due_dt date,
sls_sales int,sls_quality int
,sls_price int,dwh_created_date datetime2 default getdate());
go
if object_id('silver.erp_cust_az12 ','U') is not null
   drop table silver.erp_cust_az12;
create table silver.erp_cust_az12(cid nvarchar(20),bdate date,gen nvarchar(20),dwh_created_date datetime2 default getdate());
go
if object_id('silver.erp_loc_a101 ','U') is not null
   drop table silver.erp_loc_a101;
create table silver.erp_loc_a101(cid nvarchar(20),cntry nvarchar(20),dwh_created_date datetime2 default getdate());
go
if object_id('silver.erp_px_cat_g1v2 ','U') is not null
   drop table silver.erp_px_cat_g1v2;
create table silver.erp_px_cat_g1v2(id nvarchar(10),cat nvarchar(50),subcat nvarchar(100),
maintenance nvarchar(10),dwh_created_date datetime2 default getdate());
go
IF OBJECT_ID ('silver.crm_prd_info','U') is not null
drop table silver.crm_prd_info;
create table silver.crm_prd_info(prd_id int,cat_id nvarchar(10),prd_key nvarchar(50),
prd_nm nvarchar(50),prd_cost int,prd_line nvarchar(50),prd_start_dt date,
prd_end_date date,dwh_created_date datetime2 default getdate());



