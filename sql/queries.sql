-- =====================================================================
-- PesaPap growth analysis: SQL queries
-- Database: pesapap.db (SQLite), built from users.csv, transactions.csv, experiment.csv
-- Tables: users(user_id PK), transactions(txn_id PK, user_id FK), experiment(user_id PK/FK)
-- Each statement ends with a semicolon, and each is preceded by the business question it answers.
-- =====================================================================


-- =====================================================================
-- SETUP: clean-transactions view
-- Handling of the signup-date issue (see validation query below):
-- transactions dated before the user's signup date are excluded from all analysis.
-- Transactions on the signup date itself are kept.
-- =====================================================================
CREATE VIEW txns_clean AS
SELECT t.*
FROM transactions AS t
JOIN users AS u ON u.user_id = t.user_id
WHERE t.txn_date >= u.signup_date;


-- =====================================================================
-- VALIDATION
-- =====================================================================

-- Validation: How many transactions occur BEFORE the user's signup date,
-- which is logically impossible, and how large is the problem?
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


-- =====================================================================
-- QUESTIONS (all on clean transactions: txns_clean)
-- =====================================================================

-- Q(a): Which 10 transactions have the highest value?
SELECT
    t.txn_id,
    t.user_id,
    t.txn_date,
    t.product,
    t.amount
FROM txns_clean AS t
ORDER BY t.amount DESC, t.txn_id
LIMIT 10;


-- Q(b): What are revenue, transaction count and average transaction value
-- per county, sorted by revenue (highest first)?
SELECT
    u.county,
    COUNT(*)                AS txn_count,
    ROUND(SUM(t.amount), 0) AS revenue,
    ROUND(AVG(t.amount), 0) AS avg_txn_value
FROM txns_clean AS t
JOIN users      AS u ON u.user_id = t.user_id
GROUP BY u.county
ORDER BY revenue DESC;


-- Q(c): Which county and product combinations have more than 400 transactions?
-- The threshold of 400 was chosen after inspecting all 20 combination counts.
SELECT
    u.county,
    t.product,
    COUNT(*) AS txn_count
FROM txns_clean AS t
JOIN users      AS u ON u.user_id = t.user_id
GROUP BY u.county, t.product
HAVING COUNT(*) > 400
ORDER BY txn_count DESC;


-- Q(d): How do counties rank by total revenue (1 = highest)?
SELECT
    u.county,
    ROUND(SUM(t.amount), 0)                   AS revenue,
    RANK() OVER (ORDER BY SUM(t.amount) DESC) AS revenue_rank
FROM txns_clean AS t
JOIN users      AS u ON u.user_id = t.user_id
GROUP BY u.county
ORDER BY revenue_rank;


-- Q(e): How many transactions are Small, Medium or Large?
-- Small: amount < 600 / Medium: 600 to 1299 / Large: amount >= 1300
-- Cut-offs chosen from the amount percentiles (roughly the 33rd and 67th).
WITH labelled AS (
    SELECT
        txn_id,
        amount,
        CASE
            WHEN amount >= 1300 THEN 'Large'
            WHEN amount >= 600  THEN 'Medium'
            ELSE 'Small'
        END AS txn_size
    FROM txns_clean
)
SELECT
    txn_size,
    COUNT(*)              AS txn_count,
    ROUND(SUM(amount), 0) AS total_value
FROM labelled
GROUP BY txn_size
ORDER BY CASE txn_size WHEN 'Large' THEN 1 WHEN 'Medium' THEN 2 ELSE 3 END;


-- Q(f): Which registered users have never made a transaction on or after signup?
SELECT
    u.user_id,
    u.signup_date,
    u.county,
    u.acquisition_channel
FROM users AS u
LEFT JOIN txns_clean AS t ON t.user_id = u.user_id
WHERE t.txn_id IS NULL
ORDER BY u.signup_date;


-- Q(g): What is monthly transaction value, its change vs the previous month,
-- and is each month Growth or Decline? (CTE + LAG + CASE WHEN)
-- Note: January and June are partial months, so their trend labels are not like-for-like.
WITH monthly AS (
    SELECT
        strftime('%Y-%m', txn_date) AS month,
        SUM(amount)                 AS monthly_value
    FROM txns_clean
    GROUP BY strftime('%Y-%m', txn_date)
),
with_prev AS (
    SELECT
        month,
        monthly_value,
        LAG(monthly_value) OVER (ORDER BY month) AS prev_value
    FROM monthly
)
SELECT
    month,
    ROUND(monthly_value, 0)                                      AS monthly_value,
    ROUND(prev_value, 0)                                         AS prev_value,
    ROUND(100.0 * (monthly_value - prev_value) / prev_value, 1)  AS mom_pct,
    CASE
        WHEN prev_value IS NULL         THEN 'First month'
        WHEN monthly_value > prev_value THEN 'Growth'
        WHEN monthly_value < prev_value THEN 'Decline'
        ELSE 'Flat'
    END AS trend
FROM with_prev
ORDER BY month;


-- Q(h): What are monthly active users, their change vs the previous month,
-- and is each month Growth or Decline? (CTE + LAG + CASE WHEN)
-- Note: January and June are partial months, so their trend labels are not like-for-like.
WITH monthly AS (
    SELECT
        strftime('%Y-%m', txn_date) AS month,
        COUNT(DISTINCT user_id)     AS mau
    FROM txns_clean
    GROUP BY strftime('%Y-%m', txn_date)
),
with_prev AS (
    SELECT
        month,
        mau,
        LAG(mau) OVER (ORDER BY month) AS prev_mau
    FROM monthly
)
SELECT
    month,
    mau,
    prev_mau,
    ROUND(100.0 * (mau - prev_mau) / prev_mau, 1) AS mom_pct,
    CASE
        WHEN prev_mau IS NULL THEN 'First month'
        WHEN mau > prev_mau   THEN 'Growth'
        WHEN mau < prev_mau   THEN 'Decline'
        ELSE 'Flat'
    END AS trend
FROM with_prev
ORDER BY month;
