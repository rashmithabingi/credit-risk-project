import pandas as pd
import numpy as np

df = pd.read_csv(r"D:\credit-risk-project\scored_test.csv", usecols=["target", "risk_score"])
profit_good, loss_bad = 10000, 150000
total = len(df)

rows = []
for c in np.arange(0.05, 1.0, 0.05):
    ap = df[df["risk_score"] < c]
    defaults = int(ap["target"].sum())
    good = len(ap) - defaults
    rows.append({
        "cutoff": round(c, 2),
        "approved": len(ap),
        "approval_rate_pct": round(len(ap) / total * 100, 1),
        "defaults": defaults,
        "default_rate_pct": round(defaults / max(len(ap), 1) * 100, 2),
        "profit": good * profit_good - defaults * loss_bad,
    })

out = pd.DataFrame(rows)
print(out.to_string(index=False))
best = out.loc[out["profit"].idxmax()]
print("\nBEST CUTOFF:", best["cutoff"], "profit:", best["profit"], "approval rate:", best["approval_rate_pct"], "%")
out.to_csv(r"D:\credit-risk-project\cutoff_table.csv", index=False)