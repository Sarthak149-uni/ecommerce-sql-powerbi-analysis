# Brazilian E-Commerce Sales Analysis | MySQL + Power BI

An end-to-end independent data analytics portfolio project using the Brazilian E-Commerce Public Dataset by Olist. MySQL is used for relational data storage, validation and SQL analysis; Power BI is used to build an interactive three-page report.

**Tools:** MySQL 8.0, MySQL Workbench, Power BI Desktop, Power Query, DAX, Git/GitHub  
**Dataset:** Brazilian E-Commerce Public Dataset by Olist (Kaggle)  
**Dashboard period shown:** September 2016–September 2018

## Quick links

- [Power BI report (.pbix)](PowerBI/Ecommerce_Sales_Analysis.pbix)
- [PDF report](Results/Ecommerce_Sales_Analysis.pdf)
- [SQL scripts](SQL/)
- [Project documentation](Documentation/README.md)
- [Dashboard screenshots](Screenshots/)
- [Dataset download and setup](Dataset/README.md)
- [Dataset licence and attribution](LICENSE_DATASET_NOTE.md)

## Project overview

This project analyzes sales performance, product-category performance, customer geography and delivery outcomes. It follows this workflow:

1. Import the Olist CSV files into a MySQL database.
2. Create and validate relational tables and keys.
3. Prepare analysis-ready SQL datasets/views.
4. Connect the prepared data to Power BI.
5. Build three dashboard pages and document findings.

## Business objectives

- Monitor sales, order volume, average order value and customer reach.
- Identify categories with high revenue and item volume.
- Compare category revenue contribution using a Top 10 vs Others grouping.
- Understand customer spend by state and order activity by city.
- Measure average delivery time and on-time delivery performance.

## Dashboard pages

### 1. Executive Overview
**Subtitle:** An executive overview of revenue, order trends, customer reach, product performance, and delivery outcomes.

Includes KPI cards for Total Sales, Average Order Value, Total Orders, Total Customers and On-Time Delivery Rate; a Monthly Sales Trend; an On-Time vs Late Deliveries donut; Revenue by Product Category; and Order Month/Delivery Status slicers.

### 2. Product & Category Analysis
**Subtitle:** An analysis of product category revenue, sales volume, average product prices, and category-wise contribution to overall revenue.

Includes Total Category Revenue, Items Sold and Average Category/Product Price cards; Revenue by Product Category; Top Categories by Items Sold; and a Revenue Contribution donut that groups the top ten categories separately and combines the rest as Others.

### 3. Customer & Delivery Analysis
**Subtitle:** Customer purchasing behavior, geographic performance, and delivery efficiency.

Includes Total Customers, Total Customer Orders, Total Customer Product Spend, Average Delivery Time and On-Time Delivery Rate cards; Customer Spending by State; Top 10 Cities by Customer Orders; Order Delivery Status Distribution; and Customer State/Delivery Status slicers.

## Results visible in the current dashboard screenshots

These are screenshot-observed values, not independently re-computed here. Recheck them in the final refreshed PBIX before publication.

| Metric | Displayed value |
|---|---:|
| Total Sales | $15.74M |
| Average Order Value | $160.24 |
| Total Orders | ~98K |
| Total Customers | ~95K |
| Category/Product Spend | 13.49M |
| Items Sold | ~112K |
| Average Category/Product Price | 145.92 |
| Average Delivery Time | 12.50 days |
| On-Time Delivery Rate | 91.89% |
| On-Time deliveries | ~88.64K |
| Late deliveries | ~7.83K |

**Metric note:** Total Sales and Total Product Spend/Category Revenue are separate measures in the current report. Confirm their SQL definitions and whether freight is included before explaining the difference.

## Repository structure

