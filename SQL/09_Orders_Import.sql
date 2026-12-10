USE olist_ecommerce;

DROP TABLE IF EXISTS order_items_staging;

CREATE TABLE order_items_staging (
    order_id VARCHAR(50),
    order_item_id VARCHAR(20),
    product_id VARCHAR(50),
    seller_id VARCHAR(50),
    shipping_limit_date VARCHAR(30),
    price VARCHAR(30),
    freight_value VARCHAR(30)
);

LOAD DATA LOCAL INFILE
'F:/DA Projects/Ecommerce_SQL_PowerBI_Analysis/Dataset/Raw/olist_order_items_dataset.csv'
INTO TABLE order_items_staging
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(
    order_id,
    order_item_id,
    product_id,
    seller_id,
    shipping_limit_date,
    price,
    freight_value
);
SELECT COUNT(*) AS total_staging_items
FROM order_items_staging;

SELECT *
FROM order_items_staging
LIMIT 10;


SELECT
    SUM(order_id IS NULL OR TRIM(order_id) = '') AS missing_order_ids,
    SUM(product_id IS NULL OR TRIM(product_id) = '') AS missing_product_ids,
    SUM(seller_id IS NULL OR TRIM(seller_id) = '') AS missing_seller_ids,
    SUM(price IS NULL OR TRIM(price) = '') AS missing_prices,
    SUM(freight_value IS NULL OR TRIM(freight_value) = '') AS missing_freight
FROM order_items_staging;

SELECT
    SUM(o.order_id IS NULL) AS unmatched_orders,
    SUM(p.product_id IS NULL) AS unmatched_products,
    SUM(s.seller_id IS NULL) AS unmatched_sellers
FROM order_items_staging st
LEFT JOIN orders o
    ON st.order_id = o.order_id
LEFT JOIN products p
    ON st.product_id = p.product_id
LEFT JOIN sellers s
    ON st.seller_id = s.seller_id;
    
    SELECT COUNT(*) AS duplicate_order_items
FROM (
    SELECT order_id, order_item_id
    FROM order_items_staging
    GROUP BY order_id, order_item_id
    HAVING COUNT(*) > 1
) AS duplicates;

SELECT
    SUM(
        price IS NULL
        OR TRIM(price) = ''
        OR CAST(price AS DECIMAL(12,2)) < 0
    ) AS invalid_prices,

    SUM(
        freight_value IS NULL
        OR TRIM(freight_value) = ''
        OR CAST(freight_value AS DECIMAL(12,2)) < 0
    ) AS invalid_freight
FROM order_items_staging;

INSERT INTO order_items (
    order_id,
    order_item_id,
    product_id,
    seller_id,
    shipping_limit_date,
    price,
    freight_value
)
SELECT
    TRIM(order_id),
    CAST(TRIM(order_item_id) AS UNSIGNED),
    TRIM(product_id),
    TRIM(seller_id),
    STR_TO_DATE(
        TRIM(shipping_limit_date),
        '%Y-%m-%d %H:%i:%s'
    ),
    CAST(TRIM(price) AS DECIMAL(12,2)),
    CAST(TRIM(freight_value) AS DECIMAL(12,2))
FROM order_items_staging;

SELECT COUNT(*) AS total_order_items
FROM order_items;

SELECT *
FROM order_items
LIMIT 10;