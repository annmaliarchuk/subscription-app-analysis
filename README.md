# Subscription App Analysis: Trial Conversion, Channel ROI and Growth

Analysing 5,000 users, 23,020 transactions and $184.5K of marketing spend for a language-learning subscription app, to find where revenue growth is profitable.

> **Status: in progress.** Problem framing and data checks are done. Metrics, analysis, dashboard and recommendations are next.

## The business problem

A language-learning app sells subscriptions after a 7-day free trial. Management has two concerns:

1. Many users finish the trial but never pay.
2. Nobody knows which acquisition channels pay back and which drain the marketing budget.

## Questions

**Main question: how can we grow net revenue profitably?**

| | Question | Who acts on the answer |
|---|---|---|
| A | Why don't trial users pay, and where is it worst? | Head of Product |
| B | Which channels pay back, and which drain the budget? | Head of Marketing |
| C | Is the business growing, and what moved the numbers? | CEO |

The hypotheses for each question are in the [project brief](docs/01_project_brief.md).

## Data

There are four MySQL tables: `users`, `transactions`, `subscription_plans` and `marketing_spend`. They cover February 2024 to August 2025 and six countries, launched in three waves. See the [data dictionary](docs/02_data_dictionary.md).

| Control total | Value |
|---|---|
| Registered users | 5,000 |
| Trial users | 3,831 |
| Paying users | 3,602 |
| Net revenue | $343,563 |
| Marketing spend | $184,530 |

Every later number is checked against these totals ([control_totals.csv](data/control_totals.csv)).

## What I learned about the data so far

- **Some customers come back.** 231 users' "first payments" are actually repeats, and every one is tagged Win-back. So I count payers as distinct users, not rows.
- **Half of the marketing spend can't be linked to a channel.** $92,750 is a global SMM and content budget. I'll show channel results both with and without it.
- **Countries launched at different times.** The US launched in Feb 2024, the UK and DE in May 2024, and BR, MX and PL in Aug 2024. So I compare countries per user or at the same cohort age, never by totals.
- **The newest users haven't finished their journey.** 19 users signed up in the last two days and have no activity yet. Conversion rates use only users who had time to convert.

The full list of issues and decisions is in the [data quality log](docs/03_data_quality_log.md).

## Key findings

*Coming after the analysis phase.*

## Approach

1. ✅ Frame the problem: [project brief](docs/01_project_brief.md)
2. ✅ Know the data: [data dictionary](docs/02_data_dictionary.md), [data quality log](docs/03_data_quality_log.md), [SQL checks](sql/)
3. ⬜ Define metrics and how they connect (driver tree): [definitions and assumptions](docs/04_definitions_and_assumptions.md)
4. ⬜ Build the data layer in SQL
5. ⬜ Analyse what happened, then why
6. ⬜ Dashboard on Tableau Public
7. ⬜ Report and recommendations
8. ⬜ Final portfolio polish

## Repository

```
subscription-app-analysis/
├── README.md                          ← you are here
├── docs/
│   ├── 01_project_brief.md            ← problem, questions, hypotheses, missing data
│   ├── 02_data_dictionary.md          ← tables, columns, example user journeys
│   ├── 03_data_quality_log.md         ← issues found and what I decided
│   └── 04_definitions_and_assumptions.md
├── sql/
│   ├── 01_profiling.sql               ← size, period and values of each table
│   ├── 02_data_checks.sql             ← the questions I asked of the data
│   └── 03_control_totals.sql          ← the numbers every result must match
└── data/
    ├── README.md
    └── control_totals.csv
```

Coming later: `report/` (the final PDF) and `images/` (dashboard screenshots).

## Tools

MySQL · Google Sheets · Tableau

## How to run the SQL

The queries are written for MySQL 8. Connection details are not in this repository. Copy `.env.example` to `.env` and fill it in for your own SQL client. `.env` is git-ignored.
