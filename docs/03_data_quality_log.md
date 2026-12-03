# 03 · Data quality log

Everything surprising I found in the data, and what I decided to do about it. The checks are in [sql/02_data_checks.sql](../sql/02_data_checks.sql).

| # | Issue | How I found it | Impact | Decision |
|---|---|---|---|---|
| 1 | Some users have 2+ `first_payment` rows | 3,833 rows vs 3,602 users. All 231 repeats are tagged Win-back | Counting rows overstates new payers | Count payers with `COUNT(DISTINCT user_id)`. Treat repeats as returning customers |
| 2 | Trial list price is $6.99, but trials are charged $0 | Compared `subscription_plans` with `transactions` | Revenue built from list prices would be wrong | Use `amount_usd` only, never `list_price_usd` |
| 3 | Refunds are stored as negative rows | Transaction type summary: 77 rows, −$1,777.03 | Subtracting refunds again counts them twice | Net revenue = `SUM(amount_usd)` over all rows |
| 4 | The same plan is paid at different amounts (Monthly: $10.79–$14.99) | Refund amounts: −14.99, −14.24, −11.24, −10.79 | Comparing revenue per user without this can mislead | Check price paid by country in Phase 3 |
| 5 | 19 users have no transactions | `LEFT JOIN users → transactions`. All signed up on Aug 30–31, 2025 | Not an error: they had no time to act | Keep them in user counts |
| 6 | The data ends mid-journey for recent users | Transactions end 2025-08-30 23:46; the trial lasts 7 days | Recent months look worse for conversion and retention | Fair window: rates include only users who had time to convert or renew |
| 7 | $92,750 of spend (50.3%) is "Global · SMM + Content", which no user has | Compared countries and channels in `marketing_spend` vs `users` | Half of the spend can't be tied to a channel | Split it by share of registered users, and show results both with and without it |
| 8 | ASO Organic and Referral have users but no spend | Same comparison as #7 | Their CAC is $0, so LTV/CAC can't be calculated | Leave them out of ratio charts, or use the fully loaded view from #7 |
| 9 | Countries launched at different times: US Feb 2024; UK, DE May 2024; BR, MX, PL Aug 2024 | `MIN(signup_date)` by country, which matches the brief | Totals and "observed LTV" favour older markets | Compare per user, per month, or at the same cohort age |
| 10 | Campaign tags sit on transactions, not users; 86% are NULL | Campaign value counts; U000004's Push-tagged renewals | A tag doesn't prove the campaign caused the payment | Describe what happened after a campaign; don't claim it caused it |
| 11 | Lifetime plan has no `duration_days` | `subscription_plans` table | No natural monthly value for MRR | Decide the MRR rule in Phase 3 |
