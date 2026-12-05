/*
  Student: Claire
  Student ID: 28855
  Group: C
  Project: AgroMarket
  Script: 01_create_tables.sql - Create normalized tables in AGROMARKET_DATA
*/

ALTER SESSION SET CONTAINER = c_28855_claire_agromarket_db;

-- 1. Parent table: COUNTRY
CREATE TABLE country (
  country_id   NUMBER(10)    NOT NULL,
  country_name VARCHAR2(100) NOT NULL
) TABLESPACE agromarket_data;

-- 2. Parent table: ITEM
CREATE TABLE item (
  item_id   NUMBER(10)    NOT NULL,
  item_name VARCHAR2(120) NOT NULL
) TABLESPACE agromarket_data;

-- 3. Parent table: ELEMENT
CREATE TABLE element (
  element_id   NUMBER(10)    NOT NULL,
  element_name VARCHAR2(120) NOT NULL
) TABLESPACE agromarket_data;

-- 4. Parent table: UNIT
CREATE TABLE unit (
  unit_id   NUMBER(10)   NOT NULL,
  unit_name VARCHAR2(50) NOT NULL
) TABLESPACE agromarket_data;

-- 5. Parent table: YEAR
CREATE TABLE year (
  year_id    NUMBER(10) NOT NULL,
  year_value NUMBER(4)  NOT NULL
) TABLESPACE agromarket_data;

-- 6. Child table: OBSERVATION
CREATE TABLE observation (
  observation_id NUMBER(10)    NOT NULL,
  country_id     NUMBER(10)    NOT NULL,
  item_id        NUMBER(10)    NOT NULL,
  element_id     NUMBER(10)    NOT NULL,
  unit_id        NUMBER(10)    NOT NULL,
  year_id        NUMBER(10)    NOT NULL,
  value          NUMBER(15,2)
) TABLESPACE agromarket_data;