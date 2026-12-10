SHOW GLOBAL VARIABLES LIKE 'local_infile';

SELECT COUNT(*) AS staging_products
FROM products_staging;

USE olist_ecommerce;

LOAD DATA LOCAL INFILE
'F:/DA Projects/Ecommerce_SQL_PowerBI_Analysis/Dataset/Raw/olist_products_dataset.csv'
INTO TABLE products_staging
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS
(
    product_id,
    product_category_name,
    product_name_lenght,
    product_description_lenght,
    product_photos_qty,
    product_weight_g,
    product_length_cm,
    product_height_cm,
    product_width_cm
);

SELECT COUNT(*) AS staging_products
FROM products_staging;