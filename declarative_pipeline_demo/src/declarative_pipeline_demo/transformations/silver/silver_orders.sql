CREATE OR REFRESH STREAMING TABLE dev.databricks_demo_silver.orders
(
  CONSTRAINT valid_status EXPECT (status IN ('shipped', 'pending', 'paid', 'delivered', 'cancelled')),
  CONSTRAINT valid_customer EXPECT (customer_id IS NOT NULL) ON VIOLATION DROP ROW,
  CONSTRAINT valid_order EXPECT (order_id IS NOT NULL) ON VIOLATION DROP ROW
)
AS
WITH orders AS (
  SELECT
    order_id,
    customer_id,
    explode(items) AS item,
    shipping_address,
    status,
    total,
    order_date,
    processing_time  
  FROM STREAM dev.databricks_demo_bronze.raw_orders
)
SELECT *
FROM orders;