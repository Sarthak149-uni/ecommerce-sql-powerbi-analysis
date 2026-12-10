USE olist_ecommerce;

-- STEP 1: Remove previous staging table if it exists

DROP TABLE IF EXISTS order_items_staging;

-- STEP 2: Create staging table

CREATE TABLE order_items_staging (
    order_id VARCHAR(50),
    order_item_id VARCHAR(20),
    product_id VARCHAR(50),
    seller_id VARCHAR(50),
    shipping_limit_date VARCHAR(30),
    price VARCHAR(30),
    freight_value VARCHAR(30)
);


-- STEP 3: Load CSV data into staging table

LOAD DATA LOCAL INFILE
'F:/DA Projects/Ecommerce_SQL_PowerBI_Analysis/Dataset/Raw/olist_order_items_dataset.csv'

INTO TABLE order_items_staging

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


USE olist_ecommerce;

-- STEP 4: Verify total staging records

SELECT
    COUNT(*) AS total_staging_order_items
FROM order_items_staging;

-- STEP 5: Preview records

SELECT *
FROM order_items_staging
LIMIT 10;


-- STEP 6: Check missing values

SELECT
    SUM(order_id IS NULL OR TRIM(order_id) = '') AS missing_order_ids,
    SUM(order_item_id IS NULL OR TRIM(order_item_id) = '') AS missing_item_ids,
    SUM(product_id IS NULL OR TRIM(product_id) = '') AS missing_product_ids,
    SUM(seller_id IS NULL OR TRIM(seller_id) = '') AS missing_seller_ids,
    SUM(shipping_limit_date IS NULL OR TRIM(shipping_limit_date) = '') AS missing_shipping_dates,
    SUM(price IS NULL OR TRIM(price) = '') AS missing_prices,
    SUM(freight_value IS NULL OR TRIM(freight_value) = '') AS missing_freight_values
FROM order_items_staging;

-- STEP 6: Check duplicate order-item combinations

SELECT COUNT(*) AS duplicate_order_items
FROM (
    SELECT order_id, order_item_id
    FROM order_items_staging
    GROUP BY order_id, order_item_id
    HAVING COUNT(*) > 1
) AS duplicates;

-- STEP 7: Check unmatched order IDs

SELECT COUNT(*) AS unmatched_orders
FROM order_items_staging s
LEFT JOIN orders o
    ON s.order_id = o.order_id
WHERE o.order_id IS NULL;

-- STEP 8: Check unmatched product IDs

SELECT COUNT(*) AS unmatched_products
FROM order_items_staging s
LEFT JOIN products p
    ON s.product_id = p.product_id
WHERE p.product_id IS NULL;

-- STEP 9: Check unmatched seller IDs

SELECT COUNT(*) AS unmatched_sellers
FROM order_items_staging s
LEFT JOIN sellers se
    ON s.seller_id = se.seller_id
WHERE se.seller_id IS NULL;

-- STEP 10: Check invalid numeric values

SELECT
    SUM(
        CAST(price AS DECIMAL(12,2)) < 0
    ) AS negative_prices,

    SUM(
        CAST(freight_value AS DECIMAL(12,2)) < 0
    ) AS negative_freight_values,

    SUM(
        CAST(order_item_id AS UNSIGNED) = 0
    ) AS invalid_order_item_ids

FROM order_items_staging;

-- STEP 11: Insert validated records into final table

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
    CAST(order_item_id AS UNSIGNED),
    TRIM(product_id),
    TRIM(seller_id),
    STR_TO_DATE(
        shipping_limit_date,
        '%Y-%m-%d %H:%i:%s'
    ),
    CAST(price AS DECIMAL(12,2)),
    CAST(freight_value AS DECIMAL(12,2))
FROM order_items_staging;

-- STEP 11A: Check existing final records

SELECT
    COUNT(*) AS existing_final_records
FROM order_items;

-- STEP 11B: Check existing matching records

SELECT
    COUNT(*) AS already_existing_records
FROM order_items_staging s
INNER JOIN order_items oi
    ON s.order_id = oi.order_id
   AND CAST(s.order_item_id AS UNSIGNED) = oi.order_item_id;
   
   -- STEP 11C: Inspect the specific existing record

SELECT *
FROM order_items
WHERE order_id = '00010242fe8c5a6d1ba2dd792cb16214'
  AND order_item_id = 1;
  
  
  -- STEP 14: Verify staging and final data consistency

SELECT COUNT(*) AS mismatched_records
FROM order_items_staging s
INNER JOIN order_items oi
    ON s.order_id = oi.order_id
   AND CAST(s.order_item_id AS UNSIGNED) = oi.order_item_id
WHERE
    NOT (TRIM(s.product_id) <=> oi.product_id)
    OR NOT (TRIM(s.seller_id) <=> oi.seller_id)
    OR NOT (
        STR_TO_DATE(
            s.shipping_limit_date,
            '%Y-%m-%d %H:%i:%s'
        ) <=> oi.shipping_limit_date
    )
    OR NOT (
        CAST(s.price AS DECIMAL(12,2)) <=> oi.price
    )
    OR NOT (
        CAST(s.freight_value AS DECIMAL(12,2)) <=> oi.freight_value
    );