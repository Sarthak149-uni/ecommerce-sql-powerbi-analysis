USE olist_ecommerce;

-- Count distinct geolocation records
SELECT
    COUNT(*) AS total_rows,
    (
        SELECT COUNT(*)
        FROM (
            SELECT
                geolocation_zip_code_prefix,
                geolocation_lat,
                geolocation_lng,
                geolocation_city,
                geolocation_state
            FROM geolocation
            GROUP BY
                geolocation_zip_code_prefix,
                geolocation_lat,
                geolocation_lng,
                geolocation_city,
                geolocation_state
        ) AS unique_records
    ) AS distinct_records
FROM geolocation;



SELECT
    record_occurrences,
    COUNT(*) AS number_of_distinct_records
FROM (
    SELECT
        geolocation_zip_code_prefix,
        geolocation_lat,
        geolocation_lng,
        geolocation_city,
        geolocation_state,
        COUNT(*) AS record_occurrences
    FROM geolocation
    GROUP BY
        geolocation_zip_code_prefix,
        geolocation_lat,
        geolocation_lng,
        geolocation_city,
        geolocation_state
) AS duplicates
GROUP BY record_occurrences
ORDER BY record_occurrences;



USE olist_ecommerce;

TRUNCATE TABLE geolocation;



LOAD DATA LOCAL INFILE
'F:/DA Projects/Ecommerce_SQL_PowerBI_Analysis/Dataset/Raw/olist_geolocation_dataset.csv'

INTO TABLE geolocation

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


USE olist_ecommerce;

SELECT COUNT(*) AS total_geolocation_rows
FROM geolocation;

SHOW WARNINGS;





USE olist_ecommerce;

-- 1. Verify total records
SELECT COUNT(*) AS total_geolocation_rows
FROM geolocation;

-- 2. Check missing values
SELECT
    SUM(geolocation_zip_code_prefix IS NULL) AS missing_zip_codes,
    SUM(geolocation_lat IS NULL) AS missing_latitudes,
    SUM(geolocation_lng IS NULL) AS missing_longitudes,
    SUM(geolocation_city IS NULL) AS missing_cities,
    SUM(geolocation_state IS NULL) AS missing_states
FROM geolocation;

-- 3. Preview records
SELECT *
FROM geolocation
LIMIT 10;



USE olist_ecommerce;

SELECT 'customers' AS table_name, COUNT(*) AS total_rows FROM customers
UNION ALL
SELECT 'sellers', COUNT(*) FROM sellers
UNION ALL
SELECT 'products', COUNT(*) FROM products
UNION ALL
SELECT 'product_category_translation', COUNT(*) FROM product_category_translation
UNION ALL
SELECT 'geolocation', COUNT(*) FROM geolocation
UNION ALL
SELECT 'orders', COUNT(*) FROM orders
UNION ALL
SELECT 'order_items', COUNT(*) FROM order_items
UNION ALL
SELECT 'order_payments', COUNT(*) FROM order_payments
UNION ALL
SELECT 'order_reviews', COUNT(*) FROM order_reviews;