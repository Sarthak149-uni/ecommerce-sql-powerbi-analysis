USE olist_ecommerce;

-- Remove the old staging table, if it exists
DROP TABLE IF EXISTS category_translation_staging;

-- Create staging table
CREATE TABLE category_translation_staging (
    product_category_name VARCHAR(100),
    product_category_name_english VARCHAR(100)
);

-- Import CSV data
LOAD DATA LOCAL INFILE
'F:/DA Projects/Ecommerce_SQL_PowerBI_Analysis/Dataset/Raw/product_category_name_translation.csv'
INTO TABLE category_translation_staging
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(
    product_category_name,
    product_category_name_english
);

-- Check total imported records
SELECT COUNT(*) AS total_staging_categories
FROM category_translation_staging;

-- Preview imported records
SELECT *
FROM category_translation_staging
LIMIT 10;


-- 1. Check missing values
SELECT
    SUM(product_category_name IS NULL
        OR TRIM(product_category_name) = '') AS missing_category_names,

    SUM(product_category_name_english IS NULL
        OR TRIM(product_category_name_english) = '') AS missing_english_names
FROM category_translation_staging;


-- 2. Check duplicate category names
SELECT COUNT(*) AS duplicate_category_names
FROM (
    SELECT product_category_name
    FROM category_translation_staging
    GROUP BY product_category_name
    HAVING COUNT(*) > 1
) AS duplicates;


-- 3. Check duplicate English category names
SELECT COUNT(*) AS duplicate_english_names
FROM (
    SELECT product_category_name_english
    FROM category_translation_staging
    GROUP BY product_category_name_english
    HAVING COUNT(*) > 1
) AS duplicates;


-- 4. Check existing category names in final table
SELECT COUNT(*) AS matching_category_names
FROM category_translation_staging st
INNER JOIN product_category_translation ct
    ON st.product_category_name = ct.product_category_name;