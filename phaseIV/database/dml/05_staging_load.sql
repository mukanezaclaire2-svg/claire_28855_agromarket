/*
  Student: Claire
  Student ID: 28855
  Group: C
  Project: AgroMarket
  Script: 05_staging_load.sql - Create text-based staging table for FAOSTAT CSV
*/

ALTER SESSION SET CONTAINER = c_28855_claire_agromarket_db;
ALTER SESSION SET CURRENT_SCHEMA = claire_admin;

DROP TABLE stg_faostat_raw PURGE;

CREATE TABLE stg_faostat_raw (
  domain_code      VARCHAR2(50),
  domain_name      VARCHAR2(200),
  area_code_m49    VARCHAR2(50),
  area_name        VARCHAR2(200),
  element_code     VARCHAR2(50),
  element_name     VARCHAR2(200),
  item_code_cpc    VARCHAR2(50),
  item_name        VARCHAR2(200),
  year_code        VARCHAR2(50),
  year_val         VARCHAR2(50),
  unit_name        VARCHAR2(100),
  obs_value        VARCHAR2(100),
  flag_code        VARCHAR2(50),
  flag_description VARCHAR2(250),
  note_text        VARCHAR2(4000)
) TABLESPACE agromarket_data;