CREATE OR REFRESH STREAMING TABLE dev.databricks_demo_bronze.raw_deliverystatus AS
SELECT 
    *,
    current_timestamp() as processing_time,
    _metadata.file_name AS source_file 
FROM STREAM read_files(
  "/Volumes/dev/databricks_demo_bronze/json_files/deliverystatus/",
  format => 'json',
  multiline => true
);
