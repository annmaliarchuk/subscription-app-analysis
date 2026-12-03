-- 02_data_checks.sql
-- Purpose: the questions I asked of the data before trusting it.
-- Each check names its answer and links to a row in docs/03_data_quality_log.md.

-- Check 1. Does every transaction belong to a user?
-- Answer: yes, 0 orphan rows.
SELECT COUNT(*) AS orphan_rows
FROM transactions t
LEFT JOIN users u ON t.user_id = u.user_id
WHERE u.user_id IS NULL;

-- Check 2. Are there users with no transactions?
-- Answer: 19 users, all signed up on Aug 30-31, 2025, the last two days of data. (Log #5, #6)
SELECT u.user_id, u.signup_date, u.country
FROM users u
LEFT JOIN transactions t ON u.user_id = t.user_id
WHERE t.user_id IS NULL
ORDER BY u.signup_date;

-- Check 3. How much does a trial_start cost?
-- Answer: always $0, although the plans table lists the trial at $6.99. (Log #2)
SELECT MIN(amount_usd) AS min_amount, MAX(amount_usd) AS max_amount
FROM transactions
WHERE transaction_type = 'trial_start';

-- Check 4. How are refunds stored?
-- Answer: as negative amounts, and the same plan appears at different prices. (Log #3, #4)
SELECT amount_usd, COUNT(*) AS refunds
FROM transactions
WHERE transaction_type = 'refund'
GROUP BY amount_usd
ORDER BY refunds DESC;

-- Check 5. Why do some users have more than one first_payment?
-- Answer: Win-back = 231 = 3,833 rows - 3,602 users. Every repeat is a returning customer. (Log #1)
SELECT campaign, COUNT(*) AS first_payments
FROM transactions
WHERE transaction_type = 'first_payment'
GROUP BY campaign;

-- Check 6a. Spend rows whose country doesn't exist in users
-- Answer: Global (SMM + Content), $92,750. (Log #7)
SELECT country, channel, SUM(spend_usd) AS spend
FROM marketing_spend
WHERE country NOT IN (SELECT DISTINCT country FROM users)
GROUP BY country, channel;

-- Check 6b. User channels with no spend at all
-- Answer: ASO Organic and Referral. (Log #8)
SELECT acquisition_channel, COUNT(*) AS users
FROM users
WHERE acquisition_channel NOT IN (SELECT DISTINCT channel FROM marketing_spend)
GROUP BY acquisition_channel;

-- Check 7. When did each country start? Does it match the brief?
-- Answer: US 2024-02-01; UK, DE 2024-05-01; BR, MX 2024-08-01; PL 2024-08-03. Matches. (Log #9)
SELECT country, MIN(signup_date) AS first_signup, MAX(signup_date) AS last_signup
FROM users
GROUP BY country
ORDER BY first_signup;
