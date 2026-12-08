SET NAMES utf8mb4;
/* Soporte: categorizar solo despues de cargar productos y categorias. */
USE db_test;
START TRANSACTION;
INSERT INTO tbd_products_categories(category_ID,product_ID,status,last_update) SELECT CASE WHEN (LOWER(name) LIKE '%lentes%' OR LOWER(name) LIKE '%sunglasses%') THEN 4 ELSE 1 END,ID,b'1',CURRENT_TIMESTAMP FROM tb_products;
COMMIT;
