USE olist_ecommerce;

DROP TABLE IF EXISTS order_reviews_staging;

CREATE TABLE order_reviews_staging (
    review_id VARCHAR(50),
    order_id VARCHAR(50),
    review_score VARCHAR(20),
    review_comment_title TEXT,
    review_comment_message TEXT,
    review_creation_date VARCHAR(50),
    review_answer_timestamp VARCHAR(50)
);

LOAD DATA LOCAL INFILE
'F:/DA Projects/Ecommerce_SQL_PowerBI_Analysis/Dataset/Raw/olist_order_reviews_dataset.csv'

INTO TABLE order_reviews_staging

CHARACTER SET utf8mb4

FIELDS TERMINATED BY ','
ENCLOSED BY '"'
ESCAPED BY '"'

LINES TERMINATED BY '\n'

IGNORE 1 ROWS

(
    review_id,
    order_id,
    review_score,
    review_comment_title,
    review_comment_message,
    review_creation_date,
    review_answer_timestamp
);

SELECT COUNT(*) AS total_staging_reviews
FROM order_reviews_staging;

SELECT *
FROM order_reviews_staging
LIMIT 10;

-- Missing values
SELECT
    SUM(review_id IS NULL OR TRIM(review_id) = '') AS missing_review_ids,
    SUM(order_id IS NULL OR TRIM(order_id) = '') AS missing_order_ids,
    SUM(review_score IS NULL OR TRIM(review_score) = '') AS missing_scores
FROM order_reviews_staging;

-- Duplicate review IDs
SELECT COUNT(*) AS duplicate_review_ids
FROM (
    SELECT review_id
    FROM order_reviews_staging
    GROUP BY review_id
    HAVING COUNT(*) > 1
) AS duplicates;

-- Invalid review scores
SELECT COUNT(*) AS invalid_review_scores
FROM order_reviews_staging
WHERE review_score IS NULL
   OR TRIM(review_score) = ''
   OR CAST(review_score AS UNSIGNED) NOT BETWEEN 1 AND 5;

-- Unmatched orders
SELECT COUNT(*) AS unmatched_orders
FROM order_reviews_staging r
LEFT JOIN orders o
    ON r.order_id = o.order_id
WHERE o.order_id IS NULL;


USE olist_ecommerce;

SELECT
    review_id,
    COUNT(*) AS occurrences,
    COUNT(DISTINCT order_id) AS different_orders
FROM order_reviews_staging
GROUP BY review_id
HAVING COUNT(*) > 1
ORDER BY occurrences DESC
LIMIT 20;

SELECT *
FROM order_reviews_staging
WHERE review_id IN (
    SELECT review_id
    FROM order_reviews_staging
    GROUP BY review_id
    HAVING COUNT(*) > 1
)
ORDER BY review_id, review_creation_date;

USE olist_ecommerce;

SELECT
    COUNT(*) AS duplicate_review_order_pairs
FROM (
    SELECT review_id, order_id
    FROM order_reviews_staging
    GROUP BY review_id, order_id
    HAVING COUNT(*) > 1
) AS duplicates;

SELECT
    COUNT(*) AS total_staging_reviews,
    COUNT(DISTINCT review_id) AS unique_review_ids,
    COUNT(DISTINCT CONCAT(review_id, '|', order_id)) AS unique_review_order_pairs
FROM order_reviews_staging;
USE olist_ecommerce;

ALTER TABLE order_reviews
DROP PRIMARY KEY;

ALTER TABLE order_reviews
ADD PRIMARY KEY (review_id, order_id);


INSERT INTO order_reviews (
    review_id,
    order_id,
    review_score,
    review_comment_title,
    review_comment_message,
    review_creation_date,
    review_answer_timestamp
)
SELECT
    review_id,
    order_id,
    CAST(review_score AS UNSIGNED),
    review_comment_title,
    review_comment_message,
    STR_TO_DATE(TRIM(review_creation_date), '%Y-%m-%d %H:%i:%s'),
    STR_TO_DATE(TRIM(review_answer_timestamp), '%Y-%m-%d %H:%i:%s')
FROM order_reviews_staging;

SELECT
    COUNT(*) AS total_reviews,
    COUNT(DISTINCT review_id) AS unique_review_ids,
    COUNT(DISTINCT CONCAT(review_id, '|', order_id))
        AS unique_review_order_pairs
FROM order_reviews;