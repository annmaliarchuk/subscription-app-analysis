# 04 · Definitions and assumptions

Every metric in this project uses these definitions. The full metric list, with formulas and values, is in [05 · Metrics and driver tree](05_metrics_and_driver_tree.md).

## Base definitions

| Term | Definition | Value |
|---|---|---|
| Registered user | A row in `users` | 5,000 |
| Trial user | Distinct user with a `trial_start` | 3,831 |
| Payer | Distinct user with at least one `first_payment` | 3,602 |
| Direct payer | Payer with no `trial_start` | 1,150 |
| Gross revenue | Sum of all positive `amount_usd` | $345,340.03 |
| Refunds | Sum of `amount_usd` where type = refund (negative) | −$1,777.03 |
| Net revenue | Sum of all `amount_usd`, refunds included | $343,563.00 |
| Paid spend | Spend with a real country and channel | $91,780 |
| Shared spend | Global · SMM + Content | $92,750 |
| Total spend | Paid + shared | $184,530 |

## Decisions made in Phase 3

| Topic | Decision | Why |
|---|---|---|
| **Active subscriber** | For retention: a payment covers the calendar month it was paid in and the next months of its plan (Monthly 1, Quarterly 3, Annual 12); Lifetime covers every month. For MRR: a plan paid by the month end that still runs after it. | There is no cancellation date, so "still covered by a payment" is the best proxy |
| **MRR** | The monthly value of the plans running at the month end: Monthly = price, Quarterly = price ÷ 3, Annual = price ÷ 12, Lifetime = $0. A plan stops counting on the user's next payment date | Lifetime is a one-time payment, not recurring revenue. One plan per user avoids double counting right after an upgrade |
| **Churn** | A payer whose last payment is older than 2× its plan length (e.g. no payment for 60 days after a Monthly payment). Lifetime never churns | A grace period of one extra plan length avoids counting late payers as lost |
| **First renewal rate** | Share of first-time payers who renewed at least once, counting only those whose renewal date (+5 days) is before the data ends | Without the fair window, Annual buyers who couldn't renew yet would look like churners |
| **Trial → paid** | Trial users with a first payment ÷ all trial users (2,452 ÷ 3,831 = 64.0%) | Simple and matches the funnel counts. 51 trials started in the last week and could not finish; without them the rate is 64.5%, and no conclusion changes |
| **Observed LTV** | Net revenue ÷ payers, all time | Simple and reconciles to the control totals |
| **6-month LTV** | Revenue in the first 180 days ÷ payers, for users who signed up Aug 2024 – Feb 2025 | The fair way to compare countries that launched at different times |
| **CAC and LTV/CAC** | CAC = spend ÷ payers, shown "paid only" and "fully loaded" (see assumption 1) | With these definitions LTV/CAC equals ROAS (net revenue ÷ spend) |

**Two views of retention:** *payment retention* counts users who paid in a month; *active subscription* counts users whose payment still covers that month. Quarterly and Annual users don't pay every month, so payment retention falls to 35–45% while active subscription stays at 66–68%. Conclusions use active subscription; the gap shows the effect of the longer plans.

**Note on MRR:** the SQL in [06_revenue_and_mrr.sql](../sql/06_revenue_and_mrr.sql) uses the same rule as the spreadsheet and matches it in every month (Aug 2025: $29,055.17).

## Assumptions

1. **Shared SMM spend helps every country and channel**, including ASO Organic and Referral, because social content can send people to the app store or make them recommend the app. I split it by share of registered users. I show results two ways:
    - **Paid only:** each channel's own spend, the fairest channel comparison.
    - **Fully loaded:** own spend + SMM share, the true business cost.

   If the ranking is the same both ways, the conclusion is robust. (For channels, Facebook Ads is last both ways. For countries, the ranking flips; see the findings.)
2. **Fair window:** a rate only includes users who had time to reach the step (see the table above).
3. **Campaign tags describe, they don't prove.** Without a comparison group, I can't say a campaign caused a payment.
4. **Countries are compared per user or at the same cohort age**, because they launched at different times.
5. **Small groups are flagged.** Any rate based on fewer than 30 users is marked as directional.
