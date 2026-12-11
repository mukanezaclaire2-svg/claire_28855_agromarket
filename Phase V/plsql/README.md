# Phase V — PL/SQL Business Logic Design (`plsql/README.md`)

**Student:** MUKANEZA Claire  
**Student ID:** `28855`  
**Group:** Group C  
**Project:** AgroMarket (`c_28855_claire_agromarket_db`, schema `claire_admin`)  
**Course:** INSY 8311 — Database Development with PL/SQL

---

## Answers to Design Questions

### 1. Which business problem does each of your procedures and functions solve, and why should that logic live in the database rather than in the application?

**Functions (`plsql/functions/`):**
* **`FN_GET_ITEM_ID` (Lookup):** Resolves an agricultural commodity name (e.g., `'Bananas'`, `'Maize (corn)'`) to its surrogate primary key `ITEM_ID` in `ITEM`. Prevents duplicate commodity entries caused by inconsistent casing or whitespace.
* **`FN_VALIDATE_OBSERVATION` (Validation):** Verifies that a proposed agricultural measurement has a valid reporting year, a non-negative numeric value, and existing foreign keys in `COUNTRY`, `ITEM`, `ELEMENT`, `UNIT`, and `YEAR` before insertion or update.
* **`FN_CALC_YOY_GROWTH` (Calculation):** Computes the percentage change in an indicator (such as *Production* in `t` or *Area harvested* in `ha`) for a given item between two years (for example, tracking Bananas growing from `2,208,468 t` in 2022 to `2,437,236 t` in 2024).
* **`FN_CALC_YIELD_FROM_PROD_AREA` (Calculation):** Computes derived agricultural yield (`kg/ha`) from total production (`t`) and harvested area (`ha`) when analysts want to verify or estimate productivity per hectare.

**Procedures (`plsql/procedures/`):**
* **`PRC_REGISTER_ITEM`:** Registers a new agricultural commodity into `ITEM` (or returns the existing `ITEM_ID` if already present), standardizing the commodity name and updating a caller-tracked source tag (`IN OUT`).
* **`PRC_RECORD_OBSERVATION`:** Validates and inserts a new agricultural observation into `OBSERVATION`, returning the generated `OBSERVATION_ID` (`OUT`) and incrementing the caller's session batch counter (`IN OUT`).
* **`PRC_ADJUST_OBSERVATION_VALUE`:** Updates an existing measurement in `OBSERVATION` when an official FAOSTAT revision arrives, returning the prior value (`OUT`) and appending a timestamped revision trail to the caller's audit note (`IN OUT`).
* **`PRC_BULK_SYNC_STAGING`:** Uses an explicit cursor (`c_clean_rows`) with `BULK COLLECT` and `FORALL` to synchronize batches of validated records from `STG_FAOSTAT_CLEAN` into `OBSERVATION` without inserting duplicates.

**Why this logic belongs in the database rather than the application:**
1. **Single Source of Truth & Data Integrity:** Whether data arrives via SQL*Loader (`STG_FAOSTAT_CLEAN`), SQL Developer, or a future web/mobile AgroMarket frontend, database-resident validation and foreign-key checks guarantee that invalid or negative agricultural figures can never corrupt `OBSERVATION`.
2. **Reduced Network Round-Trips:** Bulk ingestion (`BULK COLLECT` + `FORALL`) and multi-table lookups execute directly inside Oracle's SQL/PL/SQL engine right next to `AGROMARKET_DATA`, avoiding hundreds of network round-trips per batch.
3. **Reusable Analytics in SQL:** Storing `FN_CALC_YOY_GROWTH` and `FN_GET_ITEM_ID` in the database allows any reporting view, SQL query, or application screen to call the exact same formula.

---

### 2. How will your code keep working if the data type or size of a column changes later?

All variables, parameters, and record structures in our PL/SQL subprograms use **anchored types (`%TYPE` and `%ROWTYPE`)** tied directly to the underlying Phase IV tables rather than hardcoded lengths (such as `VARCHAR2(100)`):
* Parameters and local variables mirror table columns, such as `p_item_name IN ITEM.ITEM_NAME%TYPE`, `p_value IN OBSERVATION.OBS_VALUE%TYPE`, and `v_year_id YEAR.YEAR_ID%TYPE`.
* Cursor fetch collections in `PRC_BULK_SYNC_STAGING` use record types anchored with `%ROWTYPE` (`TYPE t_clean_tab IS TABLE OF c_clean_rows%ROWTYPE;`).

