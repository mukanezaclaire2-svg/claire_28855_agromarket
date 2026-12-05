/*
  Student: Claire
  Student ID: 28855
  Group: C
  Project: AgroMarket
  Script: 08_load_observations.sql - Load OBSERVATION from cleaned staging data
*/

ALTER SESSION SET CONTAINER = c_28855_claire_agromarket_db;
ALTER SESSION SET CURRENT_SCHEMA = claire_admin;

INSERT INTO observation (
  observation_id,
  country_id,
  item_id,
  element_id,
  unit_id,
  year_id,
  value
)
SELECT (SELECT NVL(MAX(observation_id), 0) FROM observation)
       + ROW_NUMBER() OVER (
         ORDER BY c.country_id, i.item_id, e.element_id, u.unit_id, y.year_id
       ),
       c.country_id,
       i.item_id,
       e.element_id,
       u.unit_id,
       y.year_id,
       src.value
FROM stg_faostat_clean src
JOIN country c ON c.country_name = src.country_name
JOIN item i    ON i.item_name = src.item_name
JOIN element e ON e.element_name = src.element_name
JOIN unit u    ON u.unit_name = src.unit_name
JOIN "YEAR" y  ON y.year_value = src.year_value;

COMMIT;