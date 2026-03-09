import pandas as pd
import numpy as np
from faker import Faker
import psycopg2
from datetime import datetime, timedelta
import random

fake = Faker()

# Database Connection
conn = psycopg2.connect(
    host="localhost",
    database="aml_risk_monitoring",
    user="postgres",
    password="your_password"
)
cursor = conn.cursor()

# 1. Generate Customers
num_customers = 1000
customers = []
for _ in range(num_customers):
    customers.append((
        fake.city(),
        fake.country(),
        fake.date_between(start_date='-5y', end_date='today'),
        random.choice(["Low", "Medium", "High"])
    ))

cursor.executemany(
    "INSERT INTO dim_customer (city, country, join_date, risk_segment) VALUES (%s, %s, %s, %s)",
    customers
)
conn.commit()
print("Customers inserted.")

# 2. Generate Accounts
num_accounts = 1500
accounts = []
for acc_id in range(1, num_accounts + 1):
    accounts.append((
        random.randint(1, num_customers),
        random.choice(["Checking", "Savings", "Business"]),
        fake.date_between(start_date='-5y', end_date='today'),
        "Active"
    ))

cursor.executemany(
    "INSERT INTO dim_account (customer_id, account_type, open_date, status) VALUES (%s, %s, %s, %s)",
    accounts
)
conn.commit()
print("Accounts inserted.")

# 3. Generate Transactions
num_transactions = 200000
transactions = []
start_date = datetime.now() - timedelta(days=180)

for _ in range(num_transactions):
    txn_time = start_date + timedelta(
        minutes=random.randint(0, 180 * 24 * 60)
    )
    
    amount = round(np.random.exponential(scale=200), 2)

    transactions.append((
        random.randint(1, num_accounts),
        txn_time,
        amount,
        random.choice(["Debit", "Credit"]),
        random.choice(["ATM", "Web", "Mobile", "POS"]),
        random.choice(["Groceries", "Electronics", "Travel", "Utilities", "Transfer"]),
        random.choice(["Canada", "USA", "UK"]),
        random.choice(["Success", "Fail"])
    ))

cursor.executemany(
    """INSERT INTO fact_transactions 
    (account_id, txn_timestamp, amount, txn_type, channel, merchant_category, country, status)
    VALUES (%s, %s, %s, %s, %s, %s, %s, %s)""",
    transactions
)

conn.commit()
print("Transactions inserted.")

cursor.close()
conn.close()

print("Data generation complete.")