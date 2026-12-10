USE olist_ecommerce;

WITH
order_metrics AS (
    SELECT
        COUNT(DISTINCT order_id) AS total_orders,
        COUNT(DISTINCT customer_id) AS total_customers,
        MIN(order_purchase_timestamp) AS first_order_date,
        MAX(order_purchase_timestamp) AS last_order_date
    FROM orders
),

sales_metrics AS (
    SELECT
        SUM(price) AS total_product_revenue,
        SUM(freight_value) AS total_freight_value,
        COUNT(DISTINCT order_id) AS orders_with_items
    FROM order_items
),

payment_metrics AS (
    SELECT
        SUM(payment_value) AS total_payment_value
    FROM order_payments
)

SELECT
    o.total_orders,
    o.total_customers,

    ROUND(s.total_product_revenue, 2)
        AS total_product_revenue,

    ROUND(s.total_freight_value, 2)
        AS total_freight_value,

    ROUND(p.total_payment_value, 2)
        AS total_payment_value,

    ROUND(
        s.total_product_revenue /
        NULLIF(s.orders_with_items, 0), 2
    ) AS average_order_value,

    ROUND(
        s.total_freight_value /
        NULLIF(s.orders_with_items, 0), 2
    ) AS average_freight_per_order,

    o.first_order_date,
    o.last_order_date

FROM order_metrics o
CROSS JOIN sales_metrics s
CROSS JOIN payment_metrics p;




SELECT
    order_status,
    COUNT(*) AS total_orders,

    ROUND(
        COUNT(*) * 100.0 /
        (SELECT COUNT(*) FROM orders), 2
    ) AS percentage_of_orders

FROM orders
GROUP BY order_status
ORDER BY total_orders DESC;




SELECT
    DATE_FORMAT(
        order_purchase_timestamp,
        '%Y-%m'
    ) AS order_month,

    COUNT(DISTINCT o.order_id) AS total_orders,

    ROUND(SUM(oi.price), 2) AS product_revenue,

    ROUND(SUM(oi.freight_value), 2) AS freight_revenue

FROM orders o

INNER JOIN order_items oi
    ON o.order_id = oi.order_id

WHERE o.order_purchase_timestamp IS NOT NULL

GROUP BY DATE_FORMAT(
    order_purchase_timestamp,
    '%Y-%m'
)

ORDER BY order_month;



-- ============================================
-- SECTION 2: CUSTOMER BEHAVIOR ANALYSIS
-- ============================================

-- Query 4: Unique customers and repeat buyers

WITH customer_orders AS (
    SELECT
        c.customer_unique_id,
        COUNT(DISTINCT o.order_id) AS total_orders
    FROM customers c
    INNER JOIN orders o
        ON c.customer_id = o.customer_id
    GROUP BY c.customer_unique_id
)

SELECT
    COUNT(*) AS total_unique_customers,

    SUM(
        CASE WHEN total_orders > 1
        THEN 1 ELSE 0 END
    ) AS repeat_customers,

    SUM(
        CASE WHEN total_orders = 1
        THEN 1 ELSE 0 END
    ) AS one_time_customers,

    ROUND(
        SUM(CASE WHEN total_orders > 1
        THEN 1 ELSE 0 END) * 100.0 / COUNT(*),
        2
    ) AS repeat_customer_percentage,

    ROUND(AVG(total_orders), 2)
        AS average_orders_per_customer

FROM customer_orders;



-- Query 5: Top 10 repeat customers

SELECT
    c.customer_unique_id,
    COUNT(DISTINCT o.order_id) AS total_orders

FROM customers c

INNER JOIN orders o
    ON c.customer_id = o.customer_id

GROUP BY c.customer_unique_id

HAVING COUNT(DISTINCT o.order_id) > 1

ORDER BY total_orders DESC

LIMIT 10;



-- Query 6: Customer purchase frequency

WITH customer_orders AS (
    SELECT
        c.customer_unique_id,
        COUNT(DISTINCT o.order_id) AS total_orders
    FROM customers c
    INNER JOIN orders o
        ON c.customer_id = o.customer_id
    GROUP BY c.customer_unique_id
)

SELECT
    total_orders,
    COUNT(*) AS number_of_customers

FROM customer_orders

GROUP BY total_orders

ORDER BY total_orders;


-- =====================================================
-- PRODUCT AND CATEGORY PERFORMANCE ANALYSIS
-- =====================================================

USE olist_ecommerce;

-- 1. Category-wise sales performance

SELECT
    COALESCE(
        t.product_category_name_english,
        p.product_category_name,
        'Unknown'
    ) AS product_category,

    COUNT(DISTINCT oi.order_id) AS total_orders,

    COUNT(oi.product_id) AS total_items_sold,

    ROUND(SUM(oi.price), 2) AS total_revenue,

    ROUND(AVG(oi.price), 2) AS average_product_price,

    ROUND(SUM(oi.freight_value), 2) AS total_freight

FROM order_items oi

JOIN products p
    ON oi.product_id = p.product_id

LEFT JOIN product_category_translation t
    ON p.product_category_name = t.product_category_name

GROUP BY product_category

ORDER BY total_revenue DESC;




-- 2. Top 10 products by revenue

SELECT
    oi.product_id,

    COALESCE(
        t.product_category_name_english,
        p.product_category_name,
        'Unknown'
    ) AS product_category,

    COUNT(DISTINCT oi.order_id) AS total_orders,

    SUM(oi.order_item_id) AS item_count,

    ROUND(SUM(oi.price), 2) AS total_revenue,

    ROUND(AVG(oi.price), 2) AS average_price

FROM order_items oi

JOIN products p
    ON oi.product_id = p.product_id

LEFT JOIN product_category_translation t
    ON p.product_category_name = t.product_category_name

GROUP BY
    oi.product_id,
    product_category

ORDER BY total_revenue DESC

LIMIT 10;


-- 3. Category contribution to total revenue

SELECT
    COALESCE(
        t.product_category_name_english,
        p.product_category_name,
        'Unknown'
    ) AS product_category,

    ROUND(SUM(oi.price), 2) AS category_revenue,

    ROUND(
        SUM(oi.price) * 100.0 /
        (SELECT SUM(price) FROM order_items),
        2
    ) AS revenue_percentage

FROM order_items oi

JOIN products p
    ON oi.product_id = p.product_id

LEFT JOIN product_category_translation t
    ON p.product_category_name = t.product_category_name

GROUP BY product_category

ORDER BY category_revenue DESC;