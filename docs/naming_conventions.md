# Naming Conventions

This document outlines the naming conventions used across schemas, tables, views, columns, and stored procedures in the Data Warehouse.

## General Principles

- **Case & Style:** Use `snake_case` (lowercase letters with underscores separating words).
- **Language:** Use English for all object and column names.
- **Reserved Words:** Avoid SQL reserved keywords as identifiers.

## Table & View Naming

### Bronze Layer (`bronze` schema)
- Pattern: `<source_system>_<entity>`
- Names match the source system and original entity name without renaming.
- Examples: `bronze.crm_cust_info`, `bronze.erp_loc_a101`

### Silver Layer (`silver` schema)
- Pattern: `<source_system>_<entity>`
- Preserves source-aligned naming while adding technical audit columns prefixed with `dwh_`.
- Examples: `silver.crm_prd_info`, `silver.erp_cust_az12`

### Gold Layer (`gold` schema)
- Pattern: `<category>_<entity>`
  - `dim_` for dimension views (e.g., `gold.dim_customers`, `gold.dim_products`)
  - `fact_` for fact views (e.g., `gold.fact_sales`)

## Column Naming

- **Surrogate Keys:** `<entity>_key` (e.g., `customer_key`, `product_key`)
- **Technical / Audit Columns:** `dwh_<column_name>` (e.g., `dwh_create_date`)

## Stored Procedures

- Pattern: `load_<layer>`
- Examples: `bronze.load_bronze`, `silver.load_silver`
