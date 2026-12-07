/* =====================================================================
   Staging_schema/BulkInsert.sql
   ---------------------------------------------------------------------
   Loads DataSets/pharma_data_clean.csv into staging.pharma_sales.
   Change the file path to where the repo is on your machine.
   ===================================================================== */

TRUNCATE TABLE staging.pharma_sales;

BULK INSERT staging.pharma_sales
FROM 'C:\path\to\repo\DataSets\pharma_data_clean.csv'   -- <-- edit this path
WITH
(
    FIRSTROW        = 2,          -- skip header
    FIELDTERMINATOR = ',',
    ROWTERMINATOR   = '\n',       -- file uses CRLF line endings
    TABLOCK
);

-- Expect 1,995 rows
SELECT COUNT(*) AS staged_rows FROM staging.pharma_sales;
