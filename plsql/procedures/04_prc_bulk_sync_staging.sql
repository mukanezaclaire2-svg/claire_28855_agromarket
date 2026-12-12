/*
 * Student Name : Claire
 * Student ID   : 28855
 * Group        : Group C
 * Project Name : AgroMarket
 * Object       : PRC_BULK_SYNC_STAGING (Explicit Cursor + BULK COLLECT + FORALL)
 */
CREATE OR REPLACE PROCEDURE prc_bulk_sync_staging (
  p_year_filter IN     year.year_value%TYPE DEFAULT NULL,
  p_inserted_ct OUT    NUMBER,
  p_summary_msg IN OUT VARCHAR2
)
IS
  CURSOR c_clean_rows IS
    SELECT c.country_name,
           c.item_name,
           c.element_name,
           c.unit_name,
           c.year_value,
           c.value
    FROM   stg_faostat_clean c
    WHERE  c.value IS NOT NULL
      AND  c.value >= 0
      AND  (p_year_filter IS NULL OR c.year_value = p_year_filter);

  TYPE t_clean_tab IS TABLE OF c_clean_rows%ROWTYPE;
  v_batch      t_clean_tab;

  TYPE t_obs_id_tab   IS TABLE OF observation.observation_id%TYPE;
  TYPE t_c_id_tab     IS TABLE OF observation.country_id%TYPE;
  TYPE t_i_id_tab     IS TABLE OF observation.item_id%TYPE;
  TYPE t_e_id_tab     IS TABLE OF observation.element_id%TYPE;
  TYPE t_u_id_tab     IS TABLE OF observation.unit_id%TYPE;
  TYPE t_y_id_tab     IS TABLE OF observation.year_id%TYPE;
  TYPE t_val_tab      IS TABLE OF observation.value%TYPE;

  v_obs_ids    t_obs_id_tab := t_obs_id_tab();
  v_c_ids      t_c_id_tab   := t_c_id_tab();
  v_i_ids      t_i_id_tab   := t_i_id_tab();
  v_e_ids      t_e_id_tab   := t_e_id_tab();
  v_u_ids      t_u_id_tab   := t_u_id_tab();
  v_y_ids      t_y_id_tab   := t_y_id_tab();
  v_vals       t_val_tab    := t_val_tab();

  v_next_id    observation.observation_id%TYPE;
  v_c_id       country.country_id%TYPE;
  v_i_id       item.item_id%TYPE;
  v_e_id       element.element_id%TYPE;
  v_u_id       unit.unit_id%TYPE;
  v_y_id       year.year_id%TYPE;
  v_exists_cnt NUMBER;

  e_bulk_dml   EXCEPTION;
  PRAGMA EXCEPTION_INIT(e_bulk_dml, -24381);
BEGIN
  SAVEPOINT sp_before_bulk_sync;
  p_inserted_ct := 0;

  SELECT NVL(MAX(observation_id), 0)
  INTO   v_next_id
  FROM   observation;

  OPEN c_clean_rows;
  LOOP
    FETCH c_clean_rows BULK COLLECT INTO v_batch LIMIT 100;
    EXIT WHEN v_batch.COUNT = 0;

    v_obs_ids.DELETE;
    v_c_ids.DELETE;
    v_i_ids.DELETE;
    v_e_ids.DELETE;
    v_u_ids.DELETE;
    v_y_ids.DELETE;
    v_vals.DELETE;

    FOR idx IN 1 .. v_batch.COUNT LOOP
      BEGIN
        SELECT country_id INTO v_c_id
        FROM   country
        WHERE  UPPER(TRIM(country_name)) = UPPER(TRIM(v_batch(idx).country_name));

        SELECT item_id INTO v_i_id
        FROM   item
        WHERE  UPPER(TRIM(item_name)) = UPPER(TRIM(v_batch(idx).item_name));

        SELECT element_id INTO v_e_id
        FROM   element
        WHERE  UPPER(TRIM(element_name)) = UPPER(TRIM(v_batch(idx).element_name));

        SELECT unit_id INTO v_u_id
        FROM   unit
        WHERE  UPPER(TRIM(unit_name)) = UPPER(TRIM(v_batch(idx).unit_name));

        SELECT year_id INTO v_y_id
        FROM   year
        WHERE  year_value = v_batch(idx).year_value;

        SELECT COUNT(*)
        INTO   v_exists_cnt
        FROM   observation
        WHERE  country_id = v_c_id
          AND  item_id    = v_i_id
          AND  element_id = v_e_id
          AND  unit_id    = v_u_id
          AND  year_id    = v_y_id;

        IF v_exists_cnt = 0 THEN
          v_next_id := v_next_id + 1;
          v_obs_ids.EXTEND; v_obs_ids(v_obs_ids.COUNT) := v_next_id;
          v_c_ids.EXTEND;   v_c_ids(v_c_ids.COUNT)     := v_c_id;
          v_i_ids.EXTEND;   v_i_ids(v_i_ids.COUNT)     := v_i_id;
          v_e_ids.EXTEND;   v_e_ids(v_e_ids.COUNT)     := v_e_id;
          v_u_ids.EXTEND;   v_u_ids(v_u_ids.COUNT)     := v_u_id;
          v_y_ids.EXTEND;   v_y_ids(v_y_ids.COUNT)     := v_y_id;
          v_vals.EXTEND;    v_vals(v_vals.COUNT)       := v_batch(idx).value;
        END IF;
      EXCEPTION
        WHEN NO_DATA_FOUND THEN
          NULL;
      END;
    END LOOP;

    IF v_obs_ids.COUNT > 0 THEN
      FORALL i IN 1 .. v_obs_ids.COUNT SAVE EXCEPTIONS
        INSERT INTO observation (
          observation_id, country_id, item_id, element_id, unit_id, year_id, value
        ) VALUES (
          v_obs_ids(i), v_c_ids(i), v_i_ids(i), v_e_ids(i), v_u_ids(i), v_y_ids(i), v_vals(i)
        );

      p_inserted_ct := p_inserted_ct + SQL%ROWCOUNT;
    END IF;
  END LOOP;
  CLOSE c_clean_rows;

  p_summary_msg := NVL(p_summary_msg, 'BULK_SYNC') ||
                   ' -> Inserted ' || p_inserted_ct || ' new observation row(s).';
EXCEPTION
  WHEN e_bulk_dml THEN
    IF c_clean_rows%ISOPEN THEN
      CLOSE c_clean_rows;
    END IF;
    ROLLBACK TO sp_before_bulk_sync;
    p_inserted_ct := 0;
    raise_application_error(
      -20041,
      'Bulk insert failed with ' || SQL%BULK_EXCEPTIONS.COUNT ||
      ' row error(s); rolled back to savepoint sp_before_bulk_sync.'
    );
  WHEN OTHERS THEN
    IF c_clean_rows%ISOPEN THEN
      CLOSE c_clean_rows;
    END IF;
    ROLLBACK TO sp_before_bulk_sync;
    p_inserted_ct := 0;
    raise_application_error(
      -20042,
      'Bulk staging sync error: ' || SQLERRM
    );
END prc_bulk_sync_staging;
/
SHOW ERRORS