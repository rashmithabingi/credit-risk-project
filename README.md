# Credit Risk: Best Loan Approval Cut-off

Which loan applicants should a lender approve to earn the most profit? This project scores default risk on the Home Credit Default Risk dataset and finds the best approval cut-off.

![Dashboard](dashboard.png)

## Result

| Measure | Value |
|---|---|
| Best cut-off | 0.50 |
| Estimated profit | ₹15.51 Cr |
| Approval rate | 66.1% |
| Default rate among approved | 3.87% |

Approving all 61,503 applicants in the test set (cut-off 0.95, 8.07% default rate) gives an estimated loss of ₹17.94 Cr.

A 0.45 cut-off earns almost the same (₹15.49 Cr) with a lower default rate of 3.55%, so a cautious lender may prefer it.

## Steps

1. SQL (PostgreSQL): loaded the data, explored it and built the applicant_features table.
2. Python: compared logistic regression with XGBoost.
3. Excel: calculated profit for each cut-off.
4. Power BI: built a one-page dashboard.

## Model performance

| Model | AUC |
|---|---|
| Logistic regression (baseline) | 0.7091 |
| XGBoost | 0.7466 |

## SQL findings
- Age: under-30s default at 11.46%, over twice the 4.92% of those 60+. Risk falls steadily with age.
- Income: low and medium earners default at similar rates (8.2% vs 8.6%); very high earners (300k+) are lower at 5.95%. Income alone is a weak signal.
- Credit-to-income: a weak signal. Default rates range only from 7.2% to 8.8%, and loans over 6x income are not riskier (7.23%).
- Late payments: applicants late on 20%+ of past instalments default at 11.44%, vs 7.20% for never-late. 74% have no history in the 1.5M-row sample used.
- Past refusals: applicants refused on 50%+ of past applications default at 12.09%, vs 7.29% for never-refused. Risk rises with the share of refusals.
- Bureau overdue: applicants with an overdue loan at another lender default at 17.51%, vs 7.52% with none. Only 1,028 (0.3%) are flagged, and 68% have no history in the 500k-row sample used.

## Assumptions and limits

- Profit per good loan: 10,000. Loss per default: 1,50,000. These are assumed values, not company figures.
- The best cut-off changes if these values change.
- The cut-off was chosen and measured on the same data, so real profit may be lower.
- Instalment payment history comes from a 1.5M-row sample, so most applicants have none.
- Bureau history comes from a 500k-row sample, so most applicants have none.

## How to run
1. Download the Home Credit Default Risk data from Kaggle.
2. Create a PostgreSQL database named `credit_risk`.
3. Update the file paths in the load scripts.
4. Set your database password (PowerShell): `$env:DB_PASSWORD="your_password"`
5. Run `load_data.py`, `load_more.py` and `load_ext.py`.
6. Run `07_feature_table.sql`, then `model.py` and `cutoff.py`.
