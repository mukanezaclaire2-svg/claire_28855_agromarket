/*
 * Student Name : Claire
 * Student ID   : 28855
 * Group        : Group C
 * Project Name : AgroMarket
 * Object       : PKG_AGROMARKET_MGR (Package Body with Private Helpers)
 */
CREATE OR REPLACE PACKAGE BODY pkg_agromarket_mgr AS

  -- Private helper 1: standardize string input
  FUNCTION priv_normalize_text (
    p_text IN VARCHAR2
  ) RETURN VARCHAR2
  IS
  BEGIN
    RETURN UPPER(TRIM(p_text));
  END priv_normalize_text;

 -- Private helper 2: resolve all 5 foreign keys for an observation
  PROCEDURE priv_resolve_dimensions (
    p_country_name IN  country.country_name%TYPE,
    p_item_name    IN  item.item_name%TYPE,
    p_element_name IN  element.element_name%TYPE,
    p_unit_name    IN  unit.unit_name%TYPE,
    p_year_value   IN  year.year_value%TYPE,
    p_country_id   OUT country.country_id%TYPE,
    p_item_id      OUT item.item_id%TYPE,
    p_element_id   OUT element.element_id%TYPE,
    p_unit_id      OUT unit.unit_id%TYPE,
    p_year_id      OUT year.year_id%TYPE
  )
  IS
    v_country_clean VARCHAR2(200);
    v_item_clean    VARCHAR2(200);
    v_element_clean VARCHAR2(200);
    v_unit_clean    VARCHAR2(200);
  BEGIN
    v_country_clean := priv_normalize_text(NVL(p_country_name, c_default_country));
    v_item_clean    := priv_normalize_text(p_item_name);
    v_element_clean := priv_normalize_text(p_element_name);
    v_unit_clean    := priv_normalize_text(p_unit_name);

    SELECT country_id INTO p_country_id
    FROM   country
    WHERE  UPPER(TRIM(country_name)) = v_country_clean;

    SELECT item_id INTO p_item_id
    FROM   item
    WHERE  UPPER(TRIM(item_name)) = v_item_clean;

    SELECT element_id INTO p_element_id
    FROM   element
    WHERE  UPPER(TRIM(element_name)) = v_element_clean;

    SELECT unit_id INTO p_unit_id
    FROM   unit
    WHERE  UPPER(TRIM(unit_name)) = v_unit_clean;

    SELECT year_id INTO p_year_id
    FROM   year
    WHERE  year_value = p_year_value;
  END priv_resolve_dimensions;
  -- Public function 1: standard item lookup
  FUNCTION get_item_id (
    p_item_name IN item.item_name%TYPE
  ) RETURN item.item_id%TYPE
  IS
  BEGIN
    RETURN fn_get_item_id(p_item_name => p_item_name);
  END get_item_id;

  -- Public function 1 (Overloaded): lookup with optional auto-registration
  FUNCTION get_item_id (
    p_item_name         IN item.item_name%TYPE,
    p_create_if_missing IN BOOLEAN
  ) RETURN item.item_id%TYPE
  IS
    v_item_id    item.item_id%TYPE;
    v_status_msg VARCHAR2(200);
    v_tag        VARCHAR2(100) := 'PKG_LOOKUP';
  BEGIN
    v_item_id := fn_get_item_id(p_item_name => p_item_name);
    IF v_item_id IS NULL AND NVL(p_create_if_missing, FALSE) THEN
      prc_register_item(
        p_item_name  => p_item_name,
        p_item_id    => v_item_id,
        p_status_msg => v_status_msg,
        p_source_tag => v_tag
      );
    END IF;
    RETURN v_item_id;
  END get_item_id;

  -- Public function 2: YoY growth percentage
  FUNCTION calc_yoy_growth (
    p_item_name    IN item.item_name%TYPE,
    p_element_name IN element.element_name%TYPE,
    p_unit_name    IN unit.unit_name%TYPE,
    p_prev_year    IN year.year_value%TYPE,
    p_curr_year    IN year.year_value%TYPE
  ) RETURN NUMBER
  IS
  BEGIN
    RETURN fn_calc_yoy_growth(
      p_item_name    => p_item_name,
      p_element_name => p_element_name,
      p_unit_name    => p_unit_name,
      p_prev_year    => p_prev_year,
      p_curr_year    => p_curr_year
    );
  END calc_yoy_growth;

  -- Public function 3: derived yield in kg/ha
  FUNCTION calc_yield_kg_ha (
    p_production_tonnes IN observation.value%TYPE,
    p_area_hectares     IN observation.value%TYPE
  ) RETURN NUMBER
  IS
  BEGIN
    RETURN fn_calc_yield_from_prod_area(
      p_production_tonnes => p_production_tonnes,
      p_area_hectares     => p_area_hectares
    );
  END calc_yield_kg_ha;

  -- Public procedure 1: register item
  PROCEDURE register_item (
    p_item_name  IN     item.item_name%TYPE,
    p_item_id    OUT    item.item_id%TYPE,
    p_status_msg OUT    VARCHAR2,
    p_source_tag IN OUT VARCHAR2
  )
  IS
  BEGIN
    prc_register_item(
      p_item_name  => p_item_name,
      p_item_id    => p_item_id,
      p_status_msg => p_status_msg,
      p_source_tag => p_source_tag
    );
  END register_item;

  -- Public procedure 2: validate and insert observation using private resolver
  PROCEDURE record_observation (
    p_country_name IN     country.country_name%TYPE,
    p_item_name    IN     item.item_name%TYPE,
    p_element_name IN     element.element_name%TYPE,
    p_unit_name    IN     unit.unit_name%TYPE,
    p_year_value   IN     year.year_value%TYPE,
    p_value        IN     observation.value%TYPE,
    p_obs_id       OUT    observation.observation_id%TYPE,
    p_batch_count  IN OUT NUMBER
  )
  IS
    v_country_id country.country_id%TYPE;
    v_item_id    item.item_id%TYPE;
    v_element_id element.element_id%TYPE;
    v_unit_id    unit.unit_id%TYPE;
    v_year_id    year.year_id%TYPE;
    v_valid_msg  VARCHAR2(400);
    v_dup_cnt    NUMBER;
  BEGIN
    v_valid_msg := fn_validate_observation(
      p_country_name => NVL(p_country_name, c_default_country),
      p_item_name    => p_item_name,
      p_element_name => p_element_name,
      p_unit_name    => p_unit_name,
      p_year_value   => p_year_value,
      p_value        => p_value
    );

    IF v_valid_msg <> 'VALID' THEN
      raise_application_error(-20051, v_valid_msg);
    END IF;

    priv_resolve_dimensions(
      p_country_name => p_country_name,
      p_item_name    => p_item_name,
      p_element_name => p_element_name,
      p_unit_name    => p_unit_name,
      p_year_value   => p_year_value,
      p_country_id   => v_country_id,
      p_item_id      => v_item_id,
      p_element_id   => v_element_id,
      p_unit_id      => v_unit_id,
      p_year_id      => v_year_id
    );

    SELECT COUNT(*)
    INTO   v_dup_cnt
    FROM   observation
    WHERE  country_id = v_country_id
      AND  item_id    = v_item_id
      AND  element_id = v_element_id
      AND  unit_id    = v_unit_id
      AND  year_id    = v_year_id;

    IF v_dup_cnt > 0 THEN
      raise_application_error(-20052, 'Duplicate observation prevented in PKG_AGROMARKET_MGR.');
    END IF;

    SELECT NVL(MAX(observation_id), 0) + 1
    INTO   p_obs_id
    FROM   observation;

    INSERT INTO observation (
      observation_id, country_id, item_id, element_id, unit_id, year_id, value
    ) VALUES (
      p_obs_id, v_country_id, v_item_id, v_element_id, v_unit_id, v_year_id, p_value
    );

    p_batch_count := NVL(p_batch_count, 0) + 1;
  END record_observation;

  -- Public procedure 3: adjust observation value
  PROCEDURE adjust_observation_value (
    p_obs_id     IN     observation.observation_id%TYPE,
    p_new_value  IN     observation.value%TYPE,
    p_old_value  OUT    observation.value%TYPE,
    p_audit_note IN OUT VARCHAR2
  )
  IS
  BEGIN
    prc_adjust_observation_value(
      p_obs_id     => p_obs_id,
      p_new_value  => p_new_value,
      p_old_value  => p_old_value,
      p_audit_note => p_audit_note
    );
  END adjust_observation_value;

  -- Public procedure 4: bulk sync staging
  PROCEDURE bulk_sync_staging (
    p_year_filter IN     year.year_value%TYPE DEFAULT NULL,
    p_inserted_ct OUT    NUMBER,
    p_summary_msg IN OUT VARCHAR2
  )
  IS
  BEGIN
    prc_bulk_sync_staging(
      p_year_filter => p_year_filter,
      p_inserted_ct => p_inserted_ct,
      p_summary_msg => p_summary_msg
    );
  END bulk_sync_staging;

END pkg_agromarket_mgr;
/
SHOW ERRORS