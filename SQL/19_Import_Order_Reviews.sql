USE olist_ecommerce;

-- ============================================
-- STEP 1: Create order reviews staging table
-- ============================================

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


-- ============================================
-- STEP 2: Load CSV into staging table
-- ============================================

LOAD DATA LOCAL INFILE
'F:/DA Projects/Ecommerce_SQL_PowerBI_Analysis/Dataset/Raw/olist_order_reviews_dataset.csv'

INTO TABLE order_reviews_staging

FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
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
);-- ============================================
-- STEP 3: Verify staging record count
-- ============================================

SELECT COUNT(*) AS total_staging_reviews
FROM order_reviews_staging;

-- STEP 4: Preview staging records

SELECT *
FROM order_reviews_staging
LIMIT 10;

-- ============================================
-- STEP 5: Check missing values
-- ============================================

SELECT
    SUM(review_id IS NULL OR TRIM(review_id) = '')
        AS missing_review_ids,

    SUM(order_id IS NULL OR TRIM(order_id) = '')
        AS missing_order_ids,

    SUM(review_score IS NULL OR TRIM(review_score) = '')
        AS missing_review_scores,

    SUM(review_creation_date IS NULL OR TRIM(review_creation_date) = '')
        AS missing_creation_dates,

    SUM(review_answer_timestamp IS NULL OR TRIM(review_answer_timestamp) = '')
        AS missing_answer_dates

FROM order_reviews_staging;

-- ============================================
-- STEP 6: Check duplicate review IDs
-- ============================================

SELECT COUNT(*) AS duplicate_review_ids
FROM (
    SELECT review_id
    FROM order_reviews_staging
    GROUP BY review_id
    HAVING COUNT(*) > 1
) AS duplicates;

-- ============================================
-- STEP 7: Check unmatched order IDs
-- ============================================

SELECT COUNT(*) AS unmatched_orders
FROM order_reviews_staging s

LEFT JOIN orders o
    ON TRIM(s.order_id) = o.order_id

WHERE o.order_id IS NULL;

-- ============================================
-- STEP 8: Validate review scores
-- ============================================

SELECT
    SUM(
        CAST(review_score AS UNSIGNED) NOT BETWEEN 1 AND 5
    ) AS invalid_review_scores

FROM order_reviews_staging;

-- ============================================
-- STEP 9: Validate review dates
-- ============================================

SELECT
    SUM(
        STR_TO_DATE(
            NULLIF(TRIM(review_creation_date), ''),
            '%Y-%m-%d %H:%i:%s'
        ) IS NULL
    ) AS invalid_creation_dates,

    SUM(
        STR_TO_DATE(
            NULLIF(TRIM(review_answer_timestamp), ''),
            '%Y-%m-%d %H:%i:%s'
        ) IS NULL
    ) AS invalid_answer_dates

FROM order_reviews_staging;

-- ============================================
-- STEP 10: Check existing final records
-- ============================================

SELECT COUNT(*) AS existing_final_records
FROM order_reviews;

-- ============================================
-- STEP 11: Insert records into final table
-- ============================================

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
    TRIM(review_id),
    TRIM(order_id),
    CAST(review_score AS UNSIGNED),
    NULLIF(TRIM(review_comment_title), ''),
    NULLIF(TRIM(review_comment_message), ''),

    STR_TO_DATE(
        NULLIF(TRIM(review_creation_date), ''),
        '%Y-%m-%d %H:%i:%s'
    ),

    STR_TO_DATE(
        NULLIF(TRIM(review_answer_timestamp), ''),
        '%Y-%m-%d %H:%i:%s'
    )

FROM order_reviews_staging;
USE olist_ecommerce;

-- 1. Compare total rows and unique review IDs
SELECT
    COUNT(*) AS staging_rows,
    COUNT(DISTINCT review_id) AS unique_review_ids,
    COUNT(*) - COUNT(DISTINCT review_id) AS repeated_id_rows
FROM order_reviews_staging;

-- 2. Find how many review IDs occur more than once
SELECT COUNT(*) AS duplicate_id_groups
FROM (
    SELECT review_id
    FROM order_reviews_staging
    GROUP BY review_id
    HAVING COUNT(*) > 1
) AS duplicates;

-- 3. Display examples of repeated review IDs
SELECT
    review_id,
    COUNT(*) AS occurrences
FROM order_reviews_staging
GROUP BY review_id
HAVING COUNT(*) > 1
ORDER BY occurrences DESC
LIMIT 10;

-- 4. Inspect the staging table structure
DESCRIBE order_reviews_staging;

-- 5. Check final-table row count and unique IDs
SELECT
    COUNT(*) AS final_rows,
    COUNT(DISTINCT review_id) AS unique_final_review_ids
FROM order_reviews;

SHOW WARNINGS;

USE olist_ecommerce;

-- Check the number of staging records
SELECT COUNT(*) AS staging_rows
FROM order_reviews_staging;

-- Check how many distinct review IDs exist
SELECT COUNT(DISTINCT review_id) AS unique_review_ids
FROM order_reviews_staging;

