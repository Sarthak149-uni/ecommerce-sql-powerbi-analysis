USE olist_ecommerce;

SHOW TABLES;
DESCRIBE customers;
DESCRIBE orders;
DESCRIBE order_items;
SELECT
    TABLE_NAME,
    COLUMN_NAME,
    CONSTRAINT_NAME,
    REFERENCED_TABLE_NAME,
    REFERENCED_COLUMN_NAME
FROM INFORMATION_SCHEMA.KEY_COLUMN_USAGE
WHERE TABLE_SCHEMA = 'olist_ecommerce'
AND REFERENCED_TABLE_NAME IS NOT NULL
ORDER BY TABLE_NAME;

-- SELLERS DATA IMPORT VERIFICATION

SELECT COUNT(*) AS total_sellers
FROM sellers;

SELECT *
FROM sellers
LIMIT 10;

SELECT
    SUM(seller_id IS NULL) AS missing_seller_id,
    SUM(seller_city IS NULL) AS missing_seller_city,
    SUM(seller_state IS NULL) AS missing_seller_state
FROM sellers;