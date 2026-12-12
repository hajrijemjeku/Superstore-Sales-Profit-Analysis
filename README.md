# Superstore-Sales-Profit-Analysis
End-to-end BI portfolio project: Transforming raw retail sales data into a Star Schema using SQL and building a Power BI profit-analysis dashboard.


## 🎯 Key Takeaways
*A short summary of what the analysis found. The numbers and details are in the Key Findings sections below.*

* **Overall:** the business sold $2.30M and earned $286.8K (12.49% margin). Technology is the largest category in sales and profit. Furniture sells almost as much as Office Supplies but earns by far the least ($18,871 on $741,999). Central sells more than South ($501K vs. $392K) but earns less profit ($39.7K vs. $47.2K).
* **Discounts are the main driver of lost profit.** Sales with no discount or up to 20% discount make a profit. Sales above 20% discount (Medium and High tiers) lose money:

| Discount tier | Order lines | Total Profit |
|---|---|---|
| No Discount (0%) | 4,798 | +$320,988 |
| Low (1%-20%) | 3,803 | +$100,785 |
| Medium (21%-40%) | 460 | -$35,817 |
| High (41%+) | 933 | -$99,139 |

* **The pattern repeats** in every year from 2014 to 2017, in every region, and month by month (the Medium tier is positive in only one of the 48 months, by $20.30).
* **A category or region ends up with a low profit when what it earns up to 20% discount barely covers its losses above 20%:**

| | Earned up to 20% discount | Lost above 20% discount | Total Profit |
|---|---|---|---|
| Furniture | +$72.8K | -$53.8K | $18.9K |
| Central | +$92.1K | -$52.4K | $39.7K |

  Office Supplies loses $47,140 in the High tier, but it earns enough without discount to stay at $122,490.
* **Central** has the highest average discount (24.04% vs. 14.73% in South) and the largest High-tier loss of all regions. Within Central, Texas and Illinois account for almost all the losses (about -$37K and -$20K), with average discounts of 37% and 39%. The other 11 Central states sell almost without discount and all make a profit.
* **Furniture's** weak profit comes from its Medium and High tiers (-$29K and -$24.8K). Tables (-$32K) and Bookcases (-$12K) have the largest losses.
* **Supplies is an exception:** its total profit is negative without any Medium or High sales. One product, the Martin Yale Chadless Opener, loses more than the whole sub-category, mostly in Pennsylvania.
* **Limits:** these are patterns in the data, not proof of cause. The data has no cost information, and it does not show that discounts bring more sales.

---

## 📸 Dashboard Preview

**Page 1: Overview**
![Overview page](images/overview_page.png)

**Page 2: Loss Analysis**
![Loss Analysis page](images/loss_analysis_page.png)

The Power BI file is [`powerbi/superstore_analysis.pbix`](powerbi/superstore_analysis.pbix), and a PDF version of the report is [`powerbi/superstore_analysis.pdf`](powerbi/superstore_analysis.pdf).

---

## 📌 Business Problem
Despite healthy overall top-line revenue, leadership noticed stagnant profit margins across the retail business. As a BI Analyst, my objective is to analyze historical order data (9,994 order line items) to answer three core questions:
1. Which product categories generate the highest revenue vs. which ones are losing money?
2. At what threshold do promotional discounts begin eroding profit margins?
3. Which regions and states experience the highest profit leakage?

---

## 🛠️ Tech Stack & Architecture
* **Database & ETL:** Microsoft SQL Server (SSMS)
* **Data Modeling:** Kimball Dimensional Modeling (Star Schema)
* **BI & Visualization:** Power BI Desktop & DAX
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

