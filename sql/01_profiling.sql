-- 01_profiling.sql
-- Purpose: understand the size, period and values of each table
--          before calculating any metric.
-- Database: MySQL 8. Results from the run on the full dataset are in comments.

-- 1.1 Size of each table, and whether the IDs are unique
SELECT COUNT(*) AS rows_count, COUNT(DISTINCT user_id) AS unique_users
FROM users;                                    -- 5,000 / 5,000

SELECT COUNT(*) AS rows_count, COUNT(DISTINCT transaction_id) AS unique_ids
FROM transactions;                             -- 23,020 / 23,020

-- 1.2 Period covered
SELECT MIN(signup_date) AS first_signup, MAX(signup_date) AS last_signup
FROM users;                                    -- 2024-02-01 → 2025-08-31

SELECT MIN(`date`) AS first_tx, MAX(`date`) AS last_tx
FROM transactions;                             -- 2024-02-01 07:52:38 → 2025-08-30 23:46:59

-- 1.3 Values of each text column in users
SELECT country, COUNT(*) AS users
FROM users GROUP BY country ORDER BY users DESC;

SELECT platform, COUNT(*) AS users
FROM users GROUP BY platform ORDER BY users DESC;

SELECT acquisition_channel, COUNT(*) AS users
FROM users GROUP BY acquisition_channel ORDER BY users DESC;

SELECT age_group, COUNT(*) AS users
FROM users GROUP BY age_group ORDER BY age_group;

-- 1.4 Transaction types: rows, users and dollars
--    first_payment has more rows (3,833) than users (3,602): see check 2.10 in 02_data_checks.sql
SELECT transaction_type,
       COUNT(*)                AS rows_count,
       COUNT(DISTINCT user_id) AS users,
       SUM(amount_usd)         AS amount
FROM transactions
GROUP BY transaction_type;

-- 1.5 Which plans each transaction type uses
SELECT transaction_type, plan_id, COUNT(*) AS rows_count
FROM transactions
GROUP BY transaction_type, plan_id
ORDER BY transaction_type, plan_id;

-- 1.6 Campaign values (NULL = no campaign, 86% of rows)
SELECT campaign, COUNT(*) AS rows_count
FROM transactions
GROUP BY campaign ORDER BY rows_count DESC;

-- 1.7 Plans table (only 5 rows, so read it all)
SELECT * FROM subscription_plans;

-- 1.8 Marketing spend by country and channel
SELECT country, channel, SUM(spend_usd) AS spend
FROM marketing_spend
GROUP BY country, channel
ORDER BY country, spend DESC;
