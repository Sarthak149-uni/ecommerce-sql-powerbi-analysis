# Data Dictionary

The descriptions below follow the MySQL table design. Confirm exact types and constraints against the final `CREATE TABLE` scripts.

## customers
| Column | Meaning |
|---|---|
| `customer_id` | Customer record identifier; primary key |
| `customer_unique_id` | Customer identity used for distinct-customer analysis |
| `customer_zip_code_prefix` | Customer ZIP prefix |
| `customer_city` | Customer city |
| `customer_state` | State abbreviation |

## sellers
| Column | Meaning |
|---|---|
| `seller_id` | Seller identifier; primary key |
| `seller_zip_code_prefix` | Seller ZIP prefix |
| `seller_city` | Seller city |
| `seller_state` | State abbreviation |

## products
| Column | Meaning |
|---|---|
| `product_id` | Product identifier; primary key |
| `product_category_name` | Original category |
| `product_name_lenght` | Product name length (source spelling) |
| `product_description_lenght` | Description length (source spelling) |
| `product_photos_qty` | Number of photos |
| `product_weight_g` | Weight in grams |
| `product_length_cm` | Length in centimeters |
| `product_height_cm` | Height in centimeters |
| `product_width_cm` | Width in centimeters |

## product_category_translation
| Column | Meaning |
|---|---|
| `product_category_name` | Original category name; primary key in current DDL |
| `product_category_name_english` | English translation |

## geolocation
| Column | Meaning |
|---|---|
| `geolocation_id` | Generated surrogate primary key |
| `geolocation_zip_code_prefix` | ZIP prefix |
| `geolocation_lat` | Latitude |
| `geolocation_lng` | Longitude |
| `geolocation_city` | City |
| `geolocation_state` | State abbreviation |

## orders
| Column | Meaning |
|---|---|
| `order_id` | Order identifier; primary key |
| `customer_id` | Customer record ID; foreign key |
| `order_status` | Order status |
| `order_purchase_timestamp` | Purchase timestamp |
| `order_approved_at` | Approval timestamp |
| `order_delivered_carrier_date` | Carrier handover timestamp |
| `order_delivered_customer_date` | Customer delivery timestamp |
| `order_estimated_delivery_date` | Estimated delivery date |

## order_items
| Column | Meaning |
|---|---|
| `order_id` | Order ID; part of composite primary key |
| `order_item_id` | Item sequence; part of composite primary key |
| `product_id` | Product ID; foreign key |
| `seller_id` | Seller ID; foreign key |
| `shipping_limit_date` | Shipping limit timestamp |
| `price` | Item price |
| `freight_value` | Freight value |

## order_payments
| Column | Meaning |
|---|---|
| `order_id` | Order ID; part of composite primary key |
| `payment_sequential` | Payment sequence; part of composite primary key |
| `payment_type` | Payment method |
| `payment_installments` | Installment count |
| `payment_value` | Payment amount |

## order_reviews
| Column | Meaning |
|---|---|
| `review_id` | Review ID; primary key |
| `order_id` | Related order ID; foreign key |
| `review_score` | Review score |
| `review_comment_title` | Review title |
| `review_comment_message` | Review text |
| `review_creation_date` | Review creation timestamp |
| `review_answer_timestamp` | Review response timestamp |

## Analytical fields shown in Power BI
`total_sales`, `average_order_value`, `total_orders`, `total_revenue`, `total_items_sold`, `average_product_price`, `revenue_percentage`, `total_product_spend`, `customer_city`, `customer_state`, `actual_delivery_days`, `delivery_status`, and `order_month`.

These may be view columns or measures. Record their exact definitions and source view from the final SQL/DAX model; names alone do not establish identical business meaning.
