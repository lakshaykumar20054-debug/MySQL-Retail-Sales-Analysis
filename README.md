# Retail Sales Analysis — MySQL

## Dataset and attribution
- UCI Machine Learning Repository: Online Retail
- Dataset page: https://archive.ics.uci.edu/dataset/352/online+retail
- DOI: https://doi.org/10.24432/C5BW33
- License: CC BY 4.0; cite UCI when reusing.
- The source contains 541,909 historical transaction rows (2010–2011).

## Reproducible workflow
1. Install Python packages: `python -m pip install pandas openpyxl`.
2. Run `python prepare_mysql_data.py` to download the official workbook and export a MySQL-ready CSV.
3. Run `schema.sql` in MySQL Workbench.
4. Import `data/online_retail_mysql.csv` into `retail_sales`, mapping the eight source columns.
5. Run `analysis_queries.sql`.

## Analysis
Data quality, sales KPIs, monthly revenue, top countries, top products, customer lifetime revenue and weekday revenue.

**Metric note:** Revenue is Quantity × UnitPrice. The source has no product cost, so profit is not calculated. Cancelled invoices and non-positive sales lines are excluded from sales KPIs.
