# Data Model and ETL

## Database
`olist_ecommerce`

## Main relationships
- `orders.customer_id` → `customers.customer_id`
- `order_items.order_id` → `orders.order_id`
- `order_items.product_id` → `products.product_id`
- `order_items.seller_id` → `sellers.seller_id`
- `order_payments.order_id` → `orders.order_id`
- `order_reviews.order_id` → `orders.order_id`

`geolocation` uses a generated surrogate primary key because ZIP prefixes can repeat. No direct customer/seller ZIP foreign key is enforced in the current schema.

## Recommended import order
1. customers
2. sellers
3. products
4. product_category_translation
5. geolocation
6. orders
7. order_items
8. order_payments
9. order_reviews

## ETL stages
**Extract:** Download the nine CSV files and preserve an unchanged raw copy locally.

**Load:** Create the database and tables, then import CSVs using MySQL Workbench.

**Validate:** Compare row counts, inspect sample rows, check nulls in key fields, check duplicate primary/composite keys, and review import warnings.

**Transform:** Use SQL joins and aggregations to create reporting datasets. Respect table grain: orders are order-level, order_items are item-level, payments are payment-level, and reviews are review-level.

**Report:** Connect Power BI to the prepared data, create measures and build the three report pages.

## Validation examples
```sql
USE olist_ecommerce;

SELECT COUNT(*) AS total_customers FROM customers;
SELECT * FROM customers LIMIT 10;

SELECT customer_id, COUNT(*) AS duplicate_count
FROM customers
GROUP BY customer_id
HAVING COUNT(*) > 1;

SELECT COUNT(*) AS total_orders FROM orders;
SELECT COUNT(*) AS total_order_items FROM order_items;
```

The customer CSV is expected to contain 99,441 rows; use this as a reference and verify the actual import.
