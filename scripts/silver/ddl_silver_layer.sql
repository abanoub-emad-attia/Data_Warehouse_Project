-- ============================================================================
-- SCRIPT NAME: ddl_silver_layer.sql
-- SCRIPT PURPOSE:
--   Create all tables in the 'silver' schema (cleaned/transformed data layer)
--   This script will DROP existing tables if they exist and recreate them
--   with proper DDL structure
-- 
-- TABLES CREATED:
--   1. silver.crm_cust_info       - CRM Customer Information
--   2. silver.crm_prd_info        - CRM Product Information
--   3. silver.crm_sales_details   - CRM Sales Details/Transactions
--   4. silver.erp_cust_az12       - ERP Customer Data (AZ12 Module)
--   5. silver.erp_loc_a101        - ERP Location/Warehouse Data (A101 Module)
--   6. silver.erp_px_cat_g1v2     - ERP Price Category Hierarchy (G1V2 Module)
--
-- NOTES:
--   - All tables are created in the 'silver' schema
--   - Tables accept NULL values for data flexibility
--   - No primary keys or constraints (cleaned layer design)
--   - Compatible with BULK INSERT operations
-- ============================================================================

USE DataWarehouse;
GO


-- ============================================================================
-- TABLE 1: silver.crm_cust_info
-- ============================================================================
-- Purpose: Store customer information from CRM source system (cleaned)
-- ============================================================================

PRINT('Creating TABLE: silver.crm_cust_info...');
GO

IF OBJECT_ID('silver.crm_cust_info', 'U') IS NOT NULL
	DROP TABLE silver.crm_cust_info;

GO

CREATE TABLE silver.crm_cust_info
(
	cst_id              INT,
	cst_key             NVARCHAR(50),
	cst_firstname       NVARCHAR(100),
	cst_lastname        NVARCHAR(100),
	cst_marital_status  NVARCHAR(50),
	cst_gndr            NVARCHAR(50),
	cst_create_date     DATE,
	dwh_create_date DATETIME2 DEFAULT GETDATE()
);

GO

PRINT('TABLE silver.crm_cust_info created successfully.');
GO


-- ============================================================================
-- TABLE 2: silver.crm_prd_info
-- ============================================================================
-- Purpose: Store product information from CRM source system (cleaned)
-- ============================================================================

PRINT('Creating TABLE: silver.crm_prd_info...');
GO

IF OBJECT_ID('silver.crm_prd_info', 'U') IS NOT NULL
	DROP TABLE silver.crm_prd_info;

GO

CREATE TABLE silver.crm_prd_info
(
	prd_id              INT,
	cat_id				NVARCHAR(50),
	prd_key             NVARCHAR(50),
	prd_nm              NVARCHAR(200),
	prd_cost			INT,
	prd_line			NVARCHAR(50),
	prd_start_date      DATE,
	prd_end_date		DATE,
	dwh_create_date DATETIME2 DEFAULT GETDATE()
);
GO

PRINT('TABLE silver.crm_prd_info created successfully.');
GO


-- ============================================================================
-- TABLE 3: silver.crm_sales_details
-- ============================================================================
-- Purpose: Store sales transaction details from CRM source system (cleaned)
-- ============================================================================

PRINT('Creating TABLE: silver.crm_sales_details...');
GO

IF OBJECT_ID('silver.crm_sales_details', 'U') IS NOT NULL
	DROP TABLE silver.crm_sales_details;

GO

CREATE TABLE silver.crm_sales_details (
		sls_ord_num NVARCHAR(50),
		sls_prd_key NVARCHAR(50),
		sls_cust_id INT,
		sls_order_dt DATE,
		sls_ship_dt DATE,
		sls_due_dt DATE,
		sls_sales INT,
		sls_quantity INT,
		sls_price INT,
		dwh_create_date DATETIME2 DEFAULT GETDATE()

);

GO

PRINT('TABLE silver.crm_sales_details created successfully.');
GO


-- ============================================================================
-- TABLE 4: silver.erp_cust_az12
-- ============================================================================
-- Purpose: Store customer data from ERP source system (AZ12 Module - cleaned)
-- ============================================================================

PRINT('Creating TABLE: silver.erp_cust_az12...');
GO

IF OBJECT_ID('silver.erp_cust_az12', 'U') IS NOT NULL
	DROP TABLE silver.erp_cust_az12;

GO

CREATE TABLE silver.erp_cust_az12
(
	cid                 NVARCHAR(50),
	bdate               DATE,
	gen                 NVARCHAR(50),
	dwh_create_date     DATETIME2 DEFAULT GETDATE()
);

GO

PRINT('TABLE silver.erp_cust_az12 created successfully.');
GO


-- ============================================================================
-- TABLE 5: silver.erp_loc_a101
-- ============================================================================
-- Purpose: Store location/warehouse data from ERP source system (A101 Module - cleaned)
-- ============================================================================

PRINT('Creating TABLE: silver.erp_loc_a101...');
GO

IF OBJECT_ID('silver.erp_loc_a101', 'U') IS NOT NULL
	DROP TABLE silver.erp_loc_a101;

GO

CREATE TABLE silver.erp_loc_a101
(
	cid                 NVARCHAR(50),
	cntry               NVARCHAR(50),
	dwh_create_date     DATETIME2 DEFAULT GETDATE()
);

GO

PRINT('TABLE silver.erp_loc_a101 created successfully.');
GO


-- ============================================================================
-- TABLE 6: silver.erp_px_cat_g1v2
-- ============================================================================
-- Purpose: Store price category hierarchy from ERP source system (G1V2 Module - cleaned)
-- ============================================================================

PRINT('Creating TABLE: silver.erp_px_cat_g1v2...');
GO

IF OBJECT_ID('silver.erp_px_cat_g1v2', 'U') IS NOT NULL
	DROP TABLE silver.erp_px_cat_g1v2;

GO

CREATE TABLE silver.erp_px_cat_g1v2
(
	id                  NVARCHAR(50),
	cat                 NVARCHAR(50),
	subcat              NVARCHAR(50),
	maintenance         NVARCHAR(50),
	dwh_create_date     DATETIME2 DEFAULT GETDATE()
);

GO

PRINT('TABLE silver.erp_px_cat_g1v2 created successfully.');
GO


-- ============================================================================
-- SECTION: SUMMARY
-- ============================================================================

PRINT('');
PRINT('============================================================================');
PRINT('ALL SILVER LAYER TABLES CREATED SUCCESSFULLY');
PRINT('============================================================================');
PRINT('Tables created:');
PRINT('  1. silver.crm_cust_info');
PRINT('  2. silver.crm_prd_info');
PRINT('  3. silver.crm_sales_details');
PRINT('  4. silver.erp_cust_az12');
PRINT('  5. silver.erp_loc_a101');
PRINT('  6. silver.erp_px_cat_g1v2');
PRINT('============================================================================');
PRINT('');

GO