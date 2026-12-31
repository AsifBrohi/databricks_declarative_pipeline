CREATE OR REFRESH STREAMING TABLE dev.databricks_demo_bronze.raw_products AS
SELECT
    *,
    current_timestamp as processing_time,
    _metadata.file_name AS source_file 
FROM STREAM read_files(
    "/Volumes/dev/databricks_demo_bronze/json_files/products/",
    format => 'json',
    multiLine => true
);