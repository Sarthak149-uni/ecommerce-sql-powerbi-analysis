USE olist_ecommerce;

-- STEP 1: Recreate the staging table

DROP TABLE IF EXISTS order_payments_staging;

CREATE TABLE order_payments_staging (
    order_id VARCHAR(50),
    payment_sequential VARCHAR(20),
    payment_type VARCHAR(50),
    payment_installments VARCHAR(20),
    payment_value VARCHAR(30)
);

-- STEP 2: Load CSV data into staging table

LOAD DATA LOCAL INFILE
'F:/DA Projects/Ecommerce_SQL_PowerBI_Analysis/Dataset/Raw/olist_order_payments_dataset.csv'

INTO TABLE order_payments_staging

FIELDS TERMINATED BY ','
ENCLOSED BY '"'

LINES TERMINATED BY '\n'

IGNORE 1 ROWS

(
    order_id,
    payment_sequential,
    payment_type,
    payment_installments,
    payment_value
);

-- STEP 3: Verify total staging records

SELECT COUNT(*) AS total_staging_payments
FROM order_payments_staging;


-- STEP 4: Preview imported records

SELECT *
FROM order_payments_staging
LIMIT 10;


-- STEP 5: Check missing values

SELECT
    SUM(order_id IS NULL OR TRIM(order_id) = '')
        AS missing_order_ids,

    SUM(payment_sequential IS NULL OR TRIM(payment_sequential) = '')
        AS missing_payment_sequential,

    SUM(payment_type IS NULL OR TRIM(payment_type) = '')
        AS missing_payment_types,

    SUM(payment_installments IS NULL OR TRIM(payment_installments) = '')
        AS missing_installments,

    SUM(payment_value IS NULL OR TRIM(payment_value) = '')
        AS missing_payment_values

FROM order_payments_staging;

-- STEP 6: Check duplicate payment records

SELECT COUNT(*) AS duplicate_payment_records
FROM (
    SELECT order_id, payment_sequential
    FROM order_payments_staging
    GROUP BY order_id, payment_sequential
    HAVING COUNT(*) > 1
) AS duplicates;

-- STEP 7: Check unmatched order IDs

SELECT COUNT(*) AS unmatched_orders
FROM order_payments_staging s
LEFT JOIN orders o
    ON s.order_id = o.order_id
WHERE o.order_id IS NULL;

-- STEP 8: Check invalid payment values

SELECT
    SUM(CAST(payment_sequential AS UNSIGNED) = 0)
        AS invalid_payment_sequential,

    SUM(CAST(payment_installments AS UNSIGNED) = 0)
        AS zero_installments,

    SUM(CAST(payment_value AS DECIMAL(12,2)) < 0)
        AS negative_payment_values

FROM order_payments_staging;

-- STEP 9: Check existing final records

SELECT COUNT(*) AS existing_final_records
FROM order_payments;

-- STEP 10: Insert cleaned records into final table

INSERT INTO order_payments (
    order_id,
    payment_sequential,
    payment_type,
    payment_installments,
    payment_value
)
SELECT
    TRIM(order_id),
    CAST(payment_sequential AS UNSIGNED),
    LOWER(TRIM(payment_type)),
    CAST(payment_installments AS UNSIGNED),
    CAST(payment_value AS DECIMAL(12,2))
FROM order_payments_staging;

-- STEP 10: Inspect zero-installment payment records

SELECT *
FROM order_payments_staging
WHERE CAST(payment_installments AS UNSIGNED) = 0;

-- STEP 11: Compare staging and final payment records

SELECT COUNT(*) AS mismatched_records
FROM order_payments_staging s
INNER JOIN order_payments p
    ON TRIM(s.order_id) = p.order_id
    AND CAST(s.payment_sequential AS UNSIGNED) = p.payment_sequential
WHERE
    NOT (LOWER(TRIM(s.payment_type)) <=> p.payment_type)
    OR NOT (CAST(s.payment_installments AS UNSIGNED) <=> p.payment_installments)
    OR NOT (CAST(s.payment_value AS DECIMAL(12,2)) <=> p.payment_value);
    
    -- STEP 12: Final payment count verification

SELECT
    (SELECT COUNT(*) FROM order_payments_staging) AS staging_records,
    (SELECT COUNT(*) FROM order_payments) AS final_records;
    
    -- STEP 13: Preview final payment records

SELECT *
FROM order_payments
LIMIT 10;

-- ============================================
-- ORDER PAYMENTS IMPORT COMPLETED
-- ============================================

-- Staging Records: 103886
-- Final Records: 103886
-- Duplicate Records: 0
-- Unmatched Order IDs: 0
-- Mismatched Records: 0
-- Zero Installment Records: 2
-- Existing records preserved and verified.