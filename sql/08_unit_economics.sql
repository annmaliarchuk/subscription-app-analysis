-- 08_unit_economics.sql
-- Purpose: does acquisition pay back? Inputs for LTV, CAC and LTV/CAC by country and channel.
-- SQL returns the raw totals; the spreadsheet calculates the ratios, so every step is visible:
--   LTV per payer     = net revenue / payers (observed so far)
--   Global SMM share  = Global SMM + Content spend x the group's share of registered users
--   CAC paid only     = paid spend / payers
--   CAC fully loaded  = (paid spend + Global SMM share) / payers
--   LTV / CAC         = LTV / CAC. With these definitions it equals ROAS (net revenue / spend).

-- 1. By country
-- Result (fully loaded): US 2.13x ... PL 1.58x; total 1.86x.
-- Output: data/unit_economics_by_country.csv
SELECT r.country,
       r.registered_users,
       r.payers,
       r.net_revenue,
       s.paid_spend
FROM (SELECT u.country,
             COUNT(DISTINCT u.user_id) AS registered_users,
             COUNT(DISTINCT CASE WHEN t.transaction_type = 'first_payment' THEN t.user_id END) AS payers,
             ROUND(SUM(t.amount_usd), 2) AS net_revenue
      FROM users u
      LEFT JOIN transactions t ON t.user_id = u.user_id
      GROUP BY u.country) AS r
LEFT JOIN (SELECT country, SUM(spend_usd) AS paid_spend
           FROM marketing_spend
           WHERE country <> 'Global'
           GROUP BY country) AS s
       ON s.country = r.country
ORDER BY r.country;

-- 2. By acquisition channel
-- ASO Organic and Referral have no paid spend (NULL), so their paid-only CAC is not defined.
-- Result: paid channels return 2.97x on their own spend ($272,350 / $91,780).
-- Output: data/unit_economics_by_channel.csv
SELECT r.channel,
       r.registered_users,
       r.payers,
       r.net_revenue,
       s.paid_spend
FROM (SELECT u.acquisition_channel AS channel,
             COUNT(DISTINCT u.user_id) AS registered_users,
             COUNT(DISTINCT CASE WHEN t.transaction_type = 'first_payment' THEN t.user_id END) AS payers,
             ROUND(SUM(t.amount_usd), 2) AS net_revenue
      FROM users u
      LEFT JOIN transactions t ON t.user_id = u.user_id
      GROUP BY u.acquisition_channel) AS r
LEFT JOIN (SELECT channel, SUM(spend_usd) AS paid_spend
           FROM marketing_spend
           WHERE country <> 'Global'
           GROUP BY channel) AS s
       ON s.channel = r.channel
ORDER BY r.channel;

-- 3. Six-month LTV per payer by country (a fair comparison across launch dates)
-- Only users who signed up Aug 2024 - Feb 2025 (all six markets live, everyone had 6 months),
-- and only revenue from their first 180 days.
-- Result: UK $84.38, US $81.28, DE $81.19 vs PL $59.89, MX $59.77, BR $55.46.
-- Output: data/ltv_6m_by_country.csv
SELECT u.country,
       COUNT(DISTINCT CASE WHEN t.transaction_type = 'first_payment' THEN t.user_id END) AS payers,
       ROUND(SUM(t.amount_usd), 2) AS revenue_first_180d
FROM users u
JOIN transactions t
  ON t.user_id = u.user_id
 AND t.`date` < DATE_ADD(u.signup_date, INTERVAL 181 DAY)
WHERE u.signup_date >= '2024-08-01' AND u.signup_date < '2025-03-01'
GROUP BY u.country
ORDER BY u.country;

-- 4. Price actually paid for the Monthly plan, by country (regional pricing)
-- Result: US/UK $14.99, DE $14.24, PL $11.99, MX $11.24, BR $10.79.
-- Output: data/monthly_price_by_country.csv
SELECT u.country,
       t.amount_usd AS monthly_price,
       COUNT(*)     AS payments
FROM transactions t
JOIN users u ON u.user_id = t.user_id
WHERE t.plan_id = 'P02'
  AND t.transaction_type IN ('first_payment', 'renewal')
GROUP BY u.country, t.amount_usd
ORDER BY u.country, payments DESC;
