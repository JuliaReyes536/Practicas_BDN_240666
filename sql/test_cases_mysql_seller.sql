-- Casos 06-10: ejecuta con alan.cruz (seller) en db_test.
-- Todo se revierte al final; el producto QA no queda en la base.
START TRANSACTION;
SELECT '06 - consultar productos' AS caso, COUNT(*) AS resultado FROM tb_products;
SET @qa_sku = CONCAT('QA240666-', REPLACE(UUID(), '-', ''));
INSERT INTO tb_products (SKU, name, description, current_price, current_stock, status)
VALUES (@qa_sku, 'Producto temporal de verificacion', 'Registro reversible', 10.00, 1, b'1');
SET @qa_product_id = LAST_INSERT_ID();
SELECT '07 - insertar producto temporal' AS caso, @qa_product_id AS product_id;
UPDATE tb_products SET current_price=12.50 WHERE ID=@qa_product_id;
SELECT '08 - actualizar precio' AS caso, current_price FROM tb_products WHERE ID=@qa_product_id;
UPDATE tb_products SET current_stock=2 WHERE ID=@qa_product_id;
SELECT '09 - actualizar existencia' AS caso, current_stock FROM tb_products WHERE ID=@qa_product_id;
UPDATE tb_products SET status=b'0' WHERE ID=@qa_product_id;
SELECT '10 - baja logica del producto' AS caso, CAST(status AS UNSIGNED) AS activo
FROM tb_products WHERE ID=@qa_product_id;
ROLLBACK;
