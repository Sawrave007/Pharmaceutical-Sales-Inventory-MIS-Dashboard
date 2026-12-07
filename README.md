# Pharma Sales MIS: Excel → SQL Server → Power BI

An end-to-end MIS reporting project on pharmaceutical sales in Bangladesh. Invoice-line data is cleaned in Excel, loaded into SQL Server, validated and analysed with T-SQL, and presented in a Power BI dashboard built on SQL reporting views.

> **About the data:** The dataset is synthetic. It models a Bangladeshi pharmaceutical distribution business in 2025, with 10 products, 5 territories, 13 sales representatives, 8 distributors, and batch and expiry dates. Deliberate data-quality issues (duplicates, missing values, inconsistent product names, invalid quantities and mixed date formats) were introduced to make cleaning and validation realistic. No real company data is used.

---

## Pipeline

```text
Raw CSV  (DataSets/pharma_data_raw.csv)
   ↓
Excel: cleaning + validation  (DataSets/pharma_data_worksheet.csv)
   ↓
Clean CSV  (DataSets/pharma_data_clean.csv)
   ↓
SQL Server: staging schema  (all VARCHAR, BULK INSERT)
   ↓
SQL Server: pharma schema  (typed table, primary key + business-rule constraints)
   ↓
T-SQL validation and analysis
   ↓
SQL reporting view
   ↓
Power BI dashboard
```

| Stage            | What was done |
| ---------------- | ------------- |
| **1. Excel**     | Cleaned the raw file: removed duplicates, filled or flagged missing values, standardised product names, removed invalid quantities and unified date formats. Added derived columns (`Net_quantity`, `net_sales`, near-expiry flag) and a `sales_calc` check column. Built PivotTables for exploration. |
| **2. Stage**     | Loaded the clean CSV into `staging.pharma_sales` with `BULK INSERT`. Every column is text so the file always loads. |
| **3. Transform** | Moved the data into `pharma.pharma_sales` with proper types (`DATE`, `INT`, `DECIMAL(18,2)`), trimmed and upper-cased product names, and dropped `sales_calc`. Constraints reject rows that break business rules. |
| **4. Validate**  | Read-only T-SQL checks for duplicates, name variants and business rules (see below). |
| **5. Analyse**   | KPIs, distributor ranking, ABC product analysis, monthly trend with month-over-month growth. |
| **6. Report**    | `pharma.vw_sales_clean` feeds a three-page Power BI report. |

**Why a staging schema when the CSV is already clean?** Excel cleaning is manual, so SQL Server doesn't trust it. Staging accepts anything, the typed load catches anything that doesn't convert, and the constraints block anything that breaks a rule.

---

## Repository structure

```text
DataSets/
  pharma_data_raw.csv           original synthetic data (with planted issues)
  pharma_data_worksheet.csv     Excel working sheet with check columns
  pharma_data_clean.csv         cleaned file loaded into SQL Server (1,995 rows)
  pharma_data_pivot_tables.csv  Excel PivotTable output
Sql_scripts/
  Staging_schema/DDL.sql        1. create staging table
  Staging_schema/BulkInsert.sql 2. load clean CSV (edit the file path)
  Pharma_final_schema/DDL.sql   3. create typed table with constraints
  Pharma_final_schema/insertion.sql 4. staging → pharma, with row-count check
  Data_analysis/data_validation.sql 5. validation checks (read-only)
  Data_analysis/Basic_analysis.sql  6. distributor KPIs, ABC analysis
  Data_analysis/sales_analysis.sql  7. monthly trend, MoM %, running total
  Power_BI_views/views.sql      8. reporting view for Power BI
Power_BI/
  dashboard screenshots
```

Run the SQL scripts in the numbered order above.

---

## Dataset

`pharma.pharma_sales` holds **one row per invoice line**. `Invoice_ID` is unique, so it is the primary key.

