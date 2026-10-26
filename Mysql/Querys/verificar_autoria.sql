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
