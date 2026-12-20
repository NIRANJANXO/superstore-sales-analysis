# Superstore Sales Analysis (SQL + Excel)

A business performance analysis of a public Superstore sales dataset (8,399 order lines, Jan 2009 – Dec 2012), done in SQLite and Excel.

**Business question:** Sales are large, but where is the business losing money, and why?

## Dataset
Public sample dataset: https://raw.githubusercontent.com/curran/data/gh-pages/superstoreSales/superstoreSales.csv
`superstore_clean.csv` is the same data with dates converted to ISO format (YYYY-MM-DD) and column names changed to use underscores.

## Tools
SQLite (DB Browser for SQLite) and Microsoft Excel. SQL techniques used: GROUP BY, CASE, CTEs, window functions (LAG, RANK), JOIN. Excel techniques used: pivot table, conditional formatting, XLOOKUP.

## Files
- `analysis.sql` – all 8 queries, commented
- `superstore.xlsx` – Excel workbook: order-size column, pivot table (profit by order size, matching the SQL result), red highlighting of loss-making orders, and an XLOOKUP of region margin
- `superstore_clean.csv` – cleaned data (import as table `orders`)

## Key findings
- **Overall:** about 14.9M in sales, 1.52M in profit, a 10.2% margin.
- **Small orders lose money.** Order lines under 500 in sales lost about 175K in total (65.7% of them were loss-making). Lines over 2,000 earned about 1.6M. Average discount was about 5% in every size band, so discount level does not explain the gap.
- **Furniture earns little.** 5.18M in sales but only 117K profit (2.3% margin). Tables lost about 99K and Bookcases about 34K. Technology earned 886K.
- **Discounts reduce profit per line.** Lines with a 1–5% discount averaged 212 profit; lines with a 6–10% discount averaged 136.
- **Growth:** sales fell 15.7% in 2010 and 3.2% in 2011, then rose 8.2% in 2012.
- **Weakest region:** Nunavut, with a 2.4% margin.

## Recommendation
Review pricing on small orders (for example a minimum order value or a shipping surcharge) and look separately at Tables and Bookcases, which lose money across all orders.

## Limitations
- Shipping cost is a larger share of small orders (3.2% of sales vs 0.2% for the largest), but this analysis does not prove it is the cause of the losses.
- The dataset is a public sample, and it has no handling or overhead costs.
- Results describe 2009–2012 only.

## How to run
1. Open DB Browser for SQLite and create a new database.
2. Import `superstore_clean.csv` as a table named `orders` (tick "Column names in first line").
3. Run the queries in `analysis.sql`.
