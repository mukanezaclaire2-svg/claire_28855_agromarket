/*
  Student: Claire
  Student ID: 28855
  Group: C
  Project: AgroMarket
  Script: 07_load_dimensions.sql - Load COUNTRY, ITEM, ELEMENT, UNIT, and YEAR
*/

ALTER SESSION SET CONTAINER = c_28855_claire_agromarket_db;
ALTER SESSION SET CURRENT_SCHEMA = claire_admin;

-- 1. COUNTRY
INSERT INTO country (country_id, country_name)
SELECT (SELECT NVL(MAX(country_id), 0) FROM country)
       + ROW_NUMBER() OVER (ORDER BY country_name),
       country_name
FROM (
  SELECT DISTINCT country_name
  FROM stg_faostat_clean src
  WHERE country_name IS NOT NULL
    AND NOT EXISTS (
      SELECT 1
      FROM country tgt
      WHERE tgt.country_name = src.country_name
    )
);

-- 2. ITEM
INSERT INTO item (item_id, item_name)
SELECT (SELECT NVL(MAX(item_id), 0) FROM item)
       + ROW_NUMBER() OVER (ORDER BY item_name),
       item_name
FROM (
  SELECT DISTINCT item_name
  FROM stg_faostat_clean src
  WHERE item_name IS NOT NULL
    AND NOT EXISTS (
      SELECT 1
      FROM item tgt
      WHERE tgt.item_name = src.item_name
    )
);

-- 3. ELEMENT
INSERT INTO element (element_id, element_name)
SELECT (SELECT NVL(MAX(element_id), 0) FROM element)
       + ROW_NUMBER() OVER (ORDER BY element_name),
       element_name
FROM (
  SELECT DISTINCT element_name
  FROM stg_faostat_clean src
  WHERE element_name IS NOT NULL
    AND NOT EXISTS (
      SELECT 1
      FROM element tgt
      WHERE tgt.element_name = src.element_name
    )
);

-- 4. UNIT
INSERT INTO unit (unit_id, unit_name)
SELECT (SELECT NVL(MAX(unit_id), 0) FROM unit)
       + ROW_NUMBER() OVER (ORDER BY unit_name),
       unit_name
FROM (
  SELECT DISTINCT unit_name
  FROM stg_faostat_clean src
  WHERE unit_name IS NOT NULL
    AND NOT EXISTS (
      SELECT 1
      FROM unit tgt
      WHERE tgt.unit_name = src.unit_name
    )
);

-- 5. YEAR
INSERT INTO "YEAR" (year_id, year_value)
SELECT (SELECT NVL(MAX(year_id), 0) FROM "YEAR")
       + ROW_NUMBER() OVER (ORDER BY year_value),
       year_value
FROM (
  SELECT DISTINCT year_value
  FROM stg_faostat_clean src
  WHERE year_value IS NOT NULL
    AND NOT EXISTS (
      SELECT 1
      FROM "YEAR" tgt
      WHERE tgt.year_value = src.year_value
    )
);

COMMIT;