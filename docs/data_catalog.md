# Data Catalog — Gold Layer

## Overview

The **Gold Layer** is the business-level data representation structured as a **Star Schema** for analytical and reporting use cases. It consists of two dimension views (`gold.dim_customers`, `gold.dim_products`) and one fact view (`gold.fact_sales`).

---

## 1. `gold.dim_customers`

- **Purpose:** Stores enriched customer master data integrating CRM demographics with ERP birthdates, gender fallback, and geographic location.
- **Granularity:** One row per unique customer (`customer_key`).

| Column Name | Data Type | Description |
|---|---|---|
| `customer_key` | `INT` | Surrogate key uniquely identifying each customer record in the dimension table. |
| `customer_id` | `INT` | Unique numerical identifier assigned to each customer in the CRM source system. |
| `customer_number` | `NVARCHAR(50)` | Alphanumeric business identifier representing the customer (e.g., `AW00011000`). |
| `first_name` | `NVARCHAR(100)` | The customer's first name, trimmed of leading/trailing whitespace. |
| `last_name` | `NVARCHAR(100)` | The customer's last name or family name, trimmed of leading/trailing whitespace. |
| `country` | `NVARCHAR(50)` | Standardized country of residence (e.g., `United States`, `Germany`, `Australia`, `n/a`). |
| `marital_status` | `NVARCHAR(50)` | Standardized marital status (`Married`, `Single`, `n/a`). |
| `gender` | `NVARCHAR(50)` | Standardized gender (`Male`, `Female`, `n/a`); CRM is primary with ERP as fallback. |
| `birthdate` | `DATE` | The customer's date of birth (`YYYY-MM-DD`). Future dates are set to `NULL`. |
| `create_date` | `DATE` | Date the customer record was created in the CRM system. |

---

## 2. `gold.dim_products`

- **Purpose:** Provides information about currently active products and their category hierarchy from CRM and ERP sources. Historical product versions (`prd_end_date IS NOT NULL`) are excluded.
- **Granularity:** One row per active product (`product_key`).

| Column Name | Data Type | Description |
|---|---|---|
| `product_key` | `INT` | Surrogate key uniquely identifying each product record in the dimension table. |
| `product_id` | `INT` | Unique identifier assigned to the product in the CRM system. |
| `product_number` | `NVARCHAR(50)` | Structured alphanumeric code representing the product (e.g., `BK-R93R-62`). |
| `product_name` | `NVARCHAR(200)` | Descriptive name of the product including key attributes such as color and size. |
| `category_id` | `NVARCHAR(50)` | Unique identifier for the product's category, derived from the CRM product key. |
| `category` | `NVARCHAR(50)` | High-level classification of the product (e.g., `Bikes`, `Components`, `Accessories`). |
| `subcategory` | `NVARCHAR(50)` | Detailed classification within the category (e.g., `Road Bikes`, `Mountain Bikes`). |
| `maintenance` | `NVARCHAR(50)` | Indicates whether the product requires maintenance (`Yes`, `No`). |
| `cost` | `INT` | Base cost of the product in whole currency units (defaults to `0` when missing). |
| `product_line` | `NVARCHAR(50)` | Standardized product line (`Mountain`, `Road`, `Touring`, `Other Sales`, `n/a`). |
| `start_date` | `DATE` | Date the product version became active. |

---

## 3. `gold.fact_sales`

- **Purpose:** Stores transactional sales order line items linked to `gold.dim_customers` and `gold.dim_products` via surrogate keys.
- **Granularity:** One row per order line item.

| Column Name | Data Type | Description |
|---|---|---|
| `order_number` | `NVARCHAR(50)` | Alphanumeric identifier for each sales order (e.g., `SO43697`). |
| `product_key` | `INT` | Foreign key linking to `gold.dim_products.product_key`. |
| `customer_key` | `INT` | Foreign key linking to `gold.dim_customers.customer_key`. |
| `order_date` | `DATE` | Date the order was placed. |
| `shipping_date` | `DATE` | Date the order was shipped to the customer. |
| `due_date` | `DATE` | Payment due date for the order. |
| `sales_amount` | `INT` | Total monetary value of the line item (`quantity * price`). |
| `quantity` | `INT` | Number of product units ordered. |
| `price` | `INT` | Unit price of the product for the line item. |
