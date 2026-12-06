/*
 * Student Name : Claire
 * Student ID   : 28855
 * Group        : Group C
 * Project Name : AgroMarket
 * Object       : PRC_ADJUST_OBSERVATION_VALUE (Procedure - IN, OUT, IN OUT, SAVEPOINT)
 */
CREATE OR REPLACE PROCEDURE prc_adjust_observation_value (
  p_obs_id     IN     observation.observation_id%TYPE,
  p_new_value  IN     observation.value%TYPE,
  p_old_value  OUT    observation.value%TYPE,
  p_audit_note IN OUT VARCHAR2
)
IS
  e_neg_val EXCEPTION;
BEGIN
  SAVEPOINT sp_before_adjust;

  IF p_new_value IS NULL OR p_new_value < 0 THEN
    RAISE e_neg_val;
  END IF;

  SELECT value
  INTO   p_old_value
  FROM   observation
  WHERE  observation_id = p_obs_id
  FOR UPDATE;

  UPDATE observation
  SET    value = p_new_value
  WHERE  observation_id = p_obs_id;

  p_audit_note := NVL(p_audit_note, 'ADJUSTMENT') ||
                  ' [OBS_ID=' || p_obs_id ||
                  ': ' || p_old_value || ' -> ' || p_new_value || ']';
EXCEPTION
  WHEN NO_DATA_FOUND THEN
    ROLLBACK TO sp_before_adjust;
    raise_application_error(
      -20031,
      'Observation ID ' || p_obs_id || ' does not exist; no value updated.'
    );
  WHEN e_neg_val THEN
    ROLLBACK TO sp_before_adjust;
    raise_application_error(
      -20032,
      'New observation value must be zero or positive.'
    );
  WHEN OTHERS THEN
    ROLLBACK TO sp_before_adjust;
    raise_application_error(
      -20033,
      'Error adjusting observation ' || p_obs_id || ': ' || SQLERRM
    );
END prc_adjust_observation_value;
/
SHOW ERRORS