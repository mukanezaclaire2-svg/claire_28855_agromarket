/*
  Student: Claire
  Student ID: 28855
  Group: C
  Project: AgroMarket
  Script: 09_validate.sql - Validate row counts, joins, views, and constraints
*/

ALTER SESSION SET CONTAINER = c_28855_claire_agromarket_db;
ALTER SESSION SET CURRENT_SCHEMA = claire_admin;

SELECT 'STG_FAOSTAT_RAW' AS object_name, COUNT(*) AS row_cnt FROM stg_faostat_raw
UNION ALL
SELECT 'STG_FAOSTAT_CLEAN', COUNT(*) FROM stg_faostat_clean
UNION ALL
SELECT 'COUNTRY', COUNT(*) FROM country
UNION ALL
SELECT 'ITEM', COUNT(*) FROM item
UNION ALL
SELECT 'ELEMENT', COUNT(*) FROM element
UNION ALL
SELECT 'UNIT', COUNT(*) FROM unit
UNION ALL
SELECT 'YEAR', COUNT(*) FROM "YEAR"
UNION ALL
SELECT 'OBSERVATION', COUNT(*) FROM observation;

SELECT COUNT(*) AS unmatched_obs_cnt
FROM observation o
LEFT JOIN country c ON c.country_id = o.country_id
LEFT JOIN item i    ON i.item_id = o.item_id
LEFT JOIN element e ON e.element_id = o.element_id
LEFT JOIN unit u    ON u.unit_id = o.unit_id
LEFT JOIN "YEAR" y  ON y.year_id = o.year_id
WHERE c.country_id IS NULL
   OR i.item_id IS NULL
   OR e.element_id IS NULL
   OR u.unit_id IS NULL
   OR y.year_id IS NULL;

SELECT constraint_type, status, validated, COUNT(*) AS cnt
FROM all_constraints
WHERE owner = 'CLAIRE_ADMIN'
  AND table_name IN ('COUNTRY', 'ITEM', 'ELEMENT', 'UNIT', 'YEAR', 'OBSERVATION')
GROUP BY constraint_type, status, validated
ORDER BY constraint_type;