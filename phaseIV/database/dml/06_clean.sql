/*
  Student: Claire
  Student ID: 28855
  Group: C
  Project: AgroMarket
  Script: 06_clean.sql - Clean and standardize staged FAOSTAT records
*/

ALTER SESSION SET CONTAINER = c_28855_claire_agromarket_db;
ALTER SESSION SET CURRENT_SCHEMA = claire_admin;

DROP TABLE stg_faostat_clean PURGE;

CREATE TABLE stg_faostat_clean TABLESPACE agromarket_data AS
SELECT DISTINCT
       TRIM(area_code_m49) AS country_code,
       INITCAP(TRIM(area_name)) AS country_name,
       TRIM(item_code_cpc) AS item_code,
       TRIM(item_name) AS item_name,
       TRIM(element_code) AS element_code,
       TRIM(element_name) AS element_name,
       TRIM(unit_name) AS unit_name,
       TO_NUMBER(TRIM(year_val) DEFAULT NULL ON CONVERSION ERROR) AS year_value,
       TO_NUMBER(TRIM(obs_value) DEFAULT NULL ON CONVERSION ERROR) AS value,
       TRIM(flag_code) AS flag_code,
       TRIM(note_text) AS note_text
FROM stg_faostat_raw
WHERE TRIM(area_name) IS NOT NULL
  AND TRIM(item_name) IS NOT NULL
  AND TRIM(element_name) IS NOT NULL
  AND TRIM(unit_name) IS NOT NULL
  AND TO_NUMBER(TRIM(year_val) DEFAULT NULL ON CONVERSION ERROR) BETWEEN 1900 AND 2100
  AND TO_NUMBER(TRIM(obs_value) DEFAULT NULL ON CONVERSION ERROR) IS NOT NULL;