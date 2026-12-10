USE olist_ecommerce;

CREATE TABLE IF NOT EXISTS geolocation_staging (
    geolocation_zip_code_prefix VARCHAR(20),
    geolocation_lat VARCHAR(30),
    geolocation_lng VARCHAR(30),
    geolocation_city VARCHAR(100),
    geolocation_state VARCHAR(10)
);
LOAD DATA LOCAL INFILE
'F:/DA Projects/Ecommerce_SQL_PowerBI_Analysis/Dataset/Raw/olist_geolocation_dataset.csv'
INTO TABLE geolocation_staging
CHARACTER SET utf8mb4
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
SELECT COUNT(*) AS total_geolocation_records
FROM geolocation_staging;

SELECT *
FROM geolocation_staging
LIMIT 10;

SELECT
    SUM(geolocation_zip_code_prefix IS NULL) AS missing_zip,
    SUM(geolocation_lat IS NULL) AS missing_latitude,
    SUM(geolocation_lng IS NULL) AS missing_longitude,
    COUNT(DISTINCT geolocation_zip_code_prefix) AS unique_zip_prefixes
FROM geolocation_staging;


INSERT INTO geolocation (
    geolocation_zip_code_prefix,
    geolocation_lat,
    geolocation_lng,
    geolocation_city,
    geolocation_state
)
SELECT
    CAST(NULLIF(TRIM(geolocation_zip_code_prefix), '') AS UNSIGNED),
    CAST(NULLIF(TRIM(geolocation_lat), '') AS DECIMAL(10,7)),
    CAST(NULLIF(TRIM(geolocation_lng), '') AS DECIMAL(10,7)),
    TRIM(geolocation_city),
    TRIM(geolocation_state)
FROM geolocation_staging;