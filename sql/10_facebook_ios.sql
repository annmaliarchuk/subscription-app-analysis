-- 10_facebook_ios.sql
-- Purpose: did Facebook Ads get more expensive after the iOS privacy change (May-Jun 2024)?
-- Facebook's cost is compared with the other paid channels in the same country and months,
-- so a change that hits every channel (season, competition) is not blamed on Facebook.

-- 10.1 Paid channels by month and country: spend, signups and payers
-- payers = users who signed up that month through that channel and paid at least once.
-- CAC = spend / payers. This is the monthly detail behind query 10.3 and the Poland influencer campaign.
-- Result (US): Facebook CAC $45 (Feb-Apr 2024) -> $79 (May-Jul 2024) while the other paid
--              channels together stayed at about $40 (Apple Search $38 -> $47, TikTok $32 -> $36,
--              Google $45 -> $39). Facebook got 28% of the US budget in May-Jul,
--              up from 23%, but brought fewer signups (24 vs 32).
--              Influencer in Poland, March 2025: $1,500 -> 58 signups, 38 payers, $39.47 per payer.
WITH signups AS (
  SELECT DATE_FORMAT(u.signup_date, '%Y-%m') AS month,
         u.country,
         u.acquisition_channel AS channel,
         COUNT(*)         AS signups,
         COUNT(p.user_id) AS payers
  FROM users u
  LEFT JOIN (SELECT DISTINCT user_id
             FROM transactions
             WHERE transaction_type = 'first_payment') AS p
         ON p.user_id = u.user_id
  GROUP BY month, u.country, u.acquisition_channel
)
SELECT m.month,
       m.country,
       m.channel,
       m.spend_usd               AS spend,
       COALESCE(s.signups, 0)    AS signups,
       COALESCE(s.payers, 0)     AS payers
FROM marketing_spend m
LEFT JOIN signups s
       ON s.month = m.month
      AND s.country = m.country
      AND s.channel = m.channel
WHERE m.country <> 'Global'
ORDER BY m.month, m.country, m.channel;

-- 10.2 Facebook signups by platform, in 3-month periods
-- If the iOS change hurt Facebook, its iOS signups should fall more than its Android ones.
-- Result (US): iOS signups 17 -> 12, Android 8 -> 10. This fits the iOS explanation, but the
--              numbers are too small (24-41 signups per period) to confirm or reject it.
-- Output: data/facebook_signups_by_platform.csv
SELECT CASE
         WHEN signup_date < '2024-05-01' THEN '1. Feb-Apr 2024'
         WHEN signup_date < '2024-08-01' THEN '2. May-Jul 2024'
         WHEN signup_date < '2024-11-01' THEN '3. Aug-Oct 2024'
         WHEN signup_date < '2025-02-01' THEN '4. Nov 2024-Jan 2025'
         WHEN signup_date < '2025-05-01' THEN '5. Feb-Apr 2025'
         ELSE                                 '6. May-Aug 2025'
       END AS period,
       country,
       platform,
       COUNT(*) AS signups
FROM users
WHERE acquisition_channel = 'Facebook Ads'
GROUP BY period, country, platform
ORDER BY period, country, platform;

-- 10.3 US: Facebook vs the other paid channels by 3-month period (for the dashboard)
-- Same inputs as query 10.1, grouped into the 3-month periods used in the report (Table 2).
-- Influencer is left out: its spend is not fully recorded.
-- Result: Facebook CAC $45 -> $79 in May-Jul 2024; other paid channels $40 -> $41.
-- Output: data/facebook_cac_us_by_period.csv
WITH signups AS (
  SELECT DATE_FORMAT(u.signup_date, '%Y-%m') AS month,
         u.acquisition_channel AS channel,
         COUNT(p.user_id) AS payers
  FROM users u
  LEFT JOIN (SELECT DISTINCT user_id
             FROM transactions
             WHERE transaction_type = 'first_payment') AS p
         ON p.user_id = u.user_id
  WHERE u.country = 'US'
  GROUP BY month, u.acquisition_channel
)
SELECT CASE
         WHEN m.month <= '2024-04' THEN '1. Feb-Apr 2024'
         WHEN m.month <= '2024-07' THEN '2. May-Jul 2024'
         WHEN m.month <= '2024-10' THEN '3. Aug-Oct 2024'
         WHEN m.month <= '2025-01' THEN '4. Nov 2024-Jan 2025'
         WHEN m.month <= '2025-04' THEN '5. Feb-Apr 2025'
         ELSE                           '6. May-Aug 2025'
       END AS period,
       CASE WHEN m.channel = 'Facebook Ads' THEN 'Facebook Ads' ELSE 'Other paid channels' END AS channel_group,
       SUM(m.spend_usd)                                       AS spend,
       SUM(COALESCE(s.payers, 0))                             AS payers,
       ROUND(SUM(m.spend_usd) / SUM(COALESCE(s.payers, 0)), 2) AS cac
FROM marketing_spend m
LEFT JOIN signups s
       ON s.month = m.month
      AND s.channel = m.channel
WHERE m.country = 'US'
  AND m.channel <> 'Influencer'
GROUP BY period, channel_group
ORDER BY period, channel_group;
