-- =========================================================
-- Data quality checks: silver.crm.prd_info
-- =========================================================

-- 1. NULL or duplicate product IDs
-- Expectaions : No Result
SELECT
    prd_id,
    COUNT(*) AS duplicate_count
FROM silver.crm_prd_info
GROUP BY prd_id
HAVING prd_id IS NULL
    OR COUNT(*) > 1;

-- 2. Category IDs missing from ERP category table
SELECT
    prd_id,
    prd_key,
    cat_id,
    prd_nm,
    prd_cost,
    prd_line
FROM silver.crm_prd_info
WHERE cat_id IS NULL
   OR cat_id NOT IN
   (
       SELECT DISTINCT id
       FROM bronze.erp_px_cat_g1v2
   );

-- 3. Product names containing unwanted spaces
-- Expectaions : No Result
SELECT
    prd_nm
FROM silver.crm_prd_info
WHERE prd_nm IS NOT NULL
  AND prd_nm <> TRIM(prd_nm);

-- 4. NULL or negative product costs
-- Expectaions : No Result

SELECT
    prd_id,
    prd_nm,
    prd_cost
FROM silver.crm_prd_info
WHERE prd_cost IS NULL
   OR prd_cost < 0;

-- 5. Distinct standardized product lines

SELECT DISTINCT prd_line
FROM silver.crm_prd_info
ORDER BY prd_line;

-- 6. Invalid date ranges
-- Expectaions : No Result

SELECT
    prd_id,
    prd_key,
    prd_start_date,
    prd_end_date
FROM silver.crm_prd_info
WHERE prd_end_date IS NOT NULL
  AND prd_end_date < prd_start_date;

-- 7. Missing required product fields
SELECT
    prd_id,
    cat_id,
    prd_key,
    prd_nm,
    prd_cost,
    prd_line,
    prd_start_date,
    prd_end_date
FROM silver.crm_prd_info
WHERE prd_id IS NULL
   OR cat_id IS NULL
   OR prd_key IS NULL
   OR prd_nm IS NULL
   OR prd_start_date IS NULL;
SELECT 
	prd_id,
	REPLACE(SUBSTRING(prd_key,1, 5), '-','_') AS cat_id,
	prd_nm,
	prd_cost,
	prd_line,
	prd_start_date,
	prd_end_date
FROM bronze.crm_prd_info
WHERE REPLACE(SUBSTRING(prd_key,1, 5), '-','_') NOT IN (SELECT DISTINCT id FROM bronze.erp_px_cat_g1v2);


-- CHECK FOR UNWANTED SPACES
-- Expectation : No Result
SELECT 
	prd_nm
FROM bronze.crm_prd_info
WHERE prd_nm != TRIM(prd_nm);

-- Check whether we have nulls or Negative numbers
-- Expectation : No results
SELECT
	*
FROM bronze.crm_prd_info
WHERE prd_cost <0 or prd_cost IS NULL;


-- Check whether Distinct lines
-- Expectation : No results
SELECT
	CASE WHEN UPPER(TRIM(prd_line)) = 'M' THEN 'Mountain'
		 WHEN UPPER(TRIM(prd_line)) = 'R' THEN 'Road'
		 WHEN UPPER(TRIM(prd_line)) = 'S' THEN 'Other Sales'
		 WHEN UPPER(TRIM(prd_line)) = 'T' THEN 'Touring'
		 ELSE 'n/a'
	END AS prd_line
FROM bronze.crm_prd_info

SELECT *
FROM bronze.crm_prd_info
WHERE prd_end_dt < prd_start_dt;
