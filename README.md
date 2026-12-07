# PesaPap Growth Analytics
 
## Project summary
 
PesaPap is a Kenyan digital-payments start-up. The growth team wants a clear view of performance and a decision on its onboarding flow. In an experiment, group B saw a simplified sign-up screen and group A saw the existing one.
 
This project:
 
1. builds a SQLite database (`pesapap.db`) from three generated CSV files,
2. validates the data and handles a signup-date problem,
3. answers specific business questions in SQL,
4. builds a KPI scorecard with a metric dictionary, RFM segments and a cohort retention table,
5. analyses the onboarding experiment (hypothesis test, confidence interval, lift),
6. delivers a one-page recommendation for the Head of Growth.
 
## Headline recommendation
 
**Roll out the simplified sign-up screen to all new users, keeping a small holdback to confirm the effect on later activity.** Group B converted at 13.8% versus 10.5% for group A: a gain of 3.3 percentage points (32% relative lift), chi-square p = 0.005, 95% CI for the gain +1.0 to +5.7 points. At about 750 sign-ups a month this is roughly 25 extra conversions a month (range 8 to 43). The estimate is imprecise and the value of a conversion is unknown. See `reports/growth_memo.md` for the full memo and caveats.
 
## Repository structure
 
```
.
├── README.md
├── generate_data.py          # dataset generator (seed 77), unchanged
├── pesapap_analysis.ipynb    # full analysis, run top to bottom
├── requirements.txt
├── .gitignore                # excludes *.db and the generated CSVs
├── sql/
│   └── queries.sql           # validation query plus questions a to h
└── reports/
    └── growth_memo.md        # one-page memo
```
 
## Data and tables
 
`generate_data.py` creates three CSV files, which the notebook loads into `pesapap.db`.
 
**`users`** (3,000 rows, one per registered user)
 
| Column | Description |
|---|---|
| `user_id` | **Primary key** |
| `signup_date` | Date of registration (1 Jan to 30 Apr 2026) |
| `county` | Nairobi, Mombasa, Kisumu, Nakuru or Eldoret |
| `acquisition_channel` | Referral, Social, Agent or Search |
 
**`transactions`** (12,000 rows, one per payment)
 
| Column | Description |
|---|---|
| `txn_id` | **Primary key** |
| `user_id` | **Foreign key** to `users.user_id` |
| `txn_date` | Date of the transaction (15 Jan to mid-Jun 2026) |
| `product` | Airtime, Bill Pay, Send Money or Merchant Pay |
| `amount` | Transaction amount (currency not stated in the data, assumed KES) |
 
**`experiment`** (3,000 rows, one per user)
 
| Column | Description |
|---|---|
| `user_id` | **Primary key** and **foreign key** to `users.user_id` |
| `group` | Experiment arm: A (existing screen) or B (simplified screen). `group` is a reserved word in SQL, so it is quoted as `"group"` in queries |
| `converted` | 1 if the user converted, 0 otherwise (assumed to mean completing onboarding) |
 
**Derived view: `txns_clean`**. All transactions with `txn_date >= signup_date`. See the data-quality note below.
 
Relationships: `users` 1 to many `transactions`, and `users` 1 to 1 `experiment`.
 
## Data-quality finding
 
Signup dates and transaction dates are generated independently, so some transactions are dated before the user signed up, which is impossible. The validation query in `sql/queries.sql` finds **3,737 of 12,000 transactions (31.1%)**, from **1,749 users** and worth about **5.02 million**, in this state. These rows are excluded from all KPI, RFM and cohort work through the `txns_clean` view. We cannot tell which date is wrong, so excluding them is the conservative choice. The raw `transactions` table is left unchanged. The experiment analysis does not use transactions, so it is unaffected.
 
## SQL questions (`sql/queries.sql`)
 
Every query is preceded by a comment stating the business question.
 
| Query | Business question | Techniques |
|---|---|---|
| Validation | How many transactions occur before the user's signup date? | `CASE WHEN`, `JOIN` |
| a | Which 10 transactions have the highest value? | `ORDER BY`, `LIMIT` |
| b | Revenue, transaction count and average value per county | `JOIN`, `GROUP BY` |
| c | Which county and product combinations exceed a transaction threshold? | `HAVING` |
| d | How do counties rank by revenue? | `RANK() OVER` |
| e | How many transactions are Small, Medium or Large? | CTE, `CASE WHEN` |
| f | Which users have never transacted after signup? | `LEFT JOIN` |
| g | Monthly transaction value, change vs previous month, trend label | CTE, `LAG`, `CASE WHEN` |
| h | Monthly active users, change vs previous month, trend label | CTE, `LAG`, `CASE WHEN` |
 
Thresholds and cut-offs used in c and e are stated in the comments of those queries.
 
## KPI scorecard (on clean transactions)
 
| KPI | Value |
|---|---|
| Total users | 3,000 |
| Active users (at least one clean transaction) | 2,716 |
| Activation rate | 90.5% |
| Total transactions | 8,263 |
| Total transaction value | 10,956,778 |
| Average transaction value | 1,326 |
| Transactions per active user | 3.04 |
| Repeat-user rate (2 or more transactions) | 79.7% |
| Monthly active users, May 2026 (latest full month) | 1,690 |
 
The metric dictionary (name, definition, calculation) is in the notebook. January and June are partial months because transactions only run from 15 Jan to mid-June, so they should not be compared with full months.
 
## How to run
 
The project is designed to run in **Google Colab**.
 
1. Open `pesapap_analysis.ipynb` in Colab (for example **File → Open notebook → GitHub** and paste the repository URL).
2. Run the first cells, which clone this repository, move into its folder and install the requirements:
```python
!git clone https://github.com/wanjir0/plp-da-a7-pesapap-growth-analytics.git
%cd plp-da-a7-pesapap-growth-analytics
!pip install -q -r requirements.txt
%run generate_data.py
```
3. Choose **Runtime → Restart session and run all**. The notebook rebuilds `pesapap.db` from the CSVs, runs every query in `sql/queries.sql` through `pd.read_sql`, and produces the scorecard, RFM segments, cohort table and experiment analysis.
 
To run locally instead:
 
```bash
pip install -r requirements.txt
python generate_data.py
jupyter notebook pesapap_analysis.ipynb
```
 
The generated CSV files and `pesapap.db` are not committed (see `.gitignore`). They are recreated each run, and the fixed seed (77) makes the data reproducible.
 
## Key assumptions and limitations
 
- `converted = 1` is assumed to mean the user completed onboarding. The data does not define it.
- The currency of `amount` is not stated and is assumed to be KES.
- The effect on revenue is unproven: only conversion was measured, not later spending.
- The experiment split was slightly uneven (1,443 vs 1,557 users), probably by chance.
- The data are synthetic and randomly generated, so segment and cohort patterns should be described, not over-interpreted.
 
