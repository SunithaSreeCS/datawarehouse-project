--quality check in silver layer

select cst_id,count(*) from silver.crm_cust_info group by cst_id having count(*)>1 or cst_id is null;

select * from silver.crm_cust_info where trim(cst_firstname)<>cst_firstname;

select * from silver.crm_cust_info where trim(cst_lastname)<>cst_lastname;

select distinct cst_gndr from silver.crm_cust_info;

select distinct cst_marital_status from silver.crm_cust_info;

select * from silver.crm_cust_info;

select prd_id,count(*) from silver.crm_prd_info group by prd_id having count(*)>1 or prd_id is null;

select * from silver.crm_prd_info where trim(prd_key)<>prd_key;

select * from silver.crm_prd_info where trim(prd_nm)<>prd_nm;

select distinct prd_line from silver.crm_prd_info;

select * from silver.crm_prd_info where prd_start_dt >prd_end_date;

select * from silver.crm_prd_info where prd_cost<0 or prd_cost is null;


select * from silver.crm_prd_info;

----

select * from bronze.crm_sales_details;

select * from bronze.crm_sales_details where sls_ord_num is null;

select * from bronze.crm_sales_details where trim(sls_ord_num) <> sls_ord_num;
 
select * from bronze.crm_sales_details where trim(sls_prd_key) <> sls_prd_key;

select * from bronze.crm_sales_details where sls_cust_id not in (select cst_id from silver.crm_cust_info);
select * from bronze.crm_sales_details where sls_prd_key not in (select prd_key from silver.crm_prd_info);

select * from bronze.crm_sales_details where sls_order_dt> sls_due_dt or sls_order_dt> sls_ship_dt;

select * from silver.crm_sales_details where len(sls_order_dt)<>8 or len(sls_due_dt)<>8 or len(sls_ship_dt)<>8;

select sls_price,sls_quality,sls_sales from bronze.crm_sales_details where sls_price<0 or sls_price is null or sls_quality<0 or sls_quality is null or 
sls_sales is null or sls_sales<0;


------

select * from silver.erp_cust_az12;


select case when cid like 'NAS%' then SUBSTRING(cid,4)
else cid end as cid,
case when bdate> GETDATE() then null else bdate end as bdate, case when trim(upper(gen)) in ('F','FEMALE') 
then 'Female'
when trim(upper(gen)) in ('M','MALE') then 'Male'
else
'n/a' end as gen
from bronze.erp_cust_az12 where cid not in (select cst_key from silver.crm_cust_info);




select * from INFORMATION_SCHEMA.COLUMNS where TABLE_NAME in ('ERP_CUST_AZ12');



select distinct cntry from bronze.erp_loc_a101;
select REPLACE(cid,'-','') as cid,case when trim(cntry) in ('DE','Germany') then 'Germany'
when trim(cntry) in ('US','United States') then 'United States'
when trim(cntry)='' or cntry is null then 'n/a' end as cntry
from bronze.erp_loc_a101;

select REPLACE(cid,'-','') as cid,case when trim(cntry) in ('DE','Germany') then 'Germany'
when trim(cntry) in ('US','United States') then 'United States'
when trim(cntry)='' or cntry is null then 'n/a' end as cntry
from bronze.erp_loc_a101 where REPLACE(cid,'-','') not in (select cst_key from silver.crm_cust_info);


select * from silver.crm_prd_info;
select * from silver.erp_px_cat_g1v2 where id not in (select cat_id from silver.crm_prd_info);

select * from silver.erp_px_cat_g1v2 where  trim(cat)<>cat or  trim(subcat)<>subcat or trim(maintenance)<>maintenance;

select * from silver.erp_px_cat_g1v2;

--golden layer

select cst_id,count(*) from (
select ci.cst_id,ci.cst_key,ci.cst_firstname,ci.cst_lastname,ci.cst_marital_status,
ci.cst_gndr,ci.cst_created_date,ca.bdate,cl.cntry from silver.crm_cust_info ci
left join silver.erp_cust_az12 ca on ci.cst_key=ca.cid left join silver.erp_loc_a101 cl on ci.cst_key=cl.cid)a group by cst_id having count(*)>1;
