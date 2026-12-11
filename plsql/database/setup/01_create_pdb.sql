SQL> SELECT NAME
  2  FROM V$DATAFILE
  3  WHERE CON_ID = (SELECT CON_ID FROM V$PDBS WHERE NAME = 'PDB$SEED');

NAME
--------------------------------------------------------------------------------
C:\ORACLE21C\ORADATA\XE\PDBSEED\SYSTEM01.DBF
C:\ORACLE21C\ORADATA\XE\PDBSEED\SYSAUX01.DBF
C:\ORACLE21C\ORADATA\XE\PDBSEED\UNDOTBS01.DBF

SQL> /*
SQL>   Student: Claire
SQL>   Student ID: 28855
SQL>   Group: C
SQL>   Project: AgroMarket
SQL>   Script: 01_create_pdb.sql - Create, open, and save PDB state
SQL> */
SQL>
SQL> ALTER SESSION SET CONTAINER = CDB$ROOT;

Session altered.

SQL>
SQL> CREATE PLUGGABLE DATABASE c_28855_claire_agromarket_db
  2    ADMIN USER claire_admin IDENTIFIED BY claire
  3    ROLES = (DBA)
  4    FILE_NAME_CONVERT = (
  5      'C:\ORACLE21C\ORADATA\XE\PDBSEED\',
  6      'C:\ORACLE21C\ORADATA\XE\c_28855_claire_agromarket_db\'
  7    );

Pluggable database created.

SQL>
SQL> ALTER PLUGGABLE DATABASE c_28855_claire_agromarket_db OPEN;

Pluggable database altered.

SQL>
SQL> ALTER PLUGGABLE DATABASE c_28855_claire_agromarket_db SAVE STATE;

Pluggable database altered.

SQL>
SQL> SHOW PDBS;

    CON_ID CON_NAME                       OPEN MODE  RESTRICTED
---------- ------------------------------ ---------- ----------
         2 PDB$SEED                       READ ONLY  NO
         3 XEPDB1                         READ WRITE NO
         4 C_28855_CLAIRE_AGROMARKET_DB   READ WRITE NO
