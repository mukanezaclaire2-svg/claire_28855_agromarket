/*
  Student: Claire
  Student ID: 28855
  Group: C
  Project: AgroMarket
  Script: 04_views.sql - Create reporting, summary, and protected views
*/

ALTER SESSION SET CONTAINER = c_28855_claire_agromarket_db;
ALTER SESSION SET CURRENT_SCHEMA = claire_admin;

CREATE OR REPLACE VIEW vw_agriculture_observations AS
SELECT o.observation_id,
       c.country_name,
       i.item_name,
       e.element_name,
       u.unit_name,
       y.year_value,
       o.value
FROM observation o
JOIN country c ON c.country_id = o.country_id
JOIN item i    ON i.item_id = o.item_id
JOIN element e ON e.element_id = o.element_id
JOIN unit u    ON u.unit_id = o.unit_id
JOIN "YEAR" y  ON y.year_id = o.year_id;

CREATE OR REPLACE VIEW vw_element_year_summary AS
SELECT y.year_value,
       e.element_name,
       u.unit_name,
       COUNT(*) AS total_observations,
       SUM(o.value) AS total_value
FROM observation o
JOIN element e ON e.element_id = o.element_id
JOIN unit u    ON u.unit_id = o.unit_id
JOIN "YEAR" y  ON y.year_id = o.year_id
GROUP BY y.year_value, e.element_name, u.unit_name;

CREATE OR REPLACE VIEW vw_rwanda_production_ro AS
SELECT o.observation_id,
       c.country_name,
       i.item_name,
       e.element_name,
       u.unit_name,
       y.year_value,
       o.value
FROM observation o
JOIN country c ON c.country_id = o.country_id
JOIN item i    ON i.item_id = o.item_id
JOIN element e ON e.element_id = o.element_id
JOIN unit u    ON u.unit_id = o.unit_id
JOIN "YEAR" y  ON y.year_id = o.year_id
WHERE c.country_name = 'Rwanda'
  AND e.element_name = 'Production'
WITH READ ONLY;