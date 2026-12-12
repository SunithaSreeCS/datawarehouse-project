
create view gold.dim_customers as
select row_number() over (order by cst_id) as customer_key,ci.cst_id as customer_id,ci.cst_key as customer_number,ci.cst_firstname as first_name,ci.cst_lastname
as last_name,ci.cst_marital_status as marital_status,
case when ci.cst_gndr<>'n/a' then cst_gndr else isnull(ca.gen,'n/a') end  as gender
,ci.cst_created_date as created_date,ca.bdate as birthday,cl.cntry as country from silver.crm_cust_info ci
left join silver.erp_cust_az12 ca on ci.cst_key=ca.cid left join silver.erp_loc_a101 cl on ci.cst_key=cl.cid;





create view gold.dim_products as 
select row_number() over(order by prd_id) as product_key,pi.prd_id as product_id,pi.prd_key as product_number,pi.prd_nm as product_name,pi.cat_id
as category_id,pc.cat as category_name,pc.subcat as sub_category_name,pc.maintenance
,pi.prd_cost as cost,pi.prd_line as product_line,pi.prd_start_dt as start_date
from silver.crm_prd_info pi left join silver.erp_px_cat_g1v2 pc on pc.id=pi.cat_id where pi.prd_end_date is null;--helps us to fetch latest cost




create view gold.fact_sales as
select
sd.sls_ord_num as order_number, 
c.customer_key,
p.product_key,
sd.sls_order_dt as order_date,
sd.sls_ship_dt as shipping_date,
sd.sls_due_dt as due_date,
sd.sls_sales as sales_amount,
sd.sls_quality as quantity,
sd.sls_price as price
from silver.crm_sales_details sd left join gold.dim_products p on p.product_number=sd.sls_prd_key left join gold.dim_customers c
on c.customer_id=sd.sls_cust_id;
