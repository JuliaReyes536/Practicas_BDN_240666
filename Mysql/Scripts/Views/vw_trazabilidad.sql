USE db_test;
CREATE OR REPLACE SQL SECURITY INVOKER VIEW vw_trazabilidad_productos AS
-- El rol histórico procede de la bitácora; no se calcula con los roles actuales.
WITH insertions AS (SELECT l.*,ROW_NUMBER() OVER(PARTITION BY entity_id ORDER BY ID DESC) AS rn FROM tb_logs l WHERE table_name='tb_products' AND table_operation='Create' AND entity_id IS NOT NULL)
SELECT p.ID,p.SKU,p.name,p.description,p.current_price,p.current_stock,l.db_user AS inserted_by,l.db_role AS roles,l.operation_description,l.operation_date,l.ID AS log_id,l.db_account,l.role_source
FROM tb_products p LEFT JOIN insertions l ON l.entity_id=p.ID AND l.rn=1;
CREATE OR REPLACE SQL SECURITY INVOKER VIEW vw_trazabilidad_usuarios AS
WITH insertions AS (SELECT l.*,ROW_NUMBER() OVER(PARTITION BY entity_id ORDER BY ID DESC) AS rn FROM tb_logs l WHERE table_name='tb_users' AND table_operation='Create' AND entity_id IS NOT NULL)
SELECT u.ID,u.nick,u.nick AS nickname,u.email,u.rol,l.db_user AS inserted_by,l.db_role AS roles,l.operation_description,l.operation_date,l.ID AS log_id,l.db_account,l.role_source
FROM tb_users u LEFT JOIN insertions l ON l.entity_id=u.ID AND l.rn=1;
