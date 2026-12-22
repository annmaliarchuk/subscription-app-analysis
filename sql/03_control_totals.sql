-- 03_control_totals.sql
-- Purpose: the numbers every later result must match.
-- If a chart or table doesn't add up to these, something is wrong.
-- Saved results: data/control_totals.csv

-- 3.1 All control totals in one row
SELECT
  (SELECT COUNT(*) FROM users)                                    AS registered_users,  -- 5,000
  (SELECT COUNT(DISTINCT user_id) FROM transactions
     WHERE transaction_type = 'trial_start')                      AS trial_users,       -- 3,831
  (SELECT COUNT(DISTINCT user_id) FROM transactions
     WHERE transaction_type = 'first_payment')                    AS payers,            -- 3,602
  (SELECT SUM(amount_usd) FROM transactions WHERE amount_usd > 0) AS gross_revenue,     -- 345,340.03
  (SELECT SUM(amount_usd) FROM transactions
     WHERE transaction_type = 'refund')                           AS refunds,           -- -1,777.03
  (SELECT SUM(amount_usd) FROM transactions)                      AS net_revenue,       -- 343,563.00
  (SELECT SUM(spend_usd) FROM marketing_spend)                    AS total_spend;       -- 184,530

-- 3.2 Reconciliation: every user is in exactly one group, and the groups add up to 5,000
--    trial users 3,831 + direct payers 1,150 + no activity 19 = 5,000
--    (SUM(condition) counts the rows where the condition is true: a MySQL shortcut.)
--    Trap: users with no transactions get NULL from the LEFT JOIN, and NULL = 0 is never true.
--    Without COALESCE, no_activity shows 0 and the groups add up to 4,981, not 5,000.
SELECT
  SUM(has_trial = 1)                     AS trial_users,     -- 3,831
  SUM(has_trial = 0 AND has_payment = 1) AS direct_payers,   -- 1,150
  SUM(has_trial = 0 AND has_payment = 0) AS no_activity,     -- 19
  COUNT(*)                               AS total_users      -- 5,000
FROM (
  SELECT u.user_id,
         COALESCE(MAX(t.transaction_type = 'trial_start'), 0)   AS has_trial,
         COALESCE(MAX(t.transaction_type = 'first_payment'), 0) AS has_payment
  FROM users u
  LEFT JOIN transactions t ON u.user_id = t.user_id
  GROUP BY u.user_id
) AS per_user;

-- 3.3 Spend split: paid (country × channel) vs shared (Global)
SELECT
  SUM(CASE WHEN country <> 'Global' THEN spend_usd ELSE 0 END) AS paid_spend,     -- 91,780
  SUM(CASE WHEN country =  'Global' THEN spend_usd ELSE 0 END) AS shared_spend,   -- 92,750
  SUM(spend_usd)                                               AS total_spend     -- 184,530
FROM marketing_spend;
