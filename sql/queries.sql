
-- ============================================================
-- PESAPAP GROWTH ANALYTICS
-- SQL BUSINESS QUESTIONS
-- ============================================================

-- VALIDATION:
-- How many transactions occurred before the associated user's
-- signup date, and how many users are affected?

SELECT
    COUNT(*) AS invalid_transaction_count,
    COUNT(DISTINCT t.user_id) AS affected_users,
    ROUND(
        100.0 * COUNT(*) / (SELECT COUNT(*) FROM transactions),
        2
    ) AS invalid_transaction_percentage
FROM transactions AS t
JOIN users AS u
    ON t.user_id = u.user_id
WHERE DATE(t.txn_date) < DATE(u.signup_date);


-- QUESTION A:
-- How many users signed up in each county?

SELECT
    county,
    COUNT(*) AS total_signups
FROM users
GROUP BY county
ORDER BY total_signups DESC;


-- QUESTION B:
-- How many users were acquired through each acquisition channel?

SELECT
    acquisition_channel,
    COUNT(*) AS total_signups
FROM users
GROUP BY acquisition_channel
ORDER BY total_signups DESC;


-- QUESTION C:
-- How did user signups change month by month?

SELECT
    STRFTIME('%Y-%m', signup_date) AS signup_month,
    COUNT(*) AS total_signups
FROM users
GROUP BY STRFTIME('%Y-%m', signup_date)
ORDER BY signup_month;


-- QUESTION D:
-- Which products generate the highest transaction volume
-- and total transaction value, using valid transactions only?

SELECT
    t.product,
    COUNT(*) AS transaction_count,
    COUNT(DISTINCT t.user_id) AS unique_users,
    SUM(t.amount) AS total_transaction_value,
    ROUND(AVG(t.amount), 2) AS average_transaction_value
FROM transactions AS t
JOIN users AS u
    ON t.user_id = u.user_id
WHERE DATE(t.txn_date) >= DATE(u.signup_date)
GROUP BY t.product
ORDER BY total_transaction_value DESC;


-- QUESTION E:
-- Which counties generate the highest transaction value,
-- using valid transactions only?

SELECT
    u.county,
    COUNT(t.txn_id) AS transaction_count,
    COUNT(DISTINCT u.user_id) AS transacting_users,
    SUM(t.amount) AS total_transaction_value
FROM transactions AS t
JOIN users AS u
    ON t.user_id = u.user_id
WHERE DATE(t.txn_date) >= DATE(u.signup_date)
GROUP BY u.county
ORDER BY total_transaction_value DESC;


-- QUESTION F:
-- Which acquisition channels have the most active users
-- and the highest average transaction value per active user?

SELECT
    u.acquisition_channel,
    COUNT(DISTINCT u.user_id) AS active_users,
    COUNT(t.txn_id) AS transaction_count,
    SUM(t.amount) AS total_transaction_value,
    ROUND(
        1.0 * SUM(t.amount) / COUNT(DISTINCT u.user_id),
        2
    ) AS average_value_per_active_user
FROM users AS u
JOIN transactions AS t
    ON u.user_id = t.user_id
WHERE DATE(t.txn_date) >= DATE(u.signup_date)
GROUP BY u.acquisition_channel
ORDER BY average_value_per_active_user DESC;


-- QUESTION G: How does monthly transaction value change compared with the previous month?
WITH monthly_transaction_value AS (
    SELECT
        STRFTIME('%Y-%m', txn_date) AS transaction_month,
        SUM(amount) AS total_transaction_value
    FROM valid_transactions
    GROUP BY STRFTIME('%Y-%m', txn_date)
),
monthly_comparison AS (
    SELECT
        transaction_month,
        total_transaction_value,
        LAG(total_transaction_value) OVER (
            ORDER BY transaction_month
        ) AS previous_month_transaction_value
    FROM monthly_transaction_value
)
SELECT
    transaction_month,
    ROUND(total_transaction_value, 2) AS total_transaction_value,
    ROUND(previous_month_transaction_value, 2) AS previous_month_transaction_value,
    ROUND(
        total_transaction_value - previous_month_transaction_value, 2
    ) AS transaction_value_change,
    ROUND(
        (total_transaction_value - previous_month_transaction_value)
        / NULLIF(previous_month_transaction_value, 0) * 100, 2
    ) AS percentage_change,
    CASE
        WHEN previous_month_transaction_value IS NULL THEN 'No prior month'
        WHEN total_transaction_value > previous_month_transaction_value THEN 'Increasing'
        WHEN total_transaction_value < previous_month_transaction_value THEN 'Decreasing'
        ELSE 'Unchanged'
    END AS transaction_value_trend
FROM monthly_comparison
ORDER BY transaction_month;


-- QUESTION H:
-- How does the number of monthly active users change compared
-- with the previous month?
-- Uses a CTE, CASE WHEN and LAG as required.

WITH monthly_active_users AS (
    SELECT
        STRFTIME('%Y-%m', t.txn_date) AS transaction_month,
        COUNT(DISTINCT t.user_id) AS active_users
    FROM transactions AS t
    JOIN users AS u
        ON t.user_id = u.user_id
    WHERE DATE(t.txn_date) >= DATE(u.signup_date)
    GROUP BY STRFTIME('%Y-%m', t.txn_date)
),

active_user_comparison AS (
    SELECT
        transaction_month,
        active_users,
        LAG(active_users) OVER (
            ORDER BY transaction_month
        ) AS previous_month_active_users
    FROM monthly_active_users
)

SELECT
    transaction_month,
    active_users,
    previous_month_active_users,
    active_users - previous_month_active_users AS user_change,
    CASE
        WHEN previous_month_active_users IS NULL THEN 'No prior month'
        WHEN active_users > previous_month_active_users THEN 'Increasing'
        WHEN active_users < previous_month_active_users THEN 'Decreasing'
        ELSE 'Unchanged'
    END AS active_user_trend
FROM active_user_comparison
ORDER BY transaction_month;
