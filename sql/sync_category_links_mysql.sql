-- Ejecutar como ivan.ojeda (rol support), con la tabla de carga ya precargada.
-- Los triggers registran la importacion con el login real de soporte.
START TRANSACTION;
DELETE FROM db_test.tbd_products_categories;
INSERT INTO db_test.tbd_products_categories
  (category_ID, product_ID, status, creation_date, last_update)
SELECT s.category_id, s.product_id, b'1', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
FROM db_test.stage_ref_product_category s
JOIN db_test.tbc_categories c ON c.id=s.category_id
JOIN db_test.tb_products p ON p.ID=s.product_id
ORDER BY s.category_id, s.product_id;
COMMIT;
