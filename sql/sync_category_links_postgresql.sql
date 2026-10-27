-- Ejecutar como ivan.ojeda (rol support), con la tabla de carga ya precargada.
-- Sustituye las asociaciones anteriores por las compatibles con productos y categorias
-- existentes. Los triggers registran la importacion con el login real de soporte.
BEGIN;
DELETE FROM db_test.tbd_products_categories;
INSERT INTO db_test.tbd_products_categories
  (category_id, product_id, status, creation_date, last_update)
SELECT s.category_id, s.product_id, true, clock_timestamp(), clock_timestamp()
FROM db_test.stage_ref_product_category s
JOIN db_test.tbc_categories c ON c.id=s.category_id
JOIN db_test.tb_products p ON p.id=s.product_id
ORDER BY s.category_id, s.product_id;
COMMIT;
