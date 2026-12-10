USE olist_ecommerce;

SELECT COUNT(*) AS total_customers
FROM customers;

USE olist_ecommerce;

SELECT COUNT(*) AS total_sellers
FROM sellers;

SELECT *
FROM sellers
LIMIT 10;

SELECT COUNT(*) AS total_sellers
FROM sellers;

USE olist_ecommerce;

SELECT COUNT(*) AS total_products
FROM products;

SELECT
    COUNT(*) AS total_products,
    COUNT(DISTINCT product_id) AS unique_products
FROM products;

SELECT
    COUNT(*) AS total_rows,
    SUM(product_id IS NULL) AS missing_product_id,
    SUM(product_category_name IS NULL) AS missing_category
FROM products;

SELECT
    product_id,
    COUNT(*) AS duplicate_count
FROM products
GROUP BY product_id
HAVING COUNT(*) > 1;