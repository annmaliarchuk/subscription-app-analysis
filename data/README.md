# Data

The source is a MySQL database with four tables: `users`, `transactions`, `subscription_plans` and `marketing_spend`. The [data dictionary](../docs/02_data_dictionary.md) describes every column.

**What's in this folder:** small output tables only, such as [control_totals.csv](control_totals.csv).

**What's not in this folder:**
- **Raw data.** It's a course dataset, so it isn't published here. Local exports go in `data/raw/`, which is git-ignored.
- **Connection details.** They live only in a local `.env` file, which is also git-ignored.
