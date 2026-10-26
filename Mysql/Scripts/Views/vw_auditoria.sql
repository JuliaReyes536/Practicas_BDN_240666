-- Repara y unifica las vistas de consulta y auditoria de db_test.
-- Ejecutar en MySQL 8 despues de importar el respaldo de estructura completa.
SET NAMES utf8mb4;
USE db_test;

CREATE OR REPLACE ALGORITHM=UNDEFINED SQL SECURITY INVOKER
VIEW vw_product_insertions AS
SELECT
    p.ID AS product_id,
    p.SKU,
    p.name AS product_name,
    p.description,
    COALESCE(cat.categorias, 'Sin categoría') AS categorias,
    p.current_price,
    p.current_stock,
    l.db_user AS inserted_by,
    l.db_role AS role_name,
    l.operation_description AS operation_description,
    l.operation_date AS insertion_date
FROM tb_products AS p
LEFT JOIN (
    SELECT pc.product_id,
           GROUP_CONCAT(c.name ORDER BY c.name SEPARATOR ', ') AS categorias
    FROM tb_product_categories AS pc
    JOIN tb_categories AS c ON c.ID = pc.category_id
    GROUP BY pc.product_id
) AS cat ON cat.product_id = p.ID
LEFT JOIN (
    SELECT y.ID, y.entity_id, y.db_user, y.db_role, y.operation_description, y.operation_date
    FROM (
        SELECT
            x.ID,
            x.entity_id AS entity_id,
            x.db_user,
            x.db_role,
            x.operation_description,
            x.operation_date,
            ROW_NUMBER() OVER (
                PARTITION BY x.entity_id
                ORDER BY x.ID DESC
            ) AS row_num
        FROM tb_logs AS x
        WHERE x.table_name = 'tb_products'
          AND x.table_operation = 'Create'
          AND x.entity_id IS NOT NULL
    ) AS y
    WHERE y.row_num = 1
) AS l ON l.entity_id = p.ID;

CREATE OR REPLACE ALGORITHM=UNDEFINED SQL SECURITY INVOKER
VIEW vw_user_insertions AS
SELECT
    u.ID AS user_id,
    u.email,
    u.nickname,
    u.creation_date,
    l.db_user AS inserted_by,
    l.db_role AS role_name,
    l.operation_description AS operation_description,
    l.operation_date AS insertion_date
FROM tb_users AS u
LEFT JOIN tb_logs AS l
    ON l.ID = (
        SELECT MAX(x.ID)
        FROM tb_logs AS x
        WHERE x.table_name = 'tb_users'
          AND x.table_operation = 'Create'
          AND x.entity_id = u.ID
    );

CREATE OR REPLACE ALGORITHM=UNDEFINED SQL SECURITY INVOKER
VIEW vw_product_audit AS
SELECT
    p.ID AS product_id,
    p.SKU,
    p.name AS product_name,
    COALESCE(cat.categorias, 'Sin categoría') AS categorias,
    p.current_price,
    p.current_stock,
    ins.db_user AS inserted_by,
    ins.db_role AS insert_role,
    ins.operation_date AS insertion_date,
    upd.db_user AS updated_by,
    upd.db_role AS update_role,
    upd.operation_date AS last_update_date
FROM tb_products AS p
LEFT JOIN (
    SELECT pc.product_id,
           GROUP_CONCAT(c.name ORDER BY c.name SEPARATOR ', ') AS categorias
    FROM tb_product_categories AS pc
    JOIN tb_categories AS c ON c.ID = pc.category_id
    GROUP BY pc.product_id
) AS cat ON cat.product_id = p.ID
LEFT JOIN (
    SELECT y.ID, y.entity_id, y.db_user, y.db_role, y.operation_date
    FROM (
        SELECT
            x.ID,
            x.entity_id AS entity_id,
            x.db_user,
            x.db_role,
            x.operation_date,
            ROW_NUMBER() OVER (
                PARTITION BY x.entity_id
                ORDER BY x.ID DESC
            ) AS row_num
        FROM tb_logs AS x
        WHERE x.table_name = 'tb_products'
          AND x.table_operation = 'Create'
          AND x.entity_id IS NOT NULL
    ) AS y
    WHERE y.row_num = 1
) AS ins ON ins.entity_id = p.ID
LEFT JOIN (
    SELECT y.ID, y.entity_id, y.db_user, y.db_role, y.operation_date
    FROM (
        SELECT
            x.ID,
            x.entity_id AS entity_id,
            x.db_user,
            x.db_role,
            x.operation_date,
            ROW_NUMBER() OVER (
                PARTITION BY x.entity_id
                ORDER BY x.ID DESC
            ) AS row_num
        FROM tb_logs AS x
        WHERE x.table_name = 'tb_products'
          AND x.table_operation = 'Update'
          AND x.entity_id IS NOT NULL
    ) AS y
    WHERE y.row_num = 1
) AS upd ON upd.entity_id = p.ID AND upd.ID > COALESCE(ins.ID, 0);

