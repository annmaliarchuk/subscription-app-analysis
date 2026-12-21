-- 02_data_checks.sql
-- Purpose: check the data before trusting any number built on it.
-- Each check states what it looks for and what it found.
-- Issues and decisions are logged in docs/03_data_quality_log.md.

-- Check 1. Is every user_id unique?
-- Result: 5,000 rows, 5,000 unique IDs, 0 duplicates.
SELECT COUNT(*)                           AS total_rows,
       COUNT(DISTINCT user_id)            AS unique_users,
       COUNT(*) - COUNT(DISTINCT user_id) AS duplicates
FROM users;

-- Check 2. Are key user fields filled in?
-- Result: 0 NULLs in user_id, country and signup_date.
SELECT COUNT(*) - COUNT(user_id)     AS null_user_ids,
       COUNT(*) - COUNT(country)     AS null_countries,
       COUNT(*) - COUNT(signup_date) AS null_signup_dates
FROM users;

-- Check 3. Are all countries the six expected markets?
-- Result: BR, DE, MX, PL, UK, US. Nothing unexpected.
SELECT DISTINCT country
FROM users
ORDER BY country;

-- Check 4. Does every transaction belong to a registered user?
-- Result: 0 orphan transactions.
SELECT COUNT(*) AS orphan_transactions
FROM transactions t
LEFT JOIN users u ON t.user_id = u.user_id
WHERE u.user_id IS NULL;

-- Check 5. Are there users with no transactions at all?
-- Result: 19 users, all signed up on Aug 30-31, 2025 (the last two days of data).
--         Not an error: they had no time to act yet.
SELECT u.user_id, u.signup_date, u.country
FROM users u
LEFT JOIN transactions t ON t.user_id = u.user_id
WHERE t.user_id IS NULL
ORDER BY u.signup_date;

-- Check 6. Does any user have more than one trial?
-- Result: no rows. Each user started a trial at most once.
SELECT user_id, COUNT(*) AS trial_count
FROM transactions
WHERE transaction_type = 'trial_start'
GROUP BY user_id
HAVING COUNT(*) > 1;

-- Check 7. Does any trial start before the user registered?
-- Result: 0 rows.
SELECT COUNT(*) AS trials_before_signup
FROM transactions t
JOIN users u ON t.user_id = u.user_id
WHERE t.transaction_type = 'trial_start'
  AND t.`date` < u.signup_date;

-- Check 8. What does a trial cost?
-- Result: always $0, although subscription_plans lists the trial at $6.99.
--         Decision: revenue always comes from amount_usd, never from list prices.
SELECT MIN(amount_usd) AS min_amount, MAX(amount_usd) AS max_amount
FROM transactions
WHERE transaction_type = 'trial_start';

-- Check 9. How are refunds stored?
-- Result: 77 negative rows, -$1,777.03 in total.
--         Decision: net revenue = SUM(amount_usd) over all rows; never subtract refunds again.
SELECT COUNT(*) AS refunds, SUM(amount_usd) AS refund_amount
FROM transactions
WHERE transaction_type = 'refund';

-- Check 10. Can a user have more than one first_payment?
-- Result: 3,833 rows for 3,602 users. All 231 extra rows are tagged Win-back:
--         these are users who left and came back.
--         Decision: count payers with COUNT(DISTINCT user_id), never COUNT(*).
SELECT COALESCE(campaign, 'No campaign') AS campaign,
       COUNT(*)                          AS first_payments,
       COUNT(DISTINCT user_id)           AS users
FROM transactions
WHERE transaction_type = 'first_payment'
GROUP BY campaign;

-- Check 11. Do marketing_spend countries and channels match the users table?
-- Result: "Global / SMM + Content" ($92,750, 50.3% of spend) has no matching users,
--         and ASO Organic and Referral users have no spend at all.
--         Decision: show unit economics with and without the Global spend.
SELECT country, channel, SUM(spend_usd) AS spend
FROM marketing_spend
WHERE country NOT IN (SELECT DISTINCT country FROM users)
GROUP BY country, channel;

SELECT acquisition_channel, COUNT(*) AS users
FROM users
WHERE acquisition_channel NOT IN (SELECT DISTINCT channel FROM marketing_spend)
GROUP BY acquisition_channel;

-- Check 12. When did each market launch? Does it match the brief?
-- Result: US 2024-02-01; UK, DE 2024-05-01; BR, MX 2024-08-01; PL 2024-08-03. Matches.
--         Decision: compare countries per user or at the same cohort age, not by totals.
SELECT country, MIN(signup_date) AS first_signup, MAX(signup_date) AS last_signup
FROM users
GROUP BY country
ORDER BY first_signup;
