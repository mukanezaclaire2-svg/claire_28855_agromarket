/*
 * Student Name : Claire
 * Student ID   : 28855
 * Group        : Group C
 * Project Name : AgroMarket
 * Script       : 02_test_procedures_and_rollback.sql
 */
SET SERVEROUTPUT ON SIZE UNLIMITED

DECLARE
  v_before_items NUMBER;
  v_before_obs   NUMBER;
  v_after_rb_obs NUMBER;
  v_new_item_id  item.item_id%TYPE;
  v_status_msg   VARCHAR2(400);
  v_source_tag   VARCHAR2(200) := 'TEST_HARNESS';
  v_obs_id       observation.observation_id%TYPE;
  v_batch_cnt    NUMBER := 0;
  v_old_val      observation.value%TYPE;
  v_audit_note   VARCHAR2(400) := 'TEST_ADJUST';
  v_ins_cnt      NUMBER;
  v_sync_msg     VARCHAR2(400) := 'TEST_SYNC';
BEGIN
  DBMS_OUTPUT.PUT_LINE('=== 2. TESTING PROCEDURES & ROLLBACK PROOF ===');

  SELECT COUNT(*) INTO v_before_items FROM item;
  SELECT COUNT(*) INTO v_before_obs   FROM observation;
  DBMS_OUTPUT.PUT_LINE('Baseline counts -> ITEM=' || v_before_items || ', OBSERVATION=' || v_before_obs);

  -- Create outer savepoint before mutating test calls
  SAVEPOINT sp_test_start;

  -- Test 1: Register a temporary item via IN/OUT/IN OUT procedure
  prc_register_item(
    p_item_name  => 'TMP_TEST_SORGHUM_28855',
    p_item_id    => v_new_item_id,
    p_status_msg => v_status_msg,
    p_source_tag => v_source_tag
  );
  DBMS_OUTPUT.PUT_LINE('Register item -> ' || v_status_msg || ' | Tag=' || v_source_tag);

  -- Test 2: Adjust an existing observation if one exists, then roll back via savepoint
  BEGIN
    SELECT observation_id INTO v_obs_id
    FROM   observation
    WHERE  ROWNUM = 1;

    prc_adjust_observation_value(
      p_obs_id     => v_obs_id,
      p_new_value  => 999999,
      p_old_value  => v_old_val,
      p_audit_note => v_audit_note
    );
    DBMS_OUTPUT.PUT_LINE('Adjusted OBS_ID=' || v_obs_id || ' from ' || v_old_val || ' -> ' || v_audit_note);
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      DBMS_OUTPUT.PUT_LINE('Adjust test skipped -> no existing OBSERVATION rows.');
  END;

  -- Test 3: Expected error handling (negative value should raise custom -20032)
  BEGIN
    prc_adjust_observation_value(
      p_obs_id     => NVL(v_obs_id, 1),
      p_new_value  => -5,
      p_old_value  => v_old_val,
      p_audit_note => v_audit_note
    );
    DBMS_OUTPUT.PUT_LINE('ERROR: Negative value did not raise exception!');
  EXCEPTION
    WHEN OTHERS THEN
      DBMS_OUTPUT.PUT_LINE('Expected error caught -> ' || SQLCODE || ': ' || SQLERRM);
  END;

  -- Test 4: Bulk staging sync procedure
  BEGIN
    prc_bulk_sync_staging(
      p_year_filter => NULL,
      p_inserted_ct => v_ins_cnt,
      p_summary_msg => v_sync_msg
    );
    DBMS_OUTPUT.PUT_LINE('Bulk sync -> ' || v_sync_msg);
  EXCEPTION
    WHEN OTHERS THEN
      DBMS_OUTPUT.PUT_LINE('Bulk sync note -> ' || SQLERRM);
  END;

  -- Rollback all test changes back to sp_test_start
  ROLLBACK TO sp_test_start;

  SELECT COUNT(*) INTO v_after_rb_obs FROM observation;
  DBMS_OUTPUT.PUT_LINE('After ROLLBACK TO sp_test_start -> OBSERVATION=' || v_after_rb_obs || ' (expected ' || v_before_obs || ')');
END;
/