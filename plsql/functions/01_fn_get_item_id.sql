/*
 * Student Name : Claire
 * Student ID   : 28855
 * Group        : Group C
 * Project Name : AgroMarket
 * Object       : FN_GET_ITEM_ID (Lookup Function)
 */
CREATE OR REPLACE FUNCTION fn_get_item_id (
  p_item_name IN item.item_name%TYPE
) RETURN item.item_id%TYPE
IS
  v_clean_name item.item_name%TYPE;
  v_item_id    item.item_id%TYPE;
  e_dup_item   EXCEPTION;
  PRAGMA EXCEPTION_INIT(e_dup_item, -1422); -- TOO_MANY_ROWS
BEGIN
  v_clean_name := TRIM(p_item_name);
  IF v_clean_name IS NULL THEN
    RETURN NULL;
  END IF;

  SELECT item_id
  INTO   v_item_id
  FROM   item
  WHERE  UPPER(TRIM(item_name)) = UPPER(v_clean_name);

  RETURN v_item_id;
EXCEPTION
  WHEN NO_DATA_FOUND THEN
    RETURN NULL;
  WHEN e_dup_item THEN
    raise_application_error(
      -20001,
      'Multiple items matched "' || v_clean_name || '"; resolve duplicate ITEM_NAME rows first.'
    );
  WHEN OTHERS THEN
    raise_application_error(
      -20002,
      'Error looking up item "' || v_clean_name || '": ' || SQLERRM
    );
END fn_get_item_id;
/
SHOW ERRORS