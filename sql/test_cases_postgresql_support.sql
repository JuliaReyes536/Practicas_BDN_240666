-- Casos 01-05: ejecutar con ivan.ojeda en db_test mediante psql.
-- Todo se revierte al final; el usuario QA no queda en la base.
\set ON_ERROR_STOP on
BEGIN;
SELECT '01 - consultar usuarios' AS caso, COUNT(*) AS resultado FROM db_test.tb_users;
SELECT 'qa240666_' || replace(gen_random_uuid()::text, '-', '') AS qa_nick \gset
INSERT INTO db_test.tb_users (email, nick, rol, password, status)
VALUES (:'qa_nick' || '@example.invalid', :'qa_nick', 'unregistered', 'temporary-test-only', true)
RETURNING id AS qa_user_id \gset
SELECT '02 - insertar usuario temporal' AS caso, :qa_user_id AS user_id;
UPDATE db_test.tb_users SET rol='saler' WHERE id=:qa_user_id;
SELECT '03 - actualizar rol' AS caso, rol FROM db_test.tb_users WHERE id=:qa_user_id;
SELECT '04 - consultar trazabilidad de usuario' AS caso, COUNT(*) AS eventos
FROM db_test.vw_trazabilidad_usuarios WHERE nickname=:'qa_nick';
UPDATE db_test.tb_users SET status=false WHERE id=:qa_user_id;
SELECT '05 - baja logica del usuario' AS caso, status FROM db_test.tb_users WHERE id=:qa_user_id;
ROLLBACK;
