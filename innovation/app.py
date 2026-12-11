import os
import oracledb
import pandas as pd
import streamlit as st

st.set_page_config(
    page_title="AgroMarket Live Innovation (28855)",
    layout="wide",
)

st.title("AgroMarket Live Innovation — C_28855_CLAIRE_AGROMARKET_DB")
st.caption("Student: Claire | ID: 28855 | Group: C | Live Oracle 21c XE Connection")

with st.sidebar:
    st.header("Database Connection")
    db_user = st.text_input("Schema / User", value=os.getenv("ORACLE_USER", "CLAIRE_ADMIN"))
    db_dsn = st.text_input("DSN (Host:Port/PDB)", value=os.getenv("ORACLE_DSN", "localhost:1521/C_28855_CLAIRE_AGROMARKET_DB"))
    db_pass = st.text_input("Password", type="password", value=os.getenv("ORACLE_PASSWORD", ""))
    connect_btn = st.button("Test / Refresh Connection", type="primary")


def get_connection():
    if not db_user or not db_dsn or not db_pass:
        raise ValueError("Enter User, DSN, and Password to connect to the PDB.")
    return oracledb.connect(user=db_user.strip(), password=db_pass, dsn=db_dsn.strip())


if connect_btn:
    try:
        with get_connection() as conn:
            with conn.cursor() as cur:
                cur.execute("SELECT SYS_CONTEXT('USERENV', 'CON_NAME'), USER FROM DUAL")
                pdb_name, active_user = cur.fetchone()
                st.sidebar.success(f"Connected to {pdb_name} as {active_user}")
    except Exception as exc:
        st.sidebar.error(f"Connection failed: {exc}")

tab1, tab2, tab3 = st.tabs(["Analytics Explorer", "Audit Log Monitor", "Live Trigger & Rule Test"])

with tab1:
    st.subheader("AgroMarket Observations")
    try:
        with get_connection() as conn:
            dim_cur = conn.cursor()
            dim_cur.execute("SELECT item_name FROM item ORDER BY item_name")
            items = ["All"] + [r[0] for r in dim_cur.fetchall()]

            dim_cur.execute("SELECT year_value FROM year ORDER BY year_value DESC")
            years = ["All"] + [str(r[0]) for r in dim_cur.fetchall()]

            col_f1, col_f2 = st.columns(2)
            selected_item = col_f1.selectbox("Filter by Item", items)
            selected_year = col_f2.selectbox("Filter by Year", years)

            sql = """
                SELECT
                    o.observation_id,
                    c.country_name,
                    i.item_name,
                    e.element_name,
                    u.unit_name,
                    y.year_value,
                    o.value
                FROM observation o
                JOIN country c ON o.country_id = c.country_id
                JOIN item i ON o.item_id = i.item_id
                JOIN element e ON o.element_id = e.element_id
                JOIN unit u ON o.unit_id = u.unit_id
                JOIN year y ON o.year_id = y.year_id
                WHERE (:p_item = 'All' OR i.item_name = :p_item)
                  AND (:p_year = 'All' OR TO_CHAR(y.year_value) = :p_year)
                ORDER BY y.year_value DESC, o.observation_id DESC
            """
            df_obs = pd.read_sql(sql, conn, params={"p_item": selected_item, "p_year": selected_year})
            st.dataframe(df_obs, use_container_width=True)
    except ValueError as ve:
        st.info(str(ve))
    except Exception as exc:
        st.warning(f"Could not load observations: {exc}")

with tab2:
    st.subheader("Autonomous Audit Log (AUDIT_LOG)")
    try:
        with get_connection() as conn:
            audit_sql = """
                SELECT
                    audit_id,
                    db_user,
                    os_user,
                    pdb_name,
                    event_ts,
                    table_name,
                    operation,
                    result_status,
                    reason_msg
                FROM audit_log
                ORDER BY audit_id DESC
                FETCH FIRST 50 ROWS ONLY
            """
            df_audit = pd.read_sql(audit_sql, conn)
            st.dataframe(df_audit, use_container_width=True)
    except ValueError as ve:
        st.info(str(ve))
    except Exception as exc:
        st.warning(f"Could not load AUDIT_LOG: {exc}")

with tab3:
    st.subheader("Test Database Trigger Enforcement on OBSERVATION")
    st.write(
        "Attempts a parameterized INSERT into OBSERVATION. If a weekday/holiday restriction "
        "trigger is active in C_28855_CLAIRE_AGROMARKET_DB, the database rejects the write and logs DENIED in AUDIT_LOG."
    )
    try:
        with get_connection() as conn:
            with conn.cursor() as cur:
                cur.execute("SELECT country_id, country_name FROM country ORDER BY country_id")
                countries = cur.fetchall()
                cur.execute("SELECT item_id, item_name FROM item ORDER BY item_id")
                items_list = cur.fetchall()
                cur.execute("SELECT element_id, element_name FROM element ORDER BY element_id")
                elements_list = cur.fetchall()
                cur.execute("SELECT unit_id, unit_name FROM unit ORDER BY unit_id")
                units_list = cur.fetchall()
                cur.execute("SELECT year_id, year_value FROM year ORDER BY year_value DESC")
                years_list = cur.fetchall()
                cur.execute("SELECT NVL(MAX(observation_id), 0) + 1 FROM observation")
                next_id = cur.fetchone()[0]

            c_sel = st.selectbox("Country", countries, format_func=lambda x: f"{x[0]} - {x[1]}")
            i_sel = st.selectbox("Item", items_list, format_func=lambda x: f"{x[0]} - {x[1]}")
            e_sel = st.selectbox("Element", elements_list, format_func=lambda x: f"{x[0]} - {x[1]}")
            u_sel = st.selectbox("Unit", units_list, format_func=lambda x: f"{x[0]} - {x[1]}")
            y_sel = st.selectbox("Year", years_list, format_func=lambda x: f"{x[0]} - {x[1]}")
            obs_val = st.number_input("Value", min_value=0.0, value=125.0, step=5.0)

            if st.button("Attempt INSERT into OBSERVATION"):
                try:
                    with conn.cursor() as cur:
                        cur.execute(
                            """
                            INSERT INTO observation (
                                observation_id, country_id, item_id, element_id, unit_id, year_id, value
                            ) VALUES (
                                :obs_id, :c_id, :i_id, :e_id, :u_id, :y_id, :val
                            )
                            """,
                            {
                                "obs_id": int(next_id),
                                "c_id": int(c_sel[0]),
                                "i_id": int(i_sel[0]),
                                "e_id": int(e_sel[0]),
                                "u_id": int(u_sel[0]),
                                "y_id": int(y_sel[0]),
                                "val": float(obs_val),
                            },
                        )
                    conn.commit()
                    st.success(f"Row {next_id} inserted and committed.")
                except oracledb.DatabaseError as db_err:
                    conn.rollback()
                    err_obj, = db_err.args
                    st.error(f"Database blocked operation (ORA-{err_obj.code}): {err_obj.message}")
    except ValueError as ve:
        st.info(str(ve))
    except Exception as exc:
        st.warning(f"Unable to prepare test form: {exc}")
