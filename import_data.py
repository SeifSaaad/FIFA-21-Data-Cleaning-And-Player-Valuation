# pip install pandas sqlalchemy

import pandas as pd
from sqlalchemy import create_engine

df = pd.read_csv(r'../dataset/fifa21_raw_data_v2.csv', low_memory=False)

engine = create_engine('mysql+pymysql://root:password@localhost:3306/fifa21_project')

df.to_sql('raw_fifa21', con=engine, if_exists='replace', index=False)

print("Done! :)")