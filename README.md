# Retail Sales Database & Business Analysis (MySQL)

**Live demo:** https://lakshaykumar20054-debug.github.io/project-demos/MySQL-Retail-Sales-Analysis/  
**GitHub repository:** https://github.com/lakshaykumar20054-debug/MySQL-Retail-Sales-Analysis

A recruiter-ready SQL portfolio project using the UCI Online Retail transaction dataset. It builds a MySQL database, preserves raw transactions, separates cancellations from valid sales, and answers business questions with aggregations, CTEs, views, and window functions.

## Project highlights
- Official historical dataset: 541,909 transaction lines, 1 December 2010 to 9 December 2011.
- MySQL 8 schema with appropriate data types, generated line revenue, primary key, and indexes.
- Python/Pandas preparation script for repeatable CSV import.
- SQL analysis of revenue, orders, customers, products, countries, monthly trends, average order value, weekdays, cancellations, and repeat customers.
- Data-quality checks and an interactive static preview based on the first 1,000 source rows.
- GitHub Actions checks Python preparation and executes project SQL against MySQL 8.

## Repository guide
- schema.sql — creates the database and transaction table.
- analysis_queries.sql — reusable valid-sales view and business analysis queries.
- prepare_mysql_data.py — downloads the UCI workbook and prepares import files.
- data/online_retail_sample_1000.csv — first 1,000 source rows for quick testing.
- data/online_retail_mysql.csv — full prepared dataset for complete analysis.
- index.html, styles.css, app.js — interactive static preview.
- DATA_SOURCE.md — provenance, attribution, and limitations.
- tests/ — Python unit tests and MySQL integration test.
- .github/workflows/ — automated quality checks.

## Run locally

### 1. Prepare the data
Use Python 3.10 or newer:

    python -m pip install -r requirements.txt
    python prepare_mysql_data.py

This creates data/online_retail_mysql.csv with all source rows and data/online_retail_sample_1000.csv for quick testing.

### 2. Create the database
Open MySQL Workbench, connect to MySQL 8, and run schema.sql.

### 3. Import the CSV
Use the Table Data Import Wizard on the retail_sales table. Select the full CSV for complete analysis or the 1,000-row sample for a quick test. Map the eight source columns in their existing order. Do not map row_id or line_revenue; MySQL generates them.

### 4. Run the analysis
Run analysis_queries.sql in MySQL Workbench. It creates v_valid_sales, which excludes cancellation invoices, non-positive quantities/prices, and missing invoice dates from sales KPIs. The raw table remains unchanged for audit and data-quality analysis.

## Business questions
1. What are gross revenue, unique orders, identified customers, and units sold?
2. How does revenue change month by month?
3. Which countries and products contribute the most revenue?
4. Which customers have the highest lifetime revenue?
5. What is the average order value?
6. Which weekdays generate the most revenue?
7. How many cancellation lines and units are recorded?
8. What share of identified customers are repeat customers?

## Metric definitions and limitations
- Line revenue = Quantity × UnitPrice.
- Sales KPIs exclude invoice numbers beginning with C, non-positive quantity/price, and missing invoice dates.
- Identified customers are distinct non-null CustomerID values. Anonymous transactions still contribute to revenue and order totals.
- Cancellation analysis is separate from sales KPIs.
- Source prices are in GBP (£).
- Profit/margin is not calculated because the source has no product cost, COGS, or operating-expense fields.
- The web preview uses only the first 1,000 source rows. It is not random or representative of the full period; use the full CSV in MySQL for complete analysis.

## Dataset attribution
Chen, D. (2015). Online Retail [Dataset]. UCI Machine Learning Repository. https://doi.org/10.24432/C5BW33  
Licence: CC BY 4.0. See DATA_SOURCE.md.

## Author
Lakshay Kumar · Data Analytics Portfolio
