USE [DataWarehouse]
GO
/****** Object:  StoredProcedure [silver].[load_silver]    Script Date: 06-12-2026 12:40:32 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
ALTER   procedure [silver].[load_silver] as
begin
begin try
    declare @batch_st datetime;
	declare @batch_end datetime;
	declare @tbl_st datetime;
	declare @tbl_end datetime;
	set @batch_st=getdate();
	print('------Loading Silver Layer--------');
	print('Truncating crm_cust_info');
	set @tbl_st=getdate();
	truncate table silver.crm_cust_info;
	print('Loading crm_cust_info');
	insert into silver.crm_cust_info(cst_id,cst_key,cst_firstname,cst_lastname,cst_marital_status,cst_gndr,cst_created_date)
	select cst_id,cst_key,trim(cst_firstname) as cst_firstname,trim(cst_lastname) as cst_lastname,
	case when trim(upper(cst_marital_status))='M' then 'Married' when trim(upper(cst_marital_status))='S' then  'Single'
	else 'n/a' end as cst_marital_status,
	case when trim(upper(cst_gndr))='M' then 'Male' when trim(upper(cst_gndr))='F' then  'Female'
	else 'n/a' end as cst_gndr,
	cst_created_date
	from (
	select ci.*,ROW_NUMBER() over (partition by cst_id order by cst_created_date desc) as 
	rk from bronze.crm_cust_info ci) res where res.rk=1 and res.cst_id is not null;
	set @tbl_end=getdate();
	print 'Duration to load silver.crm_cust_info:'+ cast(datediff(second,@tbl_st,@tbl_end) as varchar);
	--crm_prd_info
	print('Truncating crm_prd_info');
	set @tbl_st=getdate();
	truncate table silver.crm_prd_info;
	print('Loading crm_prd_info');
	insert into silver.crm_prd_info ( prd_id,cat_id,prd_key,prd_nm,prd_cost,prd_line,prd_start_dt,prd_end_date)
	select prd_id,replace(substring(prd_key,1,5),'-','_') as cat_id,substring(prd_key,7) as prd_key,prd_nm,isnull(prd_cost,0) as prd_cost,
	case trim(upper(prd_line)) when 'R' then 'Road' when 'S' then 'Other Sales' when 'M' then 'Mountains' when 'T' then 'Touring' end as 
	prd_line,cast(prd_start_dt as date) as prd_start_dt,
	cast(lead(prd_start_dt) over( partition by prd_key order by prd_start_dt)-1 as date) as prd_end_date
	from bronze.crm_prd_info;
	set @tbl_end=getdate();
    print 'Duration to load silver.crm_prd_info:'+ cast(datediff(second,@tbl_st,@tbl_end) as varchar);
	print('Truncating crm_sales_details');
	set @tbl_st=getdate();
	truncate table silver.crm_sales_details;
	print('Loading crm_sales_details');

	insert into silver.crm_sales_details (sls_ord_num,sls_prd_key,sls_cust_id,sls_order_dt,sls_ship_dt,sls_due_dt,
	sls_sales,sls_quality,sls_price)
	select sls_ord_num,sls_prd_key,sls_cust_id,case when len(sls_order_dt)<>8 or sls_order_dt=0 then null else 
	cast(cast(sls_order_dt as varchar) as date) end as sls_order_dt,
	case when len(sls_ship_dt)<>8 or sls_ship_dt=0 then null else 
	cast(cast(sls_ship_dt as varchar) as date) end as sls_ship_dt,
	case when len(sls_due_dt)<>8 or sls_due_dt=0 then null else 
	cast(cast(sls_due_dt as varchar) as date) end as sls_due_dt,
	case when sls_sales<=0 or sls_sales is null or sls_sales<>abs(sls_price) *sls_quality
	then sls_price*sls_quality else sls_sales end as sls_sales,
	sls_quality,
	case when sls_price<=0 or sls_sales is null or sls_price<> sls_sales/nullif(sls_quality,0)
	then sls_sales/nullif(sls_quality,0) else sls_price end as sls_price
	from bronze.crm_sales_details; 
	set @tbl_end=getdate();
    print 'Duration to load silver.crm_sales_details:'+ cast(datediff(second,@tbl_st,@tbl_end) as varchar);

	print('Truncating erp_cust_az12');
	set @tbl_st=getdate();
	truncate table silver.erp_cust_az12;
	print('Loading erp_cust_az12');

	insert into silver.erp_cust_az12(cid,bdate,gen)
	select case when cid like 'NAS%' then SUBSTRING(cid,4)
	else cid end as cid,
	case when bdate> GETDATE() then null else bdate end as bdate, case when trim(upper(gen)) in ('F','FEMALE') 
	then 'Female'
	when trim(upper(gen)) in ('M','MALE') then 'Male'
	else
	'n/a' end as gen
	from bronze.erp_cust_az12 where cid not in (select cst_key from silver.crm_cust_info);
	set @tbl_end=getdate();
    print 'Duration to load silver.erp_cust_az12:'+ cast(datediff(second,@tbl_st,@tbl_end) as varchar);

	print('Truncating erp_loc_a101');
	set @tbl_st=getdate();
	truncate table silver.erp_loc_a101;
	print('Loading erp_loc_a101');

	insert into silver.erp_loc_a101 (cid,cntry)  
	select REPLACE(cid,'-','') as cid,case when trim(cntry) in ('DE','Germany') then 'Germany'
	when trim(cntry) in ('US','United States') then 'United States'
	when trim(cntry)='' or cntry is null then 'n/a' end as cntry
	from bronze.erp_loc_a101;
	set @tbl_end=getdate();
    print 'Duration to load silver.erp_loc_a101:'+ cast(datediff(second,@tbl_st,@tbl_end) as varchar);

	print('Truncating erp_px_cat_g1v2');
	set @tbl_st=getdate();
	truncate table silver.erp_px_cat_g1v2;
	print('Loading erp_px_cat_g1v2');

	insert into silver.erp_px_cat_g1v2 (id,cat,subcat,maintenance)
	select * from bronze.erp_px_cat_g1v2;
	set @tbl_end=getdate();
	set @batch_end=GETDATE();
    print 'Duration to load silver.erp_px_cat_g1v2:'+ cast(datediff(second,@tbl_st,@tbl_end) as varchar);
	print 'Duration to load entire silver layer:' + cast(datediff(second,@batch_st,@batch_end) as varchar);
	end try
	begin catch
	 print'Error occured during load of silver layer';
     print'err-msg'+error_message();
     print 'err-number'+cast(error_number() as nvarchar);
     PRINT 'err line: ' + CAST(ERROR_LINE() AS VARCHAR(10));
	end catch
end
