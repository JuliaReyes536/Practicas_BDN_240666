-- Vista de consulta de usuarios activos sin exponer la columna password.
USE db_test;

CREATE OR REPLACE
ALGORITHM=UNDEFINED
SQL SECURITY INVOKER
VIEW vw_users_active AS
SELECT
    ID AS user_id,
    email,
    nickname,
    creation_date,
    last_update,
    last_login
FROM tb_users
WHERE deleted_at IS NULL;
