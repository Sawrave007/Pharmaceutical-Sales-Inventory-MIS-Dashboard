/* =====================================================================
   Pharma_final_schema/DDL.sql
   ---------------------------------------------------------------------
   Typed reporting table. One row per invoice line (Invoice_ID is unique
   in this dataset, so it is the primary key). Business rules are
   enforced with constraints so bad rows fail the load instead of
   reaching the dashboard.
   ===================================================================== */

IF SCHEMA_ID('pharma') IS NULL
    EXEC('CREATE SCHEMA pharma');
GO

IF OBJECT_ID('pharma.pharma_sales', 'U') IS NOT NULL
    DROP TABLE pharma.pharma_sales;
GO

CREATE TABLE pharma.pharma_sales
(
    Invoice_ID         VARCHAR(50)    NOT NULL,
    [Date]             DATE           NOT NULL,
    Product            VARCHAR(100)   NOT NULL,
    Product_category   VARCHAR(100)   NOT NULL,
    Batch              VARCHAR(50)    NOT NULL,
    Expiry_Date        DATE           NOT NULL,
    Territory          VARCHAR(50)    NOT NULL,
    Sales_Rep          VARCHAR(100)   NOT NULL,   -- 'Unassigned' when unknown
    Distributor        VARCHAR(150)   NOT NULL,   -- 'Unassigned' when unknown
    Quantity           INT            NOT NULL,
    Unit_Price         DECIMAL(18,2)  NOT NULL,
    Sales_Amount       DECIMAL(18,2)  NOT NULL,
    Target             DECIMAL(18,2)  NULL,       -- kept, not used in reporting
    Return_Quantity    INT            NOT NULL,
    Near_Expiry_Flag   VARCHAR(30)    NULL,
    Net_quantity       INT            NOT NULL,
    net_sales          DECIMAL(18,2)  NOT NULL,

    CONSTRAINT PK_pharma_sales            PRIMARY KEY (Invoice_ID),
    CONSTRAINT CK_pharma_sales_qty        CHECK (Quantity > 0),
    CONSTRAINT CK_pharma_sales_price      CHECK (Unit_Price > 0),
    CONSTRAINT CK_pharma_sales_returns    CHECK (Return_Quantity BETWEEN 0 AND Quantity),
    CONSTRAINT CK_pharma_sales_expiry     CHECK (Expiry_Date >= [Date])
);
GO
