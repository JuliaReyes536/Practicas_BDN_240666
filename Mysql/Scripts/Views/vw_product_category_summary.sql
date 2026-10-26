-- Una fila por cada producto, incluso cuando no tiene categorías asignadas.
-- Las categorías múltiples se agregan en una sola columna.
USE db_test;

CREATE OR REPLACE ALGORITHM=UNDEFINED SQL SECURITY INVOKER
VIEW vw_product_category_summary AS
SELECT
    p.ID AS product_id,
    p.SKU,
    p.name AS producto,
    p.current_price,
    p.current_stock,
    p.status,
    COALESCE(cat.num_categorias, 0) AS num_categorias,
    COALESCE(cat.categorias, _utf8mb4 0x53696E2063617465676F72C3AD61) AS categorias
FROM tb_products AS p
LEFT JOIN (
    SELECT
        pc.product_id,
        COUNT(DISTINCT pc.category_id) AS num_categorias,
        GROUP_CONCAT(DISTINCT c.name ORDER BY c.name SEPARATOR ', ') AS categorias
    FROM tb_product_categories AS pc
    INNER JOIN tb_categories AS c ON c.ID = pc.category_id
    GROUP BY pc.product_id
) AS cat ON cat.product_id = p.ID;

-- Consultar todos los productos en una fila por producto:
-- SELECT product_id, SKU, producto, current_price, current_stock, status,
--        num_categorias, categorias
-- FROM vw_product_category_summary
-- ORDER BY product_id;
