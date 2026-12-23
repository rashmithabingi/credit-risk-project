-- Question: Do applicants who paid past instalments late default more?
-- Finding:  Applicants late on 20%+ of past instalments default at 11.44% vs 7.20% for never-late. Risk rises with lateness. 74% have no history in the 1.5M-row sample.

WITH late AS (
  SELECT
    sk_id_curr,
    AVG(CASE WHEN days_entry_payment > days_instalment THEN 1.0 ELSE 0 END) AS late_rate
  FROM installments_payments
  GROUP BY sk_id_curr
)
SELECT
  CASE
    WHEN l.late_rate IS NULL THEN 'No history in sample'
    WHEN l.late_rate = 0 THEN 'Never late'
    WHEN l.late_rate < 0.2 THEN 'Late <20% of the time'
    ELSE 'Late 20%+ of the time'
  END AS late_band,
  COUNT(*) AS applicants,
  ROUND(AVG(a.target)*100, 2) AS default_rate_pct
FROM application_train a
LEFT JOIN late l ON a.sk_id_curr = l.sk_id_curr
GROUP BY 1
ORDER BY 3 DESC;