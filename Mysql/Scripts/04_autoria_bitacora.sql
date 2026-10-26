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
