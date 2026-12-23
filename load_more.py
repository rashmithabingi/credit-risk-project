import os
from urllib.parse import quote_plus
password = quote_plus(os.getenv("DB_PASSWORD"))
import pandas as pd
from sqlalchemy import create_engine

engine = create_engine(f"postgresql+psycopg://postgres:{password}@localhost:5432/credit_risk")
base = r"D:\credit-risk-project\data"

files = {
    "bureau": ["SK_ID_CURR", "SK_ID_BUREAU", "CREDIT_ACTIVE", "CREDIT_DAY_OVERDUE", "AMT_CREDIT_SUM", "AMT_CREDIT_SUM_DEBT", "AMT_CREDIT_SUM_OVERDUE"],
    "previous_application": ["SK_ID_PREV", "SK_ID_CURR", "NAME_CONTRACT_STATUS", "AMT_APPLICATION", "AMT_CREDIT", "DAYS_DECISION"],
    "installments_payments": ["SK_ID_PREV", "SK_ID_CURR", "DAYS_INSTALMENT", "DAYS_ENTRY_PAYMENT", "AMT_INSTALMENT", "AMT_PAYMENT"],
}
limits = {"bureau": 500000, "previous_application": 500000, "installments_payments": 1500000}
for name, cols in files.items():
    total = 0
    first = True
    for chunk in pd.read_csv(f"{base}\\{name}.csv", usecols=cols, chunksize=50000):
        chunk.columns = [c.lower() for c in chunk.columns]
        chunk.to_sql(name, engine, if_exists="replace" if first else "append", index=False)
        first = False
        total += len(chunk)
        print(name, total, "rows")
        if limits[name] and total >= limits[name]:
            break
    print("DONE", name)