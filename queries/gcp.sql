-- Question 3. How many rows are there for the Yellow Taxi data for all CSV files in the year 2020? (1 point) 
SELECT 
    COUNT(unique_row_id) AS rows_count -- for some reason, using * here costs less MB than using unique_row_id
FROM `pj-ny-taxi-data.zoomcamp.yellow_tripdata` 
WHERE EXTRACT(YEAR FROM tpep_pickup_datetime) = 2020;

--- Question 4. How many rows are there for the Green Taxi data for all CSV files in the year 2020?
SELECT 
    COUNT(unique_row_id) AS rows_count -- for some reason, using * here costs less MB than using unique_row_id
FROM `pj-ny-taxi-data.zoomcamp.green_tripdata` 
WHERE EXTRACT(YEAR FROM lpep_pickup_datetime) = 2020;

--- Question 5. How many rows are there for the Yellow Taxi data for the March 2021 CSV file?
SELECT 
    COUNT(*) AS rows_count -- for some reason, using * here costs less MB than using unique_row_id
FROM `pj-ny-taxi-data.zoomcamp.yellow_tripdata` 
WHERE EXTRACT(YEAR FROM tpep_pickup_datetime) = 2021
  AND EXTRACT(MONTH FROM tpep_pickup_datetime) = 3;