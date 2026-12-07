-- Validation: How many transactions occur BEFORE the user's signup date,
-- which is logically impossible?
SELECT
    COUNT(*)                                                       AS total_txns,
    SUM(CASE WHEN t.txn_date < u.signup_date THEN 1 ELSE 0 END)    AS pre_signup_txns,
    ROUND(100.0 * SUM(CASE WHEN t.txn_date < u.signup_date THEN 1 ELSE 0 END)
          / COUNT(*), 1)                                           AS pct_pre_signup,
    COUNT(DISTINCT CASE WHEN t.txn_date < u.signup_date
                        THEN t.user_id END)                        AS users_affected,
    ROUND(SUM(CASE WHEN t.txn_date < u.signup_date THEN t.amount ELSE 0 END), 0)
                                                                   AS value_pre_signup
FROM transactions AS t
JOIN users        AS u ON u.user_id = t.user_id;
