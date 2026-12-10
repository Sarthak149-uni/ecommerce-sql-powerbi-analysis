USE olist_ecommerce;

-- Delivered orders without a delivery timestamp
SELECT
    COUNT(*) AS delivered_without_delivery_date
FROM orders
WHERE order_status = 'delivered'
  AND order_delivered_customer_date IS NULL;
  
  CREATE OR REPLACE VIEW vw_monthly_sales AS
SELECT
    DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m')
        AS order_month,
    COUNT(DISTINCT o.order_id) AS total_orders,
    COUNT(DISTINCT o.customer_id) AS total_customers,
    ROUND(SUM(oi.price), 2) AS product_revenue,
    ROUND(SUM(oi.freight_value), 2) AS freight_revenue,
    ROUND(SUM(oi.price + oi.freight_value), 2)
        AS total_sales
FROM orders o
JOIN order_items oi
    ON o.order_id = oi.order_id
WHERE o.order_status NOT IN ('canceled', 'unavailable')
GROUP BY
    DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m');
    
    SELECT *
FROM vw_monthly_sales
ORDER BY order_month;




-- ==========================================
-- VIEW 2: PRODUCT CATEGORY PERFORMANCE
-- ==========================================

CREATE OR REPLACE VIEW vw_category_performance AS

WITH category_sales AS (
    SELECT
        COALESCE(
            t.product_category_name_english,
            p.product_category_name,
            'Unknown'
        ) AS product_category,

        COUNT(DISTINCT o.order_id) AS total_orders,
        COUNT(*) AS total_items_sold,

        ROUND(SUM(oi.price), 2) AS total_revenue,

        ROUND(SUM(oi.freight_value), 2) AS total_freight,

        ROUND(AVG(oi.price), 2) AS average_product_price

    FROM order_items oi

    JOIN orders o
        ON oi.order_id = o.order_id

    JOIN products p
        ON oi.product_id = p.product_id

    LEFT JOIN product_category_translation t
        ON p.product_category_name =
           t.product_category_name

    WHERE o.order_status NOT IN ('canceled', 'unavailable')

    GROUP BY
        COALESCE(
            t.product_category_name_english,
            p.product_category_name,
            'Unknown'
        )
)

SELECT
    product_category,
    total_orders,
    total_items_sold,
    total_revenue,
    total_freight,
    average_product_price,

    ROUND(
        total_revenue * 100.0 /
        NULLIF(SUM(total_revenue) OVER (), 0),
        2
    ) AS revenue_percentage

FROM category_sales;



SELECT *
FROM vw_category_performance
ORDER BY total_revenue DESC;



-- ==========================================
-- VIEW 3: CUSTOMER PERFORMANCE
-- ==========================================

CREATE OR REPLACE VIEW vw_customer_performance AS

SELECT
    c.customer_unique_id,

    c.customer_city,
    c.customer_state,

    COUNT(DISTINCT o.order_id) AS total_orders,

    ROUND(
        SUM(oi.price),
        2
    ) AS total_product_spend,

    ROUND(
        SUM(oi.price + oi.freight_value),
        2
    ) AS total_spend,

    ROUND(
        AVG(oi.price + oi.freight_value),
        2
    ) AS average_item_value,

    MIN(o.order_purchase_timestamp) AS first_order_date,

    MAX(o.order_purchase_timestamp) AS last_order_date

FROM customers c

JOIN orders o
    ON c.customer_id = o.customer_id

JOIN order_items oi
    ON o.order_id = oi.order_id

WHERE o.order_status NOT IN ('canceled', 'unavailable')

GROUP BY
    c.customer_unique_id,
    c.customer_city,
    c.customer_state;
    
    
    SELECT *
FROM vw_customer_performance
ORDER BY total_spend DESC
LIMIT 20;




-- ==========================================
-- VIEW 4: DELIVERY PERFORMANCE
-- ==========================================

CREATE OR REPLACE VIEW vw_delivery_performance AS

SELECT
    o.order_id,
    c.customer_unique_id,

    c.customer_city,
    c.customer_state,

    o.order_purchase_timestamp,

    o.order_delivered_customer_date,

    o.order_estimated_delivery_date,

    DATEDIFF(
        o.order_delivered_customer_date,
        o.order_purchase_timestamp
    ) AS actual_delivery_days,

    DATEDIFF(
        o.order_estimated_delivery_date,
        o.order_purchase_timestamp
    ) AS estimated_delivery_days,

    CASE
        WHEN o.order_delivered_customer_date
             <= o.order_estimated_delivery_date
        THEN 'On Time'

        WHEN o.order_delivered_customer_date
             > o.order_estimated_delivery_date
        THEN 'Late'

        ELSE 'Unknown'
    END AS delivery_status

FROM orders o

JOIN customers c
    ON o.customer_id = c.customer_id

WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL;
  
  
  SELECT
    delivery_status,
    COUNT(*) AS total_orders,
    ROUND(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (),
        2
    ) AS percentage
FROM vw_delivery_performance
GROUP BY delivery_status;

SHOW FULL TABLES
WHERE Table_type = 'VIEW';