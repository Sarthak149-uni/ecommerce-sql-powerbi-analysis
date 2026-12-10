USE olist_ecommerce;

DROP TABLE IF EXISTS products_staging;

CREATE TABLE products_staging (
    product_id VARCHAR(50),
    product_category_name VARCHAR(100),
    product_name_lenght VARCHAR(20),
    product_description_lenght VARCHAR(20),
    product_photos_qty VARCHAR(20),
    product_weight_g VARCHAR(20),
    product_length_cm VARCHAR(20),
    product_height_cm VARCHAR(20),
    product_width_cm VARCHAR(20)
);

LOAD DATA LOCAL INFILE
'F:/DA Projects/Ecommerce_SQL_PowerBI_Analysis/Dataset/Raw/olist_products_dataset.csv'
INTO TABLE products_staging
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

SELECT COUNT(*) AS total_staging_products
FROM products_staging;

SELECT *
FROM products_staging
LIMIT 10;

USE olist_ecommerce;

-- 1. Total staging records
SELECT COUNT(*) AS total_staging_products
FROM products_staging;

-- 2. Check missing values
SELECT
    SUM(product_id IS NULL OR TRIM(product_id) = '') AS missing_product_ids,
    SUM(product_category_name IS NULL OR TRIM(product_category_name) = '') AS missing_categories,
    SUM(product_weight_g IS NULL) AS missing_weights,
    SUM(product_length_cm IS NULL) AS missing_lengths,
    SUM(product_height_cm IS NULL) AS missing_heights,
    SUM(product_width_cm IS NULL) AS missing_widths
FROM products_staging;

-- 3. Check duplicate product IDs
SELECT COUNT(*) AS duplicate_product_ids
FROM (
    SELECT product_id
    FROM products_staging
    GROUP BY product_id
    HAVING COUNT(*) > 1
) AS duplicates;

-- 4. Check invalid numeric values
SELECT
    SUM(product_name_lenght < 0) AS invalid_name_lengths,
    SUM(product_description_lenght < 0) AS invalid_description_lengths,
    SUM(product_photos_qty < 0) AS invalid_photo_counts,
    SUM(product_weight_g < 0) AS invalid_weights,
    SUM(product_length_cm < 0) AS invalid_lengths,
    SUM(product_height_cm < 0) AS invalid_heights,
    SUM(product_width_cm < 0) AS invalid_widths
FROM products_staging;

INSERT INTO products (
    product_id,
    product_category_name,
    product_name_lenght,
    product_description_lenght,
    product_photos_qty,
    product_weight_g,
    product_length_cm,
    product_height_cm,
    product_width_cm
)
SELECT
    product_id,
    NULLIF(product_category_name, ''),
    CAST(NULLIF(product_name_lenght, '') AS UNSIGNED),
    CAST(NULLIF(product_description_lenght, '') AS UNSIGNED),
    CAST(NULLIF(product_photos_qty, '') AS UNSIGNED),
    CAST(NULLIF(product_weight_g, '') AS UNSIGNED),
    CAST(NULLIF(product_length_cm, '') AS UNSIGNED),
    CAST(NULLIF(product_height_cm, '') AS UNSIGNED),
    CAST(NULLIF(product_width_cm, '') AS UNSIGNED)
FROM products_staging;


USE olist_ecommerce;

SELECT COUNT(*) AS existing_products
FROM products;

SELECT COUNT(*) AS staging_products
FROM products_staging;

SELECT COUNT(*) AS matching_product_ids
FROM products_staging s
INNER JOIN products p
    ON s.product_id = p.product_id;
    
    USE olist_ecommerce;

SELECT
    (SELECT COUNT(*) FROM products_staging) AS staging_products,
    (SELECT COUNT(*) FROM products) AS final_products,
    (SELECT COUNT(*)
     FROM products_staging s
     INNER JOIN products p
        ON s.product_id = p.product_id) AS matching_product_ids;