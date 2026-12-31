CREATE OR REFRESH STREAMING TABLE dev.databricks_demo_silver.customers 
(
  CONSTRAINT valid_customer EXPECT (customer_id IS NOT NULL) ON VIOLATION DROP ROW,
  CONSTRAINT valid_order EXPECT (full_address IS NOT NULL) ON VIOLATION DROP ROW
)
AS
SELECT 
  customer_id,
  name as customer_name,
  address as full_address,
  city, 
  country,
  email,
  phone,
  processing_time
FROM STREAM dev.databricks_demo_bronze.raw_customers;