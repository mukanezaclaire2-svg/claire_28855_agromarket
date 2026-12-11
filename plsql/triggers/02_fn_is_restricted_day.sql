/*
 * Student Name : Claire
 * Student ID   : 28855
 * Group        : Group C
 * Project Name : AgroMarket
 * Script       : 02_fn_is_restricted_day.sql (Date Rule Context & Check Function)
 */

-- Package to hold optional simulated date for deterministic testing on any day
CREATE OR REPLACE PACKAGE pkg_rule_context AS
  g_simulated_date DATE := NULL; -- NULL = use real SYSDATE in production

  PROCEDURE set_simulated_date (p_date IN DATE);
  PROCEDURE clear_simulated_date;
  FUNCTION  get_effective_date RETURN DATE;
END pkg_rule_context;
/

CREATE OR REPLACE PACKAGE BODY pkg_rule_context AS
  PROCEDURE set_simulated_date (p_date IN DATE) IS
  BEGIN
    g_simulated_date := TRUNC(p_date);
  END set_simulated_date;

  PROCEDURE clear_simulated_date IS
  BEGIN
    g_simulated_date := NULL;
  END clear_simulated_date;

  FUNCTION get_effective_date RETURN DATE IS
  BEGIN
    RETURN TRUNC(NVL(g_simulated_date, SYSDATE));
  END get_effective_date;
END pkg_rule_context;
/

-- Function returning NULL if ALLOWED, or a clear denial message if weekday or holiday
CREATE OR REPLACE FUNCTION fn_check_dml_restriction (
  p_check_date IN DATE DEFAULT NULL
) RETURN VARCHAR2
IS
  v_eval_date     DATE;
  v_day_abbr      VARCHAR2(3);
  v_holiday_name  holidays.holiday_name%TYPE;
  v_next_mon_start DATE;
  v_next_mon_end   DATE;
BEGIN
  v_eval_date := TRUNC(NVL(p_check_date, pkg_rule_context.get_effective_date));

  -- 1. Check weekday (Monday - Friday) using NLS-independent English abbreviation
  v_day_abbr := TO_CHAR(v_eval_date, 'DY', 'NLS_DATE_LANGUAGE=ENGLISH');
  IF v_day_abbr IN ('MON', 'TUE', 'WED', 'THU', 'FRI') THEN
    RETURN 'DENIED: DML is prohibited on weekdays (' ||
           TRIM(TO_CHAR(v_eval_date, 'Day', 'NLS_DATE_LANGUAGE=ENGLISH')) ||
           ', ' || TO_CHAR(v_eval_date, 'YYYY-MM-DD') || ').';
  END IF;

  -- 2. Check if v_eval_date is a public holiday in HOLIDAYS
  BEGIN
    SELECT holiday_name
    INTO   v_holiday_name
    FROM   holidays
    WHERE  TRUNC(holiday_date) = v_eval_date
      AND  ROWNUM = 1;

    RETURN 'DENIED: DML is prohibited on public holiday "' || v_holiday_name ||
           '" (' || TO_CHAR(v_eval_date, 'YYYY-MM-DD') || ').';
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      NULL;
  END;

  -- 3. Check upcoming-month holiday rule (holidays falling in ADD_MONTHS(TRUNC(v_eval_date,'MM'), 1))
  v_next_mon_start := ADD_MONTHS(TRUNC(v_eval_date, 'MM'), 1);
  v_next_mon_end   := LAST_DAY(v_next_mon_start);

  BEGIN
    SELECT holiday_name
    INTO   v_holiday_name
    FROM   holidays
    WHERE  TRUNC(holiday_date) BETWEEN v_next_mon_start AND v_next_mon_end
      AND  EXTRACT(DAY FROM holiday_date) = EXTRACT(DAY FROM v_eval_date)
      AND  ROWNUM = 1;

    RETURN 'DENIED: Day ' || EXTRACT(DAY FROM v_eval_date) ||
           ' matches upcoming-month holiday "' || v_holiday_name ||
           '" (' || TO_CHAR(v_next_mon_start, 'YYYY-MM') || ').';
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      NULL;
  END;

  RETURN NULL; -- Allowed (weekend and non-holiday)
END fn_check_dml_restriction;
/
SHOW ERRORS