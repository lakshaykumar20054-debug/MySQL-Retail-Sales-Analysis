# Dataset source, attribution, and limitations

- Original publisher: UCI Machine Learning Repository.
- Dataset: Online Retail, dataset ID 352.
- Official page: https://archive.ics.uci.edu/dataset/352/online+retail
- DOI: https://doi.org/10.24432/C5BW33
- Licence: CC BY 4.0. Retain attribution and the licence link when redistributing.
- Coverage: 541,909 transaction line items dated 2010-12-01 through 2011-12-09 for a UK-based non-store online retailer.

## Files in this repository
- data/online_retail_sample_1000.csv contains the first 1,000 source rows plus the header. It is a genuine-source convenience sample, not a random or representative sample.
- data/online_retail_mysql.csv is the full prepared source export for complete MySQL analysis.
- prepare_mysql_data.py can regenerate both CSV files from the official workbook.

No synthetic transactions are added. Raw cancellation invoices, negative quantities, missing customer identifiers, and other source characteristics are retained for data-quality review. Sales KPI queries apply documented exclusions through a separate view.

## Privacy and interpretation
CustomerID is used only as a source identifier for aggregate analysis. Do not attempt to identify individuals. The source contains no cost-of-goods-sold or operating-expense data, so revenue must not be described as profit or margin.

## Citation
Chen, D. (2015). Online Retail [Dataset]. UCI Machine Learning Repository. https://doi.org/10.24432/C5BW33
