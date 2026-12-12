/*
 * Student Name : Claire
 * Student ID   : 28855
 * Group        : Group C
 * Project Name : AgroMarket
 * Object       : PRC_RECORD_OBSERVATION (Procedure - IN, OUT, IN OUT)
 */
CREATE OR REPLACE PROCEDURE prc_record_observation (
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
  v_check_msg  VARCHAR2(400);
  v_dup_cnt    NUMBER;
  e_bad_input  EXCEPTION;
  e_dup_obs    EXCEPTION;
BEGIN
  v_check_msg := fn_validate_observation(
    p_country_name => p_country_name,
    p_item_name    => p_item_name,
    p_element_name => p_element_name,
    p_unit_name    => p_unit_name,
    p_year_value   => p_year_value,
    p_value        => p_value
  );

  IF v_check_msg <> 'VALID' THEN
    RAISE e_bad_input;
  END IF;

  SELECT country_id INTO v_country_id
  FROM   country
  WHERE  UPPER(TRIM(country_name)) = UPPER(TRIM(p_country_name));

  SELECT item_id INTO v_item_id
  FROM   item
  WHERE  UPPER(TRIM(item_name)) = UPPER(TRIM(p_item_name));

  SELECT element_id INTO v_element_id
  FROM   element
  WHERE  UPPER(TRIM(element_name)) = UPPER(TRIM(p_element_name));

  SELECT unit_id INTO v_unit_id
  FROM   unit
  WHERE  UPPER(TRIM(unit_name)) = UPPER(TRIM(p_unit_name));

  SELECT year_id INTO v_year_id
  FROM   year
  WHERE  year_value = p_year_value;

  SELECT COUNT(*)
  INTO   v_dup_cnt
  FROM   observation
  WHERE  country_id = v_country_id
    AND  item_id    = v_item_id
    AND  element_id = v_element_id
    AND  unit_id    = v_unit_id
    AND  year_id    = v_year_id;

  IF v_dup_cnt > 0 THEN
    RAISE e_dup_obs;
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
EXCEPTION
  WHEN e_bad_input THEN
    raise_application_error(-20021, v_check_msg);
  WHEN e_dup_obs THEN
    raise_application_error(
      -20022,
      'Observation already exists for ' || p_item_name || ' / ' || p_element_name || ' / ' || p_year_value || '.'
    );
  WHEN DUP_VAL_ON_INDEX THEN
    raise_application_error(
      -20023,
      'Duplicate observation key or ID prevented by unique constraint.'
    );
  WHEN OTHERS THEN
    raise_application_error(
      -20024,
      'Could not record observation: ' || SQLERRM
    );
END prc_record_observation;
/
SHOW ERRORS