-- Percentile-Based Risk Tier Assignment

TRUNCATE TABLE fact_account_risk_daily;

WITH daily_flags AS (
    SELECT
        t.account_id,
        DATE(t.txn_timestamp) AS risk_date,
        COUNT(*) AS total_flags,
        SUM(f.flag_score) AS daily_flag_score,
        SUM(t.amount) AS exposure_amount
    FROM fact_flags f
    JOIN fact_transactions t
        ON t.txn_id = f.txn_id
    GROUP BY
        t.account_id,
        DATE(t.txn_timestamp)
),

daily_with_rolling AS (
    SELECT
        df.*,
        SUM(df.daily_flag_score) OVER (
            PARTITION BY df.account_id
            ORDER BY df.risk_date
            RANGE BETWEEN INTERVAL '6 days' PRECEDING AND CURRENT ROW
        ) AS risk_score_7d
    FROM daily_flags df
),

-- Compute percentile thresholds
thresholds AS (
    SELECT
        PERCENTILE_CONT(0.99) WITHIN GROUP (ORDER BY risk_score_7d) AS p99,
        PERCENTILE_CONT(0.95) WITHIN GROUP (ORDER BY risk_score_7d) AS p95,
        PERCENTILE_CONT(0.80) WITHIN GROUP (ORDER BY risk_score_7d) AS p80
    FROM daily_with_rolling
)

INSERT INTO fact_account_risk_daily
    (account_id, risk_date, risk_score, risk_tier, total_flags, exposure_amount)
SELECT
    d.account_id,
    d.risk_date,
    d.risk_score_7d::INT,
    CASE
        WHEN d.risk_score_7d >= t.p99 THEN 'Critical'
        WHEN d.risk_score_7d >= t.p95 THEN 'High'
        WHEN d.risk_score_7d >= t.p80 THEN 'Medium'
        ELSE 'Low'
    END AS risk_tier,
    d.total_flags,
    d.exposure_amount
FROM daily_with_rolling d
CROSS JOIN thresholds t;