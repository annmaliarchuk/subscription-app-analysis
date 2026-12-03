# 02 · Data dictionary

Four tables in MySQL. **Grain** means what one row stands for. Know it before you join or count anything.

## users

**Grain:** one row per registered user. 5,000 rows, 5,000 unique `user_id`.

| Column | Meaning | Example values | Notes |
|---|---|---|---|
| user_id | Unique user ID | U000001 … U005000 | Primary key |
| signup_date | Registration date | 2024-02-01 … 2025-08-31 | Date only, no time |
| country | User's country | US 1,300 · BR 1,000 · UK 800 · DE 800 · MX 650 · PL 450 | Countries launched at different times (see data quality log) |
| platform | Device | Android 2,335 · iOS 2,045 · Web 620 | |
| acquisition_channel | Where the user came from | Google Ads 1,128 · Facebook Ads 1,014 · TikTok Ads 756 · Apple Search Ads 692 · ASO Organic 682 · Referral 407 · Influencer 321 | ASO Organic and Referral have no spend in `marketing_spend` |
| age_group | Age band | 18-24 · 25-34 · 35-44 · 45-54 · 55+ | 25-34 is the largest (1,763); 55+ the smallest (281) |

## transactions

**Grain:** one row per event in a user's subscription life. 23,020 rows, 23,020 unique `transaction_id`.

| Column | Meaning | Example values | Notes |
|---|---|---|---|
| transaction_id | Unique transaction ID | T0000001 | Primary key |
| user_id | Who made it | U000004 | Every value exists in `users` |
| date | When it happened | 2024-02-03 09:13:09 | Date and time. Ends 2025-08-30 23:46:59. A reserved word, so write it as `` `date` `` in SQL |
| transaction_type | What happened | trial_start · first_payment · renewal · upgrade · refund | See the summary below |
| plan_id | Plan involved | P01 … P05 | trial_start is always P01; upgrades go to P04 or P05 |
| amount_usd | Money in USD | 0.00 · 14.99 · −14.99 | trial_start is $0; refunds are negative. The same plan is paid at different amounts (Monthly: $10.79–$14.99) |
| campaign | Marketing campaign attached to the transaction | NULL · Email · Push Notification · Win-back · Discount | NULL in 86% of rows. A tag doesn't prove the campaign caused the payment |

**Transaction types:**

| Type | Rows | Users | Amount (USD) | Notes |
|---|---|---|---|---|
| trial_start | 3,831 | 3,831 | 0.00 | One per user |
| first_payment | 3,833 | 3,602 | 94,178.02 | 231 repeats, all tagged Win-back |
| renewal | 14,744 | 2,495 | 212,742.16 | No renewals on Lifetime |
| upgrade | 535 | 535 | 38,419.85 | To Annual (433) or Lifetime (102) |
| refund | 77 | 76 | −1,777.03 | Stored as negative amounts |

## subscription_plans

**Grain:** one row per plan. 5 rows.

| plan_id | plan_name | duration_days | list_price_usd | Notes |
|---|---|---|---|---|
| P01 | Weekly Trial | 7 | 6.99 | Actually charged $0. Don't use list prices for revenue |
| P02 | Monthly | 30 | 14.99 | Actual price varies by country |
| P03 | Quarterly | 90 | 29.99 | |
| P04 | Annual | 365 | 59.99 | |
| P05 | Lifetime | NULL | 149.99 | No duration: needs its own rule for MRR |

## marketing_spend

**Grain:** one row per month × country × channel. 407 rows, from 2024-02 to 2025-08.

| Column | Meaning | Example values | Notes |
|---|---|---|---|
| id | Row ID | 413 | |
| month | Month of spend | 2024-02 | Text in YYYY-MM format, not a date |
| country | Country of spend | US · UK · DE · BR · MX · PL · **Global** | Global doesn't exist in `users` |
| channel | Paid channel | Google Ads · Facebook Ads · Apple Search Ads · TikTok Ads · Influencer · **SMM + Content** | SMM + Content appears only with Global |
| spend_usd | Spend in USD | 4718 | Whole dollars. Total $184,530: $91,780 by country and channel, plus $92,750 Global |

## How the tables connect

```
users.user_id  ──1:many──  transactions.user_id
transactions.plan_id  ──many:1──  subscription_plans.plan_id
users (country, acquisition_channel)  ~  marketing_spend (country, channel)
```

The last link isn't a real key. Spend can only be matched to users as a group (country × channel × signup month), never to one user.

## Example user journeys

- **U000008: trial, never paid.** Started a trial on 2024-02-05 and has no other transactions.
- **U000004: paid without a trial.** First payment of $14.99 (Monthly) on 2024-02-03, then renewed every month until August 2025: 18 renewals. Two renewals carry a Push Notification tag.
- **U000005: trial, refund, came back.** Started a trial on 2024-02-04 and was charged $14.99 on day 7 (2024-02-11). Refunded the next morning, probably an automatic charge the user forgot to cancel. Paid again on 2024-04-10 through a Win-back campaign, and has renewed monthly since: 16 renewals, two tagged Email.
