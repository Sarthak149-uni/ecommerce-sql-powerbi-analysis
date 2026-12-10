USE olist_ecommerce;

-- STEP 1: Create staging table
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

-- STEP 2: Load CSV into staging table
LOAD DATA LOCAL INFILE
'F:/DA Projects/Ecommerce_SQL_PowerBI_Analysis/Dataset/Raw/olist_orders_dataset.csv'
INTO TABLE orders_staging
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

-- STEP 3: Verify staging record count
SELECT COUNT(*) AS total_staging_orders
FROM orders_staging;

-- STEP 4: Preview records
SELECT *
FROM orders_staging
LIMIT 10;

-- STEP 5: Check missing IDs
SELECT
    SUM(order_id IS NULL OR TRIM(order_id) = '') AS missing_order_ids,
    SUM(customer_id IS NULL OR TRIM(customer_id) = '') AS missing_customer_ids
FROM orders_staging;


-- STEP 6: Check duplicate order IDs
SELECT COUNT(*) AS duplicate_order_ids
FROM (
    SELECT order_id
    FROM orders_staging
    GROUP BY order_id
    HAVING COUNT(*) > 1
) AS duplicates;


-- STEP 7: Check customer IDs that do not exist
-- in the customers table
SELECT COUNT(*) AS unmatched_customers
FROM orders_staging s
LEFT JOIN customers c
    ON s.customer_id = c.customer_id
WHERE c.customer_id IS NULL;


-- STEP 8: Check invalid order statuses
SELECT order_status, COUNT(*) AS total_orders
FROM orders_staging
GROUP BY order_status
ORDER BY total_orders DESC;


-- STEP 9: Check invalid purchase timestamps
SELECT COUNT(*) AS invalid_purchase_dates
FROM orders_staging
WHERE order_purchase_timestamp IS NULL
   OR TRIM(order_purchase_timestamp) = ''
   OR STR_TO_DATE(order_purchase_timestamp, '%Y-%m-%d %H:%i:%s') IS NULL;
   
  USE olist_ecommerce;

SELECT
    (SELECT COUNT(*) FROM orders_staging) AS staging_orders,
    (SELECT COUNT(*) FROM orders) AS final_orders;
    SELECT
    COUNT(*) AS matching_order_ids
FROM orders_staging s
INNER JOIN orders o
    ON s.order_id = o.order_id;
    SELECT
    s.order_id,
    s.customer_id AS staging_customer_id,
    o.customer_id AS final_customer_id,
    s.order_status AS staging_status,
    o.order_status AS final_status
FROM orders_staging s
INNER JOIN orders o
    ON s.order_id = o.order_id
WHERE
    s.customer_id <> o.customer_id
    OR s.order_status <> o.order_status
LIMIT 10;


-- FINAL ORDERS IMPORT VERIFICATION

USE olist_ecommerce;

SELECT
    COUNT(*) AS total_orders,
    COUNT(DISTINCT order_id) AS unique_orders,
    COUNT(DISTINCT customer_id) AS unique_customers
FROM orders;

-- Verify staging and final record counts
SELECT
    (SELECT COUNT(*) FROM orders_staging) AS staging_orders,
    (SELECT COUNT(*) FROM orders) AS final_orders;

-- Verify there are no missing customer relationships
SELECT COUNT(*) AS unmatched_customers
FROM orders o
LEFT JOIN customers c
    ON o.customer_id = c.customer_id
WHERE c.customer_id IS NULL;