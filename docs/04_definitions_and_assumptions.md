# 04 · Definitions and assumptions

Every metric in this project uses these definitions. When a phase adds or changes one, it's updated here first.

## Definitions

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

## Assumptions

1. **Shared SMM spend helps every country and channel**, including ASO Organic and Referral, because social content can send people to the app store or make them recommend the app. I split it by share of registered users. I show channel results two ways:
    - **Paid only:** each channel's own spend, the fairest channel comparison.
    - **Fully loaded:** own spend + SMM share, the true business cost.

   If the channel ranking is the same both ways, the conclusion is robust.
2. **Fair window:** a rate only includes users who had time to reach the step. For trial → paid, that means users who signed up on or before 2025-08-23, at least 7 days before the data ends. *(First version; refined in Phase 3.)*
3. **Campaign tags describe, they don't prove.** Without a comparison group, I can't say a campaign caused a payment.
4. **Countries are compared per user or at the same cohort age**, because they launched at different times.

## To decide in Phase 3

- **Churn:** the rule for "this user has left", e.g. no payment for 2× the plan length.
- **MRR:** how to turn Quarterly, Annual and Lifetime payments into a monthly value.
- **Active subscriber:** the definition used in the cohort retention table.
- **LTV:** observed to date, or over a fixed window such as 6 months.
