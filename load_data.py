import os 
from urllib.parse import quote_plus
password = quote_plus(os.getenv("DB_PASSWORD"))
import pandas as pd
from sqlalchemy import create_engine

engine = create_engine(f"postgresql+psycopg://postgres:{password}@localhost:5432/credit_risk")
cols = ["SK_ID_CURR","TARGET","AMT_INCOME_TOTAL","AMT_CREDIT",
        "AMT_ANNUITY","DAYS_BIRTH","DAYS_EMPLOYED"]
df = pd.read_csv(r"D:\credit-risk-project\data\application_train.csv", usecols=cols)
df.columns = [c.lower() for c in df.columns]
df.to_sql("application_train", engine, if_exists="append", index=False)
print("Loaded", len(df), "rows")