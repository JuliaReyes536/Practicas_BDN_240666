-- Solo lectura: estado del soft delete, vista y auditoría.
USE db_test;

SHOW COLUMNS FROM tb_users LIKE 'deleted_at';
SHOW PROCEDURE STATUS WHERE Db = DATABASE() AND Name = 'sp_soft_delete_user';
SHOW TRIGGERS WHERE `Table` = 'tb_users';
SHOW CREATE VIEW vw_users_active;

SELECT
    COUNT(*) AS total_usuarios,
    SUM(deleted_at IS NULL) AS usuarios_activos,
    SUM(deleted_at IS NOT NULL) AS usuarios_eliminados_logicamente
FROM tb_users;

SELECT user_id, email, nickname, creation_date
FROM vw_users_active
ORDER BY user_id
LIMIT 20;

SELECT ID, db_user, db_role, operation_description, operation_date
FROM tb_logs
WHERE table_name = 'tb_users'
  AND operation_description LIKE '%deleted_at:%'
ORDER BY ID DESC
LIMIT 20;
