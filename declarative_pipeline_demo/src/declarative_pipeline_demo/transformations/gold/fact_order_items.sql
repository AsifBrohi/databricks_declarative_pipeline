CREATE OR REFRESH MATERIALIZED VIEW dev.databricks_demo_gold.fact_order_items AS
WITH ranked_items AS (
    SELECT 
        *,
        row_number() OVER (
            PARTITION BY order_id 
            ORDER BY product_id -- Use an updated_at or line_id column if available for deterministic ordering
        ) AS line_num

    FROM dev.databricks_demo_silver.orders
)
SELECT 
    md5(concat_ws('-', cast(ri.order_id AS STRING), cast(ri.line_num AS STRING))) AS order_line_sk,
    dom.order_sk,
    dom.customer_sk,
    p.product_sk,
    ri.quantity,
    p.unit_price,
    ri.quantity * p.unit_price AS line_total,
    dom.order_date,
    ri.line_num

FROM ranked_items ri
LEFT JOIN dev.databricks_demo_gold.dim_orders dom on dom.order_bk = ri.order_id
LEFT JOIN dev.databricks_demo_gold.dim_products p on p.product_bk =ri.product_id