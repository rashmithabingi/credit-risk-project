-- Question: Do applicants asking for a loan far above their income default more?
-- Finding: Credit-to-income is a weak single signal. Default ranges only 7.2% to 8.8% across bands, and loans over 6x income are not riskier (7.23%).

SELECT
  CASE
    WHEN amt_credit / amt_income_total < 2 THEN 'Under 2x income'
    WHEN amt_credit / amt_income_total < 4 THEN '2x-4x income'
    WHEN amt_credit / amt_income_total < 6 THEN '4x-6x income'
    ELSE 'Over 6x income'
  END AS credit_to_income,
  COUNT(*) AS applicants,
  ROUND(AVG(target)*100, 2) AS default_rate_pct
FROM application_train
WHERE amt_income_total > 0
GROUP BY 1
ORDER BY 3 DESC;