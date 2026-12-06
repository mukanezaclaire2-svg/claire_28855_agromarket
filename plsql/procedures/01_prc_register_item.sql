/*
 * Student Name : Claire
 * Student ID   : 28855
 * Group        : Group C
 * Project Name : AgroMarket
 * Object       : PRC_REGISTER_ITEM (Procedure - IN, OUT, IN OUT)
 */
CREATE OR REPLACE PROCEDURE prc_register_item (
  p_item_name  IN     item.item_name%TYPE,
  p_item_id    OUT    item.item_id%TYPE,
  p_status_msg OUT    VARCHAR2,
  p_source_tag IN OUT VARCHAR2
)
IS
  v_clean_name item.item_name%TYPE;
  v_next_id    item.item_id%TYPE;
  e_empty_name EXCEPTION;
BEGIN
  v_clean_name := TRIM(p_item_name);
  IF v_clean_name IS NULL THEN
    RAISE e_empty_name;
  END IF;

  SELECT item_id
  INTO   p_item_id
  FROM   item
  WHERE  UPPER(TRIM(item_name)) = UPPER(v_clean_name);

  p_status_msg := 'INFO: Item already exists with ITEM_ID ' || p_item_id || '.';
  p_source_tag := NVL(p_source_tag, 'MANUAL') || '->EXISTS_IN_ITEM';
EXCEPTION
  WHEN NO_DATA_FOUND THEN
    SELECT NVL(MAX(item_id), 0) + 1
    INTO   v_next_id
    FROM   item;

    INSERT INTO item (item_id, item_name)
    VALUES (v_next_id, v_clean_name);

    p_item_id    := v_next_id;
    p_status_msg := 'SUCCESS: Inserted new item with ITEM_ID ' || v_next_id || '.';
    p_source_tag := NVL(p_source_tag, 'MANUAL') || '->INSERTED_NEW';
  WHEN TOO_MANY_ROWS THEN
    raise_application_error(
      -20011,
      'Duplicate ITEM_NAME entries exist for "' || v_clean_name || '".'
    );
  WHEN e_empty_name THEN
    raise_application_error(
      -20012,
      'Item name cannot be empty or whitespace only.'
    );
  WHEN VALUE_ERROR THEN
    raise_application_error(
      -20013,
      'Item name or status value exceeds column/variable size limit.'
    );
  WHEN OTHERS THEN
    raise_application_error(
      -20014,
      'Failed to register item "' || v_clean_name || '": ' || SQLERRM
    );
END prc_register_item;
/
SHOW ERRORS