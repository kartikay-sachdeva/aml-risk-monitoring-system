-- 1. Customer Dimension

CREATE TABLE dim_customer (
    customer_id SERIAL PRIMARY KEY,
    city VARCHAR(100),
    country VARCHAR(100),
    join_date DATE,
    risk_segment VARCHAR(20)
);

-- 2. Account Dimension

CREATE TABLE dim_account (
    account_id SERIAL PRIMARY KEY,
    customer_id INT REFERENCES dim_customer(customer_id),
    account_type VARCHAR(50),
    open_date DATE,
    status VARCHAR(20)
);

-- 3. Transactions Fact Table

CREATE TABLE fact_transactions (
    txn_id SERIAL PRIMARY KEY,
    account_id INT REFERENCES dim_account(account_id),
    txn_timestamp TIMESTAMP,
    amount NUMERIC(12,2),
    txn_type VARCHAR(20),
    channel VARCHAR(20),
    merchant_category VARCHAR(100),
    country VARCHAR(100),
    status VARCHAR(20)
);

-- 4. Flags Table

CREATE TABLE fact_flags (
    flag_id SERIAL PRIMARY KEY,
    txn_id INT REFERENCES fact_transactions(txn_id),
    flag_type VARCHAR(50),
    flag_reason TEXT,
    flag_score INT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 5. Daily Account Risk Table

CREATE TABLE fact_account_risk_daily (
    account_id INT REFERENCES dim_account(account_id),
    risk_date DATE,
    risk_score INT,
    risk_tier VARCHAR(20),
    total_flags INT,
    exposure_amount NUMERIC(14,2),
    PRIMARY KEY (account_id, risk_date)
);