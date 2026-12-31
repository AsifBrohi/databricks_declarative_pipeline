CREATE OR REFRESH MATERIALIZED VIEW dev.databricks_demo_gold.dim_orders AS
SELECT
    DISTINCT
    md5(o.order_id) as order_sk,
    o.order_id as order_bk,
    c.customer_sk,
    o.total as total_amount,
    o.order_date
FROM dev.databricks_demo_silver.orders o
LEFT JOIN dev.databricks_demo_gold.dim_customers c ON c.customer_bk=o.customer_id