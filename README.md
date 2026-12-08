# Superstore-Sales-Profit-Analysis
End-to-end BI portfolio project: Transforming raw retail sales data into a Star Schema using SQL and building a Power BI profit-analysis dashboard.


## 📌 Business Problem
Despite healthy overall top-line revenue, leadership noticed stagnant profit margins across the retail business. As a BI Analyst, my objective is to analyze historical order data (9,994 order line items) to answer three core questions:
1. Which product categories generate the highest revenue vs. which ones are losing money?
2. At what threshold do promotional discounts begin eroding profit margins?
3. Which regions, states, and cities experience the highest profit leakage?

---

## 🛠️ Tech Stack & Architecture
* **Database & ETL:** Microsoft SQL Server (SSMS)
* **Data Modeling:** Kimball Dimensional Modeling (Star Schema)
* **BI & Visualization:** Power BI Desktop & DAX *(In Progress)*
* **Version Control:** Git & GitHub

---

## 🗄️ Phase 1: SQL Data Cleaning & Star Schema Modeling (Completed)
Instead of connecting a flat CSV directly to Power BI, I engineered a relational **Star Schema** in SQL Server to ensure data integrity, eliminate redundancy, and optimize analytical query performance.

### ETL & Data Quality Steps (`sql/01_build_star_schema.sql`)
* **Staging Layer (`stg_superstore`):** Imported the raw Kaggle Superstore dataset (9,994 rows) into a staging table before transforming it into production tables.
* **Primary Key Deduplication (`dim_products`):** Resolved duplicate `Product ID` entries that contained conflicting product descriptions using `group by` and `max()` aggregation so every dimension record has a strictly unique Primary Key.
* **Auto-Incrementing Location ID (dim_locations):** Created a unique location_key ID using IDENTITY(1,1) to normalize 5 repetitive address columns (Country, Region, State, City, Postal Code) out of the fact table.
* **Null & Data Type Handling:** Handled missing `Postal Code` records using `ISNULL(..., '00000')` and cast monetary fields (`Sales`, `Discount`, `Profit`) to exact `DECIMAL(18, 4)` types to prevent floating-point rounding errors.
* **Referential Integrity (fact_orders):** Populated the central fact table using a LEFT JOIN to map each order to its location_key without risking silent row drops, and verified a 100% row-count match (9,994 staging rows = 9,994 fact rows).

### Schema Structure
* **`fact_orders` (Fact Table):** `row_id` (PK), `order_id`, `order_date`, `ship_date`, `ship_mode`, `customer_id` (FK), `product_id` (FK), `location_key` (FK), `sales`, `quantity`, `discount`, `profit`
* **`dim_customers` (Dimension):** `customer_id` (PK), `customer_name`, `segment`
* **`dim_products` (Dimension):** `product_id` (PK), `product_name`, `category`, `sub_category`
* **`dim_locations` (Dimension):** `location_key` (PK), `country`, `region`, `state`, `city`, `postal_code`

---

## 📊 Phase 2: Power BI Data Modeling & Dashboard *(In Progress)*

### Data Model & Time Intelligence (`powerbi/superstore_analysis.pbix`)
* **SQL Server Integration:** Connected Power BI Desktop to the `superstore` database in Import mode, loading only the 4 clean Star Schema tables (`fact_orders`, `dim_customers`, `dim_products`, `dim_locations`) with verified 1-to-Many single-direction relationships.
* **Custom DAX Calendar Table:** Engineered a dedicated `Calendar` table bounded dynamically between `MIN(fact_orders[order_date])` and `MAX(fact_orders[ship_date])`, enriched with `Year`, `Quarter`, `MonthName`, `MonthNumber`, `Year-Month`, `YearMonth` (chronological sort key), `DayName`, `DayNumber`, and `WeekdayNumber`, and marked as the official Date Table.
* **Role-Playing Date Relationships:** Configured an **active** relationship on `order_date` for primary sales analysis alongside an **inactive** relationship on `ship_date` to support shipping-time calculations via `USERELATIONSHIP()`.
* **Discount Tier (calculated column in fact_orders):** Groups each order line into No Discount (0%), Low (1%-20%), Medium (21%-40%) and High (41%+), so discount impact can be analyzed in the same way on every page.

### Key Measures

