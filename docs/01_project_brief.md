# 01 · Project brief

## The product

The product is a mobile app for learning languages. Users start with a free 7-day trial, then buy a subscription plan: monthly, quarterly, annual or lifetime.

**The user's path:** signup → trial (can be skipped) → first payment → renewal. A user can also upgrade their plan or get a refund. Users can leave at every arrow.

## The business problem

Management is concerned about two issues:

1. Some users complete the trial but don't become paying customers.
2. It's unclear which acquisition channels bring a positive return and which simply drain the marketing budget.

## Business events

| Event | Date |
|---|---|
| Product launch (US) | February 2024 |
| Expansion into UK and DE | May 2024 |
| iOS privacy changes | May–June 2024 |
| Expansion into BR, MX and PL | August 2024 |
| Black Friday | November 2024 |
| Influencer collaboration in Poland | March 2025 |

**Why the iOS change matters:** Apple started asking iPhone users whether apps may track them across other apps, and most users say no. Without that tracking, Facebook can't see which ad led to an install or a payment. It targets ads less precisely, so each signup costs more.

## Questions

**Main question: how can we grow net revenue profitably?**

| | Question | Who acts on the answer |
|---|---|---|
| A | Why don't trial users pay, and where is it worst? | Head of Product |
| B | Which channels pay back, and which drain the budget? | Head of Marketing |
| C | Is the business growing, and what moved the numbers? | CEO |

## Hypotheses

Every hypothesis follows the same format: *I think… because… I'll check it by… I'm right if… I'm wrong if…* The verdicts are in the [report](../report/Subscription_App_Analysis_Report.pdf).

### H1. Users who skip the trial renew more often · A · Funnel by country

- **I think** Monthly payers who skipped the trial renew more often than Monthly payers who came through a trial, **because** paying without trying shows they already wanted the app.
- **I'll check it by** comparing the share of first-time Monthly payers who renewed at least once, trial vs no trial. I'll count only payers whose first renewal date has already passed, and look overall and by country.
- **I'm right if** the no-trial group renews clearly more often in most countries.
- **I'm wrong if** the rates are about the same, or the gap shows up in only one or two countries.

### H2. Business events changed MRR growth · C · MRR by month

- **I think** each event changed MRR growth around its month, **because** launches and promotions bring in new payers, while the iOS change made ads less effective.
- **I'll check it by** calculating MRR, monthly net revenue and month-over-month growth %, with the event months marked. I expect:
  - **UK/DE launch (May 2024) and BR/MX/PL launch (Aug 2024):** faster growth, coming from the new countries
  - **Black Friday (Nov 2024):** a jump in new payers and monthly revenue
  - **Poland influencer campaign (Mar 2025):** a jump in Poland only
  - **iOS change (May–Jun 2024):** slower growth from Facebook users
- **I'm wrong** for an event if growth in its month looks no different from the months around it.

### Context: user distribution · Basic

I'll show users by country, platform, channel and age group, and name the biggest and smallest groups, **so that** later results are read in context. Rates from small groups are less reliable, and small groups barely move the totals.

### H3. Most users leave in the first months · C · Cohort retention

- **I think** most users who leave do it in the first 1–2 months after signup, and then retention flattens, **because** users who stay past their first renewals have built a learning habit.
- **I'll check it by** building the cohort table (signup month × months since signup, % of users with an active subscription) and finding where the curve drops most.
- **I'm right if** the biggest drop is between M+0 and M+2 in most cohorts and the curve is nearly flat after that.
- **I'm wrong if** users keep leaving at a steady pace, or the big drops come later.

### H4. Monthly subscribers leave more often than Annual ones · C · Cohort retention

- **I think** Monthly subscribers leave more often than Annual ones, **because** they decide whether to pay 12 times a year instead of once.
- **I'll check it by** comparing the share who renewed at their first renewal date, Monthly vs Annual payers, counting only those whose renewal date has passed.
- **I'm right if** the Monthly first-renewal rate is clearly lower.
- **Limitation:** only Annual buyers from Feb–Aug 2024 have reached their renewal date, so that group is small. I'll call the result directional.

### H5. BR and MX convert from trial to paid worse · A · Trial → paid by country and channel

- **I think** BR and MX convert from trial to paid worse than the US, UK and DE, **because** a subscription is a bigger expense there, even with lower local prices.
- **I'll check it by** comparing trial → paid by country, overall and inside each channel.
- **I'm right if** BR and MX are lowest overall and inside most channels.
- **I'm wrong if** they're in the middle, or the gap disappears inside channels. Then channel mix explains it, not the market.

### H6. Later markets earn less per payer, so far · B · Unit economics by country

- **I think** markets launched later (BR, MX, PL) earn less per payer so far, **because** their users had fewer months to pay.
- **I'll check it by** comparing LTV per payer by country two ways: all-time, and only revenue from each payer's first 6 months.
- **I'm right if** the gap between early and late markets mostly disappears in the 6-month view.
- **I'm wrong if** the gap stays. Then price or retention explains it.

### H7. The cheapest channel per signup isn't the cheapest per payer · B · Channel effectiveness

- **I think** the cheapest channel per signup is not the cheapest per paying user, **because** cheap channels reach many curious, low-intent people, while search ads reach people who are already looking for an app.
- **I'll check it by** calculating cost per signup (spend ÷ signups) and cost per payer (spend ÷ payers) for each paid channel, using each channel's own spend and leaving out the shared global spend. Then I'll rank the channels both ways.
- **I'm right if** the ranking changes, especially at the top.
- **I'm wrong if** the order stays the same.

### Advanced tasks: first ideas (tested in the report)

| Task | Branch | First idea |
|---|---|---|
| Black Friday cohort | C | It brought more signups, but lower-value users. |
| Facebook Ads cost jump | B | The iOS privacy change made Facebook more expensive and shifted the channel mix. |
| Country with the best LTV/CAC | B | Its ratio is high because acquisition is cheap there, not because users pay more. |
| Channel quality vs volume | B | Channels with better retention cost more per payer but pay back over time. |
| Refunds and campaigns | A | Email/Push reminders help trial users pay; Win-back brings back lapsed users. |

## What is missing from the data

| Missing data | Why it matters | Effect on my analysis |
|---|---|---|
| Failed payment attempts and error codes | Could show technical problems that block conversion | I can only infer them from sudden drops in trial → paid by month or platform |
| Payment flow events (paywall views, clicks, drop-off step) | Would show which screen loses users | I can't test UX causes; they go into limitations and recommendations |
| App usage (lessons, sessions, time in app) | Would show whether users use the app before they pay or leave | "Users don't like the app" can't be tested; retention is the only proxy |
| Cancellation date and reason | Would define churn exactly | I must define churn with a rule (e.g. no payment for 2× the plan length) |
| Ad clicks and impressions | Would show cost per click and click → signup rates | I can only use spend and signups, so I can't prove *why* a channel's cost changed |
| Who received each Email/Push/Win-back message | Would allow a comparison group (got the message vs didn't) | I can describe what happened after a campaign, but not prove it caused it |
| Spend per user | Would give an exact acquisition cost per user | Spend is only month × country × channel, so CAC is an average per group, and global spend must be split by a rule |

These gaps will become a recommendation in the final report: start tracking payment attempts and paywall events, so the next analysis can find where trial users drop out.
