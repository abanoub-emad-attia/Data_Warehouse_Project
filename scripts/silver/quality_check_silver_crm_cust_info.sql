-- Check for Nulls or Duplicates in Primary Key
SELECT 
	COUNT(*) AS 'total count',
	cst_id
FROM bronze.crm_cust_info
GROUP BY cst_id
HAVING COUNT(*) > 1;


-- CHECK FOR UNWANTED SPACES
-- Expectation : No Result
SELECT cst_firstname
FROM bronze.crm_cust_info
WHERE cst_firstname != TRIM(cst_firstname);

-- Data standardization & Consistency
SELECT DISTINCT (cst_gndr)
FROM bronze.crm_cust_info