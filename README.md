# PesaPap Growth Analytics

## Project Overview

This project analyses user acquisition, transaction activity, customer behaviour, retention, and onboarding conversion for PesaPap, a Kenyan digital payments startup.

The analysis uses three datasets generated with a reproducible random seed of 77:

- `users.csv` — user registration details.
- `transactions.csv` — user transaction records.
- `experiment.csv` — onboarding A/B experiment assignments and conversion outcomes.

The project uses Python, pandas, SQLite, SQL, and SciPy to produce business insights and recommendations.

## Database Structure

The SQLite database contains three relational tables:

| Table | Description | Primary Key | Foreign Key |
|---|---|---|---|
| `users` | User registration date, county, and acquisition channel | `user_id` | None |
| `transactions` | Transaction date, product, and amount | `txn_id` | `user_id` references `users.user_id` |
| `experiment` | Onboarding experiment group and conversion outcome | `user_id` | `user_id` references `users.user_id` |

Each user has one experiment assignment. A user can have multiple transactions.

## Data Quality and Validation

The datasets contain:

- 3,000 users.
- 12,000 transaction records.
- 3,000 experiment assignments.

There are no missing values or duplicate primary identifiers in the generated datasets.

However, 3,737 transactions (31.14%) occur before the associated user's signup date, affecting 1,749 users.

The original CSV files and database records are preserved. A validation query identifies these records, while analytical transaction metrics use a `valid_transactions` view that excludes transactions occurring before signup.

This approach prevents invalid transaction records from distorting customer activity and transaction metrics.

## Analysis and Business Questions

The SQL analysis covers:

1. Signups by county.
2. Signups by acquisition channel.
3. Monthly signup trends.
4. Product transaction performance.
5. Transaction value by county.
6. Acquisition channel performance.
7. Monthly transaction value trends using CTEs, `LAG()`, and `CASE WHEN`.
8. Monthly active user trends using CTEs, `LAG()`, and `CASE WHEN`.

The Python notebook also includes:

- A KPI scorecard and metric dictionary.
- RFM customer segmentation.
- Signup cohort retention analysis.
- Onboarding A/B experiment analysis.
- Statistical significance testing and a 95% confidence interval.

## Headline Findings

### Acquisition and transaction activity

- Total signups: 3,000.
- Active transacting users: 2,716.
- Active user rate: 90.53%.
- Valid transactions: 8,263.
- Total valid transaction value: KSh 10,956,778.
- Average transaction value: KSh 1,326.

### Customer segmentation

RFM analysis identified:

- At Risk: 901 users (33.17%).
- Regular Customers: 812 users (29.90%).
- Champions: 641 users (23.60%).
- Big Spenders: 189 users (6.96%).
- Loyal Customers: 173 users (6.37%).

### Onboarding experiment

Group B, which received simplified onboarding, achieved a conversion rate of 13.81%, compared with 10.46% for Group A.

This represents a 3.34 percentage-point absolute improvement and a 31.96% relative lift.

The difference was statistically significant (chi-square p-value = 0.005168), with a 95% confidence interval of 1.01 to 5.67 percentage points for the conversion-rate difference.

## Headline Recommendation

PesaPap should consider a phased rollout of the simplified onboarding experience, while monitoring conversion, transaction activity, and customer retention.

The business should also investigate the At Risk customer segment and develop engagement strategies to encourage repeat transactions.

## How to Run the Project

### 1. Clone the repository

```bash
git clone https://github.com/anan9we/plp-da-a7-pesapap-growth-analytics.git
cd plp-da-a7-pesapap-growth-analytics
```

### 2. Install dependencies

```bash
pip install -r requirements.txt
```

### 3. Generate the datasets

```bash
python generate_data.py
```

This generates the three CSV files required by the analysis.

### 4. Run the analysis

Open `pesapap_analysis.ipynb` in Jupyter Notebook or VS Code.

Run all notebook cells from top to bottom. The notebook creates `pesapap.db`, builds the database tables, executes the SQL queries, and performs the analysis.

The SQL queries are also available in `sql/queries.sql`.

## Repository Structure

```text
plp-da-a7-pesapap-growth-analytics/
│
├── generate_data.py
├── users.csv                  # Generated; excluded from Git
├── transactions.csv            # Generated; excluded from Git
├── experiment.csv              # Generated; excluded from Git
├── pesapap.db                  # Generated; excluded from Git
├── pesapap_analysis.ipynb
├── README.md
├── requirements.txt
├── .gitignore
│
├── sql/
│   └── queries.sql
│
└── reports/
    └── growth_memo.md
```

## Limitations

The datasets are generated for analytical practice and do not represent verified production customer records.

Transaction data begins on 15 January 2026 and ends on 13 June 2026. January and June are therefore partial observation months. Cohort retention flags partial signup months and incomplete observation periods.

Transaction value represents the value of payments processed, not company revenue or profit.

The experiment results should be monitored during a phased rollout and validated against real-world production data before making long-term decisions.