select customer_key,count(*) from gold.dim_customers group by customer_key having count(*)>1;

select distinct gender from gold.dim_customers;



--dimension silver
select prd_id,count(*) from (
select pi.prd_id,pi.cat_id,pi.prd_key,pi.prd_nm,pi.prd_cost,pi.prd_line,pi.prd_start_dt,
pc.id,pc.cat,pc.subcat,pc.maintenance
from silver.crm_prd_info pi left join silver.erp_px_cat_g1v2 pc on pc.id=pi.cat_id where pi.prd_end_date is null)r
group by prd_id having count(*)>1;
;

--fact sales

select * from gold.fact_sales fs left join gold.dim_customers c on c.customer_key=fs.customer_key where fs.customer_key is null;

select * from gold.fact_sales fs left join gold.dim_products p on p.product_key=fs.product_key where fs.product_key is null


select * from gold.fact_sales;