```text
ecommerce-sql-powerbi-analysis/
├── Dataset/
│   └── README.md
├── Documentation/
│   ├── README.md
│   ├── LICENSE_DATASET_NOTE.md
│   ├── PowerBI/
│   │   └── README.md
│   └── docs/
│       ├── project_overview.md
│       ├── data_dictionary.md
│       ├── data_model_and_etl.md
│       ├── sql_analysis.md
│       ├── power_bi_guide.md
│       ├── dashboard_insights.md
│       └── limitations_and_recommendations.md
├── LICENSE_DATASET_NOTE.md
├── PowerBI/
│   └── Ecommerce_Sales_Analysis.pbix
├── Results/
│   └── Ecommerce_Sales_Analysis.pdf
├── SQL/
│   ├── 01_Create_Database.sql
│   ├── 02_Create_Tables.sql
│   ├── 03_Verify_Tables_and_Relationships.sql
│   ├── 04.1–04.5_Products_Import_and_Cleanup.sql
│   ├── 05_Category_Translation_Import.sql
│   ├── 06_Sellers_Import.sql
│   ├── 07_Geolocation_Import.sql
│   ├── 08_Order_Items_Import.sql
│   ├── 09_Orders_Import.sql
│   ├── 10_Order_Payments_Import.sql
│   ├── 11_Order_Reviews_Import.sql
│   ├── 12–19_Import_*.sql
│   ├── 20_Final_Database_Verification.sql
│   ├── 20.1_Final_Database_Verification.sql
│   ├── 21_SQL_Business_Analysis.sql
│   ├── 22_Seller_Performance_Analysis.sql
│   └── 23_PowerBI_Views.sql
├── Screenshots/
│   ├── executive_overview.png
│   ├── product_category_analysis.png
│   └── customer_delivery_analysis.png
├── .gitignore
└── README.md
```

The original Olist CSV files are downloaded separately and placed in the local `Dataset/Raw/` folder; they are not committed to this repository. See [Dataset setup](Dataset/README.md) before importing the data.

## Dataset

The project uses nine Olist CSV files:

| File | Purpose |
|---|---|
| `olist_customers_dataset.csv` | Customer IDs and location |
| `olist_geolocation_dataset.csv` | ZIP-prefix geolocation records |
| `olist_order_items_dataset.csv` | Products, sellers, item prices and freight by order item |
| `olist_order_payments_dataset.csv` | Payment type, installments and payment values |
| `olist_order_reviews_dataset.csv` | Review scores and comments |
| `olist_orders_dataset.csv` | Order status and purchase/delivery timestamps |
| `olist_products_dataset.csv` | Product attributes and category |
| `olist_sellers_dataset.csv` | Seller IDs and location |
| `product_category_name_translation.csv` | Portuguese-to-English category translations |

**Source:** Olist, *Brazilian E-Commerce Public Dataset by Olist*, Kaggle.  
**Dataset URL:** https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce  
**Attribution:** Dataset provided by Olist and published on Kaggle. This project uses the dataset for an independent, non-commercial portfolio analysis.  
**Licence:** CC BY-NC-SA 4.0 (Creative Commons Attribution-NonCommercial-ShareAlike 4.0 International).

Please retain this attribution when sharing the project. Do not redistribute the raw CSV files unless you have confirmed that your use complies with the dataset licence. The dataset page identifies Olist as the provider and lists the CC BY-NC-SA 4.0 licence: https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce.

## Database design

Database: `olist_ecommerce`

Tables:
`customers`, `sellers`, `products`, `product_category_translation`, `geolocation`, `orders`, `order_items`, `order_payments`, `order_reviews`.

Main foreign-key relationships:
- `orders.customer_id` → `customers.customer_id`
- `order_items.order_id` → `orders.order_id`
- `order_items.product_id` → `products.product_id`
- `order_items.seller_id` → `sellers.seller_id`
- `order_payments.order_id` → `orders.order_id`
- `order_reviews.order_id` → `orders.order_id`

The geolocation table uses a generated surrogate key because ZIP-prefix values can repeat. The current schema does not enforce a direct foreign key from customer/seller ZIP prefixes to geolocation.

