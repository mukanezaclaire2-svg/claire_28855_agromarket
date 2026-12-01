SQL> /*
SQL>   Student: Claire
SQL>   Student ID: 28855
SQL>   Group: C
SQL>   Project: AgroMarket
SQL>   Script: 03_tablespaces.sql - Create data, index, and temp tablespaces and assign to admin user
SQL> */
SQL>
SQL> ALTER SESSION SET CONTAINER = c_28855_claire_agromarket_db;

Session altered.

SQL>
SQL> CREATE TABLESPACE agromarket_data
  2    DATAFILE 'C:\ORACLE21C\ORADATA\XE\c_28855_claire_agromarket_db\agromarket_data01.dbf'
  3    SIZE 100M
  4    AUTOEXTEND ON NEXT 10M MAXSIZE 1G;

Tablespace created.

SQL>
SQL> CREATE TABLESPACE agromarket_idx
  2    DATAFILE 'C:\ORACLE21C\ORADATA\XE\c_28855_claire_agromarket_db\agromarket_idx01.dbf'
  3    SIZE 50M
  4    AUTOEXTEND ON NEXT 10M MAXSIZE 500M;

Tablespace created.

SQL>
SQL> CREATE TEMPORARY TABLESPACE agromarket_temp
  2    TEMPFILE 'C:\ORACLE21C\ORADATA\XE\c_28855_claire_agromarket_db\agromarket_temp01.tmp'
  3    SIZE 50M
  4    AUTOEXTEND ON NEXT 10M MAXSIZE 500M;

Tablespace created.

SQL>
SQL> ALTER USER claire_admin
  2    DEFAULT TABLESPACE agromarket_data
  3    TEMPORARY TABLESPACE agromarket_temp;

User altered.

SQL>
SQL> ALTER USER claire_admin QUOTA UNLIMITED ON agromarket_data;

User altered.

SQL> ALTER USER claire_admin QUOTA UNLIMITED ON agromarket_idx;

User altered.

SQL> ```[cite: 1, 2, 3]
SP2-0734: unknown command beginning "```[cite: ..." - rest of line ignored.
SQL>
SQL> ---
SQL>
SQL> ### Next Step
SP2-0734: unknown command beginning "## Next St..." - rest of line ignored.
SQL> Run `03_tablespaces.sql` (while connected as `SYS AS SYSDBA` or `CLAIRE_ADMIN` with `DBA` privileges) and paste the output here-then we'll move on to **Task 4 (`04_archive_log.sql

