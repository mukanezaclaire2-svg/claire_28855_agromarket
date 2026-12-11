/*
 * Student Name : Claire
 * Student ID   : 28855
 * Group        : Group C
 * Project Name : AgroMarket
 * Script       : 01_test_functions_and_package.sql
 */
SET SERVEROUTPUT ON SIZE UNLIMITED

DECLARE
  v_item_id      item.item_id%TYPE;
  v_pkg_item_id  item.item_id%TYPE;
  v_valid_status VARCHAR2(400);
  v_yoy_growth   NUMBER;
  v_yield_kg_ha  NUMBER;
  v_sample_item  item.item_name%TYPE;
  v_sample_elem  element.element_name%TYPE;
  v_sample_unit  unit.unit_name%TYPE;
BEGIN
  DBMS_OUTPUT.PUT_LINE('=== 1. TESTING FUNCTIONS & PACKAGE ===');

  SELECT item_name
  INTO   v_sample_item
  FROM   item
  WHERE  ROWNUM = 1;

  v_item_id     := fn_get_item_id(v_sample_item);
  v_pkg_item_id := pkg_agromarket_mgr.get_item_id(v_sample_item);
  DBMS_OUTPUT.PUT_LINE('Item "' || v_sample_item || '" -> FN ID=' || v_item_id || ', PKG ID=' || v_pkg_item_id);

  -- Non-existent item lookup returns NULL
  DBMS_OUTPUT.PUT_LINE('Missing item lookup -> ' || NVL(TO_CHAR(fn_get_item_id('NON_EXISTENT_CROP_XYZ')), 'NULL'));

  -- Validation function check (using a real row if present)
  BEGIN
    SELECT c.country_name, i.item_name, e.element_name, u.unit_name, y.year_value
    INTO   v_sample_item, v_sample_item, v_sample_elem, v_sample_unit, v_yoy_growth
    FROM   observation o
    JOIN   country     c ON c.country_id = o.country_id
    JOIN   item        i ON i.item_id    = o.item_id
    JOIN   element     e ON e.element_id = o.element_id
    JOIN   unit        u ON u.unit_id    = o.unit_id
    JOIN   year        y ON y.year_id    = o.year_id
    WHERE  ROWNUM = 1;

    v_valid_status := fn_validate_observation(
      p_country_name => 'Rwanda',
      p_item_name    => v_sample_item,
      p_element_name => v_sample_elem,
      p_unit_name    => v_sample_unit,
      p_year_value   => v_yoy_growth,
      p_value        => 125.5
    );
    DBMS_OUTPUT.PUT_LINE('Validation check -> ' || v_valid_status);
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      DBMS_OUTPUT.PUT_LINE('Validation check -> skipped (no observation rows)');
  END;

  -- Negative value validation check
  v_valid_status := fn_validate_observation(
    p_country_name => 'Rwanda',
    p_item_name    => v_sample_item,
    p_element_name => 'Production',
    p_unit_name    => 'tonnes',
    p_year_value   => 2024,
    p_value        => -10
  );
  DBMS_OUTPUT.PUT_LINE('Negative value check -> ' || v_valid_status);

  -- Yield calculation test (e.g., 500 tonnes over 250 ha = 2000 kg/ha)
  v_yield_kg_ha := fn_calc_yield_from_prod_area(500, 250);
  DBMS_OUTPUT.PUT_LINE('Yield (500t / 250ha) -> ' || v_yield_kg_ha || ' kg/ha');

  -- YoY growth test (2023 vs 2024)
  v_yoy_growth := pkg_agromarket_mgr.calc_yoy_growth(
    p_item_name    => v_sample_item,
    p_element_name => 'Production',
    p_unit_name    => 'tonnes',
    p_prev_year    => 2023,
    p_curr_year    => 2024
  );
  DBMS_OUTPUT.PUT_LINE('YoY growth (2023->2024) -> ' || NVL(TO_CHAR(v_yoy_growth), 'NULL (no pair/zero)') || '%');
END;
/