## 📊 Phase 2: Power BI Data Modeling & Dashboard (Completed)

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
* KPI cards: Loss-Making Profit, Loss-Making Sales, Loss Rate Orders %, Loss Making Shipped Orders, Avg Discount %
* Column + line chart: Total Profit and Profit Margin % by Discount Tier
* Bar chart: Loss-Making Profit by Region, with drill-down to State
* Matrix: Total Profit by Year (drill-down to Year-Month) and Discount Tier, showing whether the same pattern repeats in every year and month
* Product table: every product with a loss, sorted by Loss-Making Profit (Total Sales, Total Profit, Loss-Making Profit, Avg Discount %)
* Clicking a discount tier or a region filters the product table, so the products behind each bar are visible.

---

## 🔎 Key Findings: Overview
The Overview page describes *what* is happening. The reasons behind the losses are analyzed in the Loss Analysis section below.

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

## 🔎 Key Findings: Loss Analysis
This section answers the questions raised by the Overview.

### Why does Central earn less profit than South even though it sells more?

| | Central | South |
|---|---|---|
| Total Sales | $501,239 | $391,721 |
| Total Profit | $39,706 | $47,169 |
| Avg Discount % | 24.04% | 14.73% |
| Loss-Making Profit | -$56,315 | -$27,085 |
| Loss Rate Orders % | 42% | 23.5% |
| Loss-Making Shipped Orders | 494 | 193 |

**Loss-Making Profit by discount tier and region (all categories)**

| Region | Medium (21%-40%) | High (41%+) |
|---|---|---|
| Central | -$12K | -$41K |
| East | -$20K | -$24K |
| South | -$6K | -$18K |
| West | no sales | -$16K |

* **Central has the largest loss in the High tier of all four regions,** and in the Medium tier its loss is twice that of South. East has the largest loss in the Medium tier.
* **Central loses more than twice as much as South in the Medium and High tiers,** and 42% of its orders contain a loss-making line, against 23.5% in South.
* Central has a much higher average discount (24.04% vs. 14.73%).
* **Within Central, Texas and Illinois are the only states with loss-making lines.** Their Loss-Making Profit is about -$37K and -$20K, and their Total Profit is -$25,729 and -$12,608. Their average discounts are 37.0% and 39.0%. The other 11 states sell almost without discount (Michigan 0.71%, all others 0%) and all make a profit.
* The products with the largest losses in Central are mostly binding machines (6 of the top 9 by product name). The GBC DocuBind P400 has a loss-making profit of -$5,553 and the Fellowes PB500 -$3,432, both with an average discount of 53.33%.

### Why does Furniture earn such a small profit on high sales?
With the Furniture category selected on the Loss Analysis page:

| Discount tier | Total Profit |
|---|---|
| No Discount (0%) | $58K |
| Low (1%-20%) | $14.8K |
| Medium (21%-40%) | -$29K |
| High (41%+) | -$24.8K |

* **The profit margin falls as the discount grows:** 5.1% in the Low tier, -18.3% in the Medium tier and -69.7% in the High tier.
* **The tiers up to 20% discount earn about $72.8K, and the tiers above 20% lose about $53.8K.** This leaves the $18,871 of total profit that Furniture shows on the Overview.
* **The pattern repeats every year:** in the Year x Discount Tier matrix with the Furniture slicer, the Medium and High tiers are negative in each year, and the No Discount and Low tiers are positive.

**By sub-category** (Loss-Making Profit):

| Sub-category | Loss-Making Profit | Where it comes from |
|---|---|---|
| Tables | -$32K | High tier: -$10.7K |
| Bookcases | -$12K | High tier: -$8.1K, Medium tier: -$3K |
| Chairs | -$9.9K | Medium tier: -$6.7K |
| Furnishings | -$6.5K | High tier: -$6K |

* Chairs lose money in the Medium tier even though the highest average discount of a Chairs product is 27.5%, so discounts between 21% and 40% already lead to losses.
* Bookcases include a product sold with an average discount of 70%.
* Furnishings were sold in the No Discount, Low and High tiers (none in the Medium tier). The No Discount and Low tiers are positive, and the High tier is negative. The High tier appears only in Central (up to 60% discount), where Furnishings lose -$5.9K. In each other region the loss is less than -$360.

**By region** (Furniture, Loss-Making Profit):

