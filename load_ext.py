import os
from urllib.parse import quote_plus
password = quote_plus(os.getenv("DB_PASSWORD"))
import pandas as pd
from sqlalchemy import create_engine

engine = create_engine(f"postgresql+psycopg://postgres:{password}@localhost:5432/credit_risk")
cols = ["SK_ID_CURR", "EXT_SOURCE_1", "EXT_SOURCE_2", "EXT_SOURCE_3",
        "DAYS_ID_PUBLISH", "FLAG_OWN_CAR", "CNT_CHILDREN", "REGION_RATING_CLIENT"]
df = pd.read_csv(r"D:\credit-risk-project\data\application_train.csv", usecols=cols)
df.columns = [c.lower() for c in df.columns]
df.to_sql("application_ext", engine, if_exists="replace", index=False)
print("Loaded", len(df), "rows")