-- query to avoid duplicates during reruns
TRUNCATE TABLE fact_flags RESTART IDENTITY;

--RULE 1: Large Transaction (Top 1%)
INSERT INTO fact_flags (txn_id, flag_type, flag_reason, flag_score)
SELECT
    t.txn_id,
    'RULE',
    'Large transaction (>= 99th percentile)',
    20
FROM fact_transactions t
WHERE t.amount >= (
    SELECT PERCENTILE_CONT(0.99) WITHIN GROUP (ORDER BY amount)
    FROM fact_transactions
);

--RULE 2: Night + Large
INSERT INTO fact_flags (txn_id, flag_type, flag_reason, flag_score)
SELECT
    f.txn_id,
    'RULE',
    'Night transaction (00:00-05:00) with high amount',
    15
FROM vw_txn_features f
WHERE f.is_night_txn = 1
  AND f.amount >= (
      SELECT PERCENTILE_CONT(0.98) WITHIN GROUP (ORDER BY amount)
      FROM fact_transactions
  );

--Rule 3: Velocity Spike (many transactions in 24h)
INSERT INTO fact_flags (txn_id, flag_type, flag_reason, flag_score)
SELECT
    f.txn_id,
    'RULE',
    'Velocity Spike: High no. of transactions in last 24h',
    15
FROM vw_txn_features f
WHERE txn_count_24h >= 14;

--Rule 4: 24h spend burst
INSERT INTO fact_flags (txn_id, flag_type, flag_reason, flag_score)
SELECT
    f.txn_id,
    'RULE',
    'Spend burst: 24h sum unusually high',
    20
FROM vw_txn_features f
WHERE f.sum_amount_24h >= (
    SELECT PERCENTILE_CONT(0.99) 
    WITHIN GROUP (ORDER BY sum_amount_24h)
    FROM vw_txn_features
);

--Rule 5: Dormant Account reactivation
INSERT INTO fact_flags (txn_id, flag_type, flag_reason, flag_score)
SELECT
    f.txn_id,
    'RULE',
    'Dormant Reactivation: > 30 days since last transaction',
    15
FROM vw_txn_features f
WHERE f.days_since_last_txn >= 30;

--Rule 6: Multiple failed transactions in 24h
INSERT INTO fact_flags (txn_id, flag_type, flag_reason, flag_score)
SELECT
    f.txn_id,
    'RULE',
    'Multiple Failures: 4+ failed transactions',
    15
FROM (
    SELECT 
        t.*, 
        COUNT(*) FILTER(WHERE t.status = 'Fail') OVER(
            PARTITION BY t.account_id
            ORDER BY t.txn_timestamp
            RANGE BETWEEN INTERVAL '24 HOURS' PRECEDING AND CURRENT ROW
        ) as fail_count_24h
    FROM fact_transactions t
) f
WHERE f.fail_count_24h >= 4;

--Rule 7: Structuring like pattern (near reporting threshold)
INSERT INTO fact_flags (txn_id, flag_type, flag_reason, flag_score)
SELECT
    t.txn_id,
    'RULE',
    'Structuring pattern: amount just below threshold',
    25
FROM fact_transactions t
WHERE t.amount BETWEEN 9500 AND 9999.99;

--Rule 8: Cross Border High Amount
INSERT INTO fact_flags (txn_id, flag_type, flag_reason, flag_score)
SELECT
    t.txn_id,
    'RULE',
    'Cross-border high amount transaction',
    20
FROM fact_transactions t
WHERE t.country <> 'Canada'
  AND t.amount >= (
      SELECT PERCENTILE_CONT(0.98) WITHIN GROUP (ORDER BY amount)
      FROM fact_transactions
  );