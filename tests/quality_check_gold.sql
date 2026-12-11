/*
===============================================================================
Quality Checks: Gold Layer
===============================================================================
Script Purpose:
    This script performs quality checks to validate the integrity, consistency,
    and accuracy of the Gold Layer. These checks ensure:
    - Uniqueness of surrogate keys in dimension tables.
    - Referential integrity between fact and dimension tables.
    - Validation of relationships in the data model for analytical purposes.
    - Data consistency for sales metrics and dates.

Usage Notes:
    - Run these checks after creating the Gold views (scripts/gold/ddl_gold.sql).
    - Investigate and resolve any discrepancies found during the checks.
===============================================================================
*/

USE DataWarehouse;
GO

-- ============================================================================
-- Checking 'gold.dim_customers'
-- ============================================================================
-- Check for Uniqueness of Customer Key in gold.dim_customers
-- Expectation: No Results
SELECT
    customer_key,
    COUNT(*) AS duplicate_count
FROM gold.dim_customers
GROUP BY customer_key
HAVING COUNT(*) > 1;

-- Check for Uniqueness of Customer ID in gold.dim_customers
-- Expectation: No Results
SELECT
    customer_id,
    COUNT(*) AS duplicate_count
FROM gold.dim_customers
GROUP BY customer_id
HAVING COUNT(*) > 1 OR customer_id IS NULL;

-- Check Standardized Categorical Values
SELECT DISTINCT gender FROM gold.dim_customers ORDER BY gender;
SELECT DISTINCT marital_status FROM gold.dim_customers ORDER BY marital_status;
SELECT DISTINCT country FROM gold.dim_customers ORDER BY country;


-- ============================================================================
-- Checking 'gold.dim_products'
-- ============================================================================
-- Check for Uniqueness of Product Key in gold.dim_products
-- Expectation: No Results
SELECT
    product_key,
    COUNT(*) AS duplicate_count
FROM gold.dim_products
GROUP BY product_key
HAVING COUNT(*) > 1;

-- Check for Uniqueness of Product Number in gold.dim_products
-- Expectation: No Results
SELECT
    product_number,
    COUNT(*) AS duplicate_count
FROM gold.dim_products
GROUP BY product_number
HAVING COUNT(*) > 1 OR product_number IS NULL;

-- Check Standardized Categorical Values
SELECT DISTINCT product_line FROM gold.dim_products ORDER BY product_line;
SELECT DISTINCT category FROM gold.dim_products ORDER BY category;


-- ============================================================================
-- Checking 'gold.fact_sales'
-- ============================================================================
-- Check Data Model Connectivity between Fact and Dimensions (Referential Integrity)
-- Expectation: No Results
SELECT *
FROM gold.fact_sales f
LEFT JOIN gold.dim_customers c
    ON c.customer_key = f.customer_key
LEFT JOIN gold.dim_products p
    ON p.product_key = f.product_key
WHERE p.product_key IS NULL
   OR c.customer_key IS NULL;

-- Check for Invalid Date Orders (Order Date > Shipping/Due Dates)
-- Expectation: No Results
SELECT
    order_number,
    order_date,
    shipping_date,
    due_date
FROM gold.fact_sales
WHERE order_date > shipping_date
   OR order_date > due_date;

-- Check Data Consistency: Sales Amount = Quantity * Price & Positive Values
-- Expectation: No Results
SELECT
    order_number,
    sales_amount,
    quantity,
    price
FROM gold.fact_sales
WHERE sales_amount != quantity * price
   OR sales_amount IS NULL
   OR quantity IS NULL
   OR price IS NULL
   OR sales_amount <= 0
   OR quantity <= 0
   OR price <= 0;
GO
