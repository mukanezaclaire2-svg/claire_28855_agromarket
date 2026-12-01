
SQL> CONNECT / AS SYSDBA
Connected.
SQL> /*
SQL>   Student: Claire
SQL>   Student ID: 28855
SQL>   Group: C
SQL>   Project: AgroMarket
SQL>   Script: 04_archive_log.sql - Check and enable ARCHIVELOG mode at CDB level
SQL>
SQL>   Why ARCHIVELOG cannot be enabled for a single PDB:
SQL>   Redo logs and archive log mode belong to the entire multitenant database
SQL>   (CDB) architecture rather than an individual PDB. All PDBs share the CDB's
SQL>   redo log stream and background log writer/archiver processes, and changing
SQL>   logging mode requires mounting and opening the CDB as SYSDBA. Therefore,
SQL>   archive logging must be configured across the whole CDB, not per PDB.
SQL> */
SQL>
SQL> ALTER SESSION SET CONTAINER = CDB$ROOT;

Session altered.

SQL>
SQL> -- 1. Check current archive log mode
SQL> ARCHIVE LOG LIST;
Database log mode              No Archive Mode
Automatic archival             Disabled
Archive destination            C:\oracle21c\homes\OraDB21Home3\RDBMS
Oldest online log sequence     1
Current log sequence           3
SQL> SELECT LOG_MODE FROM V$DATABASE;

LOG_MODE
------------
NOARCHIVELOG

SQL>
SQL> -- 2. Enable ARCHIVELOG mode on local CDB (requires SYSDBA and CDB restart)
SQL> SHUTDOWN IMMEDIATE;
Database closed.
Database dismounted.
ORACLE instance shut down.
SQL> STARTUP MOUNT;
ORACLE instance started.

Total System Global Area 1610608792 bytes
Fixed Size                  9855128 bytes
Variable Size             419430400 bytes
Database Buffers         1174405120 bytes
Redo Buffers                6918144 bytes
Database mounted.
SQL> ALTER DATABASE ARCHIVELOG;

Database altered.

SQL> ALTER DATABASE OPEN;

Database altered.

SQL>
SQL> -- 3. Re-open PDBs after CDB restart and verify archive log mode
SQL> ALTER PLUGGABLE DATABASE c_28855_claire_agromarket_db OPEN;
ALTER PLUGGABLE DATABASE c_28855_claire_agromarket_db OPEN
*
ERROR at line 1:
ORA-65019: pluggable database C_28855_CLAIRE_AGROMARKET_DB already open


SQL> ALTER PLUGGABLE DATABASE c_28855_claire_agromarket_db SAVE STATE;

Pluggable database altered.

SQL>
SQL> ARCHIVE LOG LIST;
Database log mode              Archive Mode
Automatic archival             Enabled
Archive destination            C:\oracle21c\homes\OraDB21Home3\RDBMS
Oldest online log sequence     1
Next log sequence to archive   3
Current log sequence           3
SQL> SELECT LOG_MODE FROM V$DATABASE;

LOG_MODE
------------
ARCHIVELOG

SQL> SHOW PDBS;

    CON_ID CON_NAME                       OPEN MODE  RESTRICTED
---------- ------------------------------ ---------- ----------
         2 PDB$SEED                       READ ONLY  NO
         3 XEPDB1                         READ WRITE NO
         4 C_28855_CLAIRE_AGROMARKET_DB   READ WRITE NO
SQL> ```[cite: 1, 2]
SP2-0734: unknown command beginning "```[cite: ..." - rest of line ignored.
SQL>
SQL> ---
SQL>
SQL> ### Next Step
SP2-0734: unknown command beginning "## Next St..." - rest of line ignored.
SQL> Connect with `CONNECT / AS SYSDBA`, run the script, and paste the output here-then we'll move into **Task 5 (Enterprise Manager Express / SQL Developer DBA)** and **Task 6 (`05_verify.sql`)**[cite: 2, 3].
SP2-0306: Invalid option.
Usage: CONN[ECT] [{logon|/|proxy} [AS {SYSDBA|SYSOPER|SYSASM|SYSBACKUP|SYSDG|SYSKM|SYSRAC}] [edition=value]]
where <logon> ::= <username>[/<password>][@<connect_identifier>]
      <proxy> ::= <proxyuser>[<username>][/<password>][@<connect_identifier>]
SQL>
