# Analysis guide and interpretation notes

Run analysis_queries.sql after importing the full UCI source file. This page explains the purpose of each result; it does not invent business conclusions before the full dataset has been queried.

## KPI interpretation
- Revenue is gross line value calculated from quantity multiplied by unit price.
- Orders are distinct non-cancellation invoice numbers.
- Identified customers are distinct non-null CustomerID values. Anonymous transactions still contribute to revenue and order counts.
- Units sold sum positive quantities on valid sales lines.

## Recommended recruiter walkthrough
1. Explain why raw data preserves cancellations and unusual rows.
2. Show the v_valid_sales view and its inclusion rules.
3. Run the executive KPI query.
4. Compare monthly revenue and month-over-month change.
5. Explore country and product rankings.
6. Explain customer lifetime revenue and repeat-customer segmentation.
7. Finish with data-quality checks and the revenue-versus-profit limitation.

## Sample preview snapshot
The web preview is calculated from the first 1,000 source rows only:
- 1,000 raw rows
- 989 valid positive sales lines
- 10 cancellation lines
- 61 distinct non-cancellation invoices
- 46 identified customers
- 12,869 units on valid sales lines
- £24,705.38 gross line revenue

These are sample-preview values, not full-dataset results. Do not quote them as the overall performance of the retailer.
