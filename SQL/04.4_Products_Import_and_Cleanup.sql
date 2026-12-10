USE olist_ecommerce;

LOAD DATA LOCAL INFILE
'F:/DA Projects/Ecommerce_SQL_PowerBI_Analysis/Dataset/Raw/olist_products_dataset.csv'
INTO TABLE products_staging
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS
(
    product_id,
    product_category_name,
    product_name_lenght,
    product_description_lenght,
    product_photos_qty,
    product_weight_g,
    product_length_cm,
    product_height_cm,
    product_width_cm
);

DESCRIBE products_staging;

SELECT COUNT(*) AS staging_products
FROM products_staging;

USE olist_ecommerce;

LOAD DATA LOCAL INFILE
'F:/DA Projects/Ecommerce_SQL_PowerBI_Analysis/Dataset/Raw/olist_products_dataset.csv'
INTO TABLE products_staging
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(
    product_id,
    product_category_name,
    product_name_lenght,
    product_description_lenght,
    product_photos_qty,
    product_weight_g,
    product_length_cm,
    product_height_cm,
    product_width_cm
);

SELECT COUNT(*) AS staging_products
FROM products_staging;



USE olist_ecommerce;

-- 1. Check total records
SELECT COUNT(*) AS total_products
FROM products_staging;

-- 2. Check missing values
SELECT
    SUM(product_id IS NULL) AS missing_product_id,
    SUM(product_category_name IS NULL) AS missing_category,
    SUM(product_weight_g IS NULL) AS missing_weight
FROM products_staging;

-- 3. Check duplicate product IDs
SELECT
    product_id,
    COUNT(*) AS duplicate_count
FROM products_staging
GROUP BY product_id
HAVING COUNT(*) > 1;

-- 4. Preview imported records
SELECT *
FROM products_staging
LIMIT 10;