CREATE OR REFRESH MATERIALIZED VIEW dev.databricks_demo_gold.dim_product_categories AS
SELECT 
    md5(product_category) AS product_category_sk,
    product_id as product_bk,
    product_category
FROM dev.databricks_demo_silver.products