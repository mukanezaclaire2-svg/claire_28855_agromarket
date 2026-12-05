# AgroMarket — Oracle 21c XE Database Project (Phase IV)

**Student:** Claire (ID: `28855`, Group C)  
**Pluggable Database (PDB):** `c_28855_claire_agromarket_db`  
**Schema:** `claire_admin`  
**Tablespaces:** `AGROMARKET_DATA` (data) and `AGROMARKET_IDX` (indexes)  
**Dataset:** FAOSTAT Rwanda Agriculture Dataset (`FAOSTAT_Rwanda_Agriculture_2022_2024.csv.csv`, 2022–2024, 597 raw records)

---

## Project Overview

**AgroMarket** models agricultural production, harvested area, yield, livestock/stocks, and related FAOSTAT indicators for **Rwanda (2022–2024)** in an **Oracle Database 21c Express Edition** pluggable database (`c_28855_claire_agromarket_db`). The project covers database design, schema build, staging and data cleaning, normalized dimension and fact loading, integrity validation, read-only analytical views, and reporting queries.

---

## Repository Structure

```text
agromarket/
├── README.md
├── database/
│   ├── ddl/
│   │   ├── 01_create_tables.sql        # Normalized core tables & staging structures
│   │   ├── 02_constraints.sql          # Primary, foreign, unique, and check constraints (35 total)
│   │   ├── 03_indexes.sql              # Indexes placed in AGROMARKET_IDX (7 total)
│   │   └── 04_views.sql                # Analytical and read-only reporting views (3 total)
│   └── dml/
│       ├── 05_staging_load.sql         # Staging table setup (STG_FAOSTAT_RAW) & load support
│       ├── load_staging.ctl            # SQL*Loader control file for CSV ingestion (597 rows)
│       ├── load_staging.log            # SQL*Loader execution log
│       ├── 06_clean.sql                # Data cleansing & transformation into STG_FAOSTAT_CLEAN (585 rows)
│       ├── 07_load_dimensions.sql      # Populates COUNTRY, ITEM, ELEMENT, UNIT, and YEAR
│       ├── 08_load_observations.sql    # Populates fact table OBSERVATION (585 rows)
│       ├── 09_validate.sql             # Row counts, FK integrity, and constraint status checks
│       └── 10_analytics_queries.sql    # Analytical aggregations & read-only view verification