| Region | Loss-Making Profit | Medium tier | High tier |
|---|---|---|---|
| Central | -$19.6K | -$9.2K | -$10.2K |
| East | -$18.8K | -$13.7K | -$4.2K |
| West | -$12.7K | no sales | -$8.2K |
| South | -$9.5K | -$6.3K | -$2.1K |

* In Central, Furniture has $85.3K of loss-making sales. Furniture sold in the High tier has a profit margin of -77.7%, and many of the products with the largest losses were sold with discounts of up to 60%.
* **Illinois and Texas are the two states with the highest Furniture loss-making profit.**

### Why do Tables, Bookcases and Supplies have a negative total profit?
* **Tables and Bookcases:** their losses in the Medium and High tiers are larger than what they earn at lower discounts (see the Furniture section above).
* **Supplies (Office Supplies) is a different case.** It has no sales in the Medium or High tiers, but its Low tier is negative in every year, and the loss grows each year.
* **One product explains the loss of Supplies.** Supplies has a Total Profit of -$1,189 (Loss-Making Profit -$3,015) on $46.6K in sales, with an average discount of 7.68%. The Martin Yale Chadless Opener Electric Letter Opener alone has a Total Profit of -$1,299 (Loss-Making Profit -$1,499), which is larger than the loss of the whole sub-category.
* **The loss is concentrated in Pennsylvania.** There the same product sold $6,710 with a Total Profit of -$1,459 (Loss-Making Profit -$1,472) and an average discount of 20%, the top of the Low tier. Its average discount across all states is 10%.
* By region, the largest Supplies loss is in East (-$1,562). Pennsylvania (-$1,473) is the state with the highest Supplies loss-making profit in the whole dataset, so this one product accounts for nearly all of it.
* **Office Supplies as a whole:** the region with the highest loss-making profit is Central (-$33.5K), then East (-$9.8K). The category also loses -$47,140 in the High tier but stays positive overall ($122,490), because its sales without discount earn enough to cover it.

### Why does Furniture fall in the ranking after 2015?

**Total Sales by category and year**

| Year | Furniture | Office Supplies | Technology |
|---|---|---|---|
| 2014 | $157,192 | $151,776 | $175,278 |
| 2015 | $170,518 | $137,233 | $162,780 |
| 2016 | $198,901 | $183,939 | $226,364 |
| 2017 | $215,387 | $246,097 | $271,730 |

* **Furniture's sales did not fall: they grew every year.** Only its rank changed.
* Furniture was first in 2015 because Office Supplies and Technology both had lower sales that year, not because of a jump in Furniture's own sales.
* In 2016 and 2017 the other two categories grew faster. From 2016 to 2017, Furniture grew by $16.5K, Office Supplies by $62.2K and Technology by $45.4K, which moved Office Supplies ahead of Furniture.

---

## 🧠 Analytical Notes
* **Orders vs. lines:** the fact table has 9,994 rows (order lines), but `Total Orders` counts distinct `order_id`, which gives 5,009.
* **Order date vs. ship date:** `Orders by Ship Date` uses the inactive `ship_date` relationship, so an order placed in December and shipped in January falls in different years in the two measures.
* **What a "loss-making order" means:** an order is counted when at least one of its lines has negative profit. This keeps the focus on profit leakage. The alternative, orders with a negative total, nets losses against gains inside the order and hides leakage.

---

## 📂 Repository Structure
```text
├── data/
│   └── raw/                   # Raw Kaggle Superstore CSV dataset
├── sql/
│   └── 01_build_star_schema.sql  # DDL & ETL script for Star Schema creation
├── powerbi/
│   ├── superstore_analysis.pbix  # Power BI report (Overview + Loss Analysis)
│   └── superstore_analysis.pdf   # PDF version of the report
├── images/
│   ├── overview_page.png      # Screenshot of the Overview page
│   └── loss_analysis_page.png # Screenshot of the Loss Analysis page
├── LICENSE                    # MIT License
└── README.md
```