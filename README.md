# SQL Exploratory & Advanced Data Analysis — Auto Components Sales

## Overview
An end-to-end SQL analytics project built in **MySQL** on a company dataset dealing with auto components / bike sales. The dataset follows a **star schema** with one fact table (`fact_sales`) and two dimension tables (`dim_customers`, `dim_products`), covering **18,484 customers**, **295 products**, and **60,398 sales line items** across **27,659 distinct orders** (Dec 2010 – Jan 2014). Total revenue analyzed: **$29,356,250**.

## Objective
To explore the dataset from the ground up — database structure, dimensions, measures, and time range — before moving into advanced analysis (trends, cumulative metrics, YoY performance, part-to-whole, and segmentation) to answer key business questions around revenue drivers, customer behavior, and product performance.

## Approach
The project was structured into two phases, covering 9 categories of analysis in total:

**Phase 1 — Exploratory Analysis**
1. **Database & Schema Exploration** — Used `information_schema` to inventory tables and columns.
2. **Dimension vs. Measure Classification** — Separated categorical fields (country, category, product name) from quantitative fields (sales_amount, quantity), including edge cases like numeric IDs that behave as dimensions.
3. **Dimension Exploration** — Identified distinct countries, product categories, and subcategories.
4. **Date Range Analysis** — Used `MIN`/`MAX`/`TIMESTAMPDIFF` to find order date boundaries and customer age range.
5. **KPI / Measures Exploration** — Calculated core business metrics, consolidated into one report via `UNION ALL`.
6. **Magnitude Analysis** — Aggregated measures by dimension (revenue by category, customers by country/gender) via multi-table joins.
7. **Ranking Analysis** — Identified top/bottom performers using `ORDER BY ... LIMIT` and `ROW_NUMBER() OVER (...)` window functions.

**Phase 2 — Advanced Analysis**
8. **Change Over Time (Trend) Analysis** — Tracked sales, customers, and quantity by year/month.
9. **Cumulative Analysis** — Running totals and moving averages using window functions.
10. **Performance Analysis (YoY)** — Compared each product's yearly sales to its own average and prior year using `LAG()`.
11. **Part-to-Whole Analysis** — Measured each category's % contribution to total revenue.
12. **Data Segmentation** — Bucketed products by cost range and customers by spend/tenure (VIP/Regular/New).

## Key Findings

### Business KPIs
| Metric | Value |
|---|---|
| Total Sales | **$29,356,250** |
| Total Quantity Sold | **60,423 units** |
| Average Selling Price | **$486.04** |
| Total Orders | **27,659** |
| Total Products | 295 |
| Total Customers | 18,484 |

### Magnitude Analysis
- **Top customer market:** United States — 7,482 customers (2x the next-highest country, Australia at 3,591)
- **Customer gender split:** Near-even — 9,341 Male vs. 9,128 Female
- **Revenue concentration:** Bikes generated **$28.3M** (~96% of total revenue) despite making up only 33% of product SKUs (127 Components vs. 97 Bikes)
- **Highest avg. product cost:** Bikes ($949.44 avg.) vs. Accessories, the lowest ($13.17 avg.)
- **Sales volume leader:** United States — 20,481 units sold, more than Australia + Canada combined

### Ranking Analysis
- **Top revenue product:** Mountain-200 Black- 46 — $1,373,454 (top 5 spots all held by Mountain-200 variants)
- **Lowest revenue products:** Racing Socks- L ($2,430) and Racing Socks- M ($2,682)
- **Top revenue subcategory:** Road Bikes — $14,519,438 (~49% of total company revenue)
- **Top customers by revenue:** Kaitlyn Henderson & Nichole Nara, tied at $13,294 each
- **Lowest-engagement customers:** Multiple customers with only 1 lifetime order (e.g., Chloe Young, Wyatt Hill, Jordan King) — flagged as retention risks

### Change Over Time (Trend Analysis)
- Monthly revenue roughly **3x'd** from 2012 to late 2013 — from ~$500K/month to $1.6–1.8M/month
- 2014 has only 1 partial month of data in the dataset (period cutoff)

### Cumulative Analysis
- Revenue climbed to a **running total of $29.35M by 2014**
- Average price trended *down* over time (from ~$2,185 in 2011 to ~$1,435 cumulative avg by 2014), suggesting growth was driven by higher-volume, lower-priced items rather than premium products

### Performance Analysis (Year-over-Year)
- Top product (Mountain-200 Black-46) grew every year: **+$421,521 YoY in 2012**, **+$524,265 YoY in 2013** — more than doubling annually and running well above its historical average by 2013

### Part-to-Whole Analysis
- **Bikes = 96.46%** of total revenue ($28.3M of $29.36M)
- Accessories = 2.39%, Clothing = 1.16% — strong revenue concentration in a single category

### Data Segmentation
- **Product cost segments:** 110 products under $100, 101 in $100–500, 45 in $500–1000, 39 above $1000
- **Customer segments:** **79.8% "New"** (14,754 customers), 11.3% "Regular" (2,096), only **8.8% "VIP"** (1,634) — signals a large acquisition funnel but low conversion into long-term high-value customers

## Skills Demonstrated
`MySQL` · `JOIN`s (LEFT JOIN across fact/dimension tables) · `GROUP BY` / `ORDER BY` aggregation · Window functions (`ROW_NUMBER()`, `LAG()`, running totals, moving averages) · `CTEs` (Common Table Expressions) · Date functions (`TIMESTAMPDIFF`, `YEAR`, `MONTH`) · `information_schema` metadata queries · `UNION ALL` for report consolidation · `CASE WHEN` segmentation logic · Star schema data modeling (dimension vs. measure)

## Business Impact
This analysis surfaced several actionable insights: revenue is heavily concentrated in Bikes (96.46%) and Road Bikes specifically (49%), the U.S. is by far the largest market, sales nearly tripled through 2013 while average price declined, and a large majority of customers (79.8%) remain in a low-engagement "New" segment — pointing to a clear opportunity for targeted retention campaigns and diversification beyond the Bikes category.
