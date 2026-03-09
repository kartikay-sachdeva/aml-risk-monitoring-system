import psycopg2
import pandas as pd
import numpy as np

# Database Connection
conn = psycopg2.connect(
    host="localhost",
    database="aml_risk_monitoring",
    user="postgres",
    password="your_password"
)

# Pull Feature View
query = """
SELECT txn_id, account_id, amount, avg_amount_30d, std_amount_30d
FROM vw_txn_features
WHERE std_amount_30d IS NOT NULL
AND std_amount_30d > 0
"""

df = pd.read_sql(query, conn)

# Calculate Z-score
df["z_score"] = (df["amount"] - df["avg_amount_30d"]) / df["std_amount_30d"]

# Calibrate Threshold
# Start conservative
threshold = 3.5
outliers = df[np.abs(df["z_score"]) > threshold]
print(f"Statistical outliers detected: {len(outliers)}")

# Insert Into fact_flags
cursor = conn.cursor()

for _, row in outliers.iterrows():
    cursor.execute(
        """
        INSERT INTO fact_flags (txn_id, flag_type, flag_reason, flag_score)
        VALUES (%s, %s, %s, %s)
        """,
        (
            int(row["txn_id"]),
            "OUTLIER",
            f"Statistical anomaly (|Z| > {threshold})",
            25
        )
    )

conn.commit()
cursor.close()
conn.close()
print("Outlier flags inserted successfully.")