-- Check whether repeated review IDs have identical data
SELECT
    review_id,
    COUNT(*) AS occurrences,
    COUNT(DISTINCT CONCAT_WS('|',
        order_id,
        review_score,
        review_comment_title,
        review_comment_message,
        review_creation_date,
        review_answer_timestamp
    )) AS distinct_record_versions
FROM order_reviews_staging
GROUP BY review_id
HAVING COUNT(*) > 1
ORDER BY occurrences DESC
LIMIT 20;

USE olist_ecommerce;

SELECT
    COUNT(*) AS staging_rows,
    COUNT(DISTINCT review_id) AS unique_review_ids,
    COUNT(*) - COUNT(DISTINCT review_id) AS extra_duplicate_rows
FROM order_reviews_staging;

SELECT
    review_id,
    COUNT(*) AS occurrences
FROM order_reviews_staging
GROUP BY review_id
HAVING COUNT(*) > 1
ORDER BY occurrences DESC
LIMIT 10;

SELECT
    review_id,
    COUNT(*) AS occurrences,
    COUNT(DISTINCT CONCAT_WS('|',
        order_id,
        review_score,
        review_comment_title,
        review_comment_message,
        review_creation_date,
        review_answer_timestamp
    )) AS distinct_record_versions
FROM order_reviews_staging
GROUP BY review_id
HAVING COUNT(*) > 1
ORDER BY occurrences DESC
LIMIT 10;
USE olist_ecommerce;

TRUNCATE TABLE order_reviews_staging;
SELECT
    COUNT(*) AS staging_rows,
    COUNT(DISTINCT review_id) AS unique_review_ids,
    COUNT(*) - COUNT(DISTINCT review_id) AS duplicate_rows
FROM order_reviews_staging;

-- STEP 15: Inspect duplicate review IDs

SELECT
    review_id,
    COUNT(*) AS occurrences,
    COUNT(DISTINCT CONCAT_WS('|',
        order_id,
        review_score,
        review_comment_title,
        review_comment_message,
        review_creation_date,
        review_answer_timestamp
    )) AS distinct_record_versions
FROM order_reviews_staging
GROUP BY review_id
HAVING COUNT(*) > 1
ORDER BY occurrences DESC
LIMIT 15;
SHOW WARNINGS;
SELECT
    COUNT(*) AS duplicate_id_groups
FROM (
    SELECT review_id
    FROM order_reviews_staging
    GROUP BY review_id
    HAVING COUNT(*) > 1
) AS duplicates;

SELECT
    COUNT(*) AS staging_rows,
    COUNT(DISTINCT review_id) AS unique_review_ids
FROM order_reviews_staging;

SELECT *
FROM order_reviews_staging
LIMIT 10;



USE olist_ecommerce;

SELECT
    review_id,
    COUNT(*) AS occurrences,
    COUNT(DISTINCT CONCAT_WS('|',
        order_id,
        review_score,
        review_comment_title,
        review_comment_message,
        review_creation_date,
        review_answer_timestamp
    )) AS distinct_record_versions
FROM order_reviews_staging
GROUP BY review_id
HAVING COUNT(*) > 1
ORDER BY occurrences DESC
LIMIT 10;

SELECT COUNT(*) AS final_review_rows
FROM order_reviews;

DESCRIBE order_reviews;


USE olist_ecommerce;

-- Check repeated review_id + order_id combinations
SELECT
    COUNT(*) AS duplicate_key_groups
FROM (
    SELECT
        review_id,
        order_id
    FROM order_reviews_staging
    GROUP BY review_id, order_id
    HAVING COUNT(*) > 1
) AS duplicates;



SELECT
    review_id,
    order_id,
    COUNT(*) AS occurrences,
    COUNT(DISTINCT CONCAT_WS('|',
        review_score,
        review_comment_title,
        review_comment_message,
        review_creation_date,
        review_answer_timestamp
    )) AS distinct_record_versions
FROM order_reviews_staging
GROUP BY review_id, order_id
HAVING COUNT(*) > 1
ORDER BY occurrences DESC
LIMIT 10;


SELECT COUNT(*) AS final_review_rows
FROM order_reviews;


USE olist_ecommerce;

-- Check whether any staging records are missing
-- from the final table.

SELECT COUNT(*) AS missing_from_final
FROM order_reviews_staging s
LEFT JOIN order_reviews f
    ON s.review_id = f.review_id
    AND s.order_id = f.order_id
WHERE f.review_id IS NULL;

-- Check whether any records have different values

SELECT COUNT(*) AS mismatched_records
FROM order_reviews_staging s
INNER JOIN order_reviews f
    ON s.review_id = f.review_id
    AND s.order_id = f.order_id
WHERE
    NOT (s.review_score <=> f.review_score)
    OR NOT (s.review_comment_title <=> f.review_comment_title)
    OR NOT (s.review_comment_message <=> f.review_comment_message)
    OR NOT (STR_TO_DATE(s.review_creation_date, '%Y-%m-%d %H:%i:%s')
            <=> f.review_creation_date)
    OR NOT (STR_TO_DATE(s.review_answer_timestamp, '%Y-%m-%d %H:%i:%s')
            <=> f.review_answer_timestamp);