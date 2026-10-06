-- Practica 3: usuarios y roles de JuliaReyes536.
-- Requiere MySQL 8, la base y las tablas originales ya creadas.
-- Sustituye las contrasenas de ejemplo antes de ejecutar.
USE `db_test_7b`;

CREATE USER IF NOT EXISTS 'luis.david'@'%' IDENTIFIED BY 'Cambiar_240666_luis!';
CREATE USER IF NOT EXISTS 'marco.ramirez'@'%' IDENTIFIED BY 'Cambiar_240666_marco!';
CREATE USER IF NOT EXISTS 'ivan.ojeda'@'%' IDENTIFIED BY 'Cambiar_240666_luis!';
CREATE USER IF NOT EXISTS 'alan.cruz'@'%' IDENTIFIED BY 'Cambiar_240666_alan!';
CREATE USER IF NOT EXISTS 'jose.luis'@'%' IDENTIFIED BY 'Cambiar_240666_ivan!';
CREATE USER IF NOT EXISTS 'ivan.macin'@'%' IDENTIFIED BY 'Cambiar_240666_ivan!';

CREATE ROLE IF NOT EXISTS 'super_admin', 'admin', 'support', 'saler', 'unregistered';
GRANT ALL PRIVILEGES ON *.* TO 'super_admin';
GRANT ALL PRIVILEGES ON `db_test_7b`.* TO 'admin';
GRANT SELECT, INSERT, UPDATE ON `db_test_7b`.tb_users TO 'support';
GRANT SELECT, UPDATE ON `db_test_7b`.tb_products TO 'support';
GRANT SELECT, INSERT, UPDATE ON `db_test_7b`.tb_products TO 'saler';
GRANT SELECT ON `db_test_7b`.tbc_categories TO 'support', 'saler';

-- El rol unregistered no recibe privilegios sobre los datos.
GRANT 'super_admin' TO 'luis.david'@'%';
SET DEFAULT ROLE 'super_admin' TO 'luis.david'@'%';
GRANT 'admin' TO 'marco.ramirez'@'%';
SET DEFAULT ROLE 'admin' TO 'marco.ramirez'@'%';
GRANT 'support' TO 'ivan.ojeda'@'%';
SET DEFAULT ROLE 'support' TO 'ivan.ojeda'@'%';
GRANT 'saler' TO 'alan.cruz'@'%';
SET DEFAULT ROLE 'saler' TO 'alan.cruz'@'%';
GRANT 'saler' TO 'jose.luis'@'%';
SET DEFAULT ROLE 'saler' TO 'jose.luis'@'%';
GRANT 'unregistered' TO 'ivan.macin'@'%';
SET DEFAULT ROLE 'unregistered' TO 'ivan.macin'@'%';

-- Actualizacion de roles de la aplicacion. Requiere tb_users con nickname y rol.
UPDATE tb_users SET rol = 'super_admin' WHERE nickname = 'luis.david';
UPDATE tb_users SET rol = 'admin' WHERE nickname = 'marco.ramirez';
UPDATE tb_users SET rol = 'unregistered' WHERE nickname = 'ivan.macin';
UPDATE tb_users SET rol = 'saler' WHERE nickname = 'alan.cruz';
UPDATE tb_users SET rol = 'saler' WHERE nickname = 'jose.luis';
UPDATE tb_users SET rol = 'support' WHERE nickname = 'ivan.ojeda';

SELECT nickname, rol FROM tb_users WHERE nickname IN ('luis.david','marco.ramirez','ivan.macin','alan.cruz','jose.luis','ivan.ojeda') ORDER BY nickname;
