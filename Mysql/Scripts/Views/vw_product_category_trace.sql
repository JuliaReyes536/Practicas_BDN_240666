-- Usa los eventos reales; no atribuye registros sin auditoria a otra persona.
USE db_test;
CREATE OR REPLACE ALGORITHM=UNDEFINED SQL SECURITY INVOKER
VIEW vw_product_category_trace AS
WITH ranked AS (
 SELECT l.*,ROW_NUMBER() OVER(PARTITION BY entity_id,related_id,table_operation ORDER BY ID DESC) AS rn
 FROM tb_logs l WHERE table_name IN ('tb_product_categories','tbd_products_categories')
 AND table_operation IN ('Create','Update') AND entity_id IS NOT NULL AND related_id IS NOT NULL
)
SELECT p.ID AS product_id,p.SKU,p.name AS producto,c.ID AS category_id,c.name AS categoria,
 pc.assigned_at AS fecha_asignacion,SUBSTRING_INDEX(l.db_user,'@',1) AS categorizado_por,
 l.db_role AS rol,l.operation_date AS fecha_registro,l.db_user AS inserted_by,
 l.db_account,l.role_source,l.ID AS log_id,
 upd.db_user AS updated_by,upd.db_role AS update_roles,upd.operation_date AS last_update_date
FROM tb_product_categories pc JOIN tb_products p ON p.ID=pc.product_id
JOIN tb_categories c ON c.ID=pc.category_id
-- El último UPDATE no sustituye a quien hizo el INSERT.
LEFT JOIN ranked l ON l.entity_id=pc.product_id AND l.related_id=pc.category_id AND l.table_operation='Create' AND l.rn=1
LEFT JOIN ranked upd ON upd.entity_id=pc.product_id AND upd.related_id=pc.category_id AND upd.table_operation='Update' AND upd.rn=1 AND upd.ID>COALESCE(l.ID,0);
