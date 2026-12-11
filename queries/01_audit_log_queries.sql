/*
 * Student Name : Claire
 * Student ID   : 28855
 * Group        : Group C
 * Project Name : AgroMarket
 * Script       : 01_audit_log_queries.sql (Audit Log Reporting & Verification Queries)
 */

-- 1. All recent audit events with user, PDB, table, operation, and ALLOWED/DENIED status
SELECT audit_id,
       db_user,
       os_user,
       pdb_name,
       TO_CHAR(event_ts, 'YYYY-MM-DD HH24:MI:SS') AS event_time,
       table_name,
       operation,
       result_status,
       reason_msg
FROM   audit_log
ORDER  BY audit_id DESC;

-- 2. Summary breakdown by table, operation, and result status
SELECT table_name,
       operation,
       result_status,
       COUNT(*) AS attempt_count
FROM   audit_log
GROUP  BY table_name, operation, result_status
ORDER  BY table_name, operation, result_status;

-- 3. Denied attempts only (security & policy violation review)
SELECT audit_id,
       db_user,
       TO_CHAR(event_ts, 'YYYY-MM-DD HH24:MI:SS') AS denied_time,
       table_name,
       operation,
       reason_msg
FROM   audit_log
WHERE  result_status = 'DENIED'
ORDER  BY audit_id DESC;