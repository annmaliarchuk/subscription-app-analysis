# Data

The source is a MySQL database with four tables: `users`, `transactions`, `subscription_plans` and `marketing_spend`. The [data dictionary](../docs/02_data_dictionary.md) describes every column. The raw tables are not in this folder: users and payments are in the [workbook](../excel/subscription_app_analysis.xlsx), returned by [00_raw_data.sql](../sql/00_raw_data.sql).

**What's in this folder:** small result tables only. Each one is made by a query in [sql/](../sql/) and marked there with `-- Output: data/<file>.csv`. The query ID (e.g. 9.2) is the same as in the SQL document.

| Query | SQL file | Result table | What it shows |
|---|---|---|---|
| 3.1 | [03_control_totals.sql](../sql/03_control_totals.sql) | `control_totals.csv` | Control totals that every other result must match (assembled by hand from the query results) |
| 4.1 | [04_funnel_and_segments.sql](../sql/04_funnel_and_segments.sql) | `funnel_by_country.csv` | Funnel by country |
| 4.2 | [04_funnel_and_segments.sql](../sql/04_funnel_and_segments.sql) | `users_by_segment.csv` | Users and payers by segment (country, platform, channel, age group) |
| 4.3 | [04_funnel_and_segments.sql](../sql/04_funnel_and_segments.sql) | `signup_cohorts_by_channel.csv` | Signup → paid by signup month and channel |
| 5.1 | [05_trial_conversion.sql](../sql/05_trial_conversion.sql) | `trial_by_country_channel.csv` | Trial → paid by country and channel |
| 5.2 | [05_trial_conversion.sql](../sql/05_trial_conversion.sql) | `trial_by_country_platform.csv` | Trial → paid by country and platform (is the BR/MX gap explained by Android?) |
| 6.1 | [06_revenue_and_mrr.sql](../sql/06_revenue_and_mrr.sql) | `revenue_by_month_country.csv` | Revenue and new payers by month and country |
| 6.2 | [06_revenue_and_mrr.sql](../sql/06_revenue_and_mrr.sql) | `revenue_by_plan_month.csv` | Net revenue by plan and month |
| 6.3 | [06_revenue_and_mrr.sql](../sql/06_revenue_and_mrr.sql) | `signups_by_month_country.csv` | Signups by month and country |
| 6.4 | [06_revenue_and_mrr.sql](../sql/06_revenue_and_mrr.sql) | `mrr_by_month_country.csv` | MRR and active subscribers by month and country |
| 7.1 | [07_retention.sql](../sql/07_retention.sql) | `cohort_paying_users.csv` | Payment retention by signup cohort and country |
| 7.2 | [07_retention.sql](../sql/07_retention.sql) | `cohort_active_users.csv` | Active subscription retention by signup cohort and country |
| 7.3 | [07_retention.sql](../sql/07_retention.sql) | `channel_paying_users.csv` | Payment retention by acquisition channel |
| 7.4 | [07_retention.sql](../sql/07_retention.sql) | `channel_active_users.csv` | Active subscription retention by acquisition channel |
| 7.5 | [07_retention.sql](../sql/07_retention.sql) | `first_renewal_rates.csv` | First renewal rate by plan, path (trial or direct) and country |
| 7.6 | [07_retention.sql](../sql/07_retention.sql) | `churn_by_country.csv` | Churn by country |
| 8.1 | [08_unit_economics.sql](../sql/08_unit_economics.sql) | `unit_economics_by_country.csv` | Unit economics inputs: by country |
| 8.2 | [08_unit_economics.sql](../sql/08_unit_economics.sql) | `unit_economics_by_channel.csv` | Unit economics inputs: by acquisition channel |
| 8.3 | [08_unit_economics.sql](../sql/08_unit_economics.sql) | `ltv_6m_by_country.csv` | Six-month LTV per payer by country (a fair comparison across launch dates) |
| 8.4 | [08_unit_economics.sql](../sql/08_unit_economics.sql) | `monthly_price_by_country.csv` | Price actually paid for the Monthly plan, by country (regional pricing) |
| 9.1 | [09_black_friday.sql](../sql/09_black_friday.sql) | `bf_discount_by_plan.csv` | When did the discount run, and on which plans? |
| 9.2 | [09_black_friday.sql](../sql/09_black_friday.sql) | `bf_cohorts.csv` | Signups, payers and Annual buyers by half-month cohort |
| 9.3 | [09_black_friday.sql](../sql/09_black_friday.sql) | `bf_revenue.csv` | Revenue in the first 90 days and to date, by half-month cohort |
| 9.4 | [09_black_friday.sql](../sql/09_black_friday.sql) | `bf_active_day90.csv` | Users with an active plan on day 90, by half-month cohort |
| 9.5 | [09_black_friday.sql](../sql/09_black_friday.sql) | `bf_paid_spend_by_month.csv` | Paid marketing spend by month around Black Friday |
| 10.1 | [10_facebook_ios.sql](../sql/10_facebook_ios.sql) | `channel_month_economics.csv` | Paid channels by month and country: spend, signups and payers |
| 10.2 | [10_facebook_ios.sql](../sql/10_facebook_ios.sql) | `facebook_signups_by_platform.csv` | Facebook signups by platform, in 3-month periods |
| 10.3 | [10_facebook_ios.sql](../sql/10_facebook_ios.sql) | `facebook_cac_us_by_period.csv` | US: Facebook vs the other paid channels by 3-month period |
| 11.1 | [11_refunds_and_campaigns.sql](../sql/11_refunds_and_campaigns.sql) | `refunds.csv` | Every refund with the payment it reverses |
| 11.2 | [11_refunds_and_campaigns.sql](../sql/11_refunds_and_campaigns.sql) | `refunds_came_back.csv` | Refunded users who came back later through a Win-back campaign |
| 11.3 | [11_refunds_and_campaigns.sql](../sql/11_refunds_and_campaigns.sql) | `refunds_by_plan.csv` | Refund rate by plan |
| 11.4 | [11_refunds_and_campaigns.sql](../sql/11_refunds_and_campaigns.sql) | `campaigns_by_type.csv` | What each campaign is attached to |
| 11.5 | [11_refunds_and_campaigns.sql](../sql/11_refunds_and_campaigns.sql) | `winback_followup.csv` | Win-back: users brought back, and how many renewed again afterwards |
| 11.6 | [11_refunds_and_campaigns.sql](../sql/11_refunds_and_campaigns.sql) | `influencer_spend_coverage.csv` | Influencer users who joined in a country-month with no recorded influencer spend |

`control_totals.csv` was put together by hand from the results of `03_control_totals.sql`.
