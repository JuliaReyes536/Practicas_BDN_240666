SET NAMES utf8mb4;
USE db_test;

/* Ejecutar como root, luis.david o una cuenta con acceso a mysql.
   Las consultas de usuarios y roles del SGBD requieren ese acceso. */

/* 1. Cuantas tablas existen en la base de datos db_test? */
SHOW TABLES;
-- SHOW TABLES incluye las vistas; contar solamente las tablas físicas.
SELECT COUNT(*) AS total_tablas
FROM information_schema.tables
WHERE table_schema = 'db_test' AND table_type = 'BASE TABLE';

/* 2. Cuantos triggers existen en la base de datos db_test? */
SHOW TRIGGERS FROM db_test;
SELECT COUNT(*) AS total_triggers
FROM information_schema.triggers
WHERE trigger_schema = 'db_test';

/* 3. Cuantos registros existen en la tabla users? */
-- Total de usuarios.
SELECT COUNT(*) AS total_registros FROM tb_users;
-- Visualizacion de los usuarios.
SELECT * FROM tb_users;
-- Verificar que usuario de la base de datos inserto a cada usuario
-- de la plataforma ecommerce, agregando sus roles registrados en el SGBD.
-- Se relaciona por el ID exacto del usuario, no por coincidencias de texto.
-- Como en Marco, los roles se consultan en mysql.role_edges; son las asignaciones actuales.
SELECT u.nick, u.email, SUBSTRING_INDEX(b.db_user, '@', 1) AS inserted_by,
       (SELECT GROUP_CONCAT(DISTINCT re.FROM_USER ORDER BY re.FROM_USER SEPARATOR ', ')
        FROM mysql.role_edges re WHERE re.TO_USER = SUBSTRING_INDEX(b.db_user, '@', 1)) AS roles,
       b.operation_description, b.operation_date
FROM tb_users u
JOIN tb_logs b
  ON b.operation_description LIKE CONCAT('%ID=', u.ID, ',%')
 AND b.table_operation = 'Create'
 AND b.table_name = 'tb_users'
ORDER BY b.operation_date ASC, b.ID ASC;

/* 4. Cuantos registros existen en la tabla bitacora? */
SELECT COUNT(*) AS total_registros FROM tb_logs;

/* 5. Consultar todas las operaciones realizadas en la base de datos. */
SELECT * FROM tb_logs ORDER BY ID;

/* 6. Verificar que los usuarios remotos hayan sido creados. */
SELECT User, Host FROM mysql.user
WHERE Host = '%' AND account_locked = 'N'
  AND User IN ('luis.david', 'marco.ramirez', 'ivan.ojeda',
               'alan.cruz', 'jose.luis', 'ivan.macin')
ORDER BY User;

/* 7. Verificar los roles que fueron creados. */
-- Se filtran los roles del proyecto; una cuenta bloqueada no necesariamente es un rol.
SELECT User, Host FROM mysql.user
WHERE Host = '%' AND account_locked = 'Y'
  AND User IN ('super_admin', 'admin', 'support', 'saler', 'unregistered')
ORDER BY User;

/* 8. Verificar que usuarios tienen que roles. */
-- Estas asignaciones son actuales; tb_logs conserva la conexion que hizo la operacion.
SELECT TO_USER AS usuario, TO_HOST AS host,
       FROM_USER AS rol, FROM_HOST AS rol_host
FROM mysql.role_edges
WHERE TO_USER IN ('luis.david', 'marco.ramirez', 'ivan.ojeda',
                 'alan.cruz', 'jose.luis', 'ivan.macin')
ORDER BY rol, usuario, host;

/* 9. Verificar el total de procedimientos almacenados en db_test. */
-- En el alcance actual de 7A no se han agregado procedimientos.
SHOW PROCEDURE STATUS WHERE Db = 'db_test';
SELECT COUNT(*) AS total_procedimientos
FROM information_schema.routines
WHERE routine_schema = 'db_test' AND routine_type = 'PROCEDURE';

/* 10. Verificacion de productos. */
SELECT * FROM tb_products ORDER BY ID;

/* 11. Contabilizar los productos. */
-- Total de productos de esta entrega.
SELECT COUNT(*) AS total_productos FROM tb_products;

/* 12. Consulta para saber la trazabilidad de los productos. */
SELECT * FROM vw_trazabilidad_productos
ORDER BY operation_date DESC, id DESC LIMIT 10;

/* 13. Consulta la trazabilidad de usuarios. */
SELECT * FROM vw_trazabilidad_usuarios
ORDER BY operation_date ASC, nick ASC;

/* 14. Contabilizar cuantos productos hay por usuario. */
-- Ambos vendedores conservan el rol saler; el reparto se documenta en seeds/reparto.json.
SELECT COUNT(*) AS total_productos, vp.inserted_by, vp.roles
FROM vw_trazabilidad_productos vp
GROUP BY vp.inserted_by, vp.roles
ORDER BY total_productos DESC;

/* Categorias y relaciones creadas por soporte. */
SELECT * FROM tbc_categories ORDER BY ID;
SELECT COUNT(*) AS total_categorizados FROM tbd_products_categories;
SELECT SUBSTRING_INDEX(db_user,'@',1) AS categorizado_por,COUNT(*) AS total
FROM tb_logs WHERE table_name='tbd_products_categories' AND table_operation='Create'
GROUP BY categorizado_por;
