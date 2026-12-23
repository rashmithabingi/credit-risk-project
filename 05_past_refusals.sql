-- Question: Do applicants who were refused credit before default more?
-- Finding:  Applicants refused on 50%+ of past applications default at 12.09% vs 7.29% for never-refused. Risk rises with refusal share.

WITH prev AS (
  SELECT
    sk_id_curr,
    COUNT(*) AS n_prev,
    AVG(CASE WHEN name_contract_status = 'Refused' THEN 1.0 ELSE 0 END) AS refusal_rate
  FROM previous_application
  GROUP BY sk_id_curr
)
SELECT
  CASE
    WHEN p.refusal_rate IS NULL THEN 'No history in sample'
    WHEN p.refusal_rate = 0 THEN 'Never refused'
    WHEN p.refusal_rate < 0.5 THEN 'Refused <50%'
    ELSE 'Refused 50%+'
  END AS refusal_band,
  COUNT(*) AS applicants,
  ROUND(AVG(a.target)*100, 2) AS default_rate_pct
FROM application_train a
LEFT JOIN prev p ON a.sk_id_curr = p.sk_id_curr
GROUP BY 1
ORDER BY 3 DESC;