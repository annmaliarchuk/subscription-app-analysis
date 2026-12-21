# 05 · Metrics and driver tree

## Driver tree

The main question is *how can we grow net revenue profitably?* The tree breaks it into the numbers that drive it. Each box shows its value for Feb 2024 – Aug 2025.

```mermaid
flowchart LR
    G["Return on marketing<br/>ROAS 1.86x"] --> NR["Net revenue<br/>$343,563"]
    G --> MS["Marketing spend<br/>$184,530"]
    NR --> PAY["Payers<br/>3,602"]
    NR --> LTV["Revenue per payer (LTV)<br/>$95.38"]
    PAY --> SU["Signups<br/>5,000"]
    PAY --> CONV["Signup → paid<br/>72.0%"]
    CONV --> TS["Started a trial<br/>76.6%"]
    CONV --> TP["Trial → paid<br/>64.0%  ← biggest leak"]
    CONV --> DP["Paid without a trial<br/>23.0%"]
    LTV --> PRICE["Price paid<br/>Monthly $10.79–$14.99"]
    LTV --> MIX["Plan mix<br/>Monthly = 68% of revenue"]
    LTV --> RET["Retention<br/>1st renewal 94.1% · churn 6.6%"]
    LTV --> UP["Upgrades<br/>535 users"]
    MS --> PAID["Paid channels<br/>$91,780"]
    MS --> SMM["Global SMM + Content<br/>$92,750"]
```

## How the metrics connect

- **LTV ÷ CAC = ROAS.** LTV = net revenue ÷ payers and CAC = spend ÷ payers, so the payers cancel out: $95.38 ÷ $51.23 = 1.86x = $343,563 ÷ $184,530.
- **Conversion is worth money.** One extra point of trial → paid is about 38 more payers (1% of 3,831 trials), or about $3.6k at the average LTV.
- **MRR and net revenue answer different questions.** Net revenue counts cash when it's paid. MRR spreads an Annual payment over 12 months. So Black Friday (discounted Annual plans) raised November net revenue by 22.8%, while MRR growth slowed.
- **Observed LTV depends on time.** The US had 19 months to earn and BR, MX and PL only 13. Compare countries with the 6-month LTV.
- **Price and conversion pull in opposite directions.** BR and MX pay 25–28% less for the Monthly plan, yet they still convert worst. So a lower price alone hasn't fixed conversion there.

## Metric dictionary

| Metric | Formula | Value | Where |
|---|---|---|---|
| Registered users | Rows in `users` | 5,000 | [03](../sql/03_control_totals.sql) |
| Trial start rate | Trial users ÷ registered users | 76.6% | [04](../sql/04_funnel_and_segments.sql) |
| Trial → paid | Trial users who paid ÷ trial users | 64.0% | [05](../sql/05_trial_conversion.sql) |
| Signup → paid | Payers ÷ registered users | 72.0% | [04](../sql/04_funnel_and_segments.sql) |
| Direct payer share | Direct payers ÷ payers | 31.9% | [04](../sql/04_funnel_and_segments.sql) |
| Net revenue | Sum of all amounts | $343,563 | [03](../sql/03_control_totals.sql) |
| Refund rate | −Refunds ÷ gross revenue | 0.5% | [03](../sql/03_control_totals.sql) |
| MRR | Monthly value of the plans running at month end; a plan stops on the next payment | $29,055 (Aug 2025) | [06](../sql/06_revenue_and_mrr.sql) |
| Active subscribers | Users with a running paid plan at month end | 3,250 (Aug 2025) | [06](../sql/06_revenue_and_mrr.sql) |
| Cohort retention | Users with an active subscription ÷ registered users of a signup month, at M+n | 64–68% (all cohorts, M+0 to M+12) | [07](../sql/07_retention.sql) |
| First renewal rate | First payers who renewed ÷ first payers with time to renew | Monthly 94.1% | [07](../sql/07_retention.sql) |
| Churn | Payers with no payment within 2× plan length ÷ payers | 6.6% (238) | [07](../sql/07_retention.sql) |
| Upgrade rate | Upgraded users ÷ payers | 14.9% (535) | [04](../sql/04_funnel_and_segments.sql) |
| Observed LTV | Net revenue ÷ payers | $95.38 | [08](../sql/08_unit_economics.sql) |
| 6-month LTV | First-180-day revenue ÷ payers (Aug 2024 – Feb 2025 signups) | $55–84 by country | [08](../sql/08_unit_economics.sql) |
| Cost per signup | Paid spend ÷ signups | $8–29 by paid channel | [08](../sql/08_unit_economics.sql) |
| CAC, paid only | Paid spend ÷ payers | $25.48 | [08](../sql/08_unit_economics.sql) |
| CAC, fully loaded | Total spend ÷ payers | $51.23 | [08](../sql/08_unit_economics.sql) |
| ROAS (= LTV/CAC) | Net revenue ÷ spend | 1.86x total · 2.97x for paid channels on their own spend | [08](../sql/08_unit_economics.sql) |

**Paid-channel ROAS (2.97x):** revenue from users of the five paid channels ($272,350) ÷ their own spend ($91,780). Don't divide *all* revenue by paid spend (3.74x): that credits organic users' revenue to paid ads.
