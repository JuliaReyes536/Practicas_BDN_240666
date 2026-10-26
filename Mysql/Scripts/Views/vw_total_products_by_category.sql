-- Preserva todas las columnas y corrige el charset de la ruta jerarquica.
USE db_test;
CREATE OR REPLACE ALGORITHM=UNDEFINED SQL SECURITY INVOKER
VIEW vw_total_products_by_category AS
WITH RECURSIVE category_tree AS (
 SELECT c.ID AS category_ID,c.parent_id,c.name,
        CAST(c.name AS CHAR(1000) CHARACTER SET utf8mb4) COLLATE utf8mb4_unicode_ci AS category_path,
        1 AS category_level
 FROM tb_categories c WHERE c.parent_id IS NULL
 UNION ALL
 SELECT c.ID,c.parent_id,c.name,CONCAT(ct.category_path,' -> ',c.name),ct.category_level+1
 FROM tb_categories c JOIN category_tree ct ON c.parent_id=ct.category_ID
), category_closure AS (
 SELECT ID AS ancestor_id,ID AS descendant_id FROM tb_categories
 UNION ALL
 SELECT cc.ancestor_id,c.ID FROM category_closure cc JOIN tb_categories c ON c.parent_id=cc.descendant_id
), category_totals AS (
 SELECT cc.ancestor_id AS category_ID,COUNT(DISTINCT p.ID) AS total_products,
 COUNT(DISTINCT CASE WHEN p.status=b'1' THEN p.ID END) AS total_active_products,
 COUNT(DISTINCT CASE WHEN p.status=b'0' THEN p.ID END) AS total_inactive_products
 FROM category_closure cc LEFT JOIN tb_product_categories pc ON pc.category_id=cc.descendant_id
 LEFT JOIN tb_products p ON p.ID=pc.product_id GROUP BY cc.ancestor_id
), uncategorized AS (
 SELECT COUNT(DISTINCT p.ID) AS total_products,
 COUNT(DISTINCT CASE WHEN p.status=b'1' THEN p.ID END) AS total_active_products,
 COUNT(DISTINCT CASE WHEN p.status=b'0' THEN p.ID END) AS total_inactive_products
 FROM tb_products p LEFT JOIN tb_product_categories pc ON pc.product_id=p.ID WHERE pc.product_id IS NULL
)
SELECT ct.category_ID,ct.category_path,ct.category_level,COALESCE(t.total_products,0) AS total_products,
 COALESCE(t.total_active_products,0) AS total_active_products,COALESCE(t.total_inactive_products,0) AS total_inactive_products,
 0 AS total_uncategorized_products FROM category_tree ct LEFT JOIN category_totals t ON t.category_ID=ct.category_ID
UNION ALL
SELECT NULL,'Sin categoría',0,u.total_products,u.total_active_products,u.total_inactive_products,u.total_products
FROM uncategorized u;
