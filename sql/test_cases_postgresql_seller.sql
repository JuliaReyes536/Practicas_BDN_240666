-- Casos 06-10: ejecutar con alan.cruz (seller) en db_test mediante psql.
-- Todo se revierte al final; el producto QA no queda en la base.
\set ON_ERROR_STOP on
BEGIN;
SELECT '06 - consultar productos' AS caso, COUNT(*) AS resultado FROM db_test.tb_products;
SELECT 'QA240666-' || replace(gen_random_uuid()::text, '-', '') AS qa_sku \gset
INSERT INTO db_test.tb_products (sku, name, description, current_price, current_stock, status)
VALUES (:'qa_sku', 'Producto temporal de verificacion', 'Registro reversible', 10.00, 1, true)
RETURNING id AS qa_product_id \gset
SELECT '07 - insertar producto temporal' AS caso, :qa_product_id AS product_id;
UPDATE db_test.tb_products SET current_price=12.50 WHERE id=:qa_product_id;
SELECT '08 - actualizar precio' AS caso, current_price FROM db_test.tb_products WHERE id=:qa_product_id;
UPDATE db_test.tb_products SET current_stock=2 WHERE id=:qa_product_id;
SELECT '09 - actualizar existencia' AS caso, current_stock FROM db_test.tb_products WHERE id=:qa_product_id;
UPDATE db_test.tb_products SET status=false WHERE id=:qa_product_id;
SELECT '10 - baja logica del producto' AS caso, status FROM db_test.tb_products WHERE id=:qa_product_id;
ROLLBACK;
