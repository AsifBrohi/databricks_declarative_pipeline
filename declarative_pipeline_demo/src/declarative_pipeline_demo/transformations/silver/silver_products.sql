CREATE OR REFRESH STREAMING TABLE dev.databricks_demo_silver.products
SELECT
    DISTINCT
    product_id,
    product_name,
    category as product_category,
    sku,
    unit_price,
    stock_quantity
FROM stream dev.databricks_demo_bronze.raw_products
