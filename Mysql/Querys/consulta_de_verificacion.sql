USE db_test;

/* 1. Cuantas tablas existen en la base de datos db_test? */
SHOW TABLES;

/* 2. Cuanto triggers existen en la base de datos db_test? */
SHOW TRIGGERS FROM db_test;

/* 3. Cuantos registros existen en la tabla users? */
-- Total de Usuarios
SELECT COUNT(*) AS total_registros FROM tb_users;
-- Visualizacion de los Usarios
SELECT ID, nickname, email, rol, creation_date FROM tb_users;
-- Consulta para verificar que usuario de la base de datos ,
-- inserto a que usuario de la plataforma ecommerce, agregando el rol del SGBD */
SELECT nick AS nickname, email, inserted_by, roles, operation_description, operation_date
FROM vw_trazabilidad_usuarios
ORDER BY operation_date ASC;




/* 4. Cuantos registros existen en la tabla bitácora? */
SELECT COUNT(*) AS total_registros FROM tb_logs;

/* 5. Consultar todas las operaciones realizadas en la base de datos */
SELECT * FROM tb_logs;

/* 6. Verificar que los usuarios remotos hayan sido creados */
SELECT User, Host FROM mysql.user WHERE Host = '%'  AND account_locked = 'N';

/* 7. Verificar los roles que fueron creados */
SELECT User, Host FROM mysql.user WHERE Host = '%'  AND account_locked = 'Y';

/* 8. Verificar que usuarios tienen que roles */
SELECT  TO_USER AS usuario,  TO_HOST AS host, FROM_USER AS rol, FROM_HOST AS rol_host
FROM mysql.role_edges ORDER BY ROL,TO_USER, FROM_USER ;

/* 9. Verificar el total de procedimientos almacenados que existen en la base de datos db_test */
SHOW PROCEDURE STATUS WHERE Db = 'db_test';


/* 10. Verificación de Productos*/
SELECT * FROM tb_products;
/* 11. Contabilizar los productos */
SELECT COUNT(*) FROM tb_products;
/* 12. Consulta para saber la trazabilidad de los productos */
select * from vw_trazabilidad_productos ORDER BY operation_date desc limit 10;
/* 13. Consulta la trazabilidad de usuarios */
select * from vw_trazabilidad_usuarios ORDER BY operation_date asc;
/* 14. Contabilizar cuantos productos por tabla hay por usuario */
SELECT COUNT(*), vp.inserted_by
FROM vw_trazabilidad_productos vp
GROUP BY vp.inserted_by;






/* 15. Verificar los privilegios de cada rol del proyecto */
SHOW GRANTS FOR 'super_admin';
SHOW GRANTS FOR 'admin';
SHOW GRANTS FOR 'support';
SHOW GRANTS FOR 'saler';
SHOW GRANTS FOR 'unregistered';

/* 16. Verificar privilegios y roles predeterminados de los mismos usuarios */
SHOW GRANTS FOR 'luis.david'@'%';
SHOW GRANTS FOR 'marco.ramirez'@'%';
SHOW GRANTS FOR 'ivan.ojeda'@'%';
SHOW GRANTS FOR 'alan.cruz'@'%';
SHOW GRANTS FOR 'jose.luis'@'%';
SHOW GRANTS FOR 'ivan.macin'@'%';
SELECT USER, HOST, DEFAULT_ROLE_USER AS rol_predeterminado, DEFAULT_ROLE_HOST AS rol_host
FROM mysql.default_roles
WHERE USER IN ('luis.david','marco.ramirez','ivan.ojeda','alan.cruz','jose.luis','ivan.macin') ORDER BY USER;

/* 17. Verificar objetos y relaciones agregadas en la pr?ctica 3 */
USE db_test;
SELECT DATABASE() AS base,VERSION() AS version,USER() AS usuario,CURRENT_ROLE() AS rol;
SHOW FULL TABLES;
SELECT 'usuarios' AS tabla,COUNT(*) AS registros FROM tb_users UNION ALL SELECT 'productos',COUNT(*) FROM tb_products UNION ALL SELECT 'categorias',COUNT(*) FROM tb_categories UNION ALL SELECT 'relaciones',COUNT(*) FROM tb_product_categories UNION ALL SELECT 'bitacora',COUNT(*) FROM tb_logs UNION ALL SELECT 'ordenes',COUNT(*) FROM tb_orders UNION ALL SELECT 'detalles',COUNT(*) FROM tb_order_details UNION ALL SELECT 'compras',COUNT(*) FROM tb_purchases UNION ALL SELECT 'pagos',COUNT(*) FROM tb_payments;
SELECT COUNT(*)=5000 AS productos_5000_ok,COUNT(DISTINCT SKU)=COUNT(*) AS sku_unicos_ok,SUM(current_price<0 OR current_stock<0)=0 AS valores_ok FROM tb_products;
SELECT COUNT(*)=0 AS relaciones_sin_huerfanos_ok FROM tb_product_categories pc LEFT JOIN tb_products p ON p.ID=pc.product_id LEFT JOIN tb_categories c ON c.ID=pc.category_id WHERE p.ID IS NULL OR c.ID IS NULL;
SELECT COUNT(*)=(SELECT COUNT(*) FROM tb_products) AS resumen_productos_ok FROM vw_product_category_summary;
SELECT COUNT(*)=(SELECT COUNT(*) FROM tb_product_categories) AS trazabilidad_relaciones_ok FROM vw_product_category_trace;
SELECT COUNT(*)=0 AS auditoria_relaciones_ok FROM vw_product_category_trace WHERE categorizado_por IS NULL;
SELECT COUNT(*)=(SELECT COUNT(*) FROM tb_products) AS trazabilidad_productos_ok FROM vw_trazabilidad_productos;
SELECT COUNT(*)=0 AS productos_sin_auditoria_ok FROM vw_trazabilidad_productos WHERE inserted_by IS NULL;
SELECT TRIGGER_NAME,EVENT_MANIPULATION,EVENT_OBJECT_TABLE FROM information_schema.triggers WHERE trigger_schema=DATABASE() ORDER BY EVENT_OBJECT_TABLE,EVENT_MANIPULATION;
SELECT COUNT(*)=27 AS triggers_27_ok FROM information_schema.triggers WHERE trigger_schema=DATABASE();
SELECT ROUTINE_NAME,ROUTINE_TYPE FROM information_schema.routines WHERE routine_schema=DATABASE();
SELECT User,Host FROM mysql.user WHERE User IN ('luis.david','marco.ramirez','ivan.ojeda','alan.cruz','jose.luis','ivan.macin');
SELECT FROM_USER AS rol,TO_USER AS usuario,TO_HOST AS host FROM mysql.role_edges WHERE TO_USER IN ('luis.david','marco.ramirez','ivan.ojeda','alan.cruz','jose.luis','ivan.macin');
SELECT nickname,rol FROM tb_users ORDER BY ID;
SELECT * FROM vw_product_category_summary LIMIT 10;
SELECT * FROM vw_total_products_by_category;
SELECT * FROM vw_orders_summary LIMIT 10;
SELECT * FROM vw_order_details LIMIT 10;
SELECT * FROM vw_purchases_summary LIMIT 10;
SELECT * FROM vw_payments_detail LIMIT 10;

