/* =====================================================================
   Pharma_final_schema/insertion.sql
   ---------------------------------------------------------------------
   staging.pharma_sales  ->  pharma.pharma_sales
   - converts text to proper types (dates are M/D/YYYY, style 101)
   - trims text and standardises product names to upper case
   - drops sales_calc (an Excel check column identical to Sales_Amount)
   ===================================================================== */

-- Step 1: anything that will not convert? (should return 0 rows)
SELECT Invoice_ID, [Date], Expiry_Date, Quantity, Unit_Price
FROM staging.pharma_sales
WHERE TRY_CONVERT(DATE, [Date], 101)       IS NULL
   OR TRY_CONVERT(DATE, Expiry_Date, 101)  IS NULL
   OR TRY_CONVERT(INT, Quantity)           IS NULL
   OR TRY_CONVERT(DECIMAL(18,2), Unit_Price) IS NULL;

-- Step 2: load
TRUNCATE TABLE pharma.pharma_sales;
GO

INSERT INTO pharma.pharma_sales
(
    Invoice_ID, [Date], Product, Product_category, Batch, Expiry_Date,
    Territory, Sales_Rep, Distributor, Quantity, Unit_Price, Sales_Amount,
    Target, Return_Quantity, Near_Expiry_Flag, Net_quantity, net_sales
)
SELECT
    LTRIM(RTRIM(Invoice_ID)),
    TRY_CONVERT(DATE, [Date], 101),
    UPPER(LTRIM(RTRIM(Product))),
    LTRIM(RTRIM(Product_category)),
    LTRIM(RTRIM(Batch)),
    TRY_CONVERT(DATE, Expiry_Date, 101),
    LTRIM(RTRIM(Territory)),
    COALESCE(NULLIF(LTRIM(RTRIM(Sales_Rep)), ''),   'Unassigned'),
    COALESCE(NULLIF(LTRIM(RTRIM(Distributor)), ''), 'Unassigned'),
    TRY_CONVERT(INT, Quantity),
    TRY_CONVERT(DECIMAL(18,2), Unit_Price),
    TRY_CONVERT(DECIMAL(18,2), Sales_Amount),
    TRY_CONVERT(DECIMAL(18,2), Target),
    TRY_CONVERT(INT, Return_Quantity),
    LTRIM(RTRIM([Near-Expiry flag])),
    TRY_CONVERT(INT, Net_quantity),
    TRY_CONVERT(DECIMAL(18,2), net_sales)
FROM staging.pharma_sales
WHERE NULLIF(LTRIM(RTRIM(Invoice_ID)), '') IS NOT NULL;

-- Step 3: reconcile row counts (both should be 1,995)
SELECT
    (SELECT COUNT(*) FROM staging.pharma_sales) AS staged_rows,
    (SELECT COUNT(*) FROM pharma.pharma_sales)  AS loaded_rows;
