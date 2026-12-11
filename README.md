# 🏗️ Data Warehouse Project

A structured SQL Server data warehousing project that integrates data from two source systems — **CRM** and **ERP** — to build a unified, analytics-ready data warehouse following the **Medallion Architecture** (Bronze → Silver → Gold).

---

## 📁 Project Structure

```
Data_Warehouse_Project/
├── datasets/
│   ├── source_crm/                   # CRM source data
│   │   ├── cust_info.csv             # Customer demographics & profile
│   │   ├── prd_info.csv              # Product catalog with pricing & lifecycle
│   │   └── sales_details.csv         # Sales orders & transactions
│   └── source_erp/                   # ERP source data
│       ├── CUST_AZ12.csv             # Customer birth dates & gender
│       ├── LOC_A101.csv              # Customer country/location
│       └── PX_CAT_G1V2.csv           # Product categories & sub-categories
├── docs/
│   ├── data_architecture.drawio      # Medallion architecture diagram
│   ├── data_catalog.md               # Gold layer data catalog
│   └── naming_conventions.md         # Schema, table, and column conventions
├── scripts/
│   ├── init_database.sql             # Creates DataWarehouse DB & bronze/silver/gold schemas
│   ├── bronze/
│   │   ├── ddl_bronze_layer.sql      # Bronze layer raw table definitions
│   │   └── proc_load_bronze.sql      # Stored procedure: bronze.load_bronze
│   ├── silver/
│   │   ├── ddl_silver_layer.sql      # Silver layer cleaned table definitions
│   │   └── proc_load_silver.sql      # Stored procedure: silver.load_silver
│   └── gold/
│       └── ddl_gold.sql              # Gold layer star schema views
├── tests/
│   ├── quality_check_silver.sql      # Data quality validation for Silver layer
│   └── quality_check_gold.sql        # Data quality & integrity checks for Gold layer
├── .gitignore
└── README.md
```

---

## 🗂️ Data Sources

### CRM System (`datasets/source_crm/`)

| File | Description | Key Columns |
|------|-------------|-------------|
| `cust_info.csv` | Customer master data | `cst_id`, `cst_key`, `cst_firstname`, `cst_lastname`, `cst_marital_status`, `cst_gndr`, `cst_create_date` |
| `prd_info.csv` | Product catalog | `prd_id`, `prd_key`, `prd_nm`, `prd_cost`, `prd_line`, `prd_start_dt`, `prd_end_dt` |
| `sales_details.csv` | Sales transactions | `sls_ord_num`, `sls_prd_key`, `sls_cust_id`, `sls_order_dt`, `sls_ship_dt`, `sls_due_dt`, `sls_sales`, `sls_quantity`, `sls_price` |

### ERP System (`datasets/source_erp/`)

| File | Description | Key Columns |
|------|-------------|-------------|
| `CUST_AZ12.csv` | Customer birth dates & gender | `CID`, `BDATE`, `GEN` |
| `LOC_A101.csv` | Customer location/country | `CID`, `CNTRY` |
| `PX_CAT_G1V2.csv` | Product categories | `ID`, `CAT`, `SUBCAT`, `MAINTENANCE` |

---

## 🏛️ Architecture — Medallion Layers

```
┌─────────────────────────────────────────────────────────┐
│                  Source Systems                         │
│           CRM                      ERP                  │
│  (cust_info, prd_info,    (CUST_AZ12, LOC_A101,        │
│   sales_details)           PX_CAT_G1V2)                 │
└────────────────────┬────────────────────────────────────┘
                     │  Raw Ingestion (bronze.load_bronze)
                     ▼
┌─────────────────────────────────────────────────────────┐
│  🥉 BRONZE Layer  — Raw / As-Is                         │
│  • No transformations applied                           │
│  • Full history preserved via TRUNCATE + BULK INSERT    │
└────────────────────┬────────────────────────────────────┘
                     │  Cleanse & Standardize (silver.load_silver)
                     ▼
┌─────────────────────────────────────────────────────────┐
│  🥈 SILVER Layer  — Cleaned & Conformed                 │
│  • Data type casting & null handling                    │
│  • Deduplication & string trimming                      │
│  • Standardized codes (gender, marital status, country) │
│  • Key normalization across CRM ↔ ERP                  │
│  • Audit column (dwh_create_date)                       │
└────────────────────┬────────────────────────────────────┘
                     │  Integrate & Model (ddl_gold.sql)
                     ▼
┌─────────────────────────────────────────────────────────┐
│  🥇 GOLD Layer    — Business-Ready Star Schema          │
│  • gold.dim_customers                                   │
│  • gold.dim_products                                    │
│  • gold.fact_sales                                      │
│  • Optimized for analytics & BI reporting               │
└─────────────────────────────────────────────────────────┘
```

---

## 🔗 Data Integration

The two source systems are joined using normalized customer and product keys:

- **Customer:** `cst_key` (CRM) ↔ `cid` (ERP) — links demographics with birth date, gender fallback, and country
- **Product:** `cat_id` (derived from `prd_key` in CRM) ↔ `id` (ERP) — links product details with category, sub-category, and maintenance flag
- **Sales:** `sls_cust_id` and `sls_prd_key` link transactions to `gold.dim_customers` and `gold.dim_products` via surrogate keys

---

## ⚙️ Getting Started

### Prerequisites

- **Microsoft SQL Server** (Express, Developer, or Standard)
- **SQL Server Management Studio (SSMS)** or `sqlcmd`

### Execution Order

1. **Clone the repository**
   ```bash
   git clone https://github.com/abanoub-emad-attia/Data_Warehouse_Project.git
   cd Data_Warehouse_Project
   ```

2. **Initialize the database and schemas**
   - Run `scripts/init_database.sql`

3. **Build and load the Bronze layer**
   - Run `scripts/bronze/ddl_bronze_layer.sql`
   - Update the CSV file paths in `scripts/bronze/proc_load_bronze.sql` if your repo is cloned to a different directory
   - Run `scripts/bronze/proc_load_bronze.sql`
   - Execute: `EXEC bronze.load_bronze;`

4. **Build and load the Silver layer**
   - Run `scripts/silver/ddl_silver_layer.sql`
   - Run `scripts/silver/proc_load_silver.sql`
   - Execute: `EXEC silver.load_silver;`

5. **Validate the Silver layer**
   - Run `tests/quality_check_silver.sql`

6. **Build the Gold layer**
   - Run `scripts/gold/ddl_gold.sql`

7. **Validate the Gold layer**
   - Run `tests/quality_check_gold.sql`

---

## 📚 Documentation

- **[Data Catalog](docs/data_catalog.md)** — Detailed schema, data types, and business descriptions for all Gold layer views
- **[Naming Conventions](docs/naming_conventions.md)** — Naming standards across Bronze, Silver, and Gold layers
- **[Architecture Diagram](docs/data_architecture.drawio)** — Visual Medallion architecture diagram (open with [draw.io](https://app.diagrams.net/))

---

## 🧪 Data Quality Checks

The `tests/` directory contains validation scripts for both Silver and Gold layers to verify:

- No duplicate or null primary / surrogate keys
- No unwanted leading or trailing whitespace
- Valid date ranges (`start_date ≤ end_date`, `order_date ≤ shipping_date` / `due_date`)
- Referential integrity between `gold.fact_sales` and `gold.dim_customers` / `gold.dim_products`
- Standardized categorical values (gender, marital status, product line, country)
- Consistent and positive sales amounts (`sales_amount = quantity * price`)

---

## 📄 License

This project is intended for educational and analytical purposes.
