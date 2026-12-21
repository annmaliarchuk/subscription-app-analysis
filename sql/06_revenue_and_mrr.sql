-- 06_revenue_and_mrr.sql
-- Purpose: revenue, signups and MRR by month (is the business growing?).

-- 1. Revenue and new payers by month and country
-- Net revenue = SUM of all amounts, so refunds (negative rows) are already subtracted.
-- new_payers counts users with a first_payment that month (Win-back returns included).
-- Output: data/revenue_by_month_country.csv
SELECT DATE_FORMAT(t.`date`, '%Y-%m') AS month,
       u.country,
       ROUND(SUM(CASE WHEN t.amount_usd > 0 THEN t.amount_usd ELSE 0 END), 2)              AS gross_revenue,
       ROUND(SUM(CASE WHEN t.transaction_type = 'refund' THEN t.amount_usd ELSE 0 END), 2) AS refunds,
       ROUND(SUM(t.amount_usd), 2)                                                          AS net_revenue,
       COUNT(DISTINCT CASE WHEN t.transaction_type = 'first_payment' THEN t.user_id END)   AS new_payers
FROM transactions t
JOIN users u ON u.user_id = t.user_id
GROUP BY month, u.country
ORDER BY month, u.country;

-- 2. Net revenue by plan and month
-- Result: the Monthly plan brings 67.7% of net revenue.
-- Output: data/revenue_by_plan_month.csv
SELECT DATE_FORMAT(t.`date`, '%Y-%m') AS month,
       p.plan_name,
       ROUND(SUM(t.amount_usd), 2) AS net_revenue
FROM transactions t
JOIN subscription_plans p ON p.plan_id = t.plan_id
WHERE t.transaction_type <> 'trial_start'
GROUP BY month, p.plan_name
ORDER BY month, p.plan_name;

-- 3. Signups by month and country
-- Output: data/signups_by_month_country.csv
SELECT DATE_FORMAT(signup_date, '%Y-%m') AS month,
       country,
       COUNT(*) AS signups
FROM users
GROUP BY month, country
ORDER BY month, country;

-- 4. MRR and active subscribers by month and country
-- Same rule as the helper columns in the "transactions" tab of the spreadsheet:
--   end_date     = payment date + 30 / 90 / 365 days (Monthly / Quarterly / Annual); Lifetime never ends
--   next_payment = the user's next payment date (like MINIFS in the sheet)
--   A payment counts at a month end if it was paid by then, and its plan runs past the month end.
--   If the user paid again, the old plan stops on the next payment date, so nobody is counted twice.
--   Monthly value = price (Monthly), price / 3 (Quarterly), price / 12 (Annual), 0 (Lifetime).
-- Result: MRR $604.63 (Feb 2024) -> $29,055.17 (Aug 2025), the same as the spreadsheet.
-- Output: data/mrr_by_month_country.csv
WITH payments AS (
  SELECT t.user_id,
         DATE(t.`date`) AS paid_on,
         CASE t.plan_id
           WHEN 'P02' THEN t.amount_usd
           WHEN 'P03' THEN t.amount_usd / 3
           WHEN 'P04' THEN t.amount_usd / 12
           ELSE 0
         END AS monthly_value,
         CASE t.plan_id
           WHEN 'P02' THEN DATE(t.`date`) + INTERVAL 30 DAY
           WHEN 'P03' THEN DATE(t.`date`) + INTERVAL 90 DAY
           WHEN 'P04' THEN DATE(t.`date`) + INTERVAL 365 DAY
           ELSE '2099-01-01'
         END AS end_date,
         (SELECT MIN(DATE(t2.`date`))
          FROM transactions t2
          WHERE t2.user_id = t.user_id
            AND t2.transaction_type IN ('first_payment', 'renewal', 'upgrade')
            AND DATE(t2.`date`) > DATE(t.`date`)) AS next_payment
  FROM transactions t
  WHERE t.transaction_type IN ('first_payment', 'renewal', 'upgrade')
),
month_ends AS (
  SELECT DISTINCT month, LAST_DAY(CONCAT(month, '-01')) AS month_end
  FROM marketing_spend
)
SELECT m.month,
       u.country,
       ROUND(SUM(p.monthly_value), 2) AS mrr,
       COUNT(DISTINCT p.user_id)      AS active_subscribers
FROM month_ends m
JOIN payments p
  ON p.paid_on <= m.month_end
 AND LEAST(p.end_date, COALESCE(p.next_payment, p.end_date)) > m.month_end
JOIN users u ON u.user_id = p.user_id
GROUP BY m.month, u.country
ORDER BY m.month, u.country;
