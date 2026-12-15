"""Download official UCI workbook and export MySQL-ready CSV."""
from pathlib import Path
import urllib.request
import pandas as pd

ROOT = Path(__file__).resolve().parent
DATA = ROOT / "data"
DATA.mkdir(exist_ok=True)
xlsx = DATA / "Online Retail.xlsx"
url = "https://archive.ics.uci.edu/ml/machine-learning-databases/00352/Online%20Retail.xlsx"
if not xlsx.exists():
    print("Downloading official UCI Online Retail workbook...")
    urllib.request.urlretrieve(url, xlsx)

df = pd.read_excel(xlsx, engine="openpyxl")
columns = ["InvoiceNo", "StockCode", "Description", "Quantity", "InvoiceDate", "UnitPrice", "CustomerID", "Country"]
df = df[columns].copy()
df["InvoiceDate"] = pd.to_datetime(df["InvoiceDate"], errors="coerce").dt.strftime("%Y-%m-%d %H:%M:%S")
df.to_csv(DATA / "online_retail_mysql.csv", index=False)
print(f"Exported {len(df):,} source rows to data/online_retail_mysql.csv")
print("Import this CSV into the retail_sales table created by schema.sql.")