| Measure | What it does |
|---|---|
| Total Sales / Total Profit | Sum of `sales` and `profit` |
| Profit Margin % | Total Profit divided by Total Sales |
| Avg Discount % | Average discount across order lines |
| Total Orders | Distinct count of `order_id` (5,009), not the 9,994 line items |
| Orders by Ship Date | Same count, but filtered through the inactive `ship_date` relationship |
| Loss-Making Profit / Sales | Profit and sales of only those order lines where `profit < 0` |
| Orders with Loss-Making Lines | Orders that contain at least one line with `profit < 0` |
| Loss Rate Orders % / Sales % / Profit % | Loss-making share of orders, sales and profit |

### Dashboard Pages
**Page 1: Overview** answers *what is happening*.
* Slicers: Year, Region, Segment
* KPI cards: Total Sales, Total Profit, Profit Margin %, Total Orders
* Pie chart: share of Total Profit by Region (tooltip shows Total Sales and Profit by Margin %)
* Clustered bar: Total Sales and Total Profit by Category, with drill-down to Sub-Category
* Column + line chart: Total Sales and Profit Margin % by Year-Month
* Ribbon chart: Total Sales by Category across years (shows the rank of each category)

**Page 2: Loss Analysis** answers *why profit is lost*.
* Slicers: Year, Category, Sub-Category
* KPI cards: Loss-Making Profit, Loss-Making Sales, Loss Rate Orders %, Loss Making Shipped Orders
* Column + line chart: Total Profit and Profit Margin % by Discount Tier
* Bar chart: Loss-Making Profit by Region, with drill-down to State
* Clustered bar: Total Sales and Total Profit by Category, with drill-down to Sub-Category
* Product table: every product with a loss, sorted by Loss-Making Profit (Total Sales, Total Profit, Loss-Making Profit, Avg Discount %)
* Clicking a discount tier or a region filters the product table, so the products behind each bar are visible.

---

## 🔎 Key Findings: Overview
The Overview page describes *what* is happening. The reasons behind the losses are analyzed on the Loss Analysis page *(findings to be added)*.

### Headline numbers (2014-2017, no filters)

| Metric | Value |
|---|---|
| Total Sales | $2,297,200.86 |
| Total Profit | $286,817.02 |
| Profit Margin | 12.49% |
| Total Orders | 5,009 |

The Year, Region and Segment slicers show how the margin changes over time, across regions and across customer segments.

### Profit by region (pie chart)

| Region | Total Sales | Total Profit | Share of Total Profit |
|---|---|---|---|
| West | $725,457 | $108,418 | 37.8% |
| East | $678,781 | $91,522 | 32.0% |
| South | $391,721 | $47,169 | 16.5% |
| Central | $501,239 | $39,706 | 14.0% |

* West is the largest region in both sales and profit.
* **Central has higher sales than South ($501,239 vs. $391,721) but lower profit ($39,706 vs. $47,169).** It brings the smallest share of profit (14%) of all four regions.

### Sales and profit by category (clustered bar chart with drill-down)

| Category | Total Sales | Total Profit |
|---|---|---|
| Technology | $836,154 | $145,454 |
| Furniture | $741,999 | $18,871 |
| Office Supplies | $719,047 | $122,490 |

* Technology has the highest sales and the highest profit, and none of its sub-categories has a negative profit.
* **Furniture is second in sales, but its profit is the smallest of the three categories** ($18,871 on $741,999 in sales). Its profit margin stayed between 1.6% and 3.5% every year (2014: 3.5%, 2015: 1.77%, 2016: 3.5%, 2017: 1.6%), while Technology's was between 12.3% and 20.6% (2014: 12.3%, 2015: 20.6%, 2016: 17.6%, 2017: 18.6%).
* With the drill-down to sub-categories, **Tables and Bookcases (Furniture) and Supplies (Office Supplies) have a negative total profit.**

### Category ranking over the years (ribbon chart)

| Year | 1st in sales | 2nd | 3rd |
|---|---|---|---|
| 2014 | Technology | Furniture | Office Supplies |
| 2015 | Furniture | Technology | Office Supplies |
| 2016 | Technology | Furniture | Office Supplies |
| 2017 | Technology | Office Supplies | Furniture |

* Technology is first in 2014, 2016 and 2017.
* Furniture is first in 2015, but is last in 2017.
* Office Supplies is last until 2016 and rises to second place in 2017.
* The ribbon chart shows the **rank** of each category, not the amount of sales, so a lower rank does not by itself mean that sales fell.

### Monthly sales and margin (column + line chart)

