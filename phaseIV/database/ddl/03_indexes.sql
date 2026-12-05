/*
  Student: Claire
  Student ID: 28855
  Group: C
  Project: AgroMarket
  Script: 03_indexes.sql - Create indexes in AGROMARKET_IDX with justifications
*/

ALTER SESSION SET CONTAINER = c_28855_claire_agromarket_db;

-- Foreign key indexes (speed up joins and avoid full-table scans/locks on parent operations)
CREATE INDEX idx_observation_country_id ON observation (country_id) TABLESPACE agromarket_idx;
-- Speeds up joins and lookups by country_id on OBSERVATION.

CREATE INDEX idx_observation_item_id ON observation (item_id) TABLESPACE agromarket_idx;
-- Speeds up joins and lookups by item_id on OBSERVATION.

CREATE INDEX idx_observation_element_id ON observation (element_id) TABLESPACE agromarket_idx;
-- Speeds up joins and lookups by element_id on OBSERVATION.

CREATE INDEX idx_observation_unit_id ON observation (unit_id) TABLESPACE agromarket_idx;
-- Speeds up joins and lookups by unit_id on OBSERVATION.

CREATE INDEX idx_observation_year_id ON observation (year_id) TABLESPACE agromarket_idx;
-- Speeds up joins and filtering by year_id on OBSERVATION.

-- Composite index for queries filtering/grouping by item and year together
CREATE INDEX idx_observation_item_year ON observation (item_id, year_id) TABLESPACE agromarket_idx;
-- Speeds up queries that filter or join on both item_id and year_id.

-- Function-based unique index for case-insensitive item names
CREATE UNIQUE INDEX idx_item_name_upper ON item (UPPER(item_name)) TABLESPACE agromarket_idx;
-- Enforces case-insensitive uniqueness and accelerates case-insensitive item lookups.

-- Verify indexes created in AGROMARKET_IDX
SET LINESIZE 140
COLUMN index_name FORMAT A28
COLUMN table_name FORMAT A15
SELECT index_name, table_name, tablespace_name, uniqueness
FROM user_indexes
WHERE tablespace_name = 'AGROMARKET_IDX'
ORDER BY table_name, index_name;