In Phase IV, `ITEM.ITEM_NAME` had to be widened to `VARCHAR2(250)` to accommodate long FAOSTAT commodity descriptions. Because our PL/SQL code uses `ITEM.ITEM_NAME%TYPE`, widening `ITEM_NAME` or increasing precision on `OBS_VALUE` automatically propagates on recompilation without rewriting parameter declarations or risking `ORA-06502: PL/SQL: numeric or value error`.

---

### 3. Which values in your code might change in the future, and how will you avoid writing them directly into the code?

Values likely to change over time in AgroMarket include:
* **Reporting year boundaries** (currently `2022`–`2024`, which will expand to `2025`, `2026`, and beyond as new FAOSTAT releases arrive).
* **Default country context** (`'Rwanda'`).
* **Bulk processing batch size (`LIMIT`)** (currently `100` rows per fetch, which may be tuned as dataset volume grows).
* **Validation thresholds** (such as minimum allowed observation value `0` and maximum plausible single-entry threshold).

**How hardcoding is avoided:**
1. **Package Specification Constants (`PKG_AGROMARKET_MGR`):** Configurable limits and defaults (`c_min_valid_year`, `c_max_valid_year`, `c_default_country`, `c_bulk_limit`, `c_min_obs_value`) are declared once as `CONSTANT` values in the package specification and referenced everywhere else.
2. **Dynamic Dimension Lookups:** Country, item, element, unit, and year IDs are never hardcoded as numeric literals (`1`, `82`, etc.); they are looked up dynamically from `COUNTRY`, `ITEM`, `ELEMENT`, `UNIT`, and `YEAR`.

---

### 4. Which Oracle errors can each subprogram raise, and how will you turn them into messages a user can understand?

Every subprogram catches both **predefined Oracle exceptions** and **user-defined exceptions** (`PRAGMA EXCEPTION_INIT` or `RAISE_APPLICATION_ERROR` in the `-20001` to `-20099` range) and translates raw `ORA-` codes into clear, actionable messages:

| Subprogram | Potential Oracle / Business Errors | User-Friendly Message Returned |
| :--- | :--- | :--- |
| `FN_GET_ITEM_ID` | `NO_DATA_FOUND`, `TOO_MANY_ROWS` | Returns `NULL` when not found (or raises `-20001: Multiple items matched "<name>"; check ITEM table duplicates`). |
| `FN_VALIDATE_OBSERVATION` | Missing FK (`NO_DATA_FOUND`), negative value, out-of-range year | Returns `'INVALID: ...'` detailing the exact failed rule (e.g., `'INVALID: Observation value cannot be negative'`). |
| `FN_CALC_YOY_GROWTH` | `ZERO_DIVIDE` (base year value = `0`), `NO_DATA_FOUND` | Returns `NULL` cleanly instead of crashing on `ORA-01476: divisor is equal to zero`. |
| `FN_CALC_YIELD_FROM_PROD_AREA` | `ZERO_DIVIDE` (harvested area = `0`), negative input | Raises `-20002: Harvested area must be greater than zero to calculate yield`. |
| `PRC_REGISTER_ITEM` | `DUP_VAL_ON_INDEX` (`ORA-00001`), `VALUE_ERROR` (`ORA-06502`) | Handles duplicate gracefully by returning existing `ITEM_ID` and `'INFO: Item already exists'`; translates length errors to `'Item name exceeds maximum allowed column size'`. |
| `PRC_RECORD_OBSERVATION` | Integrity constraint (`ORA-02291` / `ORA-00001`), custom `-20010` validation failure | Raises `-20010` with the specific validation reason (missing dimension or duplicate country/item/element/unit/year observation). |
| `PRC_ADJUST_OBSERVATION_VALUE` | `NO_DATA_FOUND` (unknown `OBS_ID`), negative value (`-20011`) | Raises `-20012: Observation ID <id> does not exist; no update performed`. |
| `PRC_BULK_SYNC_STAGING` | `ORA-24381` (`FORALL ... SAVE EXCEPTIONS`), general `OTHERS` | Rolls back to savepoint and reports exact failing row count and error details cleanly via `DBMS_OUTPUT` / error parameter. |

