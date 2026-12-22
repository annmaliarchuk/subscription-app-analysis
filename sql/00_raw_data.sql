-- 00_raw_data.sql
-- Purpose: the two raw tables of the spreadsheet (tabs users and transactions).
--          Its formulas (MRR, retention, clients, clients2) are built on them.
-- The rows are not saved in data/: they are in the workbook.

-- 0.1 Users: one row per registered user (tab users)
SELECT user_id,
       DATE(signup_date) AS signup_date,
       country,
       platform,
       acquisition_channel,
       age_group
FROM users
ORDER BY user_id;                              -- 5,000 rows

-- 0.2 Payments: one row per payment (tab transactions, columns A-F)
-- Trial starts ($0) and refunds are left out: they don't start or extend a paid plan.
-- Refunds have their own tab (query 11.1).
SELECT transaction_id,
       user_id,
       DATE(`date`) AS payment_date,
       transaction_type,
       plan_id,
       amount_usd
FROM transactions
WHERE transaction_type IN ('first_payment', 'renewal', 'upgrade')
ORDER BY transaction_type, `date`;             -- 19,112 rows, $345,340.03