## Technology stack

| Technology | Use |
|---|---|
| MySQL 8.0 | Relational database and SQL analysis |
| MySQL Workbench | Table creation, CSV import and query execution |
| Power BI Desktop | Interactive report |
| Power Query | Data shaping |
| DAX | KPI and analytical measures |
| Git/GitHub | Version control and portfolio presentation |

## Reproduce the project

### Prerequisites
- MySQL Server 8.0 and MySQL Workbench
- Power BI Desktop
- Olist dataset CSV files

### 1. Create database
```sql
CREATE DATABASE IF NOT EXISTS olist_ecommerce;
USE olist_ecommerce;
```

### 2. Create tables
Run `SQL/02_Create_Tables.sql`.

### 3. Import CSV files
Use MySQL Workbench's Table Data Import Wizard. Recommended order:

1. customers
2. sellers
3. products
4. product_category_translation
5. geolocation
6. orders
7. order_items
8. order_payments
9. order_reviews

This order respects the main foreign-key dependencies.

### 4. Verify data
Check row counts, sample rows, nulls in key fields, duplicate keys and import warnings. The customer source file is expected to contain 99,441 rows; verify the actual imported count.

### 5. Prepare analysis data
Run the actual SQL query/view scripts in the `SQL/` folder. The Power BI model uses analytical fields such as category revenue, items sold, customer city/state, actual delivery days, delivery status and order month. Document the exact source view and definitions from your final scripts.

### 6. Open Power BI
Open `PowerBI/Ecommerce_Sales_Analysis.pbix`, update the data connection if prompted, and refresh. Never commit database passwords or credentials.

### 7. Validate report
Check all three pages, slicers, totals against SQL, date coverage and visual errors.

## Data quality and analytical considerations

- `customer_unique_id` is appropriate for distinct-customer analysis; `customer_id` identifies the customer record associated with an order.
- An order may have multiple item and payment rows. Joining multiple one-to-many tables at raw grain can multiply rows and inflate totals.
- Count distinct `order_id` for order counts.
- Use order-item grain for item counts and item-level revenue.
- Define sales, product spend and freight consistently.
- Exclude or separately label orders without delivery timestamps when calculating actual delivery duration.
- Define the delivery-rate denominator and status population explicitly.
- The first or last month may be partial; interpret monthly trends carefully.

## Limitations

- Historical data, not a live feed.
- One marketplace dataset; findings should not be generalized to all e-commerce businesses.
- City/state and ZIP-prefix data may contain spelling or location inconsistencies.
- The current dashboards are descriptive, not predictive or causal.
- Metrics depend on the final SQL view and DAX definitions.

## Future improvements

- Add payment method and installment analysis.
- Add seller performance and seller geography.
- Analyze review scores alongside delivery delays.
- Add month-over-month/year-over-year measures.
- Build a star schema and automated SQL data-quality checks.
- Add drill-through pages for category, state and seller details.

## Screenshots

Save your three final Power BI page screenshots in the `Screenshots/` folder using these exact filenames:

| Dashboard page | Required filename |
|---|---|
| Executive Overview (Dashboard 1) | `executive_overview.png` |
| Product & Category Analysis (Dashboard 2) | `product_category_analysis.png` |
| Customer & Delivery Analysis (Dashboard 3) | `customer_delivery_analysis.png` |

The filenames are case-sensitive on GitHub. If your screenshot files currently have different names, rename the actual files to match this table, or update the image paths below to match your chosen names.

![Executive Overview](Screenshots/executive_overview.png)

![Product & Category Analysis](Screenshots/product_category_analysis.png)

![Customer & Delivery Analysis](Screenshots/customer_delivery_analysis.png)

## Author

**Sarthak Uniyal**  
B.Tech Computer Science and Engineering (AIML), Graphic Era Hill University

Independent data analytics portfolio project.
