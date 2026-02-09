-- Module 3 Homework: Data Warehousing & BigQuery
-- Yellow Taxi Trip Records January 2024 - June 2024

-- =====================================================
-- SETUP: Create External Table
-- =====================================================
CREATE OR REPLACE EXTERNAL TABLE `your-project-id.your-dataset.yellow_taxi_external`
OPTIONS (
  format = 'PARQUET',
  uris = ['gs://your-bucket-name/yellow_tripdata_2024-*.parquet']
);

-- =====================================================
-- SETUP: Create Materialized (Regular) Table
-- =====================================================
CREATE OR REPLACE TABLE `your-project-id.your-dataset.yellow_taxi_materialized` AS
SELECT * FROM `your-project-id.your-dataset.yellow_taxi_external`;

-- =====================================================
-- Question 1: Counting records
-- Answer: 20,332,093
-- =====================================================
SELECT COUNT(*) as total_records
FROM `your-project-id.your-dataset.yellow_taxi_materialized`;

-- =====================================================
-- Question 2: Data read estimation
-- Answer: 0 MB for the External Table and 155.12 MB for the Materialized Table
-- =====================================================
-- Query on External Table (check bytes processed in query details)
SELECT COUNT(DISTINCT PULocationID) as distinct_pickup_locations
FROM `your-project-id.your-dataset.yellow_taxi_external`;

-- Query on Materialized Table (check bytes processed in query details)
SELECT COUNT(DISTINCT PULocationID) as distinct_pickup_locations
FROM `your-project-id.your-dataset.yellow_taxi_materialized`;

-- =====================================================
-- Question 3: Understanding columnar storage
-- Answer: BigQuery is a columnar database, and it only scans the specific 
-- columns requested in the query. Querying two columns (PULocationID, DOLocationID) 
-- requires reading more data than querying one column (PULocationID), leading to 
-- a higher estimated number of bytes processed.
-- =====================================================
-- Query with one column
SELECT PULocationID
FROM `your-project-id.your-dataset.yellow_taxi_materialized`;

-- Query with two columns
SELECT PULocationID, DOLocationID
FROM `your-project-id.your-dataset.yellow_taxi_materialized`;

-- =====================================================
-- Question 4: Counting zero fare trips
-- Answer: 128,210
-- =====================================================
SELECT COUNT(*) as zero_fare_trips
FROM `your-project-id.your-dataset.yellow_taxi_materialized`
WHERE fare_amount = 0;

-- =====================================================
-- Question 5: Partitioning and clustering
-- Answer: Partition by tpep_dropoff_datetime and Cluster on VendorID
-- =====================================================
CREATE OR REPLACE TABLE `your-project-id.your-dataset.yellow_taxi_partitioned_clustered`
PARTITION BY DATE(tpep_dropoff_datetime)
CLUSTER BY VendorID AS
SELECT * FROM `your-project-id.your-dataset.yellow_taxi_materialized`;

-- =====================================================
-- Question 6: Partition benefits
-- Answer: 310.24 MB for non-partitioned table and 26.84 MB for the partitioned table
-- =====================================================
-- Query on non-partitioned (materialized) table
SELECT DISTINCT VendorID
FROM `your-project-id.your-dataset.yellow_taxi_materialized`
WHERE DATE(tpep_dropoff_datetime) BETWEEN '2024-03-01' AND '2024-03-15';

-- Query on partitioned table
SELECT DISTINCT VendorID
FROM `your-project-id.your-dataset.yellow_taxi_partitioned_clustered`
WHERE DATE(tpep_dropoff_datetime) BETWEEN '2024-03-01' AND '2024-03-15';

-- =====================================================
-- Question 7: External table storage
-- Answer: GCP Bucket
-- =====================================================
-- External tables store data in GCS buckets, not in BigQuery storage

-- =====================================================
-- Question 8: Clustering best practices
-- Answer: False
-- =====================================================
-- It's NOT always best practice to cluster. Clustering is beneficial for:
-- - Large tables (>1GB)
-- - Queries that filter or aggregate on specific columns
-- - When query patterns are predictable
-- Small tables or tables with unpredictable query patterns may not benefit

-- =====================================================
-- Question 9: Understanding table scans
-- =====================================================
SELECT COUNT(*) 
FROM `your-project-id.your-dataset.yellow_taxi_materialized`;

-- This query will estimate 0 MB because COUNT(*) only needs to read 
-- metadata (table statistics) rather than scanning the actual data.
-- BigQuery maintains row count metadata for tables.
