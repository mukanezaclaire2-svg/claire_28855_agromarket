/*
  Student: Claire
  Student ID: 28855
  Group: C
  Project: AgroMarket
  Script: 02_constraints.sql - Add named PK, UQ, CK, and FK constraints and verify status
*/

ALTER SESSION SET CONTAINER = c_28855_claire_agromarket_db;

-- Primary Keys
ALTER TABLE country ADD CONSTRAINT pk_country PRIMARY KEY (country_id) ENABLE VALIDATE;
ALTER TABLE item ADD CONSTRAINT pk_item PRIMARY KEY (item_id) ENABLE VALIDATE;
ALTER TABLE element ADD CONSTRAINT pk_element PRIMARY KEY (element_id) ENABLE VALIDATE;
ALTER TABLE unit ADD CONSTRAINT pk_unit PRIMARY KEY (unit_id) ENABLE VALIDATE;
ALTER TABLE year ADD CONSTRAINT pk_year PRIMARY KEY (year_id) ENABLE VALIDATE;
ALTER TABLE observation ADD CONSTRAINT pk_observation PRIMARY KEY (observation_id) ENABLE VALIDATE;

-- Unique Constraints
ALTER TABLE country ADD CONSTRAINT uq_country_name UNIQUE (country_name) ENABLE VALIDATE;
ALTER TABLE item ADD CONSTRAINT uq_item_name UNIQUE (item_name) ENABLE VALIDATE;
ALTER TABLE element ADD CONSTRAINT uq_element_name UNIQUE (element_name) ENABLE VALIDATE;
ALTER TABLE unit ADD CONSTRAINT uq_unit_name UNIQUE (unit_name) ENABLE VALIDATE;
ALTER TABLE year ADD CONSTRAINT uq_year_value UNIQUE (year_value) ENABLE VALIDATE;
ALTER TABLE observation ADD CONSTRAINT uq_observation_grain
  UNIQUE (country_id, item_id, element_id, unit_id, year_id) ENABLE VALIDATE;

-- Check Constraints
ALTER TABLE year ADD CONSTRAINT ck_year_value
  CHECK (year_value BETWEEN 1900 AND 2100) ENABLE VALIDATE;
ALTER TABLE observation ADD CONSTRAINT ck_observation_value
  CHECK (value >= 0) ENABLE VALIDATE;

-- Foreign Keys (NO ACTION is Oracle's default when no ON DELETE clause is specified)
ALTER TABLE observation ADD CONSTRAINT fk_observation_country
  FOREIGN KEY (country_id) REFERENCES country (country_id) ENABLE VALIDATE;
ALTER TABLE observation ADD CONSTRAINT fk_observation_item
  FOREIGN KEY (item_id) REFERENCES item (item_id) ENABLE VALIDATE;
ALTER TABLE observation ADD CONSTRAINT fk_observation_element
  FOREIGN KEY (element_id) REFERENCES element (element_id) ENABLE VALIDATE;
ALTER TABLE observation ADD CONSTRAINT fk_observation_unit
  FOREIGN KEY (unit_id) REFERENCES unit (unit_id) ENABLE VALIDATE;
ALTER TABLE observation ADD CONSTRAINT fk_observation_year
  FOREIGN KEY (year_id) REFERENCES year (year_id) ENABLE VALIDATE;

-- Verify all constraints are ENABLED and VALIDATED
SET LINESIZE 140
COLUMN constraint_name FORMAT A28
COLUMN table_name FORMAT A15
SELECT constraint_name, constraint_type, table_name, status, validated
FROM user_constraints
ORDER BY table_name, constraint_type, constraint_name;