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

### Next Steps
* [ ] Create core profitability and discount DAX measures (`Total Sales`, `Total Profit`, `Profit Margin %`, `Avg Discount %`, `Avg Shipping Days`)
* [ ] Design the 2-page interactive executive dashboard (Overview & Discount/Regional Deep Dive)
* [ ] Document final business recommendations & attach dashboard screenshots


---

## 📂 Repository Structure
```text
├── data/
│   └── raw/                   # Raw Kaggle Superstore CSV dataset
├── sql/
│   └── 01_build_star_schema.sql  # DDL & ETL script for Star Schema creation
├── powerbi/                   # Power BI (.pbix) report file (Upcoming)
├── images/                    # Dashboard screenshots (Upcoming)
├── LICENSE                    # MIT License
└── README.md
```
