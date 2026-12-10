# Dataset

This project uses the **Brazilian E-Commerce Public Dataset by Olist**.

## Original dataset source

- **Provider:** Olist
- **Dataset:** Brazilian E-Commerce Public Dataset by Olist
- **Kaggle URL:** https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce
- **Licence listed on Kaggle:** CC BY-NC-SA 4.0

## Download and setup

1. Open the Kaggle dataset page using the link above.
2. Download the dataset and extract the archive.
3. In the project directory, create the following local folder if it does not already exist:

   `Dataset/Raw/`

4. Place the nine original CSV files in `Dataset/Raw/`.
5. Import the CSV files into the `olist_ecommerce` MySQL database by following the SQL and project documentation.

## Expected CSV files

- `olist_customers_dataset.csv`
- `olist_geolocation_dataset.csv`
- `olist_order_items_dataset.csv`
- `olist_order_payments_dataset.csv`
- `olist_order_reviews_dataset.csv`
- `olist_orders_dataset.csv`
- `olist_products_dataset.csv`
- `olist_sellers_dataset.csv`
- `product_category_name_translation.csv`

## Repository and licence note

The original CSV files are intentionally **not included** in this GitHub repository. Download them from the original Kaggle source when reproducing the analysis.

The dataset is attributed to Olist and is listed under the **CC BY-NC-SA 4.0** licence on Kaggle. Review the licence terms and the Kaggle dataset page before redistributing the data or using it commercially. This project is an independent portfolio analysis; the dataset was not created by the project author.
