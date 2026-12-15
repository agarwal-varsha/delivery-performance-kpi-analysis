"""Load the Olist CSV files into a SQLite database (olist.db).

Put the 9 CSV files from Kaggle in the data/ folder first.
The geolocation table is skipped: this project does not need it.
"""
import sqlite3
import pandas as pd

TABLES = {
    'orders': 'olist_orders_dataset.csv',
    'order_items': 'olist_order_items_dataset.csv',
    'customers': 'olist_customers_dataset.csv',
    'sellers': 'olist_sellers_dataset.csv',
    'reviews': 'olist_order_reviews_dataset.csv',
    'products': 'olist_products_dataset.csv',
    'payments': 'olist_order_payments_dataset.csv',
    'category_translation': 'product_category_name_translation.csv',
}

con = sqlite3.connect('olist.db')
for table, file in TABLES.items():
    df = pd.read_csv('data/' + file)
    df.to_sql(table, con, if_exists='replace', index=False)
    print(f'{table}: {len(df):,} rows')
con.close()
