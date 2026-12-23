import os
from urllib.parse import quote_plus
password = quote_plus(os.getenv("DB_PASSWORD"))
import pandas as pd
from sqlalchemy import create_engine
from sklearn.model_selection import train_test_split
from sklearn.linear_model import LogisticRegression
from sklearn.preprocessing import StandardScaler
from sklearn.pipeline import make_pipeline
from sklearn.metrics import roc_auc_score
from xgboost import XGBClassifier

engine = create_engine(f"postgresql+psycopg://postgres:{password}@localhost:5432/credit_risk")
df = pd.read_sql("""
  SELECT f.*, e.ext_source_1, e.ext_source_2, e.ext_source_3,
         e.days_id_publish, e.flag_own_car, e.cnt_children, e.region_rating_client
  FROM applicant_features f
  JOIN application_ext e ON f.sk_id_curr = e.sk_id_curr
""", engine)

print(df.shape, "default rate:", round(df["target"].mean() * 100, 2), "%")
df["flag_own_car"] = (df["flag_own_car"] == "Y").astype(int)
X = df.drop(columns=["target", "sk_id_curr"]).apply(pd.to_numeric, errors="coerce").fillna(0).astype(float)

y = df["target"]
X_train, X_test, y_train, y_test = train_test_split(
    X, y, test_size=0.2, random_state=42, stratify=y)

lr = make_pipeline(StandardScaler(), LogisticRegression(max_iter=1000, class_weight="balanced"))
lr.fit(X_train, y_train)
print("Logistic AUC:", round(roc_auc_score(y_test, lr.predict_proba(X_test)[:, 1]), 4))

ratio = (y_train == 0).sum() / (y_train == 1).sum()
xgb = XGBClassifier(n_estimators=300, max_depth=4, learning_rate=0.05,
                    scale_pos_weight=ratio, eval_metric="auc", n_jobs=1)
xgb.fit(X_train, y_train)
p = xgb.predict_proba(X_test)[:, 1]
print("XGBoost AUC:", round(roc_auc_score(y_test, p), 4))

out = X_test.copy()
out["target"] = y_test.values
out["risk_score"] = p
out.to_csv(r"D:\credit-risk-project\scored_test.csv", index=False)
print("Saved scored_test.csv")