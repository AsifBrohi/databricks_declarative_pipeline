CREATE OR REFRESH STREAMING TABLE dev.databricks_demo_bronze.raw_customers AS
SELECT 
    *,
    current_timestamp AS processing_time,
    _metadata.file_name as source_file 
FROM STREAM read_files(
  "/Volumes/dev/databricks_demo_bronze/json_files/customers/",
  format => 'json'
);