* **September, November and December are the three highest-sales months in every year.** January and February are the weakest months in 2014, 2015 and 2016. In 2017, February is the lowest month (20K), but January reached 44K.
* The best month of each year was 82K (September 2014), 76K (November 2015), 97K (December 2016) and 118K (November 2017).
* **The profit margin changes a lot from month to month,** from -18.05% in January 2015 to 27.2% in October 2016.
* **A month with high sales is not automatically a high-profit month.** November 2017 has the highest sales of all months but earned less profit than October 2016, which sold about half as much.

| Month | Total Sales | Total Profit | Profit Margin % | Avg Discount % |
|---|---|---|---|---|
| January 2015 | 18K | -$3,281 | -18.05% | 17.8% |
| October 2016 | 60K | $16.2K | 27.2% | 14.7% |
| March 2017 | 58.9K | $14.7K | 25% | 13% |
| November 2017 | 118.5K | $9.7K | 8.2% | 16% |

January 2015 had only 18K in sales, so a small number of loss-making lines was enough to push the margin below zero.

**Neither the average discount nor the number of orders explains the monthly margin.** The average discount of a month stays between 9.64% and 19.4%, and sorting all months by it shows no clear link with the margin. Months with almost the same discount and number of orders have very different margins:
* February 2014 and January 2015 had 28 and 29 orders and an average discount of 17.6% and 17.8%, but margins of 19% and -18.05%.
* April 2014 and July 2014 had 66 and 65 orders, with margins of 12.3% and -2.5%.

**Looking at the products of January 2015 (the month with the lowest margin) shows a clearer pattern.** The products with a negative margin were all sold with an average discount of 30% or more, except one (20% discount, margin -11%). The products with a positive margin were sold with 0% or 20% discount, except one (40% discount, margin 10%). This comes from one month only.

**Total Profit by discount tier in four months**

| Month | No Discount (0%) | Low (1%-20%) | Medium (21%-40%) | High (41%+) | Total Profit |
|---|---|---|---|---|---|
| February 2014 | $836.88 | $99.98 | no sales | -$74.56 | $862.30 |
| January 2015 | $801.92 | $388.33 | -$2,963.11 | -$1,508.14 | -$3,281.00 |
| October 2016 | $16,189.46 | $2,579.86 | -$500.24 | -$2,025.94 | $16,243.14 |
| March 2017 | $14,827.93 | $1,485.42 | -$644.15 | -$917.32 | $14,751.88 |

* **In all four months the pattern is the same:** the tiers above 20% discount (Medium and High) lost money, and the tiers up to 20% earned money.
* **January 2015 had the weakest profit from sales without discount ($802) and the largest losses in the Medium tier (-$2,963).** October 2016 and March 2017 also lost money above 20% discount, but their sales without discount earned $16,189 and $14,828, which was enough to leave margins of 27.2% and 25%.
* **The same pattern holds in every year from 2014 to 2017:** the Medium and High tiers have a negative profit, and the No Discount and Low tiers have a positive profit.
* **It also holds month by month (all 48 months):** the High tier is negative in every month, and the Low and No Discount tiers are positive in every month. The Medium tier is negative in every month except one, where it is slightly positive (+$20.30).

### Questions raised by the Overview
These questions are investigated on the Loss Analysis page:
1. Why does Central earn less profit than South even though it sells more?
2. Why does Furniture earn such a small profit on high sales?
3. Why do Tables, Bookcases and Supplies have negative profit?
4. Why does Furniture fall in the ranking after 2015?

---

## 🧠 Analytical Notes
* **Orders vs. lines:** the fact table has 9,994 rows (order lines), but `Total Orders` counts distinct `order_id`, which gives 5,009.
* **Order date vs. ship date:** `Orders by Ship Date` uses the inactive `ship_date` relationship, so an order placed in December and shipped in January falls in different years in the two measures.
* **What a "loss-making order" means:** an order is counted when at least one of its lines has negative profit. This keeps the focus on profit leakage. The alternative, orders with a negative total, nets losses against gains inside the order and hides leakage.

## 🚀 Next Steps
* [ ] Add the Loss Analysis findings (discount tiers, regions and states, products)
* [ ] Add dashboard screenshots
* [ ] Add a PDF report with the dashboard, the analysis, and a description of each visual
* [ ] Add a Customers page (top customers by total profit)

---

## 📂 Repository Structure
```text
├── data/
│   └── raw/                   # Raw Kaggle Superstore CSV dataset
├── sql/
│   └── 01_build_star_schema.sql  # DDL & ETL script for Star Schema creation
├── powerbi/
│   └── superstore_analysis.pbix  # Power BI report (Overview + Loss Analysis)
├── images/                    # Dashboard screenshots (Upcoming)
├── LICENSE                    # MIT License
└── README.md
```