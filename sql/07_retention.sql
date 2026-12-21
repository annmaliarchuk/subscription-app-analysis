-- 07_retention.sql
-- Purpose: do paying users stay? Cohort retention, first renewal and churn.
--
-- Retention is measured in two ways, the same as in the spreadsheet:
--   Payment retention (tab "clients"):  the user made a payment in that calendar month.
--   Active subscription (tab "clients 2"): a payment still covers that calendar month.
--     A Monthly payment covers the month it was paid in, Quarterly 3 months, Annual 12 months,
--     Lifetime every month until the end of the data.
-- Payment retention shows cash coming in. Active subscription shows who still has the product.
-- Users on Quarterly and Annual plans don't pay every month, so the gap between the two
-- is the effect of the longer plans.
-- Cohort sizes (signups per month) come from query 6.3.

-- 1. Payment retention by signup cohort and country
-- month_number = months between the signup month and the payment month (0 = signup month).
-- Result: same numbers as the "Cohort Retention" tab, first table (from "clients").
-- Output: data/cohort_paying_users.csv
SELECT DATE_FORMAT(u.signup_date, '%Y-%m') AS cohort_month,
       u.country,
       PERIOD_DIFF(DATE_FORMAT(t.`date`, '%Y%m'), DATE_FORMAT(u.signup_date, '%Y%m')) AS month_number,
       COUNT(DISTINCT t.user_id) AS paying_users
FROM users u
JOIN transactions t ON t.user_id = u.user_id
WHERE t.transaction_type IN ('first_payment', 'renewal', 'upgrade')
GROUP BY cohort_month, u.country, month_number
ORDER BY cohort_month, u.country, month_number;

-- 2. Active subscription retention by signup cohort and country
-- coverage -> every payment with the number of months it covers
-- months   -> one row per month (marketing_spend has every month, so I reuse it)
-- A payment covers a month if the month is 0 to (months_covered - 1) months after the payment month.
-- Result: same numbers as the "Cohort Retention" tab, second table (from "clients 2").
-- Output: data/cohort_active_users.csv
WITH coverage AS (
  SELECT user_id,
         DATE_FORMAT(`date`, '%Y%m') AS paid_month,
         CASE plan_id WHEN 'P02' THEN 1 WHEN 'P03' THEN 3 WHEN 'P04' THEN 12 ELSE 999 END AS months_covered
  FROM transactions
  WHERE transaction_type IN ('first_payment', 'renewal', 'upgrade')
),
months AS (
  SELECT DISTINCT REPLACE(month, '-', '') AS month_key
  FROM marketing_spend
)
SELECT DATE_FORMAT(u.signup_date, '%Y-%m') AS cohort_month,
       u.country,
       PERIOD_DIFF(m.month_key, DATE_FORMAT(u.signup_date, '%Y%m')) AS month_number,
       COUNT(DISTINCT c.user_id) AS active_users
FROM coverage c
JOIN months m ON PERIOD_DIFF(m.month_key, c.paid_month) BETWEEN 0 AND c.months_covered - 1
JOIN users u  ON u.user_id = c.user_id
GROUP BY cohort_month, u.country, month_number
ORDER BY cohort_month, u.country, month_number;

-- 3. Payment retention by acquisition channel
-- Same as query 1, grouped by channel instead of cohort and country.
-- Retention % = paying_users / signups of the cohorts old enough to reach that month
-- (cohort sizes by channel: query 4.3). The division is done in the spreadsheet.
-- Output: data/channel_paying_users.csv
SELECT u.acquisition_channel,
       PERIOD_DIFF(DATE_FORMAT(t.`date`, '%Y%m'), DATE_FORMAT(u.signup_date, '%Y%m')) AS month_number,
       COUNT(DISTINCT t.user_id) AS paying_users
