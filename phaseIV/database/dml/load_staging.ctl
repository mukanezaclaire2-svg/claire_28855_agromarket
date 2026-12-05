OPTIONS (SKIP=1)
LOAD DATA
INFILE 'C:\Users\PC\Downloads\FAOSTAT_Rwanda_Agriculture_2022_2024.csv.csv'
BADFILE 'C:\agromarket\database\dml\load_staging.bad'
DISCARDFILE 'C:\agromarket\database\dml\load_staging.dsc'
INTO TABLE stg_faostat_raw
APPEND
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
TRAILING NULLCOLS
(
  domain_code,
  domain_name,
  area_code_m49,
  area_name,
  element_code,
  element_name,
  item_code_cpc,
  item_name,
  year_code,
  year_val,
  unit_name,
  obs_value,
  flag_code,
  flag_description,
  note_text
)