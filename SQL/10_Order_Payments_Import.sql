USE olist_ecommerce;

DROP TABLE IF EXISTS order_payments_staging;

CREATE TABLE order_payments_staging (
    order_id VARCHAR(50),
    payment_sequential VARCHAR(20),
    payment_type VARCHAR(50),
    payment_installments VARCHAR(20),
    payment_value VARCHAR(30)
);

LOAD DATA LOCAL INFILE
'F:/DA Projects/Ecommerce_SQL_PowerBI_Analysis/Dataset/Raw/olist_order_payments_dataset.csv'
INTO TABLE order_payments_staging
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(
    order_id,
    payment_sequential,
    payment_type,
    payment_installments,
    payment_value
);


SELECT COUNT(*) AS total_staging_payments
FROM order_payments_staging;

SELECT *
FROM order_payments_staging
LIMIT 10;

SELECT
    SUM(order_id IS NULL OR TRIM(order_id) = '') AS missing_order_ids,
    SUM(payment_sequential IS NULL OR TRIM(payment_sequential) = '') AS missing_sequences,
    SUM(payment_type IS NULL OR TRIM(payment_type) = '') AS missing_payment_types,
    SUM(payment_installments IS NULL OR TRIM(payment_installments) = '') AS missing_installments,
    SUM(payment_value IS NULL OR TRIM(payment_value) = '') AS missing_payment_values
FROM order_payments_staging;

SELECT COUNT(*) AS duplicate_payment_records
FROM (
    SELECT order_id, payment_sequential
    FROM order_payments_staging
    GROUP BY order_id, payment_sequential
    HAVING COUNT(*) > 1
) AS duplicates;
SELECT
    COUNT(*) AS unmatched_payments
FROM order_payments_staging st
LEFT JOIN orders o
    ON st.order_id = o.order_id
WHERE o.order_id IS NULL;
SELECT
    SUM(
        CAST(payment_sequential AS UNSIGNED) < 1
        OR payment_sequential NOT REGEXP '^[0-9]+$'
    ) AS invalid_sequences,

    SUM(
        CAST(payment_installments AS SIGNED) < 0
        OR payment_installments NOT REGEXP '^[0-9]+$'
    ) AS invalid_installments,

    SUM(
        CAST(payment_value AS DECIMAL(12,2)) < 0
        OR payment_value NOT REGEXP '^[0-9]+(\\.[0-9]+)?$'
    ) AS invalid_payment_values
FROM order_payments_staging;

USE olist_ecommerce;

INSERT INTO order_payments (
    order_id,
    payment_sequential,
    payment_type,
    payment_installments,
    payment_value
)
SELECT
    order_id,
    CAST(payment_sequential AS UNSIGNED),
    payment_type,
    CAST(payment_installments AS UNSIGNED),
    CAST(payment_value AS DECIMAL(12,2))
FROM order_payments_staging;
SELECT COUNT(*) AS total_payments
FROM order_payments;