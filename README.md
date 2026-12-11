# AgroMarket: Database Development with PL/SQL (Phase VII Final Repository)

**Adventist University of Central Africa (AUCA)**  
**Faculty of Information Technology | Department of Information Technology**  
**Course:** INSY 8311 & Database Development with PL/SQL (Semester I, 2026-2027)  
**Instructor:** Eric Maniraguha  

---

## Identity
- **Project Title:** AgroMarket — Agricultural Production and Yield Tracking System for Rwanda
- **Student Name:** Claire
- **Student ID:** 28855
- **Group:** Group C
- **PDB Name:** C_28855_CLAIRE_AGROMARKET_DB
- **GitHub Repository:** [claire_28855_agromarket](https://github.com/mukanezaclaire2-svg/claire_28855_agromarket)

---

## Problem and Objectives
### Problem Statement
Agricultural stakeholders, policy makers, and market distributors in Rwanda lack an integrated, secure, and transactional repository to monitor multi-year crop production, harvest areas, and yield metrics. Disconnected CSV records hamper prompt crop tracking, auditability, and validation, leading to vulnerability during non-working days or security incidents.

### Main Objective
To design, implement, and deploy a secure, relational, PL/SQL-driven database and interactive application on Oracle 21c XE to monitor, validate, and analyze Rwandan agricultural production and yield data from 2022 to 2024.

### Specific Objectives
1. Build a normalized 3NF schema (COUNTRY, ITEM, ELEMENT, UNIT, YEAR, OBSERVATION) in PDB C_28855_CLAIRE_AGROMARKET_DB.
2. Clean and ingest FAOSTAT Rwanda agriculture datasets into production tables.
3. Establish robust business rules, stored procedures, functions, packages, and analytical queries.
4. Implement weekday/holiday DML security triggers, autonomous auditing (AUDIT_LOG), and access control.
5. Deliver a live interactive Python/Streamlit innovation connected via oracledb for real-time visibility.

---

## Data Source
- **Dataset:** FAOSTAT Rwanda Agriculture Production (2022-2024)
- **Dataset Card:** data/dataset_card.md
- **File Path:** data/raw/FAOSTAT_Rwanda_Agriculture_2022_2024.csv
- **Size:** ~816 KB | **License:** CC-BY-4.0
- **Variables:** Country, Item (Crop), Element (Area Harvested, Production, Yield), Unit, Year, Value.

---

## Business Process
- **Modeling Tool:** draw.io / Lucidchart
- **Diagram Link:** [docs/business_process/business_process_diagram.pdf](docs/business_process/business_process_diagram.pdf)
- **Description:** Swimlane workflow mapping agricultural data collection, validation, PL/SQL staging ingestion, rule checks, audit logging, and final dashboard analytics.

---

## Database Design
- **ERD Image:** [docs/design/erd.png](docs/design/erd.png)
- **Data Dictionary:** [docs/design/data_dictionary.md](docs/design/data_dictionary.md)
- **Normalization:** UNF → 1NF → 2NF → 3NF fully decoupling dimensions (COUNTRY, ITEM, ELEMENT, UNIT, YEAR) from fact observation measurements (OBSERVATION).

---

## How to Run
Every script starts with the standard identity header and must be executed in order:
1. **Create PDB:** sqlplus sys/sys_password@localhost:1521/XE as sysdba @plsql/database/setup/01_create_pdb.sql
2. **Setup User & Tablespaces:** @plsql/database/setup/02_create_user.sql, @plsql/database/setup/03_tablespaces.sql
3. **DDL Schema:** @plsql/database/ddl/01_create_tables.sql, @02_constraints.sql, @03_indexes.sql, @04_views.sql
4. **ETL & Data Load:** @plsql/database/dml/05_staging_load.sql to @09_validate.sql
5. **Security & Triggers:** @plsql/triggers/01_ddl_holidays_audit.sql to @05_security_and_sqli_test.sql
6. **Innovation App:** Run python -m streamlit run innovation/app.py after installing equirements.txt.

---

## PL/SQL, Triggers, and Security
- **Procedures & Functions:** Automated staging loading, data verification, and analytical cursors.
- **Packages:** pkg_agromarket_analytics grouping crop analytics, production trend analysis, and performance metrics.
- **Triggers:** Day-of-week and holiday DML restriction triggers blocking INSERT/UPDATE/DELETE on restricted days or public holidays.
- **Audit Logging:** Autonomous procedure prc_log_audit_event committing DENIED or ALLOWED events into AUDIT_LOG even upon transaction rollback.
- **SQL Injection Prevention:** Enforced via strict PL/SQL bind variables throughout all queries and the Streamlit app.
- **Access Control:** Role AGROMARKET_VIEWER restricted to READ-ONLY on views and tables.

---

## Innovation
- **What It Does:** Live Python Streamlit interactive analytics, audit log monitor, and live database trigger enforcement tester.
- **Tool Used:** Python 3.x, Streamlit, oracledb.
- **Folder Link:** [innovation/](innovation/)

---

## Data Pipeline, Challenges, and Future Work
### Data Pipeline Stages
1. **Data Source:** Raw FAOSTAT CSV in data/raw/
2. **Quality Check & Design:** Data issues quantified, 3NF normalization, ERD and dictionary
3. **Database Setup:** PDB C_28855_CLAIRE_AGROMARKET_DB with CLAIRE_ADMIN and tablespaces
4. **Cleaning & Loading:** Staging to normalized tables, removing invalid/duplicate records
5. **Business Logic:** PL/SQL procedures, packages, functions, and window aggregation
6. **Rules & Security:** Day/holiday restriction triggers and autonomous AUDIT_LOG
7. **Innovation:** Python Streamlit UI connected via oracledb using parameterized binds
8. **Final Results:** Filtered crop insights, real-time trigger enforcement, audit trails

### Challenges and Solutions
1. **Challenge:** Connecting Python to Oracle 21c XE safely. **Solution:** Configured oracledb thin mode using environment variables without hardcoded secrets.
2. **Challenge:** Capturing DENIED audit logs upon transaction abort. **Solution:** Built PRAGMA AUTONOMOUS_TRANSACTION inside prc_log_audit_event to persist log entries regardless of rollback.

### Future Work
1. Add predictive crop yield forecasting using Oracle Machine Learning (OML) or Python.
2. Automate nightly ingestion of live market price feeds using DBMS_SCHEDULER and REST endpoints.

---

## References (APA 7th Edition)
Food and Agriculture Organization of the United Nations. (2024). *FAOSTAT Rwanda Agriculture Production (2022-2024)*. FAO. https://www.fao.org/faostat
Oracle Corporation. (2021). *Oracle Database PL/SQL Language Reference (Release 21c)*. Oracle Press.
