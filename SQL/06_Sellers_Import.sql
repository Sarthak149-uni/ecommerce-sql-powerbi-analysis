USE olist_ecommerce;

CREATE TABLE IF NOT EXISTS sellers_staging (
    seller_id VARCHAR(50),
    seller_zip_code_prefix VARCHAR(20),
    seller_city VARCHAR(100),
    seller_state VARCHAR(10)
);

LOAD DATA LOCAL INFILE
'F:/DA Projects/Ecommerce_SQL_PowerBI_Analysis/Dataset/Raw/olist_sellers_dataset.csv'
INTO TABLE sellers_staging
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(
    seller_id,
    seller_zip_code_prefix,
    seller_city,
    seller_state
);

SELECT COUNT(*) AS total_staging_sellers
FROM sellers_staging;

SELECT *
FROM sellers_staging
LIMIT 10;

SELECT
    SUM(seller_id IS NULL OR TRIM(seller_id) = '') AS missing_seller_ids,
    COUNT(DISTINCT seller_id) AS unique_seller_ids
FROM sellers_staging;

INSERT INTO sellers (
    seller_id,
    seller_zip_code_prefix,
    seller_city,
    seller_state
)
SELECT
    TRIM(seller_id),
    CAST(NULLIF(TRIM(seller_zip_code_prefix), '') AS UNSIGNED),
    TRIM(seller_city),
    TRIM(seller_state)
FROM sellers_staging
WHERE seller_id IS NOT NULL
AND TRIM(seller_id) <> ''
AND NOT EXISTS (
    SELECT 1
    FROM sellers s
    WHERE s.seller_id = TRIM(sellers_staging.seller_id)
);

SELECT COUNT(*) AS total_sellers
FROM sellers;