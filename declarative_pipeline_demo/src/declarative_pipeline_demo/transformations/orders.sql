CREATE OR REFRESH STREAMING TABLE dev.databricks_demo_bronze.raw_orders AS 
SELECT
  *,
  current_timestamp() as processing_time,
  _metadata.file_name AS source_file 
FROM STREAM read_files(
  "/Volumes/dev/databricks_demo_bronze/json_files/orders/",
  format => 'json'
);

-- silver table 

-- CREATE OR REFRESH STREAMING TABLE dev.databricks_demo_silver.orders AS 
--   (
--     CONSTRAINT order_status EXPECT (order_status IN ('shipped','pending','paid','delivered','cancelled')),
--     CONSTRAINT order_id EXPECT (order_customer_id IS NOT NULL) ON VIOLATION DROP ROW
   
--   )
-- SELECT
--   order_id,
--   customer_id,
--   order_date,
--   order_status,
--   processing_time  
-- FROM STREAM dev.databricks_demo_bronze.raw_orders;
