/*
===============================================================================
Quality Checks: Silver Layer
===============================================================================
Script Purpose:
    This script performs quality checks for data consistency, accuracy, and
    standardization across the 'silver' schema tables. It includes checks for:
    - Null or duplicate primary keys.
    - Unwanted spaces in string fields.
    - Data standardization and consistency.
    - Invalid date ranges and orders.
    - Data consistency between related fields.

Usage Notes:
    - Run these checks after loading the Silver layer (EXEC silver.load_silver;).
    - Investigate and resolve any discrepancies returned by the checks.
===============================================================================
*/

USE DataWarehouse;
GO

-- ============================================================================
-- Checking 'silver.crm_cust_info'
-- ============================================================================
-- Check for NULLs or Duplicates in Primary Key
-- Expectation: No Results
SELECT
    cst_id,
    COUNT(*) AS duplicate_count
FROM silver.crm_cust_info
GROUP BY cst_id
HAVING COUNT(*) > 1 OR cst_id IS NULL;

-- Check for Unwanted Spaces
-- Expectation: No Results
SELECT
    cst_key,
    cst_firstname,
    cst_lastname
FROM silver.crm_cust_info
WHERE cst_key != TRIM(cst_key)
   OR cst_firstname != TRIM(cst_firstname)
   OR cst_lastname != TRIM(cst_lastname);

-- Data Standardization & Consistency
SELECT DISTINCT cst_marital_status
FROM silver.crm_cust_info;

SELECT DISTINCT cst_gndr
FROM silver.crm_cust_info;


-- ============================================================================
-- Checking 'silver.crm_prd_info'
-- ============================================================================
-- Check for NULLs or Duplicates in Primary Key
-- Expectation: No Results
SELECT
    prd_id,
    COUNT(*) AS duplicate_count
FROM silver.crm_prd_info
GROUP BY prd_id
HAVING COUNT(*) > 1 OR prd_id IS NULL;

-- Check for Unwanted Spaces
-- Expectation: No Results
SELECT
    prd_nm
FROM silver.crm_prd_info
WHERE prd_nm != TRIM(prd_nm);

-- Check for NULLs or Negative Values in Cost
-- Expectation: No Results
SELECT
    prd_id,
    prd_nm,
    prd_cost
FROM silver.crm_prd_info
WHERE prd_cost IS NULL OR prd_cost < 0;

-- Data Standardization & Consistency
SELECT DISTINCT prd_line
FROM silver.crm_prd_info
ORDER BY prd_line;

-- Check for Invalid Date Orders (End Date < Start Date)
-- Expectation: No Results
SELECT
    prd_id,
    prd_key,
    prd_start_date,
    prd_end_date
FROM silver.crm_prd_info
WHERE prd_end_date < prd_start_date;

-- Check for Category IDs missing from ERP Category table
-- Expectation: No Results
SELECT
    prd_id,
    prd_key,
    cat_id,
    prd_nm
FROM silver.crm_prd_info
WHERE cat_id IS NULL
   OR cat_id NOT IN (SELECT DISTINCT id FROM silver.erp_px_cat_g1v2);


-- ============================================================================
-- Checking 'silver.crm_sales_details'
-- ============================================================================
-- Check for Invalid Date Orders (Order Date > Shipping/Due Dates)
-- Expectation: No Results
SELECT
    sls_ord_num,
    sls_order_dt,
    sls_ship_dt,
    sls_due_dt
FROM silver.crm_sales_details
WHERE sls_order_dt > sls_ship_dt
   OR sls_order_dt > sls_due_dt;

-- Check Data Consistency: Sales = Quantity * Price
-- Expectation: No Results
SELECT DISTINCT
    sls_sales,
    sls_quantity,
    sls_price
FROM silver.crm_sales_details
WHERE sls_sales != sls_quantity * sls_price
   OR sls_sales IS NULL
   OR sls_quantity IS NULL
   OR sls_price IS NULL
   OR sls_sales <= 0
   OR sls_quantity <= 0
   OR sls_price <= 0
ORDER BY sls_sales, sls_quantity, sls_price;


-- ============================================================================
-- Checking 'silver.erp_cust_az12'
-- ============================================================================
-- Check for uncleaned 'NAS' prefix or unmatched Customer IDs
-- Expectation: No Results
SELECT
    cid
FROM silver.erp_cust_az12
WHERE cid LIKE 'NAS%'
   OR cid NOT IN (SELECT cst_key FROM silver.crm_cust_info);

-- Identify Out-of-Range Birthdates
-- Expectation: Birthdates between 1926-01-01 and Today
SELECT DISTINCT
    bdate
FROM silver.erp_cust_az12
WHERE bdate < '1926-01-01'
   OR bdate > GETDATE();

-- Data Standardization & Consistency
SELECT DISTINCT gen
FROM silver.erp_cust_az12;


-- ============================================================================
-- Checking 'silver.erp_loc_a101'
-- ============================================================================
-- Check for uncleaned '-' or unmatched Customer IDs
-- Expectation: No Results
SELECT
    cid
FROM silver.erp_loc_a101
WHERE cid LIKE '%-%'
   OR cid NOT IN (SELECT cst_key FROM silver.crm_cust_info);

-- Data Standardization & Consistency
SELECT DISTINCT cntry
FROM silver.erp_loc_a101
ORDER BY cntry;


-- ============================================================================
-- Checking 'silver.erp_px_cat_g1v2'
-- ============================================================================
-- Check for Unwanted Spaces
-- Expectation: No Results
SELECT
    id,
    cat,
    subcat,
    maintenance
FROM silver.erp_px_cat_g1v2
WHERE cat != TRIM(cat)
   OR subcat != TRIM(subcat)
   OR maintenance != TRIM(maintenance);

-- Data Standardization & Consistency
SELECT DISTINCT maintenance
FROM silver.erp_px_cat_g1v2;
GO
