-- Question: Do lower-income applicants default more?
-- Finding:  Only very high earners (300k+) stand out at 5.95%. Low and medium incomes default at similar rates (8.2% vs 8.6%), so income alone is a weak signal.

SELECT
  CASE
    WHEN amt_income_total < 100000 THEN 'Low (<100k)'
    WHEN amt_income_total < 200000 THEN 'Medium (100k-200k)'
    WHEN amt_income_total < 300000 THEN 'High (200k-300k)'
    ELSE 'Very high (300k+)'
  END AS income_band,
  COUNT(*) AS applicants,
  ROUND(AVG(target)*100, 2) AS default_rate_pct
FROM application_train
GROUP BY 1
ORDER BY 3 DESC;