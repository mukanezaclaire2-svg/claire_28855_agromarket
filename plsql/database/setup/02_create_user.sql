SQL>   Student: Claire
SQL>   Student ID: 28855
SQL>   Group: C
SQL>   Project: AgroMarket
SQL>   Script: 02_create_user.sql - Configure PDB admin user and grant DBA role
SQL> */
SQL>
SQL> ALTER SESSION SET CONTAINER = c_28855_claire_agromarket_db;

Session altered.

SQL>
SQL> -- Ensure claire_admin exists (if not created during PDB creation)
SQL> DECLARE
  2    v_cnt NUMBER;
  3  BEGIN
  4    SELECT COUNT(*) INTO v_cnt FROM dba_users WHERE username = 'CLAIRE_ADMIN';
  5    IF v_cnt = 0 THEN
  6      EXECUTE IMMEDIATE 'CREATE USER claire_admin IDENTIFIED BY claire';
  7    END IF;
  8  END;
  9  /

PL/SQL procedure successfully completed.

SQL>
SQL> GRANT DBA TO claire_admin;

Grant succeeded.

SQL> -- Confirm connection as claire_admin to the PDB
SQL> CONNECT claire_admin/claire@localhost:1521/c_28855_claire_agromarket_db
Connected.
SQL> SHOW CON_NAME;

CON_NAME
------------------------------
C_28855_CLAIRE_AGROMARKET_DB
SQL> SHOW USER;
USER is "CLAIRE_ADMIN"