FROM users u
JOIN transactions t ON t.user_id = u.user_id
WHERE t.transaction_type IN ('first_payment', 'renewal', 'upgrade')
GROUP BY u.acquisition_channel, month_number
ORDER BY u.acquisition_channel, month_number;

-- 4. Active subscription retention by acquisition channel
-- Same as query 2, grouped by channel.
-- Output: data/channel_active_users.csv
WITH coverage AS (
  SELECT user_id,
         DATE_FORMAT(`date`, '%Y%m') AS paid_month,
         CASE plan_id WHEN 'P02' THEN 1 WHEN 'P03' THEN 3 WHEN 'P04' THEN 12 ELSE 999 END AS months_covered
  FROM transactions
  WHERE transaction_type IN ('first_payment', 'renewal', 'upgrade')
),
months AS (
  SELECT DISTINCT REPLACE(month, '-', '') AS month_key
  FROM marketing_spend
)
SELECT u.acquisition_channel,
       PERIOD_DIFF(m.month_key, DATE_FORMAT(u.signup_date, '%Y%m')) AS month_number,
       COUNT(DISTINCT c.user_id) AS active_users
FROM coverage c
JOIN months m ON PERIOD_DIFF(m.month_key, c.paid_month) BETWEEN 0 AND c.months_covered - 1
JOIN users u  ON u.user_id = c.user_id
GROUP BY u.acquisition_channel, month_number
ORDER BY u.acquisition_channel, month_number;

-- 5. First renewal rate by plan, path (trial or direct) and country
-- First payment = the first_payment row that is not a Win-back repeat (one per user, see data check 10).
-- Only first payments whose renewal date (+5 days) is before the data ends, so users
-- who could not renew yet are not counted as lost.
-- Result: Monthly 94.1% (trial 94.3% vs direct 93.8%); Annual 89.7% (only 97 payers).
-- Output: data/first_renewal_rates.csv
SELECT p.plan_name,
       CASE WHEN f.user_id IN (SELECT user_id FROM transactions WHERE transaction_type = 'trial_start')
            THEN 'trial' ELSE 'direct' END AS path,
       u.country,
       COUNT(*) AS first_payers,
       SUM(CASE WHEN f.user_id IN (SELECT user_id FROM transactions WHERE transaction_type = 'renewal')
                THEN 1 ELSE 0 END) AS renewed
FROM transactions f
JOIN users u              ON u.user_id = f.user_id
JOIN subscription_plans p ON p.plan_id = f.plan_id
WHERE f.transaction_type = 'first_payment'
  AND (f.campaign IS NULL OR f.campaign <> 'Win-back')
  AND p.duration_days IS NOT NULL
  AND f.`date` + INTERVAL (p.duration_days + 5) DAY < '2025-08-31'
GROUP BY p.plan_name, path, u.country
ORDER BY p.plan_name, path, u.country;

-- 6. Churn by country
-- Churned = no new payment within 2x the plan length after the last payment. Lifetime never churns.
-- last_pay -> each payer's last payment date; joined back to find that payment's plan.
-- Result: 238 of 3,602 payers (6.6%).
-- Output: data/churn_by_country.csv
WITH last_pay AS (
  SELECT user_id, MAX(`date`) AS last_date
  FROM transactions
  WHERE transaction_type IN ('first_payment', 'renewal', 'upgrade')
  GROUP BY user_id
)
SELECT u.country,
       COUNT(*) AS payers,
       SUM(CASE WHEN p.duration_days IS NOT NULL
                 AND l.last_date + INTERVAL (2 * p.duration_days) DAY < '2025-08-31'
                THEN 1 ELSE 0 END) AS churned
FROM last_pay l
JOIN transactions t       ON t.user_id = l.user_id
                         AND t.`date` = l.last_date
                         AND t.transaction_type IN ('first_payment', 'renewal', 'upgrade')
JOIN subscription_plans p ON p.plan_id = t.plan_id
JOIN users u              ON u.user_id = l.user_id
GROUP BY u.country
ORDER BY u.country;