* **Period:** January – December 2025
* **5 territories:** Dhaka, Chattogram, Rajshahi, Khulna, Sylhet
* **10 products** across tablets, capsules, sachets and injections
* **13 sales representatives**, each assigned to one territory
* **8 distributors**
* Batch, expiry, sales and return information

Two lines have no recorded sales rep or distributor in the source. They are labelled `Unassigned` rather than guessed.

The `Target` field is kept but **not used in reporting**. The synthetic targets total about BDT 170M against about BDT 3.9M of sales, so target-achievement figures would be meaningless.

**Scope of "inventory":** the data has no stock-on-hand levels. Inventory analysis covers **batch shelf life at the time of sale, near-expiry sales, and returns**.

---

## Data quality and validation

`data_validation.sql` is read-only: every issue query should return no rows. Fixes happen in the load step, not in the validation script.

| Check | Rule |
| --- | --- |
| Volume and coverage | Row counts, date range, distinct products, territories, reps, distributors |
| Missing values | Unassigned reps and distributors, missing targets |
| Duplicates | Repeated `Invoice_ID`; the same line entered under different IDs |
| Name consistency | Product names that differ only by spacing; one category per product |
| Quantities | Quantity and price must be positive; returns between 0 and quantity |
| Arithmetic | `Sales_Amount = Quantity × Unit_Price`; `net_sales = Net_quantity × Unit_Price` |
| Expiry | No sale after expiry; one expiry date per batch |
| Ownership | Each sales rep belongs to one territory |

The table also has a primary key and CHECK constraints, so the most important rules are enforced, not only reported.

---

## SQL analysis

* **Distributor KPIs:** rank, invoice lines, units, gross and net sales, returned value, return rate
* **ABC analysis:** products classed A/B/C by cumulative share of net sales
* **Monthly trend:** gross and net sales, month-over-month growth %, cumulative net sales
* **Reporting view `vw_sales_clean`:** adds month start, return value, days of shelf life left at sale, and shelf-life buckets (< 90, 90–179, 180–364, 365+ days)

Techniques: CTEs, window functions (`RANK`, `LAG`, running `SUM`), `CASE`, `NULLIF`, views, constraints.

---

## Dashboard

**Sales overview**

![Sales overview](Power_BI/sales_overview.png)

**Sales breakdown by territory, category and sales rep**

![Sales breakdown](Power_BI/sales_breakdown.png)

**Inventory and returns (near-expiry filter applied)**

![Inventory and returns](Power_BI/inventory_returns.png)

---

## Key findings

* **Dhaka drives the business.** It generated **41.1%** of net sales (BDT 1.62M of 3.94M), about twice Chattogram (20.8%).
* **Sales are concentrated in a few products.** ORS (29.1%) and Insulin (19.4%) make up almost half of net sales, and four products reach 70%. Napa 500mg sells the most units (about 189K) but contributes only 7.2% of value because of its low price.
* **No strong seasonality.** Monthly net sales stay between about BDT 250K and 393K. The peak is March and the lowest months are November and April.
* **Returns are low.** Returned value was about BDT 8.9K, roughly 0.2% of gross sales.
* **Near-expiry sales need watching.** 64 invoice lines (about 24K units, BDT 187K) were sold with less than 90 days of shelf life left, across six products.

---

## Tools

**Excel** · **SQL Server / T-SQL** · **Power BI**

* Excel PivotTables and data-cleaning functions
* SQL Server: `BULK INSERT`, staging and typed schemas, constraints, views
* T-SQL: CTEs, window functions
* Power BI and DAX

---

## Project scope

The project shows a practical MIS reporting workflow:

```text
Clean → Validate → Calculate reliable metrics → Analyse → Build reporting views → Present in Power BI
```

The aim is not complex machine learning or software engineering. It is to show how business data can be **cleaned, validated, analysed and turned into useful management information**.

---

## Author

**Sawrave Ahmed**

[GitHub](https://github.com/Sawrave007) · [LinkedIn](https://www.linkedin.com/in/sawrave-ahmed007)
