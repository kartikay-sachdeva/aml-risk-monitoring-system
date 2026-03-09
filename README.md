## Overview
This project simulates a financial risk monitoring system used in AML (Anti-Money Laundering) and fraud detection environments.

The system analyzes synthetic financial transactions to identify suspicious activity using SQL rule-based detection, statistical anomaly detection in Python, and account-level risk scoring, with results visualized in a Power BI executive dashboard.

The objective is to demonstrate how raw transactional data can be transformed into actionable risk insights.

## Tech Stack
- PostgreSQL – database and data modeling
- SQL – feature engineering and rule-based detection
- Python – synthetic data generation and anomaly detection
- Pandas / NumPy / Faker – data processing and simulation
- Power BI – risk monitoring dashboard
- GitHub – project version control

## Key Features
- Synthetic financial transaction dataset (~200k transactions)
- SQL window-function based behavioral feature engineering
- Rule-based suspicious activity detection
- Statistical anomaly detection using Z-scores
- Executive Power BI monitoring dashboard

## The dashboard provides a high-level monitoring view of financial risk exposure.

### Key metrics include:
- Total Transactions
- Total Alerts
- Alert Rate %
- Total Risk Exposure
- Risk Tier Distribution
- Alert Type Breakdown
- Top Risk Accounts

## Dashboard Screenshot
![Dashboard](screenshots/dashboard_overview.png)