-- Transaction View
CREATE OR REPLACE VIEW vw_txn_features AS
SELECT
    t.txn_id,
    t.account_id,
    t.txn_timestamp,
    t.amount,
    t.channel,
    t.country,
    t.status,

    EXTRACT(HOUR FROM t.txn_timestamp) AS hour_of_day,

    CASE 
        WHEN EXTRACT(HOUR FROM t.txn_timestamp) BETWEEN 0 AND 5 
        THEN 1 ELSE 0 
    END AS is_night_txn,

    COUNT(*) OVER (
        PARTITION BY t.account_id
        ORDER BY t.txn_timestamp
        RANGE BETWEEN INTERVAL '24 HOURS' PRECEDING AND CURRENT ROW
    ) AS txn_count_24h,

    SUM(t.amount) OVER (
        PARTITION BY t.account_id
        ORDER BY t.txn_timestamp
        RANGE BETWEEN INTERVAL '24 HOURS' PRECEDING AND CURRENT ROW
    ) AS sum_amount_24h,

    AVG(t.amount) OVER (
        PARTITION BY t.account_id
        ORDER BY t.txn_timestamp
        RANGE BETWEEN INTERVAL '30 DAYS' PRECEDING AND CURRENT ROW
    ) AS avg_amount_30d,

    STDDEV(t.amount) OVER (
        PARTITION BY t.account_id
        ORDER BY t.txn_timestamp
        RANGE BETWEEN INTERVAL '30 DAYS' PRECEDING AND CURRENT ROW
    ) AS std_amount_30d,

    EXTRACT(EPOCH FROM (
        t.txn_timestamp - LAG(t.txn_timestamp) OVER (
            PARTITION BY t.account_id
            ORDER BY t.txn_timestamp
        )
    )) / 86400 AS days_since_last_txn

FROM fact_transactions t;