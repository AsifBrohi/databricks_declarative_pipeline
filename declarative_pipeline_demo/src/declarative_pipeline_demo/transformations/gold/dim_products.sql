CREATE OR REFRESH MATERIALIZED VIEW dev.databricks_demo_gold.dim_products AS 
SELECT
    md5(p.product_id) as product_sk,
    p.product_id as product_bk,
    pc.product_category_sk,
    p.product_name,
    p.stock_quantity,
    p.unit_price
FROM dev.databricks_demo_silver.products p
JOIN dev.databricks_demo_gold.dim_product_categories pc ON p.product_id=pc.product_bk
