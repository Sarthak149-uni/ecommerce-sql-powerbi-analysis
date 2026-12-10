SELECT COUNT(*) AS total_products
FROM products_staging;

SELECT
    SUM(product_id IS NULL) AS missing_product_id,
    SUM(product_category_name IS NULL) AS missing_category,
    SUM(product_weight_g IS NULL) AS missing_weight
FROM products_staging;


SELECT
    COUNT(*) AS duplicate_product_ids
FROM (
    SELECT product_id
    FROM products_staging
    GROUP BY product_id
    HAVING COUNT(*) > 1
) AS duplicates;

SELECT COUNT(*) AS original_products
FROM products;


SELECT COUNT(*) AS already_existing
FROM products_staging s
INNER JOIN products p
    ON s.product_id = p.product_id;
    
    
    SELECT COUNT(*) AS missing_from_original
FROM products_staging s
LEFT JOIN products p
    ON s.product_id = p.product_id
WHERE p.product_id IS NULL;

DESCRIBE products;

DESCRIBE products_staging;

SELECT
    SUM(TRIM(product_category_name) = '') AS blank_categories,
    SUM(TRIM(product_name_lenght) = '') AS blank_name_lengths,
    SUM(TRIM(product_description_lenght) = '') AS blank_description_lengths,
    SUM(TRIM(product_photos_qty) = '') AS blank_photo_counts,
    SUM(TRIM(product_weight_g) = '') AS blank_weights
FROM products_staging;



USE olist_ecommerce;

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
    s.product_id,
    NULLIF(TRIM(s.product_category_name), ''),
    CAST(NULLIF(TRIM(s.product_name_lenght), '') AS UNSIGNED),
    CAST(NULLIF(TRIM(s.product_description_lenght), '') AS UNSIGNED),
    CAST(NULLIF(TRIM(s.product_photos_qty), '') AS UNSIGNED),
    CAST(NULLIF(TRIM(s.product_weight_g), '') AS UNSIGNED),
    CAST(NULLIF(TRIM(s.product_length_cm), '') AS UNSIGNED),
    CAST(NULLIF(TRIM(s.product_height_cm), '') AS UNSIGNED),
    CAST(NULLIF(TRIM(s.product_width_cm), '') AS UNSIGNED)
FROM products_staging s
LEFT JOIN products p
    ON s.product_id = p.product_id
WHERE p.product_id IS NULL;



-- 1. Check total products
SELECT COUNT(*) AS total_products
FROM products;

-- 2. Check duplicate product IDs
SELECT
    product_id,
    COUNT(*) AS duplicate_count
FROM products
GROUP BY product_id
HAVING COUNT(*) > 1;

-- 3. Check missing product IDs
SELECT COUNT(*) AS missing_product_ids
FROM products
WHERE product_id IS NULL;

-- 4. Check how many staging records are still missing
SELECT COUNT(*) AS remaining_missing_products
FROM products_staging s
LEFT JOIN products p
    ON s.product_id = p.product_id
WHERE p.product_id IS NULL;