---

### 5. Where should each COMMIT happen: inside the procedure or in the program that calls it? Why?

* **Single-operation procedures (`PRC_REGISTER_ITEM`, `PRC_RECORD_OBSERVATION`, `PRC_ADJUST_OBSERVATION_VALUE`) do NOT execute `COMMIT` internally.** Instead, they leave transaction control (`COMMIT` or `ROLLBACK`) to the **calling program or test harness**. This allows a caller to chain multiple steps together—such as registering a new commodity with `PRC_REGISTER_ITEM` and immediately recording its 2024 production and yield with `PRC_RECORD_OBSERVATION`—so that if the second step fails, the caller can `ROLLBACK` the entire unit of work cleanly.
* **Batch / savepoint-guarded procedures (`PRC_BULK_SYNC_STAGING`)** establish an explicit **`SAVEPOINT sp_before_bulk_sync`** at entry so that if a partial failure occurs mid-batch, the procedure rolls back cleanly to `sp_before_bulk_sync` and leaves `OBSERVATION` completely unchanged, while still letting the outer caller decide whether to commit a clean run.

---

### 6. What does each window-function result tell you about your business, and what decision could someone make from it?

1. **Commodity Production Ranking by Year (`01_wf_rank_top_crops_by_year.sql` — `RANK()` / `DENSE_RANK()`):**
   * *What it tells us:* Ranks Rwanda's agricultural commodities by tonnage (`t`) within each year (showing Bananas #1 at `2,437,236 t`, Sweet potatoes #2 at `1,398,268.09 t`, and Cassava #3 at `1,301,324.78 t` in 2024).
   * *Business decision:* Helps agricultural planners and AgroMarket buyers prioritize cold-chain storage, transport corridors, and market-day capacity for top-volume staple crops.
2. **Year-over-Year Commodity Growth (`02_wf_yoy_production_lag.sql` — `LAG()`):**
   * *What it tells us:* Places each commodity's 2022, 2023, and 2024 production side by side on the same row and calculates exact annual tonnage and percentage changes (e.g., Maize climbing from `458,522.08 t` → `508,491.97 t` → `627,086.15 t`, while Potatoes declined from `908,007.15 t` → `865,014 t` → `827,355.28 t`).
   * *Business decision:* Alerts agronomists and extension officers to investigate declining crops (like Potatoes) for seed quality or weather stress while scaling input supply chains for fast-growing crops (like Maize).
3. **Cumulative Multi-Year Production (`03_wf_running_total_production.sql` — `SUM() OVER (PARTITION BY item_name ORDER BY year_value)`):**
   * *What it tells us:* Accumulates total multi-year output across 2022–2024 for every commodity.
   * *Business decision:* Supports multi-year food-security reserve planning and regional export quota forecasting.
4. **Commodity Share of Annual National Tonnage (`04_wf_commodity_share_of_total.sql` — `RATIO_TO_REPORT()` / `SUM() OVER (PARTITION BY year_value)`):**
   * *What it tells us:* Shows each crop's percentage contribution to Rwanda's total annual agricultural tonnage (`9.30M t` in 2024), highlighting concentration risk (top 5 crops account for over 70% of total tonnage).
   * *Business decision:* Guides diversification grants and price-stabilization subsidies so market shocks in one staple do not destabilize national food supply.

---

### 7. How will you prove that every object you created compiled without errors?

1. **Immediate Compilation Check in SQL*Plus:** Every DDL/PL/SQL creation script ends with `SHOW ERRORS` so any compilation warning or line-number error prints immediately upon execution.
2. **Data Dictionary Verification Query (`USER_OBJECTS` & `USER_ERRORS`):** After running all scripts in `plsql/`, we execute a verification query (and capture its screenshot) confirming `STATUS = 'VALID'` and zero rows in `USER_ERRORS`:
   ```sql
   SELECT object_name, object_type, status
   FROM   user_objects
   WHERE  object_type IN ('FUNCTION', 'PROCEDURE', 'PACKAGE', 'PACKAGE BODY')
   ORDER  BY object_type, object_name;

   SELECT name, type, line, position, text
   FROM   user_errors
   ORDER  BY name, sequence;