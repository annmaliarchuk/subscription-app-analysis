# Subscription App Analysis: Trial Conversion, Channel ROI and Growth

Analysis of a language-learning subscription app: 5,000 users in 6 countries, February 2024 – August 2025. I used SQL, a spreadsheet model and Tableau to find where users drop off before paying, which acquisition channels pay back, and whether a Black Friday discount was worth it.

**[📊 Interactive dashboard (Tableau Public)](https://public.tableau.com/app/profile/hanna.maliarchuk/viz/subscription_app_analysis/01-BusinessPerformance)** · **[📄 Report (PDF)](report/Subscription_App_Analysis_Report.pdf)** · **[🗄️ SQL](sql/)** · **[📗 Workbook (Google Sheets)](https://docs.google.com/spreadsheets/d/1CrhTPlNCNQA0afz3pC5Rp7iJkWkOhn8YSc3XEAOdNeE/edit)**

## Business questions

| | Question | For |
|---|---|---|
| A | Where do users drop off before paying, and where is it worst? | Product |
| B | Which acquisition channels pay back their cost? | Marketing |
| C | Is the business growing, and what moved the numbers? | Management |

## Key findings

1. **The free trial is the biggest leak.** 3,831 of 5,000 users started a trial, and 1,379 of them (36%) never paid. Almost no one is lost outside the trial: of all 1,398 users who never paid, only 19 had not started one, and they signed up in the last two days of the data. The loss is highest in Mexico (47% of trial users) and Brazil (44%), and lowest in the US (28%).
2. **Country matters more than channel.** Trial → paid ranges from 71.8% in the US to 52.7% in Mexico (19 points). Between channels the gap is only 5 points.
3. **Users who pay, stay.** 94% of Monthly payers renew at least once and churn is 6.6%. MRR grew from $605 to $29,055, but growth slowed from May 2025.
4. **Marketing pays back 1.86x; Facebook Ads is the weakest paid channel** (LTV/CAC 1.46x). In the US its cost per paying user rose 75% after the iOS privacy change, while the other paid channels together stayed at about $40.
5. **Black Friday did not pay off.** 84% of its payers took the half-price Annual plan. Revenue per user so far is $28, against $90 for the early-November cohort: about $14k less, and still about $8k behind even if 90% renew at full price.
6. **Refunds are small, and no group stands out.** 77 refunds for $1,777 (0.5% of gross revenue), all 1–13 days after a first payment. The rate is about 2% on every plan, and almost the same after a free trial (2.1%) as for other first payments (1.9%).

## Recommendations

1. **Improve trial conversion, starting with Brazil and Mexico** (about +120 payers at Poland's level): trial reminders, local-language onboarding, a clear price before the trial ends.
2. **Move part of the Facebook Ads budget to Google Ads and TikTok Ads.**
3. **Test influencer campaigns with full cost tracking** before scaling them.
4. **Replace the 50% Black Friday discount** with a smaller or targeted offer.
5. **Test a clear price message during the trial**, and measure its effect on refunds and on trial → paid with an A/B test.

The full list, with the reasoning behind each one, is in the [report](report/Subscription_App_Analysis_Report.pdf).

## Dashboard

Two linked dashboards on [Tableau Public](https://public.tableau.com/app/profile/hanna.maliarchuk/viz/subscription_app_analysis/01-BusinessPerformance). Click an image to open the interactive version; the workbook file is in [tableau/](tableau/).

**Business Performance:** KPI cards, subscription funnel, signup → paid and trial → paid by country, MRR with key events (market launches, iOS privacy change, Black Friday, Poland influencer campaign), LTV/CAC by country with and without global spend, and a cohort retention heatmap. Click a country to filter.

[![Business Performance dashboard](images/dashboard_business_performance.png)](https://public.tableau.com/app/profile/hanna.maliarchuk/viz/subscription_app_analysis/01-BusinessPerformance)

**Marketing Performance:** spend and ROAS cards, LTV/CAC by channel, paying users by channel, channel volume vs value, and Facebook CAC vs the other paid channels after the iOS change. Click a channel to filter.

[![Marketing Performance dashboard](images/dashboard_marketing_performance.png)](https://public.tableau.com/app/profile/hanna.maliarchuk/viz/subscription_app_analysis/01-BusinessPerformance)

## How I worked

| Step | What I did | Where |
|---|---|---|
| 1. Check the data | Profiling, 12 data checks and control totals; every issue logged with a decision | [sql/01–03](sql/), [data quality log](docs/03_data_quality_log.md) |
| 2. Define metrics | Definitions, assumptions, metric dictionary and driver tree | [definitions](docs/04_definitions_and_assumptions.md), [metrics](docs/05_metrics_and_driver_tree.md) |
| 3. Query | 12 SQL files (CTEs, CASE, LEFT JOINs, subqueries) → 26 result tables used in the workbook | [sql/](sql/), [data/](data/) |
| 4. Calculate | Google Sheet (also as an Excel file to download): 18 analysis tabs, two views of retention, and 54 automatic checks that compare the formulas with the SQL results | [Google Sheet](https://docs.google.com/spreadsheets/d/1CrhTPlNCNQA0afz3pC5Rp7iJkWkOhn8YSc3XEAOdNeE/edit), [excel/](excel/) |
| 5. Visualise | Two Tableau dashboards | [tableau/](tableau/) |
| 6. Report | Findings, advanced analysis, recommendations and limitations | [report/](report/) |

**Tools:** MySQL 8 · Google Sheets / Excel · Tableau Public

## Limitations

- Markets launched at different times, so countries are also compared on a 6-month LTV.
- Half of the marketing spend (Global SMM + Content) has no channel or country; results are shown with and without it.
- There is no ad-click, payment-attempt or app-usage data, so causes are narrowed down, not proven.
- Some groups are small (for example 24–41 US Facebook signups per quarter); those results are directional.
- The Black Friday Annual buyers renew only from November 2025, so the final result is not known yet.

## Repository

```
subscription-app-analysis/
├── README.md
├── report/      ← final report (PDF)
├── tableau/     ← dashboard workbook (.twbx, opens in Tableau Public)
├── images/      ← dashboard screenshots
├── excel/       ← calculation workbook (Excel copy of the Google Sheet)
├── sql/         ← 00 raw data, 01–03 data checks, 04–11 analysis (MySQL 8)
├── data/        ← SQL result tables used in the workbook (CSV), see data/README.md
└── docs/        ← project brief, data dictionary, data quality log, definitions, metrics
```
