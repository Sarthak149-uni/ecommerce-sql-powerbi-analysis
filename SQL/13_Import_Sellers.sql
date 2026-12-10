USE olist_ecommerce;

DROP TABLE IF EXISTS sellers_staging;

CREATE TABLE sellers_staging (
    seller_id VARCHAR(50),
    seller_zip_code_prefix VARCHAR(20),
    seller_city VARCHAR(100),
    seller_state VARCHAR(10)
);

LOAD DATA LOCAL INFILE
'F:/DA Projects/Ecommerce_SQL_PowerBI_Analysis/Dataset/Raw/olist_sellers_dataset.csv'
INTO TABLE sellers_staging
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
USE olist_ecommerce;

-- 1. Check missing values
SELECT
    SUM(seller_id IS NULL OR TRIM(seller_id) = '') AS missing_seller_ids,
    SUM(seller_zip_code_prefix IS NULL OR TRIM(seller_zip_code_prefix) = '') AS missing_zip_codes,
    SUM(seller_city IS NULL OR TRIM(seller_city) = '') AS missing_cities,
    SUM(seller_state IS NULL OR TRIM(seller_state) = '') AS missing_states
FROM sellers_staging;

-- 2. Check duplicate seller IDs
SELECT COUNT(*) AS duplicate_seller_ids
FROM (
    SELECT seller_id
    FROM sellers_staging
    GROUP BY seller_id
    HAVING COUNT(*) > 1
) AS duplicates;

-- 3. Check invalid ZIP codes
SELECT COUNT(*) AS invalid_zip_codes
FROM sellers_staging
WHERE seller_zip_code_prefix NOT REGEXP '^[0-9]{5}$';

-- 4. Check existing seller IDs
SELECT COUNT(*) AS matching_seller_ids
FROM sellers_staging st
INNER JOIN sellers s
    ON st.seller_id = s.seller_id;
    
    USE olist_ecommerce;

SELECT
    (SELECT COUNT(*) FROM sellers_staging) AS staging_sellers,
    (SELECT COUNT(*) FROM sellers) AS final_sellers,
    (SELECT COUNT(*)
     FROM sellers_staging st
     INNER JOIN sellers s
        ON st.seller_id = s.seller_id) AS matching_seller_ids;