-- 09_black_friday.sql
-- Purpose: was the Black Friday promotion worth it?
-- Compare the users who signed up during the promotion with neighbouring half-month cohorts.

-- 9.1 When did the discount run, and on which plans?
-- Result: Nov 15 - Dec 11, 2024. 167 of 196 discounted first payments were the Annual plan,
--         at about $26 instead of about $51 (regional prices).
-- Output: data/bf_discount_by_plan.csv
SELECT plan_id,
       COUNT(*)                  AS discounted_first_payments,
       ROUND(AVG(amount_usd), 2) AS avg_price,
       MIN(`date`)               AS first_purchase,
       MAX(`date`)               AS last_purchase
FROM transactions
WHERE transaction_type = 'first_payment'
  AND campaign = 'Discount'
GROUP BY plan_id
ORDER BY plan_id;

-- Queries 9.2-9.4 compare half-month signup cohorts, October - December 2024.
-- signup_period is text like '2024-11 (15-31)': the Black Friday cohort is '2024-11 (15-31)'.

-- 9.2 Signups, payers and Annual buyers by half-month cohort
-- First payments tagged Win-back are repeats of returning users, so they are left out (check 2.10).
-- Result: Black Friday cohort: 234 signups in 16 days (14.6 a day, about the same as 14.4 a day on Nov 1-14),
--         165 payers, 139 bought Annual (84%), all 165 used the discount.
-- Output: data/bf_cohorts.csv
SELECT CONCAT(DATE_FORMAT(u.signup_date, '%Y-%m'),
              CASE WHEN DAY(u.signup_date) < 15 THEN ' (1-14)' ELSE ' (15-31)' END) AS signup_period,
       COUNT(DISTINCT u.user_id) AS registrations,
       COUNT(DISTINCT t.user_id) AS payers,
       COUNT(DISTINCT CASE WHEN t.plan_id = 'P04' THEN t.user_id END)       AS annual_buyers,
       COUNT(DISTINCT CASE WHEN t.campaign = 'Discount' THEN t.user_id END) AS discount_buyers
FROM users u
LEFT JOIN transactions t
       ON t.user_id = u.user_id
      AND t.transaction_type = 'first_payment'
      AND (t.campaign IS NULL OR t.campaign <> 'Win-back')
WHERE u.signup_date >= '2024-10-01' AND u.signup_date < '2025-01-01'
GROUP BY signup_period
ORDER BY signup_period;

-- 9.3 Revenue in the first 90 days and to date, by half-month cohort
-- Revenue per user = revenue / registrations (query 9.2), calculated in the spreadsheet.
-- Result: Black Friday cohort $21.12 per user in 90 days and $28.18 to date,
--         vs $34.68 and $89.62 for the early-November cohort.
-- Output: data/bf_revenue.csv
SELECT CONCAT(DATE_FORMAT(u.signup_date, '%Y-%m'),
              CASE WHEN DAY(u.signup_date) < 15 THEN ' (1-14)' ELSE ' (15-31)' END) AS signup_period,
       ROUND(SUM(CASE WHEN t.`date` < u.signup_date + INTERVAL 90 DAY THEN t.amount_usd ELSE 0 END), 2) AS revenue_90d,
       ROUND(SUM(t.amount_usd), 2) AS revenue_to_date
FROM users u
JOIN transactions t ON t.user_id = u.user_id
WHERE u.signup_date >= '2024-10-01' AND u.signup_date < '2025-01-01'
GROUP BY signup_period
ORDER BY signup_period;

-- 9.4 Users with an active plan on day 90, by half-month cohort
-- Active on day 90 = a payment made by day 90 whose plan still runs after day 90
-- (Lifetime never ends). active_d90_annual = active thanks to an Annual plan.
-- Result: Black Friday cohort: 161 of 234 active (68.8%), and 139 of the 161 are on the Annual plan,
--         which cannot lapse before day 365. This is why its retention looks normal.
-- Output: data/bf_active_day90.csv
SELECT CONCAT(DATE_FORMAT(u.signup_date, '%Y-%m'),
              CASE WHEN DAY(u.signup_date) < 15 THEN ' (1-14)' ELSE ' (15-31)' END) AS signup_period,
       COUNT(DISTINCT u.user_id) AS active_d90,
       COUNT(DISTINCT CASE WHEN t.plan_id = 'P04' THEN u.user_id END) AS active_d90_annual
FROM users u
JOIN transactions t       ON t.user_id = u.user_id
JOIN subscription_plans p ON p.plan_id = t.plan_id
WHERE u.signup_date >= '2024-10-01' AND u.signup_date < '2025-01-01'
  AND t.transaction_type IN ('first_payment', 'renewal', 'upgrade')
  AND t.`date` <= u.signup_date + INTERVAL 90 DAY
  AND (p.duration_days IS NULL
       OR t.`date` + INTERVAL p.duration_days DAY > u.signup_date + INTERVAL 90 DAY)
GROUP BY signup_period
ORDER BY signup_period;

-- 9.5 Paid marketing spend by month around Black Friday
-- Result: paid spend rose from $5,176 in October to $8,709 in November, then $5,060 in December.
-- Output: data/bf_paid_spend_by_month.csv
SELECT month,
       SUM(CASE WHEN country <> 'Global' THEN spend_usd ELSE 0 END) AS paid_spend,
       SUM(spend_usd)                                               AS total_spend
FROM marketing_spend
WHERE month BETWEEN '2024-09' AND '2025-01'
GROUP BY month
ORDER BY month;
