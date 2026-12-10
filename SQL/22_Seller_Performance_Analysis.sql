
USE olist_ecommerce;

-- =====================================================
-- SELLER PERFORMANCE ANALYSIS
-- =====================================================

-- 1. Overall seller performance

SELECT
    COUNT(DISTINCT s.seller_id) AS total_sellers,
    COUNT(DISTINCT oi.order_id) AS total_orders,
    COUNT(*) AS total_items_sold,
    ROUND(SUM(oi.price), 2) AS total_revenue,
    ROUND(SUM(oi.freight_value), 2) AS total_freight,
    ROUND(AVG(oi.price), 2) AS average_item_price
FROM sellers s
LEFT JOIN order_items oi
    ON s.seller_id = oi.seller_id;


-- 2. Top 10 sellers by revenue

SELECT
    s.seller_id,
    s.seller_city,
    s.seller_state,
    COUNT(DISTINCT oi.order_id) AS total_orders,
    COUNT(*) AS total_items_sold,
    ROUND(SUM(oi.price), 2) AS total_revenue,
    ROUND(AVG(oi.price), 2) AS average_item_price
FROM sellers s
JOIN order_items oi
    ON s.seller_id = oi.seller_id
GROUP BY
    s.seller_id,
    s.seller_city,
    s.seller_state
ORDER BY total_revenue DESC
LIMIT 10;


-- 3. Top 10 sellers by number of orders

SELECT
    s.seller_id,
    s.seller_city,
    s.seller_state,
    COUNT(DISTINCT oi.order_id) AS total_orders,
    COUNT(*) AS total_items_sold,
    ROUND(SUM(oi.price), 2) AS total_revenue
FROM sellers s
JOIN order_items oi
    ON s.seller_id = oi.seller_id
GROUP BY
    s.seller_id,
    s.seller_city,
    s.seller_state
ORDER BY total_orders DESC
LIMIT 10;


-- 4. Seller performance by state

SELECT
    s.seller_state,
    COUNT(DISTINCT s.seller_id) AS total_sellers,
    COUNT(DISTINCT oi.order_id) AS total_orders,
    COUNT(oi.order_id) AS total_items_sold,
    ROUND(SUM(oi.price), 2) AS total_revenue
FROM sellers s
LEFT JOIN order_items oi
    ON s.seller_id = oi.seller_id
GROUP BY s.seller_state
ORDER BY total_revenue DESC;


-- 5. Sellers with the highest average item price

SELECT
    s.seller_id,
    s.seller_city,
    s.seller_state,
    COUNT(*) AS total_items_sold,
    ROUND(AVG(oi.price), 2) AS average_item_price,
    ROUND(SUM(oi.price), 2) AS total_revenue
FROM sellers s
JOIN order_items oi
    ON s.seller_id = oi.seller_id
GROUP BY
    s.seller_id,
    s.seller_city,
    s.seller_state
HAVING COUNT(*) >= 5
ORDER BY average_item_price DESC
LIMIT 10;




-- =====================================================
-- CUSTOMER EXPERIENCE & DELIVERY PERFORMANCE ANALYSIS
-- =====================================================

USE olist_ecommerce;

-- 1. Overall delivery performance

SELECT
    COUNT(*) AS delivered_orders,

    ROUND(
        AVG(
            DATEDIFF(
                order_delivered_customer_date,
                order_purchase_timestamp
            )
        ), 2
    ) AS average_delivery_days,

    ROUND(
        AVG(
            DATEDIFF(
                order_estimated_delivery_date,
                order_purchase_timestamp
            )
        ), 2
    ) AS average_estimated_delivery_days

FROM orders
WHERE order_status = 'delivered'
  AND order_delivered_customer_date IS NOT NULL
  AND order_purchase_timestamp IS NOT NULL
  AND order_estimated_delivery_date IS NOT NULL;


-- 2. On-time versus late deliveries

SELECT
    CASE
        WHEN order_delivered_customer_date
             <= order_estimated_delivery_date
        THEN 'On Time'
        ELSE 'Late'
    END AS delivery_status,

    COUNT(*) AS total_orders,

    ROUND(
        COUNT(*) * 100.0 /
        (SELECT COUNT(*)
         FROM orders
         WHERE order_status = 'delivered'
           AND order_delivered_customer_date IS NOT NULL
           AND order_estimated_delivery_date IS NOT NULL),
        2
    ) AS percentage

FROM orders

WHERE order_status = 'delivered'
  AND order_delivered_customer_date IS NOT NULL
  AND order_estimated_delivery_date IS NOT NULL

GROUP BY delivery_status;


-- 3. Average delivery days by customer state

SELECT
    c.customer_state,

    COUNT(DISTINCT o.order_id) AS total_orders,

    ROUND(
        AVG(
            DATEDIFF(
                o.order_delivered_customer_date,
                o.order_purchase_timestamp
            )
        ), 2
    ) AS average_delivery_days

FROM orders o

JOIN customers c
    ON o.customer_id = c.customer_id

WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL

GROUP BY c.customer_state

ORDER BY average_delivery_days DESC;






-- 4. Overall customer review performance

SELECT
    COUNT(*) AS total_reviews,

    ROUND(AVG(review_score), 2) AS average_review_score,

    SUM(review_score = 5) AS five_star_reviews,

    SUM(review_score = 1) AS one_star_reviews

FROM order_reviews;


-- 5. Review score distribution

SELECT
    review_score,

    COUNT(*) AS total_reviews,

    ROUND(
        COUNT(*) * 100.0 /
        (SELECT COUNT(*) FROM order_reviews),
        2
    ) AS review_percentage

FROM order_reviews

GROUP BY review_score

ORDER BY review_score;


-- 6. Delivery performance versus review score

WITH delivery_metrics AS (
    SELECT
        order_id,

        CASE
            WHEN order_delivered_customer_date
                 <= order_estimated_delivery_date
            THEN 'On Time'
            ELSE 'Late'
        END AS delivery_status

    FROM orders

    WHERE order_status = 'delivered'
      AND order_delivered_customer_date IS NOT NULL
      AND order_estimated_delivery_date IS NOT NULL
),

review_metrics AS (
    SELECT
        order_id,
        AVG(review_score) AS average_review_score

    FROM order_reviews

    GROUP BY order_id
)

SELECT
    d.delivery_status,

    COUNT(*) AS reviewed_orders,

    ROUND(
        AVG(r.average_review_score), 2
    ) AS average_review_score

FROM delivery_metrics d

JOIN review_metrics r
    ON d.order_id = r.order_id

GROUP BY d.delivery_status;
