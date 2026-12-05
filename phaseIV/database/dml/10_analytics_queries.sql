/*
  Student: Claire
  Student ID: 28855
  Group: C
  Project: AgroMarket
  Script: 10_analytics_queries.sql - Analytical queries on AgroMarket views
*/

ALTER SESSION SET CONTAINER = c_28855_claire_agromarket_db;
ALTER SESSION SET CURRENT_SCHEMA = claire_admin;

SET PAGESIZE 100
SET LINESIZE 140
COLUMN item_name FORMAT A40
COLUMN element_name FORMAT A25
COLUMN unit_name FORMAT A15

-- 1. Summary by Year and Element using VW_ELEMENT_YEAR_SUMMARY
SELECT year_value,
       element_name,
       unit_name,
       total_observations,
       ROUND(total_value, 2) AS total_value
FROM vw_element_year_summary
ORDER BY year_value, element_name;

-- 2. Top 10 Agricultural Items by Production Volume in 2024 (Read-Only View)
SELECT item_name,
       unit_name,
       year_value,
       value AS production_value
FROM vw_rwanda_production_ro
WHERE year_value = 2024
  AND unit_name = 't'
ORDER BY value DESC
FETCH FIRST 10 ROWS ONLY;

-- 3. Year-over-Year Production Comparison (2022 vs 2024) using VW_AGRICULTURE_OBSERVATIONS
SELECT item_name,
       MAX(CASE WHEN year_value = 2022 THEN value END) AS prod_2022,
       MAX(CASE WHEN year_value = 2023 THEN value END) AS prod_2023,
       MAX(CASE WHEN year_value = 2024 THEN value END) AS prod_2024
FROM vw_agriculture_observations
WHERE element_name = 'Production'
  AND unit_name = 't'
GROUP BY item_name
ORDER BY prod_2024 DESC NULLS LAST
FETCH FIRST 10 ROWS ONLY;

-- 4. Verify Read-Only Enforcement on VW_RWANDA_PRODUCTION_RO (Expected: ORA-42399)
DELETE FROM vw_rwanda_production_ro WHERE ROWNUM = 1;