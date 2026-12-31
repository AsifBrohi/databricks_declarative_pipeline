CREATE OR REFRESH MATERIALIZED VIEW dev.databricks_demo_gold.dim_customers AS 
SELECT 
    md5(customer_id) as customer_sk,
    customer_id as customer_bk,
    customer_name,
    full_address as customer_address,
    city as customer_city,
    TRIM(regexp_extract(UPPER(full_address), '([A-Z]{1,2}[0-9][A-Z0-9]? ?[0-9][A-Z]{2})', 1)) AS customer_postcode,
    email as customer_email,
    phone as customer_phone,
    country
FROM dev.databricks_demo_silver.customers