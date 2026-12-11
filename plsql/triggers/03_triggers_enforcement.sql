/*
 * Student Name : Claire
 * Student ID   : 28855
 * Group        : Group C
 * Project Name : AgroMarket
 * Script       : 03_triggers_enforcement.sql (Simple Triggers & Compound Trigger)
 */

-- Simple Trigger 1: ITEM table
CREATE OR REPLACE TRIGGER trg_item_dml_guard
BEFORE INSERT OR UPDATE OR DELETE ON item
FOR EACH ROW
DECLARE
  v_op     VARCHAR2(10);
  v_reason VARCHAR2(500);
BEGIN
  v_op := CASE
            WHEN INSERTING THEN 'INSERT'
            WHEN UPDATING  THEN 'UPDATE'
            WHEN DELETING  THEN 'DELETE'
          END;

  v_reason := fn_check_dml_restriction();

  IF v_reason IS NOT NULL THEN
    prc_log_audit_event('ITEM', v_op, 'DENIED', v_reason);
    raise_application_error(-20101, v_reason);
  ELSE
    prc_log_audit_event(
      'ITEM',
      v_op,
      'ALLOWED',
      'Row operation allowed on ITEM (' || NVL(:NEW.item_name, :OLD.item_name) || ').'
    );
  END IF;
END;
/

-- Simple Trigger 2: COUNTRY table
CREATE OR REPLACE TRIGGER trg_country_dml_guard
BEFORE INSERT OR UPDATE OR DELETE ON country
FOR EACH ROW
DECLARE
  v_op     VARCHAR2(10);
  v_reason VARCHAR2(500);
BEGIN
  v_op := CASE
            WHEN INSERTING THEN 'INSERT'
            WHEN UPDATING  THEN 'UPDATE'
            WHEN DELETING  THEN 'DELETE'
          END;

  v_reason := fn_check_dml_restriction();

  IF v_reason IS NOT NULL THEN
    prc_log_audit_event('COUNTRY', v_op, 'DENIED', v_reason);
    raise_application_error(-20102, v_reason);
  ELSE
    prc_log_audit_event(
      'COUNTRY',
      v_op,
      'ALLOWED',
      'Row operation allowed on COUNTRY (' || NVL(:NEW.country_name, :OLD.country_name) || ').'
    );
  END IF;
END;
/

-- Compound Trigger: OBSERVATION fact table (handles bulk/multi-row DML without ORA-04091)
CREATE OR REPLACE TRIGGER trg_observation_compound_guard
FOR INSERT OR UPDATE OR DELETE ON observation
COMPOUND TRIGGER

  TYPE t_obs_id_list IS TABLE OF observation.observation_id%TYPE INDEX BY PLS_INTEGER;
  g_affected_ids t_obs_id_list;
  g_op           VARCHAR2(10);
  g_row_count    PLS_INTEGER := 0;

  BEFORE STATEMENT IS
    v_reason VARCHAR2(500);
  BEGIN
    g_affected_ids.DELETE;
    g_row_count := 0;
    g_op := CASE
              WHEN INSERTING THEN 'INSERT'
              WHEN UPDATING  THEN 'UPDATE'
              WHEN DELETING  THEN 'DELETE'
            END;

    v_reason := fn_check_dml_restriction();
    IF v_reason IS NOT NULL THEN
      prc_log_audit_event('OBSERVATION', g_op, 'DENIED', v_reason);
      raise_application_error(-20103, v_reason);
    END IF;
  END BEFORE STATEMENT;

  AFTER EACH ROW IS
  BEGIN
    g_row_count := g_row_count + 1;
    g_affected_ids(g_row_count) := NVL(:NEW.observation_id, :OLD.observation_id);
  END AFTER EACH ROW;

  AFTER STATEMENT IS
    v_total_obs NUMBER;
  BEGIN
    -- Safe to query OBSERVATION here without mutating-table error (ORA-04091)
    SELECT COUNT(*) INTO v_total_obs FROM observation;

    prc_log_audit_event(
      'OBSERVATION',
      g_op,
      'ALLOWED',
      'Batch ' || g_op || ' allowed (' || g_row_count ||
      ' row(s) affected; total OBSERVATION rows=' || v_total_obs || ').'
    );
  END AFTER STATEMENT;

END trg_observation_compound_guard;
/
SHOW ERRORS