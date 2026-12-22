-- 11_refunds_and_campaigns.sql
-- Purpose: who asks for a refund, when, and what campaigns are attached to which payments.

-- 11.1 Every refund with the payment it reverses
-- The reversed payment = the user's latest payment on or before the refund (MAX of the dates).
-- last_first_payment = the user's latest first payment before the refund; if it is the same
-- date as paid_at, the refund reverses a first payment, not a renewal or upgrade.
-- days_from_trial_start: a payment 8 days or less after the trial start is the automatic
-- charge at the end of the free trial. NULL = the user never had a trial.
-- Result: all 77 refunds reverse a first payment, 1-13 days after it (median 6).
--         51 of them (66%) reverse the automatic charge at the end of a free trial. Most first payments
--         (64%) follow a trial, so this is not a sign of a trial problem: the refund rate is 2.1% after
--         a trial and 1.9% for the other first payments.
-- Output: data/refunds.csv
SELECT r.transaction_id,
       r.user_id,
       u.country,
       u.acquisition_channel,
       r.plan_id,
       r.amount_usd,
       MAX(p.`date`) AS paid_at,
       r.`date`      AS refunded_at,
       CASE WHEN MAX(p.`date`) = MAX(CASE WHEN p.transaction_type = 'first_payment' THEN p.`date` END)
            THEN 'first_payment' ELSE 'renewal or upgrade' END AS refunded_payment_type,
       DATEDIFF(r.`date`, MAX(p.`date`))        AS days_to_refund,
       DATEDIFF(MAX(p.`date`), MIN(tr.`date`))  AS days_from_trial_start
FROM transactions r
JOIN users u ON u.user_id = r.user_id
JOIN transactions p                 -- the user's payments made on or before the refund
  ON p.user_id = r.user_id
 AND p.transaction_type IN ('first_payment', 'renewal', 'upgrade')
 AND p.`date` <= r.`date`
LEFT JOIN transactions tr           -- the user's trial start, if any
  ON tr.user_id = r.user_id
 AND tr.transaction_type = 'trial_start'
WHERE r.transaction_type = 'refund'
GROUP BY r.transaction_id, r.user_id, u.country, u.acquisition_channel, r.plan_id, r.amount_usd, r.`date`
ORDER BY r.`date`;

-- 11.2 Refunded users who came back later through a Win-back campaign
-- Result: 31 of the 76 refunded users paid again later through Win-back.
-- Output: data/refunds_came_back.csv
SELECT COUNT(DISTINCT r.user_id) AS refunded_users,
       COUNT(DISTINCT w.user_id) AS came_back
FROM transactions r
LEFT JOIN transactions w
       ON w.user_id = r.user_id
      AND w.transaction_type = 'first_payment'
      AND w.campaign = 'Win-back'
      AND w.`date` > r.`date`
WHERE r.transaction_type = 'refund';

-- 11.3 Refund rate by plan
-- Result: about 2% of first payments are refunded on every plan (Monthly 2.1%, Annual 1.9%).
-- Output: data/refunds_by_plan.csv
SELECT p.plan_name,
       SUM(CASE WHEN t.transaction_type = 'first_payment' THEN 1 ELSE 0 END)          AS first_payments,
       SUM(CASE WHEN t.transaction_type = 'refund' THEN 1 ELSE 0 END)                 AS refunds,
       ROUND(-SUM(CASE WHEN t.transaction_type = 'refund' THEN t.amount_usd ELSE 0 END), 2) AS refunded_usd
FROM transactions t
JOIN subscription_plans p ON p.plan_id = t.plan_id
WHERE t.transaction_type IN ('first_payment', 'refund')
GROUP BY p.plan_name
ORDER BY first_payments DESC;

-- 11.4 What each campaign is attached to
-- Result: Email and Push appear on renewals and upgrades only, never during a trial.
--         Discount appears on first payments (Black Friday); Win-back on returning users.
--         433 of the 535 upgrades are to the Annual plan.
SELECT transaction_type,
       COALESCE(campaign, 'No campaign') AS campaign,
       plan_id,
       COUNT(*)                  AS transactions,
       COUNT(DISTINCT user_id)   AS users,
       ROUND(SUM(amount_usd), 2) AS amount
FROM transactions
GROUP BY transaction_type, campaign, plan_id
ORDER BY transaction_type, campaign, plan_id;

-- 11.5 Win-back: users brought back, and how many renewed again afterwards
-- Result: 223 users came back; 160 of them renewed again.
SELECT COUNT(DISTINCT w.user_id) AS users_brought_back,
       COUNT(DISTINCT r.user_id) AS renewed_after_return
FROM transactions w
LEFT JOIN transactions r
       ON r.user_id = w.user_id
      AND r.transaction_type = 'renewal'
      AND r.`date` > w.`date`
WHERE w.transaction_type = 'first_payment'
  AND w.campaign = 'Win-back';

-- 11.6 Influencer users who joined in a country-month with no recorded influencer spend
-- Result: 175 of 321 Influencer users, so Influencer CAC is understated.
SELECT u.country,
       COUNT(*) AS influencer_users,
       SUM(CASE WHEN s.spend IS NULL THEN 1 ELSE 0 END) AS joined_without_recorded_spend
FROM users u
LEFT JOIN (SELECT month, country, SUM(spend_usd) AS spend
           FROM marketing_spend
           WHERE channel = 'Influencer'
           GROUP BY month, country) AS s
       ON s.month = DATE_FORMAT(u.signup_date, '%Y-%m')
      AND s.country = u.country
WHERE u.acquisition_channel = 'Influencer'
GROUP BY u.country
ORDER BY u.country;
