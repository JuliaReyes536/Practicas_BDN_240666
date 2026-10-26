/* ============================================================
   TABLAS DE CATEGORÍAS Y RELACIONES — RAMA Practica03
   ============================================================ */
-- Conserva los datos y usa los nombres del repositorio docente.
USE db_test;
SET @old=(SELECT COUNT(*) FROM information_schema.tables WHERE table_schema=DATABASE() AND table_name='tb_categories' AND table_type='BASE TABLE');
SET @ddl=IF(@old=1,'DROP VIEW IF EXISTS tbc_categories','SELECT 1');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;
SET @ddl=IF(@old=1,'RENAME TABLE tb_categories TO tbc_categories','SELECT 1');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;
SET @ddl=IF((SELECT COUNT(*) FROM information_schema.columns WHERE table_schema=DATABASE() AND table_name='tbc_categories' AND column_name='parent_id')=1,'ALTER TABLE tbc_categories RENAME COLUMN parent_id TO sup_id_category','SELECT 1');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;
CREATE TABLE IF NOT EXISTS tbc_categories (
 ID INT UNSIGNED NOT NULL AUTO_INCREMENT,
 name VARCHAR(120) NOT NULL,
 description TEXT,
 sup_id_category INT UNSIGNED DEFAULT NULL,
 status BIT(1) NOT NULL DEFAULT b'1',
 creation_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
 last_update DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
 code VARCHAR(10) NOT NULL DEFAULT '',
 PRIMARY KEY(ID),UNIQUE KEY name(name),UNIQUE KEY code(code),
 CONSTRAINT fk_superior_category FOREIGN KEY(sup_id_category) REFERENCES tbc_categories(ID)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
ALTER TABLE tbc_categories MODIFY name VARCHAR(120) NOT NULL,
 MODIFY description TEXT,MODIFY code VARCHAR(10) NOT NULL DEFAULT '';
SET @ddl=IF((SELECT COUNT(*) FROM information_schema.columns WHERE table_schema=DATABASE() AND table_name='tbc_categories' AND column_name='sup_id_category')=0,'ALTER TABLE tbc_categories ADD COLUMN sup_id_category INT UNSIGNED NULL, ADD CONSTRAINT fk_superior_category FOREIGN KEY(sup_id_category) REFERENCES tbc_categories(ID)','SELECT 1');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;
SET @old=(SELECT COUNT(*) FROM information_schema.tables WHERE table_schema=DATABASE() AND table_name='tb_product_categories' AND table_type='BASE TABLE');
SET @ddl=IF(@old=1,'RENAME TABLE tb_product_categories TO tbd_products_categories','SELECT 1');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;
SET @ddl=IF((SELECT COUNT(*) FROM information_schema.columns WHERE table_schema=DATABASE() AND table_name='tbd_products_categories' AND column_name='assigned_at')=1,'ALTER TABLE tbd_products_categories RENAME COLUMN assigned_at TO creation_date','SELECT 1');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;
CREATE TABLE IF NOT EXISTS tbd_products_categories (
 category_ID INT UNSIGNED NOT NULL,product_ID INT UNSIGNED NOT NULL,
 status BIT(1) NOT NULL DEFAULT b'1',
 creation_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
 last_update DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
 PRIMARY KEY(category_ID,product_ID),
 CONSTRAINT fk_category FOREIGN KEY(category_ID) REFERENCES tbc_categories(ID),
 CONSTRAINT fk_product FOREIGN KEY(product_ID) REFERENCES tb_products(ID)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
SET @ddl=IF((SELECT COUNT(*) FROM information_schema.columns WHERE table_schema=DATABASE() AND table_name='tbd_products_categories' AND column_name='status')=0,'ALTER TABLE tbd_products_categories ADD COLUMN status BIT(1) NOT NULL DEFAULT b''1''','SELECT 1');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;
SET @ddl=IF((SELECT COUNT(*) FROM information_schema.columns WHERE table_schema=DATABASE() AND table_name='tbd_products_categories' AND column_name='last_update')=0,'ALTER TABLE tbd_products_categories ADD COLUMN last_update DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP','SELECT 1');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;
/* Compatibilidad con los módulos del ZIP anterior. */
CREATE OR REPLACE SQL SECURITY INVOKER VIEW tb_categories AS
SELECT ID,code,name,description,sup_id_category AS parent_id,status,creation_date,last_update FROM tbc_categories;
CREATE OR REPLACE SQL SECURITY INVOKER VIEW tb_product_categories AS
SELECT product_ID AS product_id,category_ID AS category_id,creation_date AS assigned_at FROM tbd_products_categories;
