/* =====================================================================
   Data_analysis/data_validation.sql
   ---------------------------------------------------------------------
   Read-only checks on pharma.pharma_sales before analysis and Power BI.
   Every "issue" query should return 0 rows (or 0) on a clean load.
   This script never changes data; fixes belong in the load step.
   ===================================================================== */

-- =====================================================================
-- 1. VOLUME & COVERAGE
-- =====================================================================
SELECT
    COUNT(*)                     AS invoice_lines,
    COUNT(DISTINCT Invoice_ID)   AS distinct_invoice_ids,
    MIN([Date])                  AS first_sale_date,
    MAX([Date])                  AS last_sale_date,
    COUNT(DISTINCT Product)      AS products,
    COUNT(DISTINCT Territory)    AS territories,
    COUNT(DISTINCT Sales_Rep)    AS sales_reps,     -- includes 'Unassigned'
    COUNT(DISTINCT Distributor)  AS distributors    -- includes 'Unassigned'
FROM pharma.pharma_sales;

-- =====================================================================
-- 2. MISSING / UNASSIGNED VALUES
-- =====================================================================
SELECT
    SUM(CASE WHEN Sales_Rep   = 'Unassigned' THEN 1 ELSE 0 END) AS unassigned_rep,
    SUM(CASE WHEN Distributor = 'Unassigned' THEN 1 ELSE 0 END) AS unassigned_distributor,
    SUM(CASE WHEN Target IS NULL             THEN 1 ELSE 0 END) AS null_target
FROM pharma.pharma_sales;

-- =====================================================================
-- 3. DUPLICATES
-- =====================================================================
-- 3a. Duplicate invoice IDs (also blocked by the primary key)
SELECT Invoice_ID, COUNT(*) AS cnt
FROM pharma.pharma_sales
GROUP BY Invoice_ID
HAVING COUNT(*) > 1;

-- 3b. Same line entered twice under different IDs
SELECT [Date], Product, Territory, Sales_Rep, Distributor, Quantity, COUNT(*) AS cnt
FROM pharma.pharma_sales
GROUP BY [Date], Product, Territory, Sales_Rep, Distributor, Quantity
HAVING COUNT(*) > 1;

-- =====================================================================
-- 4. PRODUCT-NAME CONSISTENCY
-- =====================================================================
-- Names that differ only by spacing (e.g. 'NAPA 500MG' vs 'NAPA500MG')
SELECT REPLACE(Product, ' ', '') AS name_key,
       COUNT(DISTINCT Product)   AS spellings
FROM pharma.pharma_sales
GROUP BY REPLACE(Product, ' ', '')
HAVING COUNT(DISTINCT Product) > 1;

-- One product should have one category
SELECT Product, COUNT(DISTINCT Product_category) AS categories
FROM pharma.pharma_sales
GROUP BY Product
HAVING COUNT(DISTINCT Product_category) > 1;

-- =====================================================================
-- 5. BUSINESS RULES
-- =====================================================================
-- 5a. Invalid quantities or prices
SELECT * FROM pharma.pharma_sales
WHERE Quantity <= 0 OR Unit_Price <= 0 OR Return_Quantity < 0;

-- 5b. More returned than sold
SELECT * FROM pharma.pharma_sales
WHERE Return_Quantity > Quantity;

-- 5c. Sales amount must equal quantity x unit price
SELECT Invoice_ID, Quantity, Unit_Price, Sales_Amount
FROM pharma.pharma_sales
WHERE ABS(Sales_Amount - Quantity * Unit_Price) > 0.01;

-- 5d. Net figures must equal sold minus returned
SELECT Invoice_ID, Quantity, Return_Quantity, Net_quantity, net_sales
FROM pharma.pharma_sales
WHERE Net_quantity <> Quantity - Return_Quantity
   OR ABS(net_sales - Net_quantity * Unit_Price) > 0.01;

-- 5e. Sold after expiry
SELECT Invoice_ID, [Date], Expiry_Date
FROM pharma.pharma_sales
WHERE Expiry_Date < [Date];

-- 5f. Each batch should have exactly one expiry date
SELECT Batch, COUNT(DISTINCT Expiry_Date) AS expiry_dates
FROM pharma.pharma_sales
GROUP BY Batch
HAVING COUNT(DISTINCT Expiry_Date) > 1;

-- 5g. Each sales rep should belong to one territory
SELECT Sales_Rep, COUNT(DISTINCT Territory) AS territories
FROM pharma.pharma_sales
WHERE Sales_Rep <> 'Unassigned'
GROUP BY Sales_Rep
HAVING COUNT(DISTINCT Territory) > 1;
