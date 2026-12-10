USE olist_ecommerce;

-- Create staging table
DROP TABLE IF EXISTS geolocation_staging;

CREATE TABLE geolocation_staging (
    geolocation_zip_code_prefix VARCHAR(20),
    geolocation_lat VARCHAR(30),
    geolocation_lng VARCHAR(30),
    geolocation_city VARCHAR(100),
    geolocation_state VARCHAR(10)
);

-- Import CSV data
LOAD DATA LOCAL INFILE
'F:/DA Projects/Ecommerce_SQL_PowerBI_Analysis/Dataset/Raw/olist_geolocation_dataset.csv'
INTO TABLE geolocation_staging
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(
    geolocation_zip_code_prefix,
    geolocation_lat,
    geolocation_lng,
    geolocation_city,
    geolocation_state
);

-- Verify imported row count
SELECT COUNT(*) AS total_staging_geolocation
FROM geolocation_staging;

-- Preview records
SELECT *
FROM geolocation_staging
LIMIT 10;


-- Check missing values
SELECT
    SUM(geolocation_zip_code_prefix IS NULL
        OR TRIM(geolocation_zip_code_prefix) = '') AS missing_zip_codes,

    SUM(geolocation_lat IS NULL
        OR TRIM(geolocation_lat) = '') AS missing_latitudes,

    SUM(geolocation_lng IS NULL
        OR TRIM(geolocation_lng) = '') AS missing_longitudes,

    SUM(geolocation_city IS NULL
        OR TRIM(geolocation_city) = '') AS missing_cities,

    SUM(geolocation_state IS NULL
        OR TRIM(geolocation_state) = '') AS missing_states
FROM geolocation_staging;

-- Check invalid latitude and longitude values
SELECT
    SUM(
        CAST(geolocation_lat AS DECIMAL(12,8)) NOT BETWEEN -90 AND 90
    ) AS invalid_latitudes,

    SUM(
        CAST(geolocation_lng AS DECIMAL(12,8)) NOT BETWEEN -180 AND 180
    ) AS invalid_longitudes
FROM geolocation_staging;


INSERT INTO geolocation (
    geolocation_zip_code_prefix,
    geolocation_lat,
    geolocation_lng,
    geolocation_city,
    geolocation_state
)
SELECT
    CAST(geolocation_zip_code_prefix AS UNSIGNED),
    CAST(geolocation_lat AS DECIMAL(10,7)),
    CAST(geolocation_lng AS DECIMAL(10,7)),
    TRIM(geolocation_city),
    UPPER(TRIM(geolocation_state))
FROM geolocation_staging
WHERE geolocation_zip_code_prefix REGEXP '^[0-9]+$'
  AND geolocation_lat REGEXP '^-?[0-9]+(\\.[0-9]+)?$'
  AND geolocation_lng REGEXP '^-?[0-9]+(\\.[0-9]+)?$';
  
  SELECT COUNT(*) AS final_geolocation_records
FROM geolocation;

SELECT *
FROM geolocation
LIMIT 10;