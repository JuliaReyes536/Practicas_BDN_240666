-- Practica 03 | Julia Reyes | Matricula 240666 | MySQL 8.4
-- Ejecutar en db_test como administrador. No contiene contrasenas reales.
USE `db_test`;

-- Roles requeridos por la practica. Superadmin se limita a db_test.
CREATE ROLE IF NOT EXISTS
  'superadmin', 'admin', 'seller', 'buyer', 'support', 'common', 'not_registered';
GRANT ALL PRIVILEGES ON `db_test`.* TO 'superadmin';
GRANT ALL PRIVILEGES ON `db_test`.* TO 'admin';

-- Soporte mantiene usuarios y categorias, y consulta trazabilidad.
GRANT SELECT, INSERT, UPDATE ON `db_test`.`tb_users` TO 'support';
GRANT SELECT, UPDATE ON `db_test`.`tb_products` TO 'support';
GRANT SELECT, INSERT, UPDATE ON `db_test`.`tbc_categories` TO 'support';
GRANT SELECT, INSERT, UPDATE, DELETE ON `db_test`.`tbd_products_categories` TO 'support';
GRANT SELECT ON `db_test`.`vw_trazabilidad_usuarios` TO 'support';
GRANT SELECT ON `db_test`.`vw_trazabilidad_productos` TO 'support';
GRANT SELECT ON `db_test`.`vw_trazabilidad_categorias` TO 'support';
GRANT SELECT ON `db_test`.`vw_trazabilidad_productos_categorias` TO 'support';
GRANT SELECT ON `db_test`.`vw_trazabilidad_products_users_providers` TO 'support';
GRANT EXECUTE ON PROCEDURE `db_test`.`sp_soft_delete_user` TO 'support';

-- Las vistas presentan el actor sin host y agregan nickname/rol; db_host conserva
-- la procedencia de la conexion. Se conservan primero las columnas historicas.
CREATE OR REPLACE SQL SECURITY DEFINER VIEW `vw_trazabilidad_usuarios` AS
SELECT l.`ID`, l.`table_name`, l.`operation`,
       SUBSTRING_INDEX(l.`db_user`, '@', 1) AS `db_user`,
       l.`description`, l.`operation_date`, l.`operation_status`,
       COALESCE(u.`nickname`, SUBSTRING_INDEX(l.`db_user`, '@', 1)) AS `nickname`,
       u.`rol`, NULLIF(SUBSTRING_INDEX(l.`db_user`, '@', -1), '') AS `db_host`
FROM `tb_logs` AS l
LEFT JOIN `tb_users` AS u
  ON u.`nickname`=SUBSTRING_INDEX(l.`db_user`, '@', 1)
WHERE l.`table_name`='tb_users' AND l.`operation_status`=b'1';

CREATE OR REPLACE SQL SECURITY DEFINER VIEW `vw_trazabilidad_productos` AS
SELECT l.`ID`, l.`table_name`, l.`operation`,
       SUBSTRING_INDEX(l.`db_user`, '@', 1) AS `db_user`,
       l.`description`, l.`operation_date`, l.`operation_status`,
       COALESCE(u.`nickname`, SUBSTRING_INDEX(l.`db_user`, '@', 1)) AS `nickname`,
       u.`rol`, NULLIF(SUBSTRING_INDEX(l.`db_user`, '@', -1), '') AS `db_host`
FROM `tb_logs` AS l
LEFT JOIN `tb_users` AS u
  ON u.`nickname`=SUBSTRING_INDEX(l.`db_user`, '@', 1)
WHERE l.`table_name`='tb_products' AND l.`operation_status`=b'1';
GRANT SELECT ON `db_test`.`vw_trazabilidad_usuarios` TO 'support';
GRANT SELECT ON `db_test`.`vw_trazabilidad_productos` TO 'support';

-- El vendedor administra productos y su relacion de propietario.
GRANT SELECT, INSERT, UPDATE ON `db_test`.`tb_products` TO 'seller';
GRANT SELECT ON `db_test`.`tbc_categories` TO 'seller';
GRANT SELECT, INSERT, UPDATE ON `db_test`.`tbd_products_users_providers` TO 'seller';

-- Comprador, comun y no registrado: alcances separados.
GRANT SELECT ON `db_test`.`tb_products` TO 'buyer', 'common';
GRANT SELECT ON `db_test`.`tbc_categories` TO 'buyer', 'common';
GRANT SELECT, INSERT, UPDATE ON `db_test`.`tb_carts` TO 'buyer';
GRANT SELECT, INSERT, UPDATE ON `db_test`.`tbd_carts_items` TO 'buyer';
GRANT SELECT, INSERT ON `db_test`.`tb_buyer_orders` TO 'buyer';
GRANT SELECT, INSERT, UPDATE ON `db_test`.`tbd_users_wishlist_products` TO 'buyer';
-- not_registered no recibe privilegios sobre tablas.

