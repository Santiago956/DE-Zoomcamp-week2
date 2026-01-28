
# DE Zoomcamp Week 2 - Data Pipeline & Data Warehousing

## Overview
This project demonstrates building a data pipeline for NYC taxi data using **Google Cloud Platform (GCP)** services and **Kestra** orchestration tool. The pipeline downloads, processes, and loads both Yellow and Green taxi trip data into BigQuery.

## Architecture

### Components
- **Kestra**: Workflow orchestration and scheduling
- **Google Cloud Storage (GCS)**: Data lake for storing CSV files
- **Google BigQuery**: Data warehouse for analytics
- **Docker Compose**: Local development environment with PostgreSQL and pgAdmin
- **Kestra PostgreSQL**: Backend database for Kestra metadata

## Workflow: `ingest_gcp_scheduled.yaml`

### Key Features
- **Scheduled ingestion**: Automatically runs on the 1st of each month
    - Green taxi: 9 AM EST
    - Yellow taxi: 10 AM EST
- **Dynamic processing**: Supports both yellow and green taxi data
- **Data deduplication**: Uses MD5 hash on key trip attributes to prevent duplicates
- **Idempotent MERGE**: Only inserts new unique records into BigQuery

### Pipeline Steps
1. **Extract**: Download gzipped CSV from NYC TLC Data repository
2. **Upload**: Store to GCS
3. **Create External Table**: Reference CSV in BigQuery
4. **Transform**: Generate unique row IDs and add metadata
5. **Merge**: Upsert into main taxi_tripdata table
6. **Cleanup**: Remove temporary execution files

## Queries (`gcp.sql`)

### Question 3: Yellow Taxi Row Count (2020)
```sql
SELECT COUNT(unique_row_id) AS rows_count
FROM `pj-ny-taxi-data.zoomcamp.yellow_tripdata`
WHERE EXTRACT(YEAR FROM tpep_pickup_datetime) = 2020;
```

### Question 4: Green Taxi Row Count (2020)
```sql
SELECT COUNT(unique_row_id) AS rows_count
FROM `pj-ny-taxi-data.zoomcamp.green_tripdata`
WHERE EXTRACT(YEAR FROM lpep_pickup_datetime) = 2020;
```

### Question 5: Yellow Taxi Row Count (March 2021)
```sql
SELECT COUNT(*) AS rows_count
FROM `pj-ny-taxi-data.zoomcamp.yellow_tripdata`
WHERE EXTRACT(YEAR FROM tpep_pickup_datetime) = 2021
    AND EXTRACT(MONTH FROM tpep_pickup_datetime) = 3;
```

## Setup

### Prerequisites
- Docker & Docker Compose
- GCP Project with BigQuery and GCS enabled
- Service account credentials

### Local Environment
```bash
docker-compose up -d
```

### Configuration
1. Set environment variables in `.env_encoded` for Kestra:
    - `GCP_SERVICE_ACCOUNT` (base64 encoded)
2. Add the following variables in the KV store on the Kestra UI:
    - `GCP_PROJECT_ID`
    - `GCP_DATASET`
    - `GCP_BUCKET_NAME`
    - `GCP_LOCATION`
    ### Repository Structure
    ```
    /DE-Zoomcamp-week2
    │
    ├── README.md
    ├── .env_encoded # don't commit
    ├── flow/
    │   └── ingest_gcp_scheduled.yaml
    ├── keys/
    │   └── service-account.json  # don't commit
    └── queries/
        └── gcp.sql
    ```

2. Access Kestra UI: `http://localhost:8080`
3. Access pgAdmin: `http://localhost:8085`

## Data Schema

### Yellow Taxi Table
- VendorID, tpep_pickup_datetime, tpep_dropoff_datetime
- passenger_count, trip_distance, RatecodeID
- fare_amount, tip_amount, total_amount
- Partitioned by `DATE(tpep_pickup_datetime)`

### Green Taxi Table
- Similar to yellow with `lpep_*` timestamps
- Additional fields: trip_type, ehail_fee
- Partitioned by `DATE(lpep_pickup_datetime)`
