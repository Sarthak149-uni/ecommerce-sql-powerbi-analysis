USE olist_ecommerce;

SELECT COUNT(*) AS total_customers
FROM customers;





USE olist_ecommerce;

DROP TABLE IF EXISTS orders_staging;

CREATE TABLE orders_staging (
    order_id VARCHAR(50),
    customer_id VARCHAR(50),
    order_status VARCHAR(30),
    order_purchase_timestamp VARCHAR(30),
    order_approved_at VARCHAR(30),
    order_delivered_carrier_date VARCHAR(30),
    order_delivered_customer_date VARCHAR(30),
    order_estimated_delivery_date VARCHAR(30)
);

LOAD DATA LOCAL INFILE
'F:/DA Projects/Ecommerce_SQL_PowerBI_Analysis/Dataset/Raw/olist_orders_dataset.csv'
INTO TABLE orders_staging
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(
    order_id,
    customer_id,
    order_status,
    order_purchase_timestamp,
    order_approved_at,
    order_delivered_carrier_date,
    order_delivered_customer_date,
    order_estimated_delivery_date
);


SELECT COUNT(*) AS total_staging_orders
FROM orders_staging;

SELECT *
FROM orders_staging
LIMIT 10;

SELECT
    COUNT(*) AS total_orders,
    SUM(order_id IS NULL OR TRIM(order_id) = '') AS missing_order_ids,
    SUM(customer_id IS NULL OR TRIM(customer_id) = '') AS missing_customer_ids,
    SUM(order_purchase_timestamp IS NULL
        OR TRIM(order_purchase_timestamp) = '') AS missing_purchase_dates
FROM orders_staging;

SELECT
    COUNT(*) AS duplicate_order_ids
FROM (
    SELECT order_id
    FROM orders_staging
    GROUP BY order_id
    HAVING COUNT(*) > 1
) AS duplicates;


SELECT
    COUNT(*) AS unmatched_customers
FROM orders_staging s
LEFT JOIN customers c
    ON s.customer_id = c.customer_id
WHERE c.customer_id IS NULL;


SELECT
    SUM(
        STR_TO_DATE(
            NULLIF(TRIM(order_purchase_timestamp), ''),
            '%Y-%m-%d %H:%i:%s'
        ) IS NULL
    ) AS invalid_purchase_dates,

    SUM(
        TRIM(order_approved_at) <> ''
        AND STR_TO_DATE(
            TRIM(order_approved_at),
            '%Y-%m-%d %H:%i:%s'
        ) IS NULL
    ) AS invalid_approval_dates

FROM orders_staging;

USE olist_ecommerce;

INSERT INTO orders (
    order_id,
    customer_id,
    order_status,
    order_purchase_timestamp,
    order_approved_at,
    order_delivered_carrier_date,
    order_delivered_customer_date,
    order_estimated_delivery_date
)
SELECT
    TRIM(order_id),
    TRIM(customer_id),
    TRIM(order_status),

    STR_TO_DATE(
        NULLIF(TRIM(order_purchase_timestamp), ''),
        '%Y-%m-%d %H:%i:%s'
    ),

    STR_TO_DATE(
        NULLIF(TRIM(order_approved_at), ''),
        '%Y-%m-%d %H:%i:%s'
    ),

    STR_TO_DATE(
        NULLIF(TRIM(order_delivered_carrier_date), ''),
        '%Y-%m-%d %H:%i:%s'
    ),

    STR_TO_DATE(
        NULLIF(TRIM(order_delivered_customer_date), ''),
        '%Y-%m-%d %H:%i:%s'
    ),

    STR_TO_DATE(
        NULLIF(TRIM(order_estimated_delivery_date), ''),
        '%Y-%m-%d %H:%i:%s'
    )

FROM orders_staging;

SELECT COUNT(*) AS total_orders
FROM orders;

SELECT *
FROM orders
LIMIT 10;


SELECT
    COUNT(*) AS total_orders,
    COUNT(DISTINCT order_id) AS unique_orders,
    SUM(order_purchase_timestamp IS NULL) AS missing_purchase_dates
FROM orders;