-- Quita la asignacion heredada de Ivan Macin; IF EXISTS permite repetirlo.
REVOKE IF EXISTS 'user_not_registered' FROM 'ivan.macin'@'%';

-- Cuentas de Julia 240666; las claves se gestionan aparte desde .env privado.
GRANT 'superadmin' TO 'luis.david'@'%';
GRANT 'admin' TO 'marco.ramirez'@'%';
GRANT 'support' TO 'ivan.ojeda'@'%';
GRANT 'seller' TO 'alan.cruz'@'%';
GRANT 'seller' TO 'jose.luis'@'%';
GRANT 'not_registered' TO 'ivan.macin'@'%';
SET DEFAULT ROLE 'superadmin' TO 'luis.david'@'%';
SET DEFAULT ROLE 'admin' TO 'marco.ramirez'@'%';
SET DEFAULT ROLE 'support' TO 'ivan.ojeda'@'%';
SET DEFAULT ROLE 'seller' TO 'alan.cruz'@'%';
SET DEFAULT ROLE 'seller' TO 'jose.luis'@'%';
SET DEFAULT ROLE 'not_registered' TO 'ivan.macin'@'%';

-- Se conservan los nombres que ya usa la aplicacion de Julia.
UPDATE `tb_users` SET `rol`='super_admin' WHERE `nickname`='luis.david' AND `rol`<>'super_admin';
UPDATE `tb_users` SET `rol`='admin' WHERE `nickname`='marco.ramirez' AND `rol`<>'admin';
UPDATE `tb_users` SET `rol`='support' WHERE `nickname`='ivan.ojeda' AND `rol`<>'support';
UPDATE `tb_users` SET `rol`='saler' WHERE `nickname`='alan.cruz' AND `rol`<>'saler';
UPDATE `tb_users` SET `rol`='saler' WHERE `nickname`='jose.luis' AND `rol`<>'saler';
UPDATE `tb_users` SET `rol`='unregistered' WHERE `nickname`='ivan.macin' AND `rol`<>'unregistered';

-- El actor se muestra sin @host; db_host conserva el dato original.
CREATE OR REPLACE SQL SECURITY DEFINER VIEW `vw_trazabilidad_categorias` AS
SELECT l.`ID`, l.`table_name`, l.`operation`,
       SUBSTRING_INDEX(l.`db_user`, '@', 1) AS `db_user`,
       COALESCE(u.`nickname`, SUBSTRING_INDEX(l.`db_user`, '@', 1)) AS `nickname`,
       u.`rol`, l.`description`, l.`operation_date`, l.`operation_status`,
       NULLIF(SUBSTRING_INDEX(l.`db_user`, '@', -1), '') AS `db_host`
FROM `tb_logs` AS l
LEFT JOIN `tb_users` AS u
  ON u.`nickname`=SUBSTRING_INDEX(l.`db_user`, '@', 1)
WHERE l.`table_name`='tbc_categories' AND l.`operation_status`=b'1';
GRANT SELECT ON `db_test`.`vw_trazabilidad_categorias` TO 'support';

CREATE OR REPLACE SQL SECURITY DEFINER VIEW `vw_trazabilidad_eventos_actor` AS
SELECT l.`ID`, l.`table_name`, l.`operation`,
       SUBSTRING_INDEX(l.`db_user`, '@', 1) AS `db_user`,
       COALESCE(u.`nickname`, SUBSTRING_INDEX(l.`db_user`, '@', 1)) AS `nickname`,
       u.`rol`, l.`description`, l.`operation_date`, l.`operation_status`,
       NULLIF(SUBSTRING_INDEX(l.`db_user`, '@', -1), '') AS `db_host`
FROM `tb_logs` AS l
LEFT JOIN `tb_users` AS u
  ON u.`nickname`=SUBSTRING_INDEX(l.`db_user`, '@', 1)
WHERE l.`operation_status`=b'1';
GRANT SELECT ON `db_test`.`vw_trazabilidad_eventos_actor` TO 'support';

-- Reparto validado: Alan 5,000; Jose 10,000; Luis (super_admin) 7.
-- El producto restante existente es 15008 y aun no tenia propietario.
INSERT INTO `tbd_products_users_providers`
  (`user_ID`,`product_ID`,`type_ownership`,`status`,`avalaible_date`,`creation_date`,`last_update`)
SELECT u.`ID`, 15008, 'Owner', b'1', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
FROM `tb_users` u
WHERE u.`nickname`='jose.luis'
  AND EXISTS (SELECT 1 FROM `tb_products` p WHERE p.`ID`=15008)
  AND NOT EXISTS (
    SELECT 1 FROM `tbd_products_users_providers` a WHERE a.`product_ID`=15008
  );

SELECT `nickname`,`rol` FROM `tb_users`
WHERE `nickname` IN ('luis.david','marco.ramirez','ivan.ojeda',
                     'alan.cruz','jose.luis','ivan.macin')
ORDER BY `nickname`;
