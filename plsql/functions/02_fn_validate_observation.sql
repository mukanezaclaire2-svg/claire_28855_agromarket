/*
 * Student Name : Claire
 * Student ID   : 28855
 * Group        : Group C
 * Project Name : AgroMarket
 * Object       : FN_CALC_YOY_GROWTH (Calculation Function)
 */
CREATE OR REPLACE FUNCTION fn_calc_yoy_growth (
  p_item_name    IN item.item_name%TYPE,
  p_element_name IN element.element_name%TYPE,
  p_unit_name    IN unit.unit_name%TYPE,
  p_prev_year    IN year.year_value%TYPE,
  p_curr_year    IN year.year_value%TYPE
) RETURN NUMBER
IS
  v_prev_val observation.value%TYPE;
  v_curr_val observation.value%TYPE;
BEGIN
  SELECT o.value
  INTO   v_prev_val
  FROM   observation o
  JOIN   item    i ON i.item_id    = o.item_id
  JOIN   element e ON e.element_id = o.element_id
  JOIN   unit    u ON u.unit_id    = o.unit_id
  JOIN   year    y ON y.year_id    = o.year_id
  WHERE  UPPER(TRIM(i.item_name))    = UPPER(TRIM(p_item_name))
    AND  UPPER(TRIM(e.element_name)) = UPPER(TRIM(p_element_name))
    AND  UPPER(TRIM(u.unit_name))    = UPPER(TRIM(p_unit_name))
    AND  y.year_value                = p_prev_year;

  SELECT o.value
  INTO   v_curr_val
  FROM   observation o
  JOIN   item    i ON i.item_id    = o.item_id
  JOIN   element e ON e.element_id = o.element_id
  JOIN   unit    u ON u.unit_id    = o.unit_id
  JOIN   year    y ON y.year_id    = o.year_id
  WHERE  UPPER(TRIM(i.item_name))    = UPPER(TRIM(p_item_name))
    AND  UPPER(TRIM(e.element_name)) = UPPER(TRIM(p_element_name))
    AND  UPPER(TRIM(u.unit_name))    = UPPER(TRIM(p_unit_name))
    AND  y.year_value                = p_curr_year;

  IF v_prev_val IS NULL OR v_prev_val = 0 THEN
    RETURN NULL;
  END IF;

  RETURN ROUND(((v_curr_val - v_prev_val) / v_prev_val) * 100, 2);
EXCEPTION
  WHEN NO_DATA_FOUND THEN
    RETURN NULL;
  WHEN ZERO_DIVIDE THEN
    RETURN NULL;
  WHEN OTHERS THEN
    raise_application_error(-20003, 'Error calculating YoY growth: ' || SQLERRM);
END fn_calc_yoy_growth;
/
SHOW ERRORS