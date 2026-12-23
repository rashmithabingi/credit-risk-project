DROP TABLE IF EXISTS applicant_features;

CREATE TABLE applicant_features AS
SELECT
  a.sk_id_curr,
  a.target,
  a.amt_income_total,
  a.amt_credit,
  a.amt_annuity,
  -a.days_birth / 365.0 AS age_years,
  a.days_employed,
  a.amt_credit / NULLIF(a.amt_income_total, 0) AS credit_to_income,
  a.amt_annuity / NULLIF(a.amt_income_total, 0) AS annuity_to_income,
  COALESCE(i.late_rate, -1) AS late_rate,
  COALESCE(p.n_prev, 0) AS n_prev_apps,
  COALESCE(p.refusal_rate, -1) AS refusal_rate,
  COALESCE(b.n_loans, 0) AS n_bureau_loans,
  COALESCE(b.ever_overdue, 0) AS ever_overdue
FROM application_train a
LEFT JOIN (
  SELECT sk_id_curr,
         AVG(CASE WHEN days_entry_payment > days_instalment THEN 1.0 ELSE 0 END) AS late_rate
  FROM installments_payments GROUP BY sk_id_curr
) i ON a.sk_id_curr = i.sk_id_curr
LEFT JOIN (
  SELECT sk_id_curr, COUNT(*) AS n_prev,
         AVG(CASE WHEN name_contract_status = 'Refused' THEN 1.0 ELSE 0 END) AS refusal_rate
  FROM previous_application GROUP BY sk_id_curr
) p ON a.sk_id_curr = p.sk_id_curr
LEFT JOIN (
  SELECT sk_id_curr, COUNT(*) AS n_loans,
         MAX(CASE WHEN credit_day_overdue > 0 OR amt_credit_sum_overdue > 0 THEN 1 ELSE 0 END) AS ever_overdue
  FROM bureau GROUP BY sk_id_curr
) b ON a.sk_id_curr = b.sk_id_curr;

SELECT COUNT(*) FROM applicant_features;