USE olist_ecommerce;

CREATE TABLE IF NOT EXISTS category_translation_staging (
    product_category_name VARCHAR(100),
    product_category_name_english VARCHAR(100)
);

LOAD DATA LOCAL INFILE
'F:/DA Projects/Ecommerce_SQL_PowerBI_Analysis/Dataset/Raw/product_category_name_translation.csv'
INTO TABLE category_translation_staging
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(
    product_category_name,
    product_category_name_english
);
SELECT COUNT(*) AS total_categories
FROM category_translation_staging;

SELECT *
FROM category_translation_staging
LIMIT 10;


USE olist_ecommerce;

INSERT INTO product_category_translation (
    product_category_name,
    product_category_name_english
)
SELECT
    TRIM(s.product_category_name),
    TRIM(s.product_category_name_english)
FROM category_translation_staging s
LEFT JOIN product_category_translation p
    ON TRIM(s.product_category_name) = p.product_category_name
WHERE p.product_category_name IS NULL;

SELECT COUNT(*) AS total_categories
FROM product_category_translation;

SELECT *
FROM product_category_translation
ORDER BY product_category_name
LIMIT 15;

SELECT COUNT(*) AS missing_translations
FROM products p
LEFT JOIN product_category_translation c
    ON p.product_category_name = c.product_category_name
WHERE p.product_category_name IS NOT NULL
AND c.product_category_name IS NULL;


SELECT DISTINCT
    p.product_category_name
FROM products p
LEFT JOIN product_category_translation c
    ON p.product_category_name = c.product_category_name
WHERE p.product_category_name IS NOT NULL
AND c.product_category_name IS NULL
ORDER BY p.product_category_name;