/* 18. Verificar categor?as y relaciones con los nombres de la rama Practica03 */
SELECT ID,name,description,sup_id_category,CAST(status AS UNSIGNED) AS status FROM tbc_categories ORDER BY ID;
SELECT category_ID,product_ID,CAST(status AS UNSIGNED) AS status,creation_date,last_update FROM tbd_products_categories LIMIT 10;
SELECT * FROM vw_trazabilidad_categorias ORDER BY operation_date;
SELECT COUNT(*)=6 AS roles_predeterminados_ok FROM mysql.default_roles
WHERE USER IN ('luis.david','marco.ramirez','ivan.ojeda','alan.cruz','jose.luis','ivan.macin');

/* 19. Autor?a hist?rica, usuario de conexi?n y roles registrados al operar. */
/* ============================================================
   VERIFICACIÓN: QUIÉN INSERTÓ QUÉ Y CON QUÉ CUENTA/ROL
   ============================================================ */
USE db_test;
-- La autoría es la registrada al realizar la operación, no el rol actual.
SELECT table_name,table_operation,db_user AS usuario_conexion,db_account AS cuenta_mysql,
 db_role AS roles_registrados,role_source AS origen_del_rol,COUNT(*) AS operaciones
FROM tb_logs GROUP BY table_name,table_operation,db_user,db_account,db_role,role_source
ORDER BY table_name,table_operation,db_user;

/* Productos: cada fila se vincula al ID exacto de su evento de INSERT. */
SELECT ID,SKU,name,inserted_by,db_account,roles,role_source,log_id,operation_date
FROM vw_trazabilidad_productos ORDER BY ID LIMIT 25;
/* Usuarios: el rol de aplicación se distingue del rol del autor del INSERT. */
SELECT ID,nickname,rol AS rol_aplicacion,inserted_by,db_account,roles AS roles_autor,
 role_source,log_id,operation_date FROM vw_trazabilidad_usuarios ORDER BY ID;
/* Relaciones: creador y modificador son campos distintos. */
SELECT product_id,SKU,category_id,categoria,inserted_by,db_account,rol AS roles_autor,
 role_source,updated_by,update_roles,fecha_registro,last_update_date
FROM vw_product_category_trace ORDER BY product_id,category_id LIMIT 25;

/* Roles asignados AHORA; no se presentan como roles activos ni históricos. */
SELECT re.TO_USER AS usuario,re.TO_HOST AS host,
 GROUP_CONCAT(CONCAT(re.FROM_USER,'@',re.FROM_HOST) ORDER BY re.FROM_USER SEPARATOR ', ') AS roles_asignados_actuales
FROM mysql.role_edges re WHERE re.TO_USER IN ('luis.david','marco.ramirez','ivan.ojeda','alan.cruz','jose.luis','ivan.macin')
GROUP BY re.TO_USER,re.TO_HOST ORDER BY usuario;
SELECT USER,HOST,DEFAULT_ROLE_USER,DEFAULT_ROLE_HOST FROM mysql.default_roles
WHERE USER IN ('luis.david','marco.ramirez','ivan.ojeda','alan.cruz','jose.luis','ivan.macin') ORDER BY USER;

SELECT COUNT(*)=0 AS productos_sin_autor_ok FROM vw_trazabilidad_productos WHERE inserted_by IS NULL;
SELECT COUNT(*)=0 AS usuarios_sin_autor_ok FROM vw_trazabilidad_usuarios WHERE inserted_by IS NULL;
SELECT COUNT(*)=0 AS relaciones_sin_autor_ok FROM vw_product_category_trace WHERE inserted_by IS NULL;
SELECT COUNT(*)=0 AS entidades_historicas_identificadas_ok FROM tb_logs
WHERE table_name IN ('tb_users','tb_products','tb_categories','tbc_categories','tb_product_categories','tbd_products_categories') AND entity_id IS NULL;
