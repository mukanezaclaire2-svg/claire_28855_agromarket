/*
 * Student Name : Claire
 * Student ID   : 28855
 * Group        : Group C
 * Project Name : AgroMarket
 * Object       : PKG_AGROMARKET_MGR (Package Specification)
 */
CREATE OR REPLACE PACKAGE pkg_agromarket_mgr AS

  -- Package-level constants and custom exceptions
  c_default_country CONSTANT country.country_name%TYPE := 'Rwanda';
  e_invalid_obs     EXCEPTION;
  PRAGMA EXCEPTION_INIT(e_invalid_obs, -20051);

  -- Public functions (including overloaded get_item_id)
  FUNCTION get_item_id (
    p_item_name IN item.item_name%TYPE
  ) RETURN item.item_id%TYPE;

  FUNCTION get_item_id (
    p_item_name    IN item.item_name%TYPE,
    p_create_if_missing IN BOOLEAN
  ) RETURN item.item_id%TYPE;

  FUNCTION calc_yoy_growth (
    p_item_name    IN item.item_name%TYPE,
    p_element_name IN element.element_name%TYPE,
    p_unit_name    IN unit.unit_name%TYPE,
    p_prev_year    IN year.year_value%TYPE,
    p_curr_year    IN year.year_value%TYPE
  ) RETURN NUMBER;

  FUNCTION calc_yield_kg_ha (
    p_production_tonnes IN observation.value%TYPE,
    p_area_hectares     IN observation.value%TYPE
  ) RETURN NUMBER;

  -- Public procedures
  PROCEDURE register_item (
    p_item_name  IN     item.item_name%TYPE,
    p_item_id    OUT    item.item_id%TYPE,
    p_status_msg OUT    VARCHAR2,
    p_source_tag IN OUT VARCHAR2
  );

  PROCEDURE record_observation (
    p_country_name IN     country.country_name%TYPE,
    p_item_name    IN     item.item_name%TYPE,
    p_element_name IN     element.element_name%TYPE,
    p_unit_name    IN     unit.unit_name%TYPE,
    p_year_value   IN     year.year_value%TYPE,
    p_value        IN     observation.value%TYPE,
    p_obs_id       OUT    observation.observation_id%TYPE,
    p_batch_count  IN OUT NUMBER
  );

  PROCEDURE adjust_observation_value (
    p_obs_id     IN     observation.observation_id%TYPE,
    p_new_value  IN     observation.value%TYPE,
    p_old_value  OUT    observation.value%TYPE,
    p_audit_note IN OUT VARCHAR2
  );

  PROCEDURE bulk_sync_staging (
    p_year_filter IN     year.year_value%TYPE DEFAULT NULL,
    p_inserted_ct OUT    NUMBER,
    p_summary_msg IN OUT VARCHAR2
  );

END pkg_agromarket_mgr;
/
SHOW ERRORS