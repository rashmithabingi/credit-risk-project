-- Question: Which age group has the highest default rate?
-- Finding: Under-30s default at 11.46%, over twice the 4.92% of 60+. Risk falls steadily with age. 

SELECT
  CASE
    WHEN -days_birth/365 < 30 THEN 'Under 30'
    WHEN -days_birth/365 < 45 THEN '30-44'
    WHEN -days_birth/365 < 60 THEN '45-59'
    ELSE '60+'
  END AS age_band,
  COUNT(*) AS applicants,
  ROUND(AVG(target)*100, 2) AS default_rate_pct
FROM application_train
GROUP BY 1
ORDER BY 3 DESC;