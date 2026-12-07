-- CHECK FOR INVALID DATES

SELECT
   NULLIF([sls_due_dt], 0)
FROM bronze.crm_sales_details
WHERE [sls_due_dt] <= 0 
OR LEN([sls_due_dt]) != 8
OR [sls_due_dt] > 20500101
OR [sls_due_dt] < 19900101;

-- CHECK FOR INVALID DATE ORDER
SELECT * FROM bronze.crm_sales_details
WHERE sls_order_dt > sls_ship_dt
OR sls_order_dt > sls_due_dt;

-- CHECK FOR SALES, PRICE ,QUANTITIY
SELECT DISTINCT
	sls_sales AS old_sls_sales,
	sls_quantity,
	sls_price AS old_sls_price,

	CASE WHEN sls_sales IS NULL OR sls_sales <= 0 OR sls_sales != sls_quantity * ABS(sls_price)
	THEN sls_quantity * ABS(sls_price)
	ELSE sls_sales
	END AS sls_sales,

	CASE WHEN sls_price IS NULL OR sls_price <= 0 
	THEN sls_sales / NULLIF(sls_quantity,0)
	ElSE sls_price
	END AS sls_price,

	sls_order_dt,
	sls_due_dt,
	sls_ship_dt
FROM bronze.crm_sales_details
WHERE sls_sales != sls_quantity*sls_price
OR sls_sales IS NULL OR sls_quantity IS NULL OR sls_price IS NULL
OR sls_sales <= 0 OR sls_quantity <= 0 OR sls_price <=0
ORDER BY sls_sales, sls_quantity, sls_price;
GO 

SELECT *
FROM silver.crm_sales_details
