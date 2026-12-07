/* =====================================================================
   Staging_schema/DDL.sql
   ---------------------------------------------------------------------
   Landing table for the Excel-cleaned CSV (DataSets/pharma_data_clean.csv).
   Every column is VARCHAR so the file always loads; types are applied
   and checked when the data moves into the pharma schema.
   ===================================================================== */

IF SCHEMA_ID('staging') IS NULL
    EXEC('CREATE SCHEMA staging');
GO

IF OBJECT_ID('staging.pharma_sales', 'U') IS NOT NULL
    DROP TABLE staging.pharma_sales;
GO

CREATE TABLE staging.pharma_sales
(
    Invoice_ID          VARCHAR(100),
    [Date]              VARCHAR(100),
    Product             VARCHAR(100),
    Product_category    VARCHAR(100),
    Batch               VARCHAR(100),
    Expiry_Date         VARCHAR(100),
    Territory           VARCHAR(100),
    Sales_Rep           VARCHAR(100),
    Distributor         VARCHAR(150),
    Quantity            VARCHAR(100),
    Unit_Price          VARCHAR(100),
    Sales_Amount        VARCHAR(100),
    Target              VARCHAR(100),
    Return_Quantity     VARCHAR(100),
    sales_calc          VARCHAR(100),
    [Near-Expiry flag]  VARCHAR(100),
    Net_quantity        VARCHAR(100),
    net_sales           VARCHAR(100)
);
GO
