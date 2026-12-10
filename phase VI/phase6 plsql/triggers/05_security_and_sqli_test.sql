SELECT USER AS current_user,
       SYS_CONTEXT('USERENV', 'CON_NAME') AS pdb_name
FROM   DUAL;

-- Allowed: read-only SELECT
SELECT COUNT(*) AS item_count FROM claire_admin.item;

-- Denied: no INSERT privilege (ORA-01031)
INSERT INTO claire_admin.item (item_id, item_name)
VALUES (88888, 'UNPRIVILEGED_INSERT');
