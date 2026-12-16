"""Load the UCI sample into MySQL and execute the analysis SQL."""
import csv
import os
import re
from datetime import datetime
from pathlib import Path
import mysql.connector

ROOT = Path(__file__).resolve().parents[1]
SAMPLE = ROOT / "data" / "online_retail_sample_1000.csv"


def statements(path):
    text = re.sub(r"--.*?$", "", path.read_text(encoding="utf-8"), flags=re.M)
    return [part.strip() for part in text.split(";") if part.strip()]


def main():
    connection = mysql.connector.connect(
        host=os.getenv("MYSQL_HOST", "127.0.0.1"),
        port=int(os.getenv("MYSQL_PORT", "3306")),
        user=os.getenv("MYSQL_USER", "root"),
        password=os.getenv("MYSQL_PASSWORD", "portfolio_test"),
        database=os.getenv("MYSQL_DATABASE", "retail_sales_db"),
    )
    cursor = connection.cursor()
    try:
        for statement in statements(ROOT / "schema.sql"):
            cursor.execute(statement)
        cursor.execute("DELETE FROM retail_sales")
        with SAMPLE.open(newline="", encoding="utf-8") as handle:
            rows = []
            for item in csv.DictReader(handle):
                date_value = datetime.strptime(item["InvoiceDate"], "%m/%d/%y %H:%M") if item["InvoiceDate"] else None
                rows.append((
                    item["InvoiceNo"], item["StockCode"], item["Description"] or None,
                    int(item["Quantity"]), date_value, item["UnitPrice"],
                    item["CustomerID"] or None, item["Country"],
                ))
        cursor.executemany(
            """INSERT INTO retail_sales
            (invoice_no, stock_code, description, quantity, invoice_date, unit_price, customer_id, country)
            VALUES (%s,%s,%s,%s,%s,%s,%s,%s)""", rows
        )
        connection.commit()
        for statement in statements(ROOT / "analysis_queries.sql"):
            if statement.upper().startswith("USE "):
                continue
            cursor.execute(statement)
            if cursor.with_rows:
                cursor.fetchall()
        cursor.execute(
            """SELECT COUNT(*), COUNT(DISTINCT invoice_no), COUNT(DISTINCT customer_id),
                      SUM(quantity), ROUND(SUM(line_revenue),2) FROM v_valid_sales"""
        )
        row_count, orders, customers, units, revenue = cursor.fetchone()
        assert row_count == 989, row_count
        assert orders == 61, orders
        assert customers == 46, customers
        assert units == 12869, units
        assert float(revenue) == 24705.38, revenue
        print("MySQL integration checks passed.")
        print(f"Loaded {len(rows):,} sample rows; validated {row_count:,} valid sales lines.")
    finally:
        cursor.close()
        connection.close()


if __name__ == "__main__":
    main()
