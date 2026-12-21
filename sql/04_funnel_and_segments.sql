-- 04_funnel_and_segments.sql
-- Purpose: the subscription funnel by country, who the users are,
--          and signup -> paid by signup month and channel.
-- Method: first build one row per user with 1/0 flags (did the user start a trial,
--         pay, renew, upgrade?), then add the flags up.

-- 1. Funnel by country
-- Result: 5,000 signups -> 3,831 trials -> 3,602 payers (2,452 after a trial + 1,150 direct)
--         -> 2,495 renewed -> 535 upgraded.
-- Output: data/funnel_by_country.csv
WITH user_flags AS (
  SELECT u.user_id,
         u.country,
         MAX(CASE WHEN t.transaction_type = 'trial_start'   THEN 1 ELSE 0 END) AS has_trial,
         MAX(CASE WHEN t.transaction_type = 'first_payment' THEN 1 ELSE 0 END) AS has_payment,
         MAX(CASE WHEN t.transaction_type = 'renewal'       THEN 1 ELSE 0 END) AS has_renewal,
         MAX(CASE WHEN t.transaction_type = 'upgrade'       THEN 1 ELSE 0 END) AS has_upgrade
  FROM users u
  LEFT JOIN transactions t ON t.user_id = u.user_id
  GROUP BY u.user_id, u.country
)
SELECT country,
       COUNT(*)                   AS signups,
       SUM(has_trial)             AS trial_users,
       SUM(has_trial * has_payment)       AS paid_after_trial,
       SUM(has_trial * (1 - has_payment)) AS trial_no_payment,
       SUM((1 - has_trial) * has_payment) AS paid_without_trial,
       SUM(has_payment)           AS payers,
       SUM(has_renewal)           AS renewed_users,
       SUM(has_upgrade)           AS upgraded_users,
       SUM((1 - has_trial) * (1 - has_payment)) AS no_activity
FROM user_flags
GROUP BY country
ORDER BY signups DESC;

-- 2. Users and payers by segment (country, platform, channel, age group)
-- One small query per segment, stacked with UNION ALL into one table.
-- Output: data/users_by_segment.csv
SELECT 'country' AS segment_type, u.country AS segment,
       COUNT(DISTINCT u.user_id) AS registered_users,
       COUNT(DISTINCT CASE WHEN t.transaction_type = 'first_payment' THEN t.user_id END) AS payers
FROM users u LEFT JOIN transactions t ON t.user_id = u.user_id
GROUP BY u.country
UNION ALL
SELECT 'platform', u.platform,
       COUNT(DISTINCT u.user_id),
       COUNT(DISTINCT CASE WHEN t.transaction_type = 'first_payment' THEN t.user_id END)
FROM users u LEFT JOIN transactions t ON t.user_id = u.user_id
GROUP BY u.platform
UNION ALL
SELECT 'channel', u.acquisition_channel,
       COUNT(DISTINCT u.user_id),
       COUNT(DISTINCT CASE WHEN t.transaction_type = 'first_payment' THEN t.user_id END)
FROM users u LEFT JOIN transactions t ON t.user_id = u.user_id
GROUP BY u.acquisition_channel
UNION ALL
SELECT 'age_group', u.age_group,
       COUNT(DISTINCT u.user_id),
       COUNT(DISTINCT CASE WHEN t.transaction_type = 'first_payment' THEN t.user_id END)
FROM users u LEFT JOIN transactions t ON t.user_id = u.user_id
GROUP BY u.age_group;

-- 3. Signup -> paid by signup month and channel
-- Used for: the March 2024 dip (is it the channel mix?) and the 2025 slowdown.
-- Note: users who signed up in the last week of August 2025 had little time to pay.
-- Output: data/signup_cohorts_by_channel.csv
SELECT DATE_FORMAT(u.signup_date, '%Y-%m') AS cohort_month,
       u.acquisition_channel,
       COUNT(*)         AS signups,
       COUNT(p.user_id) AS payers
FROM users u
LEFT JOIN (SELECT DISTINCT user_id
           FROM transactions
           WHERE transaction_type = 'first_payment') AS p
       ON p.user_id = u.user_id
GROUP BY cohort_month, u.acquisition_channel
ORDER BY cohort_month, u.acquisition_channel;
