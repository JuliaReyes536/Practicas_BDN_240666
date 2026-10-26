-- Archivo: 00_base.sql
SET NAMES utf8mb4;
CREATE DATABASE IF NOT EXISTS db_test CHARACTER SET utf8mb4;
USE db_test;
CREATE TABLE IF NOT EXISTS `tb_logs` (
  `ID` int NOT NULL AUTO_INCREMENT,
  `table_name` varchar(80) NOT NULL,
  `table_operation` enum('Create','Read','Update','Delete') DEFAULT NULL,
  `db_user` varchar(80) NOT NULL,
  `operation_date` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `operation_description` text NOT NULL,
  `operation_status` bit(1) DEFAULT b'1',
  PRIMARY KEY (`ID`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS `tb_products` (
  `ID` int unsigned NOT NULL AUTO_INCREMENT,
  `SKU` varchar(50) NOT NULL,
  `name` varchar(250) NOT NULL,
  `description` text,
  `current_price` decimal(10,2) NOT NULL DEFAULT '0.00',
  `current_stock` int unsigned NOT NULL DEFAULT '0',
  `status` bit(1) DEFAULT b'1',
  `creation_date` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `last_update` datetime NOT NULL ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`ID`),
  UNIQUE KEY `SKU` (`SKU`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS `tb_users` (
  `ID` int NOT NULL AUTO_INCREMENT,
  `email` varchar(100) NOT NULL,
  `nick` varchar(50) NOT NULL,
  `password` varchar(255) NOT NULL,
  `creation_date` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `last_update` datetime DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP,
  `last_login` datetime DEFAULT NULL,
  `status` bit(1) DEFAULT b'1',
  `nickname` varchar(100) GENERATED ALWAYS AS (`nick`) VIRTUAL,
  `rol` varchar(32) NOT NULL DEFAULT 'unregistered',
  PRIMARY KEY (`ID`),
  UNIQUE KEY `email` (`email`),
  UNIQUE KEY `nick` (`nick`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


-- Archivo: 01_migracion.sql
USE db_test;
SET @ddl=IF((SELECT COUNT(*) FROM information_schema.columns WHERE table_schema=DATABASE() AND table_name='tb_users' AND column_name='deleted_at')=0,'ALTER TABLE tb_users ADD COLUMN deleted_at DATETIME NULL', 'SELECT 1');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;
SET @ddl=IF((SELECT COUNT(*) FROM information_schema.columns WHERE table_schema=DATABASE() AND table_name='tb_logs' AND column_name='db_role')=0,'ALTER TABLE tb_logs ADD COLUMN db_role TEXT NULL', 'SELECT 1');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;


-- Archivo: 02_categorias.sql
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


-- Archivo: 03_auditoria.sql
USE db_test;
DROP TRIGGER IF EXISTS trg_users_after_insert;
DELIMITER $$
CREATE TRIGGER trg_users_after_insert AFTER INSERT ON tb_users FOR EACH ROW BEGIN
 INSERT INTO tb_logs(table_name,table_operation,db_user,db_role,operation_description,operation_date,operation_status)
 VALUES('tb_users','Create',USER(),COALESCE(NULLIF(CURRENT_ROLE(),'NONE'),'NONE'),CONCAT('Usuario creado. ID=', NEW.ID, ', nick=',NEW.nick),CURRENT_TIMESTAMP,b'1');
END$$
DELIMITER ;
DROP TRIGGER IF EXISTS trg_users_after_update;
DELIMITER $$
CREATE TRIGGER trg_users_after_update AFTER UPDATE ON tb_users FOR EACH ROW BEGIN
 INSERT INTO tb_logs(table_name,table_operation,db_user,db_role,operation_description,operation_date,operation_status)
 VALUES('tb_users','Update',USER(),COALESCE(NULLIF(CURRENT_ROLE(),'NONE'),'NONE'),CONCAT('Usuario actualizado. ID=',NEW.ID, ', deleted_at=',COALESCE(CAST(NEW.deleted_at AS CHAR),'NULL')),CURRENT_TIMESTAMP,b'1');
END$$
DELIMITER ;
DROP TRIGGER IF EXISTS trg_users_after_delete;
DELIMITER $$
CREATE TRIGGER trg_users_after_delete AFTER DELETE ON tb_users FOR EACH ROW BEGIN
 INSERT INTO tb_logs(table_name,table_operation,db_user,db_role,operation_description,operation_date,operation_status)
 VALUES('tb_users','Delete',USER(),COALESCE(NULLIF(CURRENT_ROLE(),'NONE'),'NONE'),CONCAT('Usuario eliminado. ID=',OLD.ID),CURRENT_TIMESTAMP,b'1');
END$$
DELIMITER ;
DROP TRIGGER IF EXISTS trg_products_after_insert;
DELIMITER $$
CREATE TRIGGER trg_products_after_insert AFTER INSERT ON tb_products FOR EACH ROW BEGIN
 INSERT INTO tb_logs(table_name,table_operation,db_user,db_role,operation_description,operation_date,operation_status)
 VALUES('tb_products','Create',USER(),COALESCE(NULLIF(CURRENT_ROLE(),'NONE'),'NONE'),CONCAT('Producto creado. ID=',NEW.ID, ', SKU=',NEW.SKU),CURRENT_TIMESTAMP,b'1');
END$$
DELIMITER ;
DROP TRIGGER IF EXISTS trg_products_after_update;
DELIMITER $$
CREATE TRIGGER trg_products_after_update AFTER UPDATE ON tb_products FOR EACH ROW BEGIN
 INSERT INTO tb_logs(table_name,table_operation,db_user,db_role,operation_description,operation_date,operation_status)
 VALUES('tb_products','Update',USER(),COALESCE(NULLIF(CURRENT_ROLE(),'NONE'),'NONE'),CONCAT('Producto actualizado. ID=',NEW.ID, ', precio=',NEW.current_price, ', stock=',NEW.current_stock),CURRENT_TIMESTAMP,b'1');
END$$
DELIMITER ;
DROP TRIGGER IF EXISTS trg_products_after_delete;
DELIMITER $$
CREATE TRIGGER trg_products_after_delete AFTER DELETE ON tb_products FOR EACH ROW BEGIN
 INSERT INTO tb_logs(table_name,table_operation,db_user,db_role,operation_description,operation_date,operation_status)
 VALUES('tb_products','Delete',USER(),COALESCE(NULLIF(CURRENT_ROLE(),'NONE'),'NONE'),CONCAT('Producto eliminado. ID=',OLD.ID),CURRENT_TIMESTAMP,b'1');
END$$
DELIMITER ;
DROP TRIGGER IF EXISTS trg_categories_after_insert;
DELIMITER $$
CREATE TRIGGER trg_categories_after_insert AFTER INSERT ON tbc_categories FOR EACH ROW BEGIN
 INSERT INTO tb_logs(table_name,table_operation,db_user,db_role,operation_description,operation_date,operation_status)
 VALUES('tb_categories','Create',USER(),COALESCE(NULLIF(CURRENT_ROLE(),'NONE'),'NONE'),CONCAT('Categoria creada. ID=',NEW.ID, ', nombre=',NEW.name),CURRENT_TIMESTAMP,b'1');
END$$
DELIMITER ;
DROP TRIGGER IF EXISTS trg_categories_after_update;
DELIMITER $$
CREATE TRIGGER trg_categories_after_update AFTER UPDATE ON tbc_categories FOR EACH ROW BEGIN
 INSERT INTO tb_logs(table_name,table_operation,db_user,db_role,operation_description,operation_date,operation_status)
 VALUES('tb_categories','Update',USER(),COALESCE(NULLIF(CURRENT_ROLE(),'NONE'),'NONE'),CONCAT('Categoria actualizada. ID=',NEW.ID),CURRENT_TIMESTAMP,b'1');
END$$
DELIMITER ;
DROP TRIGGER IF EXISTS trg_categories_after_delete;
DELIMITER $$
CREATE TRIGGER trg_categories_after_delete AFTER DELETE ON tbc_categories FOR EACH ROW BEGIN
 INSERT INTO tb_logs(table_name,table_operation,db_user,db_role,operation_description,operation_date,operation_status)
 VALUES('tb_categories','Delete',USER(),COALESCE(NULLIF(CURRENT_ROLE(),'NONE'),'NONE'),CONCAT('Categoria eliminada. ID=',OLD.ID),CURRENT_TIMESTAMP,b'1');
END$$
DELIMITER ;
DROP TRIGGER IF EXISTS trg_product_categories_after_insert;
DELIMITER $$
CREATE TRIGGER trg_product_categories_after_insert AFTER INSERT ON tbd_products_categories FOR EACH ROW BEGIN
 INSERT INTO tb_logs(table_name,table_operation,db_user,db_role,operation_description,operation_date,operation_status)
 VALUES('tb_product_categories','Create',USER(),COALESCE(NULLIF(CURRENT_ROLE(),'NONE'),'NONE'),CONCAT('Producto ID: ',NEW.product_id, ', Categoria ID: ',NEW.category_id),CURRENT_TIMESTAMP,b'1');
END$$
DELIMITER ;
DROP TRIGGER IF EXISTS trg_product_categories_after_update;
DELIMITER $$
CREATE TRIGGER trg_product_categories_after_update AFTER UPDATE ON tbd_products_categories FOR EACH ROW BEGIN
 INSERT INTO tb_logs(table_name,table_operation,db_user,db_role,operation_description,operation_date,operation_status)
 VALUES('tb_product_categories','Update',USER(),COALESCE(NULLIF(CURRENT_ROLE(),'NONE'),'NONE'),CONCAT('Producto ID: ',NEW.product_id, ', Categoria ID: ',NEW.category_id),CURRENT_TIMESTAMP,b'1');
END$$
DELIMITER ;
DROP TRIGGER IF EXISTS trg_product_categories_after_delete;
DELIMITER $$
CREATE TRIGGER trg_product_categories_after_delete AFTER DELETE ON tbd_products_categories FOR EACH ROW BEGIN
 INSERT INTO tb_logs(table_name,table_operation,db_user,db_role,operation_description,operation_date,operation_status)
 VALUES('tb_product_categories','Delete',USER(),COALESCE(NULLIF(CURRENT_ROLE(),'NONE'),'NONE'),CONCAT('Producto ID: ',OLD.product_id, ', Categoria ID: ',OLD.category_id),CURRENT_TIMESTAMP,b'1');
END$$
DELIMITER ;

/* Genera el c?digo de compatibilidad cuando el INSERT usa la estructura docente. */
DROP TRIGGER IF EXISTS trg_categories_before_insert;
DELIMITER $$
CREATE TRIGGER trg_categories_before_insert BEFORE INSERT ON tbc_categories FOR EACH ROW
BEGIN
 IF NEW.code='' THEN SET NEW.code=LEFT(SHA2(NEW.name,256),10); END IF;
END$$
DELIMITER ;


-- Archivo: 04_autoria_bitacora.sql
/* ============================================================
   AUTORÍA Y ROLES DE LA BITÁCORA
   ============================================================ */
-- USER() identifica la conexión que realizó la operación.
-- CURRENT_ROLE() dentro de un trigger corresponde al DEFINER, no al cliente.
-- Se conservan los roles ASIGNADOS al autor al ocurrir la operación.
-- El rol activo de la sesión se comprueba por separado; no se infiere.
USE db_test;
SET NAMES utf8mb4;

SET @ddl=IF((SELECT COUNT(*) FROM information_schema.columns WHERE table_schema=DATABASE() AND table_name='tb_logs' AND column_name='entity_id')=0,'ALTER TABLE tb_logs ADD COLUMN entity_id BIGINT UNSIGNED NULL','SELECT 1');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;
SET @ddl=IF((SELECT COUNT(*) FROM information_schema.columns WHERE table_schema=DATABASE() AND table_name='tb_logs' AND column_name='related_id')=0,'ALTER TABLE tb_logs ADD COLUMN related_id BIGINT UNSIGNED NULL','SELECT 1');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;
SET @ddl=IF((SELECT COUNT(*) FROM information_schema.columns WHERE table_schema=DATABASE() AND table_name='tb_logs' AND column_name='db_account')=0,'ALTER TABLE tb_logs ADD COLUMN db_account VARCHAR(288) NULL','SELECT 1');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;
SET @ddl=IF((SELECT COUNT(*) FROM information_schema.columns WHERE table_schema=DATABASE() AND table_name='tb_logs' AND column_name='role_source')=0,'ALTER TABLE tb_logs ADD COLUMN role_source VARCHAR(40) NOT NULL DEFAULT ''LEGACY_UNSPECIFIED''','SELECT 1');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

/* Identificar las entidades históricas sin modificar su usuario, rol ni fecha. */
UPDATE tb_logs SET entity_id=CAST(REGEXP_SUBSTR(operation_description,'[0-9]+') AS UNSIGNED)
WHERE entity_id IS NULL AND table_name IN ('tb_users','tb_products','tb_categories','tbc_categories')
AND operation_description REGEXP '^(Usuario|Producto|Categoria|Categoría) (creado|creada|actualizado|actualizada|eliminado|eliminada)[.] ID=[0-9]+';
UPDATE tb_logs
SET entity_id=CAST(SUBSTRING_INDEX(SUBSTRING_INDEX(operation_description,'Producto ID: ',-1),',',1) AS UNSIGNED),
 related_id=CAST(REGEXP_SUBSTR(SUBSTRING_INDEX(operation_description,',',-1),'[0-9]+') AS UNSIGNED)
WHERE entity_id IS NULL AND table_name IN ('tb_product_categories','tbd_products_categories')
AND operation_description REGEXP '^Producto ID: [0-9]+, (Categoria|Categoría) ID: [0-9]+';

/* Capturar la cuenta y sus roles usando el usuario y HOST correctos. */
DROP TRIGGER IF EXISTS trg_logs_capture_author;
DELIMITER $$
CREATE TRIGGER trg_logs_capture_author BEFORE INSERT ON tb_logs FOR EACH ROW
BEGIN
 DECLARE v_user VARCHAR(128);
 DECLARE v_client_host VARCHAR(255);
 DECLARE v_account_host VARCHAR(255);
 DECLARE v_roles TEXT;
 SET v_user=SUBSTRING_INDEX(USER(),'@',1);
 SET v_client_host=SUBSTRING_INDEX(USER(),'@',-1);
 -- Una cuenta específica prevalece sobre la cuenta comodín '%' del proyecto.
 SELECT Host INTO v_account_host FROM mysql.user
 WHERE User=v_user AND (Host=v_client_host OR v_client_host LIKE Host)
 ORDER BY (Host=v_client_host) DESC,(Host='%') ASC,LENGTH(Host) DESC,Host LIMIT 1;
 SELECT GROUP_CONCAT(DISTINCT CONCAT(FROM_USER,'@',FROM_HOST) ORDER BY FROM_USER,FROM_HOST SEPARATOR ', ')
 INTO v_roles FROM mysql.role_edges WHERE TO_USER=v_user AND TO_HOST=v_account_host;
 SET NEW.db_user=USER();
 SET NEW.db_account=CONCAT(v_user,'@',v_account_host);
 SET NEW.db_role=COALESCE(v_roles,'SIN_ROL_ASIGNADO');
 SET NEW.role_source='ASSIGNED_ROLES_AT_EVENT';
 IF NEW.table_name IN ('tb_users','tb_products','tb_categories','tbc_categories')
 AND NEW.operation_description REGEXP '^(Usuario|Producto|Categoria|Categoría) (creado|creada|actualizado|actualizada|eliminado|eliminada)[.] ID=[0-9]+' THEN
  SET NEW.entity_id=CAST(REGEXP_SUBSTR(NEW.operation_description,'[0-9]+') AS UNSIGNED);
 ELSEIF NEW.table_name IN ('tb_product_categories','tbd_products_categories')
 AND NEW.operation_description REGEXP '^Producto ID: [0-9]+, (Categoria|Categoría) ID: [0-9]+' THEN
  SET NEW.entity_id=CAST(SUBSTRING_INDEX(SUBSTRING_INDEX(NEW.operation_description,'Producto ID: ',-1),',',1) AS UNSIGNED);
  SET NEW.related_id=CAST(REGEXP_SUBSTR(SUBSTRING_INDEX(NEW.operation_description,',',-1),'[0-9]+') AS UNSIGNED);
 ELSEIF NEW.table_name IN ('tb_orders','tb_order_details','tb_purchases','tb_payments')
 AND NEW.operation_description REGEXP '^(Orden|Detalle|Compra|Pago) .*ID: [0-9]+' THEN
  SET NEW.entity_id=CAST(REGEXP_SUBSTR(NEW.operation_description,'[0-9]+') AS UNSIGNED);
 END IF;
END$$
DELIMITER ;

/* Conservar la autoría histórica aun si cambian los roles de la cuenta. */
DROP TRIGGER IF EXISTS trg_logs_preserve_author;
DELIMITER $$
CREATE TRIGGER trg_logs_preserve_author BEFORE UPDATE ON tb_logs FOR EACH ROW
BEGIN
 SET NEW.db_user=OLD.db_user;
 SET NEW.db_role=OLD.db_role;
 SET NEW.db_account=OLD.db_account;
 SET NEW.role_source=OLD.role_source;
END$$
DELIMITER ;


-- Archivo: Orders_Purchases/01_create_orders.sql
USE db_test;
-- Encabezado de orden de cliente. Ejecutar primero.
CREATE TABLE IF NOT EXISTS tb_orders (
    ID BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    order_number VARCHAR(32) NOT NULL,
    user_id INT NOT NULL,
    ordered_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    order_status ENUM('pending', 'confirmed', 'processing', 'shipped', 'delivered', 'cancelled')
        NOT NULL DEFAULT 'pending',
    shipping_status ENUM('pending', 'preparing', 'shipped', 'delivered', 'returned', 'not_applicable')
        NOT NULL DEFAULT 'pending',
    recipient_name VARCHAR(150) NOT NULL,
    recipient_phone VARCHAR(30) NOT NULL,
    address_line VARCHAR(220) NOT NULL,
    neighborhood VARCHAR(120) NOT NULL,
    city VARCHAR(120) NOT NULL,
    state_region VARCHAR(120) NOT NULL,
    postal_code VARCHAR(12) NOT NULL,
    country_code CHAR(2) NOT NULL DEFAULT 'MX',
    subtotal DECIMAL(12,2) NOT NULL,
    shipping_cost DECIMAL(12,2) NOT NULL DEFAULT 0.00,
    total_amount DECIMAL(12,2) NOT NULL,
    notes VARCHAR(500) NULL,
    deleted_at DATETIME NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (ID),
    UNIQUE KEY uq_tb_orders_order_number (order_number),
    KEY ix_tb_orders_user_ordered (user_id, ordered_at),
    KEY ix_tb_orders_status_ordered (order_status, ordered_at),
    KEY ix_tb_orders_shipping_status (shipping_status),
    CONSTRAINT fk_tb_orders_user
        FOREIGN KEY (user_id) REFERENCES tb_users (ID)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT chk_tb_orders_amounts
        CHECK (subtotal >= 0 AND shipping_cost >= 0 AND total_amount = subtotal + shipping_cost),
    CONSTRAINT chk_tb_orders_soft_delete CHECK (deleted_at IS NULL OR order_status = 'cancelled')
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;


-- Archivo: Orders_Purchases/02_create_order_details.sql
USE db_test;
-- Renglones de cada orden. Conserva datos del producto y precio al momento de la venta.
CREATE TABLE IF NOT EXISTS tb_order_details (
    ID BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    order_id BIGINT UNSIGNED NOT NULL,
    product_id INT UNSIGNED NOT NULL,
    product_sku VARCHAR(80) NOT NULL,
    product_name VARCHAR(255) NOT NULL,
    quantity INT UNSIGNED NOT NULL,
    unit_price DECIMAL(10,2) NOT NULL,
    line_total DECIMAL(12,2) GENERATED ALWAYS AS (quantity * unit_price) STORED,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (ID),
    UNIQUE KEY uq_tb_order_details_order_product (order_id, product_id),
    KEY ix_tb_order_details_product (product_id),
    CONSTRAINT fk_tb_order_details_order
        FOREIGN KEY (order_id) REFERENCES tb_orders (ID)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_tb_order_details_product
        FOREIGN KEY (product_id) REFERENCES tb_products (ID)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT chk_tb_order_details_quantity CHECK (quantity > 0),
    CONSTRAINT chk_tb_order_details_unit_price CHECK (unit_price >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;


-- Archivo: Orders_Purchases/03_create_purchases.sql
USE db_test;
-- Compra confirmada/consolidada del cliente: como máximo una por orden.
CREATE TABLE IF NOT EXISTS tb_purchases (
    ID BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    purchase_number VARCHAR(32) NOT NULL,
    order_id BIGINT UNSIGNED NOT NULL,
    purchased_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    purchase_status ENUM('completed', 'refunded', 'disputed') NOT NULL DEFAULT 'completed',
    amount DECIMAL(12,2) NOT NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (ID),
    UNIQUE KEY uq_tb_purchases_purchase_number (purchase_number),
    UNIQUE KEY uq_tb_purchases_order (order_id),
    KEY ix_tb_purchases_date_status (purchased_at, purchase_status),
    CONSTRAINT fk_tb_purchases_order
        FOREIGN KEY (order_id) REFERENCES tb_orders (ID)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT chk_tb_purchases_amount CHECK (amount >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;


-- Archivo: Orders_Purchases/04_create_payments.sql
USE db_test;
-- Un pedido puede tener varios pagos (parcialidades, intentos o liquidación).
CREATE TABLE IF NOT EXISTS tb_payments (
    ID BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    order_id BIGINT UNSIGNED NOT NULL,
    user_id INT NOT NULL,
    payment_method ENUM('cash', 'card', 'bank_transfer', 'digital_wallet', 'other') NOT NULL,
    payment_type ENUM('one_time', 'deposit', 'installment', 'refund') NOT NULL DEFAULT 'one_time',
    payment_status ENUM('pending', 'authorized', 'paid', 'failed', 'refunded') NOT NULL DEFAULT 'pending',
    amount DECIMAL(12,2) NOT NULL,
    payment_reference VARCHAR(120) NULL,
    paid_at DATETIME NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (ID),
    KEY ix_tb_payments_order_created (order_id, created_at),
    KEY ix_tb_payments_user_created (user_id, created_at),
    KEY ix_tb_payments_status (payment_status),
    KEY ix_tb_payments_reference (payment_reference),
    CONSTRAINT fk_tb_payments_order
        FOREIGN KEY (order_id) REFERENCES tb_orders (ID)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_tb_payments_user
        FOREIGN KEY (user_id) REFERENCES tb_users (ID)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT chk_tb_payments_amount CHECK (amount > 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;


-- Archivo: Orders_Purchases/06_create_audit_triggers.sql
-- Auditoría CRUD conforme al esquema existente de tb_logs.
-- Ejecutar después de crear las cuatro tablas. DROP/CREATE requiere ventana
-- controlada; un fallo entre ambos deja temporalmente el trigger ausente.
USE db_test;

DROP TRIGGER IF EXISTS trg_orders_after_insert;
DROP TRIGGER IF EXISTS trg_orders_after_update;
DROP TRIGGER IF EXISTS trg_orders_after_delete;
DROP TRIGGER IF EXISTS trg_order_details_after_insert;
DROP TRIGGER IF EXISTS trg_order_details_after_update;
DROP TRIGGER IF EXISTS trg_order_details_after_delete;
DROP TRIGGER IF EXISTS trg_purchases_after_insert;
DROP TRIGGER IF EXISTS trg_purchases_after_update;
DROP TRIGGER IF EXISTS trg_purchases_after_delete;
DROP TRIGGER IF EXISTS trg_payments_after_insert;
DROP TRIGGER IF EXISTS trg_payments_after_update;
DROP TRIGGER IF EXISTS trg_payments_after_delete;

DELIMITER $$

CREATE TRIGGER trg_orders_after_insert AFTER INSERT ON tb_orders
FOR EACH ROW
BEGIN
    INSERT INTO tb_logs (table_name, table_operation, db_user, db_role, operation_description, operation_date, operation_status)
    VALUES ('tb_orders', 'Create', USER(), COALESCE(NULLIF(CURRENT_ROLE(), 'NONE'), 'NONE'),
            CONCAT('Orden creada - ID: ', NEW.ID, ', número: ', NEW.order_number,
                   ', usuario ID: ', NEW.user_id, ', total: ', NEW.total_amount), CURRENT_TIMESTAMP, b'1');
END$$

CREATE TRIGGER trg_orders_after_update AFTER UPDATE ON tb_orders
FOR EACH ROW
BEGIN
    DECLARE cambios TEXT;
    SET cambios = CONCAT_WS(', ',
        IF(NOT (OLD.order_number <=> NEW.order_number), 'numero de orden actualizado', NULL),
        IF(NOT (OLD.ordered_at <=> NEW.ordered_at), 'fecha de orden actualizada', NULL),
        IF(NOT (OLD.deleted_at <=> NEW.deleted_at), CONCAT('baja logica: ', COALESCE(CAST(NEW.deleted_at AS CHAR), 'restaurado')), NULL),
        IF(NOT (OLD.user_id <=> NEW.user_id), CONCAT('usuario: ', OLD.user_id, ' -> ', NEW.user_id), NULL),
        IF(NOT (OLD.order_status <=> NEW.order_status), CONCAT('estado: ', OLD.order_status, ' -> ', NEW.order_status), NULL),
        IF(NOT (OLD.shipping_status <=> NEW.shipping_status), CONCAT('envío: ', OLD.shipping_status, ' -> ', NEW.shipping_status), NULL),
        IF(NOT (OLD.subtotal <=> NEW.subtotal), CONCAT('subtotal: ', OLD.subtotal, ' -> ', NEW.subtotal), NULL),
        IF(NOT (OLD.shipping_cost <=> NEW.shipping_cost), CONCAT('envío: ', OLD.shipping_cost, ' -> ', NEW.shipping_cost), NULL),
        IF(NOT (OLD.total_amount <=> NEW.total_amount), CONCAT('total: ', OLD.total_amount, ' -> ', NEW.total_amount), NULL),
        IF(NOT (OLD.recipient_name <=> NEW.recipient_name) OR NOT (OLD.recipient_phone <=> NEW.recipient_phone)
           OR NOT (OLD.address_line <=> NEW.address_line) OR NOT (OLD.neighborhood <=> NEW.neighborhood)
           OR NOT (OLD.city <=> NEW.city) OR NOT (OLD.state_region <=> NEW.state_region)
           OR NOT (OLD.postal_code <=> NEW.postal_code) OR NOT (OLD.country_code <=> NEW.country_code),
           'dirección/destinatario de envío actualizado', NULL),
        IF(NOT (OLD.notes <=> NEW.notes), 'notas actualizadas', NULL));
    IF OCTET_LENGTH(cambios) > 0 THEN
        INSERT INTO tb_logs (table_name, table_operation, db_user, db_role, operation_description, operation_date, operation_status)
        VALUES ('tb_orders', 'Update', USER(), COALESCE(NULLIF(CURRENT_ROLE(), 'NONE'), 'NONE'),
                CONCAT('Orden actualizada - ID: ', NEW.ID, ', cambios: ', cambios), CURRENT_TIMESTAMP, b'1');
    END IF;
END$$

CREATE TRIGGER trg_orders_after_delete AFTER DELETE ON tb_orders
FOR EACH ROW
BEGIN
    INSERT INTO tb_logs (table_name, table_operation, db_user, db_role, operation_description, operation_date, operation_status)
    VALUES ('tb_orders', 'Delete', USER(), COALESCE(NULLIF(CURRENT_ROLE(), 'NONE'), 'NONE'),
            CONCAT('Orden eliminada físicamente - ID: ', OLD.ID, ', número: ', OLD.order_number), CURRENT_TIMESTAMP, b'1');
END$$

CREATE TRIGGER trg_order_details_after_insert AFTER INSERT ON tb_order_details
FOR EACH ROW
BEGIN
    INSERT INTO tb_logs (table_name, table_operation, db_user, db_role, operation_description, operation_date, operation_status)
    VALUES ('tb_order_details', 'Create', USER(), COALESCE(NULLIF(CURRENT_ROLE(), 'NONE'), 'NONE'),
            CONCAT('Detalle creado - ID: ', NEW.ID, ', orden ID: ', NEW.order_id,
                   ', producto ID: ', NEW.product_id, ', SKU: ', NEW.product_sku,
                   ', cantidad: ', NEW.quantity, ', precio: ', NEW.unit_price), CURRENT_TIMESTAMP, b'1');
END$$

CREATE TRIGGER trg_order_details_after_update AFTER UPDATE ON tb_order_details
FOR EACH ROW
BEGIN
    DECLARE cambios TEXT;
    SET cambios = CONCAT_WS(', ',
        IF(NOT (OLD.order_id <=> NEW.order_id), CONCAT('orden: ', OLD.order_id, ' -> ', NEW.order_id), NULL),
        IF(NOT (OLD.product_id <=> NEW.product_id), CONCAT('producto: ', OLD.product_id, ' -> ', NEW.product_id), NULL),
        IF(NOT (OLD.product_sku <=> NEW.product_sku), 'SKU actualizado', NULL),
        IF(NOT (OLD.product_name <=> NEW.product_name), 'nombre de producto actualizado', NULL),
        IF(NOT (OLD.quantity <=> NEW.quantity), CONCAT('cantidad: ', OLD.quantity, ' -> ', NEW.quantity), NULL),
        IF(NOT (OLD.unit_price <=> NEW.unit_price), CONCAT('precio: ', OLD.unit_price, ' -> ', NEW.unit_price), NULL));
    IF OCTET_LENGTH(cambios) > 0 THEN
        INSERT INTO tb_logs (table_name, table_operation, db_user, db_role, operation_description, operation_date, operation_status)
        VALUES ('tb_order_details', 'Update', USER(), COALESCE(NULLIF(CURRENT_ROLE(), 'NONE'), 'NONE'),
                CONCAT('Detalle actualizado - ID: ', NEW.ID, ', orden ID: ', NEW.order_id, ', cambios: ', cambios), CURRENT_TIMESTAMP, b'1');
    END IF;
END$$

CREATE TRIGGER trg_order_details_after_delete AFTER DELETE ON tb_order_details
FOR EACH ROW
BEGIN
    INSERT INTO tb_logs (table_name, table_operation, db_user, db_role, operation_description, operation_date, operation_status)
    VALUES ('tb_order_details', 'Delete', USER(), COALESCE(NULLIF(CURRENT_ROLE(), 'NONE'), 'NONE'),
            CONCAT('Detalle eliminado físicamente - ID: ', OLD.ID, ', orden ID: ', OLD.order_id,
                   ', producto ID: ', OLD.product_id), CURRENT_TIMESTAMP, b'1');
END$$

CREATE TRIGGER trg_purchases_after_insert AFTER INSERT ON tb_purchases
FOR EACH ROW
BEGIN
    INSERT INTO tb_logs (table_name, table_operation, db_user, db_role, operation_description, operation_date, operation_status)
    VALUES ('tb_purchases', 'Create', USER(), COALESCE(NULLIF(CURRENT_ROLE(), 'NONE'), 'NONE'),
            CONCAT('Compra consolidada creada - ID: ', NEW.ID, ', número: ', NEW.purchase_number,
                   ', orden ID: ', NEW.order_id, ', importe: ', NEW.amount), CURRENT_TIMESTAMP, b'1');
END$$

CREATE TRIGGER trg_purchases_after_update AFTER UPDATE ON tb_purchases
FOR EACH ROW
BEGIN
    DECLARE cambios TEXT;
    SET cambios = CONCAT_WS(', ',
        IF(NOT (OLD.purchase_number <=> NEW.purchase_number), 'numero de compra actualizado', NULL),
        IF(NOT (OLD.purchased_at <=> NEW.purchased_at), 'fecha de compra actualizada', NULL),
        IF(NOT (OLD.order_id <=> NEW.order_id), CONCAT('orden: ', OLD.order_id, ' -> ', NEW.order_id), NULL),
        IF(NOT (OLD.purchase_status <=> NEW.purchase_status), CONCAT('estado: ', OLD.purchase_status, ' -> ', NEW.purchase_status), NULL),
        IF(NOT (OLD.amount <=> NEW.amount), CONCAT('importe: ', OLD.amount, ' -> ', NEW.amount), NULL));
    IF OCTET_LENGTH(cambios) > 0 THEN
        INSERT INTO tb_logs (table_name, table_operation, db_user, db_role, operation_description, operation_date, operation_status)
        VALUES ('tb_purchases', 'Update', USER(), COALESCE(NULLIF(CURRENT_ROLE(), 'NONE'), 'NONE'),
                CONCAT('Compra consolidada actualizada - ID: ', NEW.ID, ', cambios: ', cambios), CURRENT_TIMESTAMP, b'1');
    END IF;
END$$

CREATE TRIGGER trg_purchases_after_delete AFTER DELETE ON tb_purchases
FOR EACH ROW
BEGIN
    INSERT INTO tb_logs (table_name, table_operation, db_user, db_role, operation_description, operation_date, operation_status)
    VALUES ('tb_purchases', 'Delete', USER(), COALESCE(NULLIF(CURRENT_ROLE(), 'NONE'), 'NONE'),
            CONCAT('Compra consolidada eliminada físicamente - ID: ', OLD.ID, ', orden ID: ', OLD.order_id), CURRENT_TIMESTAMP, b'1');
END$$

CREATE TRIGGER trg_payments_after_insert AFTER INSERT ON tb_payments
FOR EACH ROW
BEGIN
    INSERT INTO tb_logs (table_name, table_operation, db_user, db_role, operation_description, operation_date, operation_status)
    VALUES ('tb_payments', 'Create', USER(), COALESCE(NULLIF(CURRENT_ROLE(), 'NONE'), 'NONE'),
            CONCAT('Pago creado - ID: ', NEW.ID, ', orden ID: ', NEW.order_id, ', usuario ID: ', NEW.user_id,
                   ', método: ', NEW.payment_method, ', tipo: ', NEW.payment_type,
                   ', estado: ', NEW.payment_status, ', importe: ', NEW.amount), CURRENT_TIMESTAMP, b'1');
END$$

CREATE TRIGGER trg_payments_after_update AFTER UPDATE ON tb_payments
FOR EACH ROW
BEGIN
    DECLARE cambios TEXT;
    SET cambios = CONCAT_WS(', ',
        IF(NOT (OLD.order_id <=> NEW.order_id), CONCAT('orden: ', OLD.order_id, ' -> ', NEW.order_id), NULL),
        IF(NOT (OLD.user_id <=> NEW.user_id), CONCAT('usuario: ', OLD.user_id, ' -> ', NEW.user_id), NULL),
        IF(NOT (OLD.payment_method <=> NEW.payment_method), CONCAT('método: ', OLD.payment_method, ' -> ', NEW.payment_method), NULL),
        IF(NOT (OLD.payment_type <=> NEW.payment_type), CONCAT('tipo: ', OLD.payment_type, ' -> ', NEW.payment_type), NULL),
        IF(NOT (OLD.payment_status <=> NEW.payment_status), CONCAT('estado: ', OLD.payment_status, ' -> ', NEW.payment_status), NULL),
        IF(NOT (OLD.amount <=> NEW.amount), CONCAT('importe: ', OLD.amount, ' -> ', NEW.amount), NULL),
        IF(NOT (OLD.payment_reference <=> NEW.payment_reference), 'referencia actualizada', NULL),
        IF(NOT (OLD.paid_at <=> NEW.paid_at), 'fecha de pago actualizada', NULL));
    IF OCTET_LENGTH(cambios) > 0 THEN
        INSERT INTO tb_logs (table_name, table_operation, db_user, db_role, operation_description, operation_date, operation_status)
        VALUES ('tb_payments', 'Update', USER(), COALESCE(NULLIF(CURRENT_ROLE(), 'NONE'), 'NONE'),
                CONCAT('Pago actualizado - ID: ', NEW.ID, ', orden ID: ', NEW.order_id, ', cambios: ', cambios), CURRENT_TIMESTAMP, b'1');
    END IF;
END$$

CREATE TRIGGER trg_payments_after_delete AFTER DELETE ON tb_payments
FOR EACH ROW
BEGIN
    INSERT INTO tb_logs (table_name, table_operation, db_user, db_role, operation_description, operation_date, operation_status)
    VALUES ('tb_payments', 'Delete', USER(), COALESCE(NULLIF(CURRENT_ROLE(), 'NONE'), 'NONE'),
            CONCAT('Pago eliminado físicamente - ID: ', OLD.ID, ', orden ID: ', OLD.order_id), CURRENT_TIMESTAMP, b'1');
END$$

DELIMITER ;


-- Archivo: Orders_Purchases/07_create_views.sql
-- Vistas de consulta operacional. SECURITY INVOKER respeta permisos del usuario lector.
USE db_test;

CREATE OR REPLACE ALGORITHM=UNDEFINED SQL SECURITY INVOKER
VIEW vw_orders_summary AS
SELECT
    o.ID AS order_id,
    o.order_number,
    o.user_id,
    SUBSTRING_INDEX(u.email, '@', 1) AS customer,
    o.ordered_at,
    o.order_status,
    o.shipping_status,
    o.recipient_name,
    o.city,
    o.state_region,
    o.subtotal,
    o.shipping_cost,
    o.total_amount,
    COALESCE(d.item_count, 0) AS item_count,
    COALESCE(d.units, 0) AS total_units,
    COALESCE(pay.paid_amount, 0.00) AS paid_amount,
    o.total_amount - COALESCE(pay.paid_amount, 0.00) AS balance_due
FROM tb_orders AS o
JOIN tb_users AS u ON u.ID = o.user_id
LEFT JOIN (
    SELECT order_id, COUNT(*) AS item_count, SUM(quantity) AS units
    FROM tb_order_details GROUP BY order_id
) AS d ON d.order_id = o.ID
LEFT JOIN (
    SELECT order_id,
           SUM(CASE WHEN payment_status = 'paid' AND payment_type <> 'refund' THEN amount
                    WHEN payment_status = 'paid' AND payment_type = 'refund' THEN -amount
                    ELSE 0 END) AS paid_amount
    FROM tb_payments GROUP BY order_id
) AS pay ON pay.order_id = o.ID;

CREATE OR REPLACE ALGORITHM=UNDEFINED SQL SECURITY INVOKER
VIEW vw_order_details AS
SELECT
    d.ID AS order_detail_id,
    o.ID AS order_id,
    o.order_number,
    o.ordered_at,
    o.order_status,
    d.product_id,
    d.product_sku,
    d.product_name,
    d.quantity,
    d.unit_price,
    d.line_total
FROM tb_order_details AS d
JOIN tb_orders AS o ON o.ID = d.order_id;

CREATE OR REPLACE ALGORITHM=UNDEFINED SQL SECURITY INVOKER
VIEW vw_purchases_summary AS
SELECT
    p.ID AS purchase_id,
    p.purchase_number,
    p.order_id,
    o.order_number,
    o.user_id,
    SUBSTRING_INDEX(u.email, '@', 1) AS customer,
    p.purchased_at,
    p.purchase_status,
    p.amount,
    COALESCE(pay.paid_amount, 0.00) AS paid_amount
FROM tb_purchases AS p
JOIN tb_orders AS o ON o.ID = p.order_id
JOIN tb_users AS u ON u.ID = o.user_id
LEFT JOIN (
    SELECT order_id,
           SUM(CASE WHEN payment_status = 'paid' AND payment_type <> 'refund' THEN amount
                    WHEN payment_status = 'paid' AND payment_type = 'refund' THEN -amount
                    ELSE 0 END) AS paid_amount
    FROM tb_payments GROUP BY order_id
) AS pay ON pay.order_id = p.order_id;

CREATE OR REPLACE ALGORITHM=UNDEFINED SQL SECURITY INVOKER
VIEW vw_payments_detail AS
SELECT
    p.ID AS payment_id,
    p.order_id,
    o.order_number,
    p.user_id,
    SUBSTRING_INDEX(u.email, '@', 1) AS payer,
    p.payment_method,
    p.payment_type,
    p.payment_status,
    p.amount,
    p.payment_reference,
    p.paid_at,
    p.created_at
FROM tb_payments AS p
JOIN tb_orders AS o ON o.ID = p.order_id
JOIN tb_users AS u ON u.ID = p.user_id;

CREATE OR REPLACE ALGORITHM=UNDEFINED SQL SECURITY INVOKER
VIEW vw_orders_active AS
SELECT * FROM tb_orders WHERE deleted_at IS NULL;


-- Archivo: Soft_Delete/01_add_deleted_at.sql
-- Agrega la marca de borrado lógico una sola vez (re-ejecutable).
USE db_test;

SET @soft_delete_column_exists := (
    SELECT COUNT(*)
    FROM information_schema.columns
    WHERE table_schema = DATABASE()
      AND table_name = 'tb_users'
      AND column_name = 'deleted_at'
);

SET @soft_delete_ddl := IF(
    @soft_delete_column_exists = 0,
    'ALTER TABLE tb_users ADD COLUMN deleted_at DATETIME NULL DEFAULT NULL COMMENT ''Soft-delete timestamp; NULL means active''',
    'SELECT ''tb_users.deleted_at ya existe; sin cambios'' AS resultado'
);

PREPARE soft_delete_stmt FROM @soft_delete_ddl;
EXECUTE soft_delete_stmt;
DEALLOCATE PREPARE soft_delete_stmt;


-- Archivo: Soft_Delete/03_create_soft_delete_procedure.sql
-- Instala/reemplaza el procedimiento de baja lógica.
-- El DEFINER será la cuenta que ejecute este archivo; otorgar EXECUTE solo
-- a los roles/personas autorizados.
USE db_test;

DROP PROCEDURE IF EXISTS sp_soft_delete_user;

DELIMITER $$
CREATE PROCEDURE sp_soft_delete_user(IN p_user_id INT)
SQL SECURITY DEFINER
MODIFIES SQL DATA
BEGIN
    IF p_user_id IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'El ID del usuario es obligatorio';
    END IF;

    UPDATE tb_users
       SET deleted_at = CURRENT_TIMESTAMP
     WHERE ID = p_user_id
       AND deleted_at IS NULL;

    IF ROW_COUNT() = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Usuario inexistente o ya eliminado';
    END IF;
END$$
DELIMITER ;


-- Archivo: Soft_Delete/04_create_active_users_view.sql
-- Vista de consulta de usuarios activos sin exponer la columna password.
USE db_test;

CREATE OR REPLACE
ALGORITHM=UNDEFINED
SQL SECURITY INVOKER
VIEW vw_users_active AS
SELECT
    ID AS user_id,
    email,
    nickname,
    creation_date,
    last_update,
    last_login
FROM tb_users
WHERE deleted_at IS NULL;


-- Archivo: Views/vw_auditoria.sql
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



-- Archivo: Views/vw_product_category_summary.sql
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


-- Archivo: Views/vw_product_category_trace.sql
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


-- Archivo: Views/vw_total_products_by_category.sql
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


-- Archivo: Views/vw_trazabilidad.sql
USE db_test;
CREATE OR REPLACE SQL SECURITY INVOKER VIEW vw_trazabilidad_productos AS
-- El rol histórico procede de la bitácora; no se calcula con los roles actuales.
WITH insertions AS (SELECT l.*,ROW_NUMBER() OVER(PARTITION BY entity_id ORDER BY ID DESC) AS rn FROM tb_logs l WHERE table_name='tb_products' AND table_operation='Create' AND entity_id IS NOT NULL)
SELECT p.ID,p.SKU,p.name,p.description,p.current_price,p.current_stock,l.db_user AS inserted_by,l.db_role AS roles,l.operation_description,l.operation_date,l.ID AS log_id,l.db_account,l.role_source
FROM tb_products p LEFT JOIN insertions l ON l.entity_id=p.ID AND l.rn=1;
CREATE OR REPLACE SQL SECURITY INVOKER VIEW vw_trazabilidad_usuarios AS
WITH insertions AS (SELECT l.*,ROW_NUMBER() OVER(PARTITION BY entity_id ORDER BY ID DESC) AS rn FROM tb_logs l WHERE table_name='tb_users' AND table_operation='Create' AND entity_id IS NOT NULL)
SELECT u.ID,u.nick,u.nick AS nickname,u.email,u.rol,l.db_user AS inserted_by,l.db_role AS roles,l.operation_description,l.operation_date,l.ID AS log_id,l.db_account,l.role_source
FROM tb_users u LEFT JOIN insertions l ON l.entity_id=u.ID AND l.rn=1;


-- Archivo: Views/vw_trazabilidad_categorias.sql
/* ============================================================
   TRAZABILIDAD DE CATEGORÍAS — RAMA Practica03
   ============================================================ */
USE db_test;
CREATE OR REPLACE SQL SECURITY INVOKER VIEW vw_trazabilidad_categorias AS
SELECT l.ID AS log_id,
 l.entity_id AS category_id,
 l.table_operation AS operation,l.db_user,
 SUBSTRING_INDEX(l.db_user,'@',1) AS username,
 l.db_role AS roles,l.operation_description,l.operation_date,l.operation_status,l.db_account,l.role_source
FROM tb_logs l WHERE l.table_name IN ('tb_categories','tbc_categories');


-- Archivo: remote_users_privileges_creation.sql
-- Fuente: MTI-MarcoRH/Praticas_BDN_MATRICULA, rama Practica03.
-- Adaptado a matricula 240666; CREATE USER IF NOT EXISTS conserva contrasenas.
USE db_test;

/* ============================================================
   CREACIÓN DE USUARIOS REMOTOS
   ============================================================ */

CREATE USER IF NOT EXISTS 'marco.ramirez'@'%'
IDENTIFIED BY 'Cambiar_240666_marco!';

CREATE USER IF NOT EXISTS 'luis.david'@'%'
IDENTIFIED BY 'Cambiar_240666_luis!';

CREATE USER IF NOT EXISTS 'ivan.macin'@'%'
IDENTIFIED BY 'Cambiar_240666_ivan!';

CREATE USER IF NOT EXISTS 'ivan.ojeda'@'%'
IDENTIFIED BY 'Cambiar_240666_luis!';

CREATE USER IF NOT EXISTS 'jose.luis'@'%'
IDENTIFIED BY 'Cambiar_240666_ivan!';

CREATE USER IF NOT EXISTS 'alan.cruz'@'%'
IDENTIFIED BY 'Cambiar_240666_alan!';


/* ============================================================
   ASIGNACIÓN DE PRIVILEGIOS DIRECTOS
   ============================================================ */

/*
IMPORTANTE:
Este privilegio solamente debe asignarse al usuario administrador
*/

GRANT ALL PRIVILEGES ON *.*
TO 'luis.david'@'%';


/*
Asignar privilegios CRUD sobre la base db_test. solo 1 vez al usuario sin rol
no es considerada una buena práctica ya podría generar problemas de seguridad,
pero es para fines de aprendizaje.
*/

-- Ejemplo conservado para aprendizaje; ivan.macin mantiene unregistered.
-- GRANT SELECT, INSERT, UPDATE, DELETE
-- ON db_test.*
-- TO 'ivan.macin'@'%';


/* ============================================================
   CREACIÓN DE ROLES PARA EL SISTEMA E-COMMERCE
   ============================================================ */

CREATE ROLE IF NOT EXISTS 'super_admin';
CREATE ROLE IF NOT EXISTS 'admin';
CREATE ROLE IF NOT EXISTS 'saler';
CREATE ROLE IF NOT EXISTS 'buyer';
CREATE ROLE IF NOT EXISTS 'support';
CREATE ROLE IF NOT EXISTS 'common';
CREATE ROLE IF NOT EXISTS 'unregistered';


/* ============================================================
   ASIGNACIÓN DE PRIVILEGIOS A LOS ROLES
   ============================================================ */

/* SUPERADMIN */
GRANT ALL PRIVILEGES
ON *.*
TO 'super_admin';

/* ADMIN */
GRANT ALL PRIVILEGES
ON db_test.*
TO 'admin';


/* SUPPORT */
GRANT SELECT, INSERT, UPDATE
ON db_test.tb_users
TO 'support';

GRANT SELECT, UPDATE
ON db_test.tb_products
TO 'support';

GRANT SELECT, INSERT, UPDATE
ON db_test.tbc_categories
TO 'support';

GRANT SELECT, INSERT, UPDATE
ON db_test.tbd_products_categories
TO 'support';



/* SELLER */
GRANT SELECT, INSERT, UPDATE
ON db_test.tb_products
TO 'saler';

GRANT SELECT
ON db_test.tbc_categories
TO 'saler';

/* ============================================================
   ASIGNACIÓN DE ROLES A LOS USUARIOS
   ============================================================ */

-- Este deben ser ustedes
GRANT 'super_admin'
TO 'luis.david'@'%';

-- Este debe ser el Prof. Marco
GRANT 'admin'
TO 'marco.ramirez'@'%';

-- SOPORTE
GRANT 'support'
TO 'ivan.ojeda'@'%';

-- VENDEDORES
GRANT 'saler'
TO 'alan.cruz'@'%';

GRANT 'saler'
TO 'jose.luis'@'%';

/* ============================================================
   ESTABLECER ROLES PREDETERMINADOS
   ============================================================ */

/*
Esto permite que el rol se active automáticamente cuando
el usuario inicia sesión.
*/
SET DEFAULT ROLE 'super_admin'
TO 'luis.david'@'%';

SET DEFAULT ROLE 'admin'
TO 'marco.ramirez'@'%';

SET DEFAULT ROLE 'support'
TO 'ivan.ojeda'@'%';

SET DEFAULT ROLE 'saler'
TO 'alan.cruz'@'%';
SET DEFAULT ROLE 'saler'
TO 'jose.luis'@'%';


/* ============================================================
   MENSAJE DE CONFIRMACIÓN
   ============================================================ */

SELECT "Los usuarios y privilegios han sido creados correctamente" AS mensaje;






/* USUARIO NO REGISTRADO */
GRANT 'unregistered' TO 'ivan.macin'@'%';
SET DEFAULT ROLE 'unregistered' TO 'ivan.macin'@'%';

GRANT SELECT,INSERT,UPDATE ON db_test.tb_categories TO 'support';
GRANT SELECT,INSERT,UPDATE ON db_test.tb_product_categories TO 'support';
GRANT SELECT ON db_test.tb_categories TO 'saler';
GRANT SELECT ON db_test.tb_product_categories TO 'saler';
GRANT EXECUTE ON PROCEDURE db_test.sp_soft_delete_user TO 'admin';
GRANT SELECT ON db_test.vw_users_active TO 'support','saler';
GRANT SELECT ON db_test.vw_product_category_summary TO 'support','saler';
GRANT SELECT ON db_test.vw_product_category_trace TO 'support','saler';
GRANT SELECT ON db_test.vw_total_products_by_category TO 'support','saler';
GRANT SELECT ON db_test.vw_trazabilidad_productos TO 'support','saler';
GRANT SELECT ON db_test.vw_trazabilidad_usuarios TO 'support','saler';
GRANT SELECT ON db_test.vw_product_insertions TO 'support','saler';
GRANT SELECT ON db_test.vw_user_insertions TO 'support','saler';
GRANT SELECT ON db_test.vw_product_audit TO 'support','saler';
GRANT SELECT ON db_test.tb_logs TO 'support','saler';

/* Verificación de acceso a las vistas de órdenes, compras y pagos. */
-- Las vistas SECURITY INVOKER requieren permisos sobre las tablas consultadas.
GRANT SELECT (ID, email) ON db_test.tb_users TO 'saler';
GRANT SELECT ON db_test.tb_orders TO 'support', 'saler';
GRANT SELECT ON db_test.tb_order_details TO 'support', 'saler';
GRANT SELECT ON db_test.tb_purchases TO 'support', 'saler';
GRANT SELECT ON db_test.tb_payments TO 'support', 'saler';
GRANT SELECT ON db_test.vw_orders_summary TO 'support', 'saler';
GRANT SELECT ON db_test.vw_orders_active TO 'support', 'saler';
GRANT SELECT ON db_test.vw_order_details TO 'support', 'saler';
GRANT SELECT ON db_test.vw_purchases_summary TO 'support', 'saler';
GRANT SELECT ON db_test.vw_payments_detail TO 'support', 'saler';

/* Actualización de roles de la aplicación. */
-- nickname es un alias generado de nick; no modificar la columna generada.
UPDATE tb_users SET rol = 'super_admin' WHERE nickname = 'luis.david' AND rol <> 'super_admin';
UPDATE tb_users SET rol = 'admin' WHERE nickname = 'marco.ramirez' AND rol <> 'admin';
UPDATE tb_users SET rol = 'support' WHERE nickname = 'ivan.ojeda' AND rol <> 'support';
UPDATE tb_users SET rol = 'saler' WHERE nickname IN ('alan.cruz','jose.luis') AND rol <> 'saler';
UPDATE tb_users SET rol = 'unregistered' WHERE nickname = 'ivan.macin' AND rol <> 'unregistered';

-- Verificación de los mismos usuarios y roles del proyecto.
SELECT nickname, rol FROM tb_users
WHERE nickname IN ('luis.david','marco.ramirez','ivan.ojeda','alan.cruz','jose.luis','ivan.macin')
ORDER BY nickname;

-- Privilegios de las tablas f?sicas y de la vista de trazabilidad docente.
GRANT SELECT ON db_test.tbd_products_categories TO 'saler';
GRANT SELECT ON db_test.vw_trazabilidad_categorias TO 'support','saler';


-- Archivo: Soft_Delete/06_productos.sql
USE db_test;
DROP PROCEDURE IF EXISTS sp_restore_product;
DELIMITER $$
CREATE PROCEDURE `sp_restore_product`(
    IN p_product_id INT UNSIGNED
)
BEGIN

    IF NOT EXISTS (
        SELECT 1
        FROM tb_products
        WHERE ID = p_product_id
    ) THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'El producto especificado no existe';

    END IF;


    IF EXISTS (
        SELECT 1
        FROM tb_products
        WHERE ID = p_product_id
          AND status = b'1'
    ) THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'El producto ya se encuentra activo';

    END IF;


    UPDATE tb_products
    SET status = b'1'
    WHERE ID = p_product_id;

END$$
DELIMITER ;
DROP PROCEDURE IF EXISTS sp_soft_delete_product;
DELIMITER $$
CREATE PROCEDURE `sp_soft_delete_product`(
    IN p_product_id INT UNSIGNED
)
BEGIN


    IF NOT EXISTS (
        SELECT 1
        FROM tb_products
        WHERE ID = p_product_id
    ) THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'El producto especificado no existe';

    END IF;



    IF EXISTS (
        SELECT 1
        FROM tb_products
        WHERE ID = p_product_id
          AND status = b'0'
    ) THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'El producto ya se encuentra eliminado';

    END IF;



    UPDATE tb_products
    SET status = b'0'
    WHERE ID = p_product_id;

END$$
DELIMITER ;
GRANT EXECUTE ON PROCEDURE db_test.sp_restore_product TO 'admin';
GRANT EXECUTE ON PROCEDURE db_test.sp_soft_delete_product TO 'admin';
