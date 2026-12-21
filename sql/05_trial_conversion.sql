-- 05_trial_conversion.sql
-- Purpose: trial -> paid conversion by country, channel and platform.
-- Converted = a trial user who has at least one first_payment.
-- The trial -> paid % is calculated in the spreadsheet as converted / trial_users,
-- so any total (by country, by channel, overall) is a SUM / SUM, not an average of rates.
-- Note: 51 trials started in the last 7 days of data and could not finish yet.
--       Leaving them out changes the overall rate from 64.0% to 64.5%; no conclusion changes.

-- 1. By country and channel
-- Result: 2,452 of 3,831 trial users paid (64.0%). US 71.8% ... MX 52.7%.
-- Output: data/trial_by_country_channel.csv
SELECT u.country,
       u.acquisition_channel,
       COUNT(*)         AS trial_users,
       COUNT(p.user_id) AS converted
FROM transactions t
JOIN users u ON u.user_id = t.user_id
LEFT JOIN (SELECT DISTINCT user_id
           FROM transactions
           WHERE transaction_type = 'first_payment') AS p
       ON p.user_id = t.user_id
WHERE t.transaction_type = 'trial_start'
GROUP BY u.country, u.acquisition_channel
ORDER BY u.country, u.acquisition_channel;

-- 2. By country and platform (is the BR/MX gap explained by Android?)
-- Output: data/trial_by_country_platform.csv
SELECT u.country,
       u.platform,
       COUNT(*)         AS trial_users,
       COUNT(p.user_id) AS converted
FROM transactions t
JOIN users u ON u.user_id = t.user_id
LEFT JOIN (SELECT DISTINCT user_id
           FROM transactions
           WHERE transaction_type = 'first_payment') AS p
       ON p.user_id = t.user_id
WHERE t.transaction_type = 'trial_start'
GROUP BY u.country, u.platform
ORDER BY u.country, u.platform;
