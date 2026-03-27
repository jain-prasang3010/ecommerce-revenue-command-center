import pandas as pd
import numpy as np
import random
from datetime import datetime, timedelta
import os

np.random.seed(42)
random.seed(42)

# Ensure data directory exists
os.makedirs('data', exist_ok=True)

print("Generating Products...")
# 100 products
categories = ['Electronics', 'Clothing', 'Home', 'Accessories', 'Beauty']
product_ids = [f"P{str(i).zfill(4)}" for i in range(1, 101)]
product_categories = np.random.choice(categories, 100)
# Make some products expensive and others cheap
prices = np.random.exponential(scale=2000, size=100) + 100
products_df = pd.DataFrame({
    'product_id': product_ids,
    'product_category_name': product_categories,
    'price': np.round(prices, 2),
    'inventory_count': np.random.randint(10, 500, size=100)
})
products_df.to_csv('data/products.csv', index=False)

print("Generating Customers...")
# 10,000 customers
customer_ids = [f"C{str(i).zfill(5)}" for i in range(1, 10001)]
states = ['Maharashtra', 'Delhi', 'Karnataka', 'Gujarat', 'Tamil Nadu', 'West Bengal', 'Telangana']
customer_states = np.random.choice(states, 10000, p=[0.25, 0.2, 0.15, 0.1, 0.1, 0.1, 0.1])
signup_dates = [datetime(2022, 1, 1) + timedelta(days=random.randint(0, 700)) for _ in range(10000)]
customers_df = pd.DataFrame({
    'customer_id': customer_ids,
    'customer_name': [f"Customer {i}" for i in range(1, 10001)],
    'customer_state': customer_states,
    'signup_date': [dt.strftime('%Y-%m-%d') for dt in signup_dates]
})
customers_df.to_csv('data/customers.csv', index=False)

print("Generating Orders...")
# 50,000 orders
order_ids = [f"O{str(i).zfill(5)}" for i in range(1, 50001)]
order_customer_ids = np.random.choice(customer_ids, 50000)
order_statuses = np.random.choice(['delivered', 'shipped', 'canceled'], 50000, p=[0.9, 0.05, 0.05])
order_dates = [datetime(2022, 6, 1) + timedelta(days=random.randint(0, 600), hours=random.randint(0, 23)) for _ in range(50000)]
orders_df = pd.DataFrame({
    'order_id': order_ids,
    'customer_id': order_customer_ids,
    'order_purchase_timestamp': [dt.strftime('%Y-%m-%d %H:%M:%S') for dt in order_dates],
    'order_status': order_statuses
})
orders_df.to_csv('data/orders.csv', index=False)

print("Generating Order Items (Pareto distribution)...")
# 20% of products get 60% of sales
top_20_products = product_ids[:20]
bottom_80_products = product_ids[20:]
prob_dist = [0.60/20]*20 + [0.40/80]*80

num_items_per_order = np.random.choice([1, 2, 3, 4], 50000, p=[0.6, 0.25, 0.1, 0.05])
order_items = []
current_order_id = []

for idx, order_id in enumerate(order_ids):
    count = num_items_per_order[idx]
    current_order_id.extend([order_id] * count)

chosen_products = np.random.choice(product_ids, sum(num_items_per_order), p=prob_dist)
# Map prices
price_map = dict(zip(products_df.product_id, products_df.price))
chosen_prices = [price_map[pid] for pid in chosen_products]

order_items_df = pd.DataFrame({
    'order_id': current_order_id,
    'product_id': chosen_products,
    'price': chosen_prices
})
order_items_df.to_csv('data/order_items.csv', index=False)

print("Generating Order Payments...")
# order payments value is sum of order items price
order_totals = order_items_df.groupby('order_id')['price'].sum().reset_index()
order_totals.columns = ['order_id', 'payment_value']

payment_methods = np.random.choice(['UPI', 'Credit Card', 'Debit Card', 'Net Banking'], len(order_totals), p=[0.5, 0.25, 0.15, 0.1])
order_totals['payment_method'] = payment_methods
order_totals['payment_value'] = np.round(order_totals['payment_value'], 2)

order_totals.to_csv('data/order_payments.csv', index=False)

print("Data Generation Complete! (>50K records generated)")
