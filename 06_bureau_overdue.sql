-- Question: Do applicants with overdue loans at other lenders default more?
-- Finding:  Applicants with an overdue loan at another lender default at 17.51% vs 7.52% with none, but only 1,028 applicants (0.3%) are flagged. 68% have no bureau history in the 500k-row sample.

WITH bur AS (
  SELECT
    sk_id_curr,
    COUNT(*) AS n_loans,
    MAX(CASE WHEN credit_day_overdue > 0 OR amt_credit_sum_overdue > 0 THEN 1 ELSE 0 END) AS ever_overdue
  FROM bureau
  GROUP BY sk_id_curr
)
SELECT
  CASE
    WHEN b.ever_overdue IS NULL THEN 'No history in sample'
    WHEN b.ever_overdue = 0 THEN 'No overdue loans'
    ELSE 'Has overdue loan'
  END AS overdue_band,
  COUNT(*) AS applicants,
  ROUND(AVG(a.target)*100, 2) AS default_rate_pct
FROM application_train a
LEFT JOIN bur b ON a.sk_id_curr = b.sk_id_curr
GROUP BY 1
ORDER BY 3 DESC;