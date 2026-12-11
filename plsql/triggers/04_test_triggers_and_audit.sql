/*
 * Student Name : Claire
 * Student ID   : 28855
 * Group        : Group C
 * Project Name : AgroMarket
 * Script       : 04_test_triggers_and_audit.sql (Weekday, Weekend, Holiday & Audit Proof)
 */
SET DEFINE OFF
SET SERVEROUTPUT ON SIZE UNLIMITED

SELECT USER AS current_user,
       SYS_CONTEXT('USERENV', 'CON_NAME') AS pdb_name,
       SYSTIMESTAMP AS test_timestamp
FROM   DUAL;

DECLARE
  v_sample_obs_id observation.observation_id%TYPE;
  v_orig_val      observation.value%TYPE;
BEGIN
  DBMS_OUTPUT.PUT_LINE('=== PHASE VI TRIGGER & AUDIT VERIFICATION ===');

  -- 1. Simulate a normal WEEKDAY (Wednesday, 2026-12-09) -> INSERT, UPDATE, DELETE must be DENIED
  pkg_rule_context.set_simulated