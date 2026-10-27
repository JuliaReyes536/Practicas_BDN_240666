-- Casos 01-05: ejecuta con la cuenta de aplicacion ivan.ojeda en db_test.
-- Todo se revierte al final; el usuario QA no queda en la base.
START TRANSACTION;
SELECT '01 - consultar usuarios' AS caso, COUNT(*) AS resultado FROM tb_users;
SET @qa_nick = CONCAT('qa240666_', REPLACE(UUID(), '-', ''));
SET @qa_email = CONCAT(@qa_nick, '@example.invalid');
INSERT INTO tb_users (email, nick, rol, password, status)
VALUES (@qa_email, @qa_nick, 'unregistered', 'temporary-test-only', b'1');
SET @qa_user_id = LAST_INSERT_ID();
SELECT '02 - insertar usuario temporal' AS caso, @qa_user_id AS user_id;
UPDATE tb_users SET rol='saler' WHERE ID=@qa_user_id;
SELECT '03 - actualizar rol' AS caso, rol FROM tb_users WHERE ID=@qa_user_id;
SELECT '04 - consultar trazabilidad de usuario' AS caso, COUNT(*) AS eventos
FROM vw_trazabilidad_usuarios WHERE nickname=@qa_nick;
UPDATE tb_users SET status=b'0' WHERE ID=@qa_user_id;
SELECT '05 - baja logica del usuario' AS caso, CAST(status AS UNSIGNED) AS activo
FROM tb_users WHERE ID=@qa_user_id;
ROLLBACK;
