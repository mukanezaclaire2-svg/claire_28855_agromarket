
SQL> /*
SQL>   Student: Claire
SQL>   Student ID: 28855
SQL>   Group: C
SQL>   Project: AgroMarket
SQL>   Script: 05_verify.sql - Verify PDB status, admin user tablespaces, tablespace settings, and ARCHIVELOG mode
SQL> */
SQL>
SQL> SET LINESIZE 150
SQL> SET PAGESIZE 50
SQL> COLUMN name FORMAT A32
SQL> COLUMN username FORMAT A20
SQL> COLUMN default_tablespace FORMAT A20
SQL> COLUMN temporary_tablespace FORMAT A20
SQL> COLUMN tablespace_name FORMAT A20
SQL>
SQL> -- 1. Confirm PDB exists and is OPEN (READ WRITE)
SQL> ALTER SESSION SET CONTAINER = CDB$ROOT;

Session altered.

SQL> SELECT CON_ID, NAME, OPEN_MODE, RESTRICTED
  2  FROM V$PDBS
  3  WHERE NAME = 'C_28855_CLAIRE_AGROMARKET_DB';

    CON_ID NAME                             OPEN_MODE  RES
---------- -------------------------------- ---------- ---
         4 C_28855_CLAIRE_AGROMARKET_DB     READ WRITE NO

SQL>
SQL> -- 2. Confirm archive log mode of the database
SQL> SELECT NAME AS DB_NAME, LOG_MODE
  2  FROM V$DATABASE;

DB_NAME   LOG_MODE
--------- ------------
XE        ARCHIVELOG

SQL>
SQL> -- Switch into AgroMarket PDB for user & tablespace checks
SQL> ALTER SESSION SET CONTAINER = c_28855_claire_agromarket_db;

Session altered.

SQL> SHOW CON_NAME;

CON_NAME
------------------------------
C_28855_CLAIRE_AGROMARKET_DB
SQL>
SQL> -- 3. Confirm admin user's default and temporary tablespaces
SQL> SELECT USERNAME, ACCOUNT_STATUS, DEFAULT_TABLESPACE, TEMPORARY_TABLESPACE
  2  FROM DBA_USERS
  3  WHERE USERNAME = 'CLAIRE_ADMIN';

USERNAME             ACCOUNT_STATUS                   DEFAULT_TABLESPACE   TEMPORARY_TABLESPACE
-------------------- -------------------------------- -------------------- --------------------
CLAIRE_ADMIN         OPEN                             AGROMARKET_DATA      AGROMARKET_TEMP

SQL>
SQL> -- 4. Confirm data and index tablespaces (size, autoextend, maxsize)
SQL> SELECT TABLESPACE_NAME,
  2         ROUND(BYTES / 1024 / 1024, 2) AS SIZE_MB,
  3         AUTOEXTENSIBLE,
  4         ROUND(INCREMENT_BY * 8192 / 1024 / 1024, 2) AS NEXT_MB,
  5         ROUND(MAXBYTES / 1024 / 1024, 2) AS MAX_MB
  6  FROM DBA_DATA_FILES
  7  WHERE TABLESPACE_NAME IN ('AGROMARKET_DATA', 'AGROMARKET_IDX')
  8  ORDER BY TABLESPACE_NAME;

TABLESPACE_NAME         SIZE_MB AUT    NEXT_MB     MAX_MB
-------------------- ---------- --- ---------- ----------
AGROMARKET_DATA             100 YES         10       1024
AGROMARKET_IDX               50 YES         10        500

SQL>
SQL> -- 5. Confirm temporary tablespace (size, autoextend, maxsize)
SQL> SELECT TABLESPACE_NAME,
  2         ROUND(BYTES / 1024 / 1024, 2) AS SIZE_MB,
  3         AUTOEXTENSIBLE,
  4         ROUND(INCREMENT_BY * 8192 / 1024 / 1024, 2) AS NEXT_MB,
  5         ROUND(MAXBYTES / 1024 / 1024, 2) AS MAX_MB
  6  FROM DBA_TEMP_FILES
  7  WHERE TABLESPACE_NAME = 'AGROMARKET_TEMP';

TABLESPACE_NAME         SIZE_MB AUT    NEXT_MB     MAX_MB
-------------------- ---------- --- ---------- ----------
AGROMARKET_TEMP              50 YES         10        500

