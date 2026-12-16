"""Prepare the official UCI Online Retail workbook for MySQL import."""
from pathlib import Path
import urllib.request
import pandas as pd

ROOT = Path(__file__).resolve().parent
DATA_DIR = ROOT / "data"
SOURCE_URL = "https://archive.ics.uci.edu/ml/machine-learning-databases/00352/Online%20Retail.xlsx"
SOURCE_COLUMNS = ["InvoiceNo", "StockCode", "Description", "Quantity", "InvoiceDate", "UnitPrice", "CustomerID", "Country"]


def prepare_frame(frame: pd.DataFrame) -> pd.DataFrame:
    """Return the eight source fields in import-ready types and order."""
    result = frame.loc[:, SOURCE_COLUMNS].copy()
    result["InvoiceNo"] = result["InvoiceNo"].astype("string").str.strip()
    result["StockCode"] = result["StockCode"].astype("string").str.strip()
    result["Description"] = result["Description"].astype("string")
    result["Quantity"] = pd.to_numeric(result["Quantity"], errors="coerce").astype("Int64")
    result["InvoiceDate"] = pd.to_datetime(result["InvoiceDate"], errors="coerce").dt.strftime("%Y-%m-%d %H:%M:%S")
    result["UnitPrice"] = pd.to_numeric(result["UnitPrice"], errors="coerce").round(2)
    result["CustomerID"] = pd.to_numeric(result["CustomerID"], errors="coerce").astype("Int64").astype("string")
    result["Country"] = result["Country"].astype("string").str.strip()
    return result


def main() -> None:
    DATA_DIR.mkdir(exist_ok=True)
    workbook = DATA_DIR / "Online Retail.xlsx"
    if not workbook.exists():
        print("Downloading the official UCI Online Retail workbook...")
        urllib.request.urlretrieve(SOURCE_URL, workbook)
    source = pd.read_excel(workbook, engine="openpyxl")
    prepared = prepare_frame(source)
    full_path = DATA_DIR / "online_retail_mysql.csv"
    sample_path = DATA_DIR / "online_retail_sample_1000.csv"
    prepared.to_csv(full_path, index=False, na_rep="")
    prepared.head(1000).to_csv(sample_path, index=False, na_rep="")
    print(f"Source rows: {len(prepared):,}")
    print(f"Full MySQL import file: {full_path}")
    print(f"First-1,000-row preview sample: {sample_path}")


if __name__ == "__main__":
    main()
