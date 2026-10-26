/* ============================================================
   TRAZABILIDAD DE CATEGORÍAS — RAMA Practica03
   ============================================================ */
USE db_test;
CREATE OR REPLACE SQL SECURITY INVOKER VIEW vw_trazabilidad_categorias AS
SELECT l.ID AS log_id,
 l.entity_id AS category_id,
 l.table_operation AS operation,l.db_user,
 SUBSTRING_INDEX(l.db_user,'@',1) AS username,
 l.db_role AS roles,l.operation_description,l.operation_date,l.operation_status,l.db_account,l.role_source
FROM tb_logs l WHERE l.table_name IN ('tb_categories','tbc_categories');
