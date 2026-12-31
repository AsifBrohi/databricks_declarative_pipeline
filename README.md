# Declarative Pipeline Demo
 
An end-to-end ecommerce pipeline on Databricks, built with declarative SQL and the medallion architecture.
 
Python classes generate JSON files for customers, products, orders and delivery status updates. The pipeline ingests those files incrementally, cleans them, and models them into dimension and fact tables.
 
**Stack:** Databricks Free Edition, Lakeflow Spark Declarative Pipelines (SQL), Unity Catalog, Python, Declarative Automation Bundles

## Architecture
![Pipeline architecture](architecture.png)

| Layer | Table type | Purpose | Tables |
|---|---|---|---|
| Bronze | Streaming table | Load the raw JSON files | `raw_customers`, `raw_products`, `raw_orders`, `raw_deliverystatus` |
| Silver | Streaming table | Clean and structure the raw records | `customers`, `products`, `orders`, `orderstatus` |
| Gold | Materialised view | Join and model data for analysis | `dim_customers`, `dim_products`, `dim_orders`, `fact_order_items`, `fact_delivery_status` |
 
### Why two table types?
 
- **Streaming tables (bronze and silver)** process each input record once. New files are picked up on each run without reprocessing old ones, which suits append-only data.
- **Materialised views (gold)** always reflect the current result of their query, so joins stay correct when upstream data changes. Databricks refreshes them incrementally where it can and recomputes them in full otherwise.
 
## Data generation
 
Two Python classes create the source data:
 
| Class | Generates |
|---|---|
| Ecommerce generator | Customer, product and order JSON files |
| Status update generator | Delivery status updates for orders |
 
Status updates have their own class because they arrive after an order is placed. New statuses can be generated and ingested without creating new orders.
 
## Project structure
```text
.
├── declarative_pipeline_demo/
│   ├── databricks.yml          # Bundle configuration and targets
│   └── transformation/
│       ├── bronze/             # Streaming tables: raw JSON ingestion
│       │   └── *.sql
│       ├── silver/             # Streaming tables: cleaned data
│       │   └── *.sql
│       └── gold/               # Materialised views: dimensions and facts
│           └── *.sql
├── notebooks/                  # Python classes that generate the JSON files
└── README.md
```
 
Execution order is not defined anywhere in the project. Databricks works it out from the references between tables.
## SQL patterns
 
Simplified examples of the pattern used in each layer.
 
**Bronze:** ingest new files from the volume
 
```sql
CREATE OR REFRESH STREAMING TABLE raw_customers
AS SELECT *
FROM STREAM read_files(
  '/Volumes/<catalog>/<schema>/<volume>/customers/',
  format => 'json'
);
```
 
**Silver:** read incrementally from bronze
 
```sql
CREATE OR REFRESH STREAMING TABLE customers
AS SELECT ...
FROM STREAM raw_customers;
```
 
**Gold:** model the cleaned data
 
```sql
CREATE OR REFRESH MATERIALIZED VIEW dim_customers
AS SELECT ...
FROM customers;
```
 
## Getting started
 
### Prerequisites
 
- A Databricks workspace with Unity Catalog (Free Edition works)
- The [Databricks CLI](https://docs.databricks.com/dev-tools/cli/install.html)
- A Unity Catalog volume for the JSON files
 
### Run the pipeline
 
1. Log in to your workspace:
 
   ```bash
   databricks auth login --host <workspace-url>
   ```
 
2. Run the ecommerce generator, then the status update generator, to write JSON files to the volume.
 
3. Validate and deploy the bundle:
 
   ```bash
   databricks bundle validate --target dev
   databricks bundle deploy --target dev
   ```
 
4. Run the pipeline, using its resource key from the bundle configuration:
 
   ```bash
   databricks bundle run <pipeline_resource_key> --target dev
   ```
 
To see incremental processing, generate more files and run the pipeline again. The bronze tables' output records will count only the newly ingested rows.
 
## Possible improvements
 
- Add data quality expectations, such as non-null keys and valid order statuses
- Track customer and product history with `AUTO CDC` (SCD Type 2)
- Add a schedule to the Databricks job so data refreshes automatically:
 
  | Source data | New files | Job schedule |
  |---|---|---|
  | Customers, products, orders | Every 10 minutes | Every 10 minutes |
  | Delivery status | Every 30 minutes | Picked up by the next 10-minute run |
 
  One triggered serverless job covers both. Streaming tables only process new files, so runs with no delivery updates add no delivery rows. Continuous mode would only be worth its always-on compute if the data had to be fresh within seconds.
- Add a dashboard on top of the gold layer

## References
I learned the concepts behind this project (streaming tables, materialised views and change data capture) from the free Databricks Academy course [Build Data Pipelines with Lakeflow Spark Declarative Pipelines](https://www.databricks.com/training/catalog/build-data-pipelines-with-lakeflow-spark-declarative-pipelines-2965).

The project itself is my own work, including the Python data generators and the design of the gold layer: customer, product and order dimensions with two fact tables.
 
## Author
 
**Asif Brohi**, Data Engineer
 
[github.com/AsifBrohi](https://github.com/AsifBrohi)
 