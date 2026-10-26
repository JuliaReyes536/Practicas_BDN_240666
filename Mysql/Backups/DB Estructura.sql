-- MySQL dump 10.13  Distrib 8.0.46, for Win64 (x86_64)
--
-- Host: 127.0.0.1    Database: db_test
-- ------------------------------------------------------
-- Server version	8.0.46

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Temporary view structure for view `tb_categories`
--

DROP TABLE IF EXISTS `tb_categories`;
/*!50001 DROP VIEW IF EXISTS `tb_categories`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `tb_categories` AS SELECT 
 1 AS `ID`,
 1 AS `code`,
 1 AS `name`,
 1 AS `description`,
 1 AS `parent_id`,
 1 AS `status`,
 1 AS `creation_date`,
 1 AS `last_update`*/;
SET character_set_client = @saved_cs_client;

--
-- Table structure for table `tb_logs`
--

DROP TABLE IF EXISTS `tb_logs`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `tb_logs` (
  `ID` int NOT NULL AUTO_INCREMENT,
  `table_name` varchar(100) NOT NULL,
  `table_operation` enum('Create','Read','Update','Delete') NOT NULL,
  `db_user` varchar(80) NOT NULL,
  `operation_description` text NOT NULL,
  `operation_date` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `operation_status` bit(1) DEFAULT b'1',
  `db_role` text,
  `entity_id` bigint unsigned DEFAULT NULL,
  `related_id` bigint unsigned DEFAULT NULL,
  `db_account` varchar(288) DEFAULT NULL,
  `role_source` varchar(40) NOT NULL DEFAULT 'LEGACY_UNSPECIFIED',
  PRIMARY KEY (`ID`)
) ENGINE=InnoDB AUTO_INCREMENT=10242 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_logs_capture_author` BEFORE INSERT ON `tb_logs` FOR EACH ROW BEGIN
 DECLARE v_user VARCHAR(128);
 DECLARE v_client_host VARCHAR(255);
 DECLARE v_account_host VARCHAR(255);
 DECLARE v_roles TEXT;
 SET v_user=SUBSTRING_INDEX(USER(),'@',1);
 SET v_client_host=SUBSTRING_INDEX(USER(),'@',-1);
 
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
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_logs_preserve_author` BEFORE UPDATE ON `tb_logs` FOR EACH ROW BEGIN
 SET NEW.db_user=OLD.db_user;
 SET NEW.db_role=OLD.db_role;
 SET NEW.db_account=OLD.db_account;
 SET NEW.role_source=OLD.role_source;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `tb_order_details`
--

DROP TABLE IF EXISTS `tb_order_details`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `tb_order_details` (
  `ID` bigint unsigned NOT NULL AUTO_INCREMENT,
  `order_id` bigint unsigned NOT NULL,
  `product_id` int unsigned NOT NULL,
  `product_sku` varchar(80) COLLATE utf8mb4_unicode_ci NOT NULL,
  `product_name` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `quantity` int unsigned NOT NULL,
  `unit_price` decimal(10,2) NOT NULL,
  `line_total` decimal(12,2) GENERATED ALWAYS AS ((`quantity` * `unit_price`)) STORED,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`ID`),
  UNIQUE KEY `uq_tb_order_details_order_product` (`order_id`,`product_id`),
  KEY `ix_tb_order_details_product` (`product_id`),
  CONSTRAINT `fk_tb_order_details_order` FOREIGN KEY (`order_id`) REFERENCES `tb_orders` (`ID`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_tb_order_details_product` FOREIGN KEY (`product_id`) REFERENCES `tb_products` (`ID`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `chk_tb_order_details_quantity` CHECK ((`quantity` > 0)),
  CONSTRAINT `chk_tb_order_details_unit_price` CHECK ((`unit_price` >= 0))
) ENGINE=InnoDB AUTO_INCREMENT=12 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_order_details_after_insert` AFTER INSERT ON `tb_order_details` FOR EACH ROW BEGIN
    INSERT INTO tb_logs (table_name, table_operation, db_user, db_role, operation_description, operation_date, operation_status)
    VALUES ('tb_order_details', 'Create', USER(), COALESCE(NULLIF(CURRENT_ROLE(), 'NONE'), 'NONE'),
            CONCAT('Detalle creado - ID: ', NEW.ID, ', orden ID: ', NEW.order_id,
                   ', producto ID: ', NEW.product_id, ', SKU: ', NEW.product_sku,
                   ', cantidad: ', NEW.quantity, ', precio: ', NEW.unit_price), CURRENT_TIMESTAMP, b'1');
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_order_details_after_update` AFTER UPDATE ON `tb_order_details` FOR EACH ROW BEGIN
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
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_order_details_after_delete` AFTER DELETE ON `tb_order_details` FOR EACH ROW BEGIN
    INSERT INTO tb_logs (table_name, table_operation, db_user, db_role, operation_description, operation_date, operation_status)
    VALUES ('tb_order_details', 'Delete', USER(), COALESCE(NULLIF(CURRENT_ROLE(), 'NONE'), 'NONE'),
            CONCAT('Detalle eliminado físicamente - ID: ', OLD.ID, ', orden ID: ', OLD.order_id,
                   ', producto ID: ', OLD.product_id), CURRENT_TIMESTAMP, b'1');
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `tb_orders`
--

DROP TABLE IF EXISTS `tb_orders`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `tb_orders` (
  `ID` bigint unsigned NOT NULL AUTO_INCREMENT,
  `order_number` varchar(32) COLLATE utf8mb4_unicode_ci NOT NULL,
  `user_id` int NOT NULL,
  `ordered_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `order_status` enum('pending','confirmed','processing','shipped','delivered','cancelled') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'pending',
  `shipping_status` enum('pending','preparing','shipped','delivered','returned','not_applicable') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'pending',
  `recipient_name` varchar(150) COLLATE utf8mb4_unicode_ci NOT NULL,
  `recipient_phone` varchar(30) COLLATE utf8mb4_unicode_ci NOT NULL,
  `address_line` varchar(220) COLLATE utf8mb4_unicode_ci NOT NULL,
  `neighborhood` varchar(120) COLLATE utf8mb4_unicode_ci NOT NULL,
  `city` varchar(120) COLLATE utf8mb4_unicode_ci NOT NULL,
  `state_region` varchar(120) COLLATE utf8mb4_unicode_ci NOT NULL,
  `postal_code` varchar(12) COLLATE utf8mb4_unicode_ci NOT NULL,
  `country_code` char(2) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'MX',
  `subtotal` decimal(12,2) NOT NULL,
  `shipping_cost` decimal(12,2) NOT NULL DEFAULT '0.00',
  `total_amount` decimal(12,2) NOT NULL,
  `notes` varchar(500) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `deleted_at` datetime DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`ID`),
  UNIQUE KEY `uq_tb_orders_order_number` (`order_number`),
  KEY `ix_tb_orders_user_ordered` (`user_id`,`ordered_at`),
  KEY `ix_tb_orders_status_ordered` (`order_status`,`ordered_at`),
  KEY `ix_tb_orders_shipping_status` (`shipping_status`),
  CONSTRAINT `fk_tb_orders_user` FOREIGN KEY (`user_id`) REFERENCES `tb_users` (`ID`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `chk_tb_orders_amounts` CHECK (((`subtotal` >= 0) and (`shipping_cost` >= 0) and (`total_amount` = (`subtotal` + `shipping_cost`)))),
  CONSTRAINT `chk_tb_orders_soft_delete` CHECK (((`deleted_at` is null) or (`order_status` = _utf8mb4'cancelled')))
) ENGINE=InnoDB AUTO_INCREMENT=12 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_orders_after_insert` AFTER INSERT ON `tb_orders` FOR EACH ROW BEGIN
    INSERT INTO tb_logs (table_name, table_operation, db_user, db_role, operation_description, operation_date, operation_status)
    VALUES ('tb_orders', 'Create', USER(), COALESCE(NULLIF(CURRENT_ROLE(), 'NONE'), 'NONE'),
            CONCAT('Orden creada - ID: ', NEW.ID, ', número: ', NEW.order_number,
                   ', usuario ID: ', NEW.user_id, ', total: ', NEW.total_amount), CURRENT_TIMESTAMP, b'1');
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_orders_after_update` AFTER UPDATE ON `tb_orders` FOR EACH ROW BEGIN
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
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_orders_after_delete` AFTER DELETE ON `tb_orders` FOR EACH ROW BEGIN
    INSERT INTO tb_logs (table_name, table_operation, db_user, db_role, operation_description, operation_date, operation_status)
    VALUES ('tb_orders', 'Delete', USER(), COALESCE(NULLIF(CURRENT_ROLE(), 'NONE'), 'NONE'),
            CONCAT('Orden eliminada físicamente - ID: ', OLD.ID, ', número: ', OLD.order_number), CURRENT_TIMESTAMP, b'1');
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `tb_payments`
--

DROP TABLE IF EXISTS `tb_payments`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `tb_payments` (
  `ID` bigint unsigned NOT NULL AUTO_INCREMENT,
  `order_id` bigint unsigned NOT NULL,
  `user_id` int NOT NULL,
  `payment_method` enum('cash','card','bank_transfer','digital_wallet','other') COLLATE utf8mb4_unicode_ci NOT NULL,
  `payment_type` enum('one_time','deposit','installment','refund') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'one_time',
  `payment_status` enum('pending','authorized','paid','failed','refunded') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'pending',
  `amount` decimal(12,2) NOT NULL,
  `payment_reference` varchar(120) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `paid_at` datetime DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`ID`),
  KEY `ix_tb_payments_order_created` (`order_id`,`created_at`),
  KEY `ix_tb_payments_user_created` (`user_id`,`created_at`),
  KEY `ix_tb_payments_status` (`payment_status`),
  KEY `ix_tb_payments_reference` (`payment_reference`),
  CONSTRAINT `fk_tb_payments_order` FOREIGN KEY (`order_id`) REFERENCES `tb_orders` (`ID`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_tb_payments_user` FOREIGN KEY (`user_id`) REFERENCES `tb_users` (`ID`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `chk_tb_payments_amount` CHECK ((`amount` > 0))
) ENGINE=InnoDB AUTO_INCREMENT=23 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_payments_after_insert` AFTER INSERT ON `tb_payments` FOR EACH ROW BEGIN
    INSERT INTO tb_logs (table_name, table_operation, db_user, db_role, operation_description, operation_date, operation_status)
    VALUES ('tb_payments', 'Create', USER(), COALESCE(NULLIF(CURRENT_ROLE(), 'NONE'), 'NONE'),
            CONCAT('Pago creado - ID: ', NEW.ID, ', orden ID: ', NEW.order_id, ', usuario ID: ', NEW.user_id,
                   ', método: ', NEW.payment_method, ', tipo: ', NEW.payment_type,
                   ', estado: ', NEW.payment_status, ', importe: ', NEW.amount), CURRENT_TIMESTAMP, b'1');
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_payments_after_update` AFTER UPDATE ON `tb_payments` FOR EACH ROW BEGIN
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
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_payments_after_delete` AFTER DELETE ON `tb_payments` FOR EACH ROW BEGIN
    INSERT INTO tb_logs (table_name, table_operation, db_user, db_role, operation_description, operation_date, operation_status)
    VALUES ('tb_payments', 'Delete', USER(), COALESCE(NULLIF(CURRENT_ROLE(), 'NONE'), 'NONE'),
            CONCAT('Pago eliminado físicamente - ID: ', OLD.ID, ', orden ID: ', OLD.order_id), CURRENT_TIMESTAMP, b'1');
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Temporary view structure for view `tb_product_categories`
--

DROP TABLE IF EXISTS `tb_product_categories`;
/*!50001 DROP VIEW IF EXISTS `tb_product_categories`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `tb_product_categories` AS SELECT 
 1 AS `product_id`,
 1 AS `category_id`,
 1 AS `assigned_at`*/;
SET character_set_client = @saved_cs_client;

--
-- Table structure for table `tb_products`
--

DROP TABLE IF EXISTS `tb_products`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `tb_products` (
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
) ENGINE=InnoDB AUTO_INCREMENT=5030 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_products_after_insert` AFTER INSERT ON `tb_products` FOR EACH ROW BEGIN
 INSERT INTO tb_logs(table_name,table_operation,db_user,db_role,operation_description,operation_date,operation_status)
 VALUES('tb_products','Create',USER(),COALESCE(NULLIF(CURRENT_ROLE(),'NONE'),'NONE'),CONCAT('Producto creado. ID=',NEW.ID, ', SKU=',NEW.SKU),CURRENT_TIMESTAMP,b'1');
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_products_after_update` AFTER UPDATE ON `tb_products` FOR EACH ROW BEGIN
 INSERT INTO tb_logs(table_name,table_operation,db_user,db_role,operation_description,operation_date,operation_status)
 VALUES('tb_products','Update',USER(),COALESCE(NULLIF(CURRENT_ROLE(),'NONE'),'NONE'),CONCAT('Producto actualizado. ID=',NEW.ID, ', precio=',NEW.current_price, ', stock=',NEW.current_stock),CURRENT_TIMESTAMP,b'1');
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_products_after_delete` AFTER DELETE ON `tb_products` FOR EACH ROW BEGIN
 INSERT INTO tb_logs(table_name,table_operation,db_user,db_role,operation_description,operation_date,operation_status)
 VALUES('tb_products','Delete',USER(),COALESCE(NULLIF(CURRENT_ROLE(),'NONE'),'NONE'),CONCAT('Producto eliminado. ID=',OLD.ID),CURRENT_TIMESTAMP,b'1');
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `tb_purchases`
--

DROP TABLE IF EXISTS `tb_purchases`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `tb_purchases` (
  `ID` bigint unsigned NOT NULL AUTO_INCREMENT,
  `purchase_number` varchar(32) COLLATE utf8mb4_unicode_ci NOT NULL,
  `order_id` bigint unsigned NOT NULL,
  `purchased_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `purchase_status` enum('completed','refunded','disputed') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'completed',
  `amount` decimal(12,2) NOT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`ID`),
  UNIQUE KEY `uq_tb_purchases_purchase_number` (`purchase_number`),
  UNIQUE KEY `uq_tb_purchases_order` (`order_id`),
  KEY `ix_tb_purchases_date_status` (`purchased_at`,`purchase_status`),
  CONSTRAINT `fk_tb_purchases_order` FOREIGN KEY (`order_id`) REFERENCES `tb_orders` (`ID`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `chk_tb_purchases_amount` CHECK ((`amount` >= 0))
) ENGINE=InnoDB AUTO_INCREMENT=12 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_purchases_after_insert` AFTER INSERT ON `tb_purchases` FOR EACH ROW BEGIN
    INSERT INTO tb_logs (table_name, table_operation, db_user, db_role, operation_description, operation_date, operation_status)
    VALUES ('tb_purchases', 'Create', USER(), COALESCE(NULLIF(CURRENT_ROLE(), 'NONE'), 'NONE'),
            CONCAT('Compra consolidada creada - ID: ', NEW.ID, ', número: ', NEW.purchase_number,
                   ', orden ID: ', NEW.order_id, ', importe: ', NEW.amount), CURRENT_TIMESTAMP, b'1');
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_purchases_after_update` AFTER UPDATE ON `tb_purchases` FOR EACH ROW BEGIN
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
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_purchases_after_delete` AFTER DELETE ON `tb_purchases` FOR EACH ROW BEGIN
    INSERT INTO tb_logs (table_name, table_operation, db_user, db_role, operation_description, operation_date, operation_status)
    VALUES ('tb_purchases', 'Delete', USER(), COALESCE(NULLIF(CURRENT_ROLE(), 'NONE'), 'NONE'),
            CONCAT('Compra consolidada eliminada físicamente - ID: ', OLD.ID, ', orden ID: ', OLD.order_id), CURRENT_TIMESTAMP, b'1');
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `tb_users`
--

DROP TABLE IF EXISTS `tb_users`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `tb_users` (
  `ID` int NOT NULL AUTO_INCREMENT,
  `email` varchar(80) NOT NULL,
  `nick` varchar(100) NOT NULL,
  `password` varchar(255) NOT NULL,
  `creation_date` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `last_update` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `last_login` datetime DEFAULT NULL,
  `nickname` varchar(100) GENERATED ALWAYS AS (`nick`) VIRTUAL,
  `rol` varchar(32) NOT NULL DEFAULT 'unregistered',
  `deleted_at` datetime DEFAULT NULL,
  PRIMARY KEY (`ID`),
  UNIQUE KEY `email` (`email`),
  UNIQUE KEY `nickname` (`nick`)
) ENGINE=InnoDB AUTO_INCREMENT=11 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_users_after_insert` AFTER INSERT ON `tb_users` FOR EACH ROW BEGIN
 INSERT INTO tb_logs(table_name,table_operation,db_user,db_role,operation_description,operation_date,operation_status)
 VALUES('tb_users','Create',USER(),COALESCE(NULLIF(CURRENT_ROLE(),'NONE'),'NONE'),CONCAT('Usuario creado. ID=', NEW.ID, ', nick=',NEW.nick),CURRENT_TIMESTAMP,b'1');
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_users_after_update` AFTER UPDATE ON `tb_users` FOR EACH ROW BEGIN
 INSERT INTO tb_logs(table_name,table_operation,db_user,db_role,operation_description,operation_date,operation_status)
 VALUES('tb_users','Update',USER(),COALESCE(NULLIF(CURRENT_ROLE(),'NONE'),'NONE'),CONCAT('Usuario actualizado. ID=',NEW.ID, ', deleted_at=',COALESCE(CAST(NEW.deleted_at AS CHAR),'NULL')),CURRENT_TIMESTAMP,b'1');
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_users_after_delete` AFTER DELETE ON `tb_users` FOR EACH ROW BEGIN
 INSERT INTO tb_logs(table_name,table_operation,db_user,db_role,operation_description,operation_date,operation_status)
 VALUES('tb_users','Delete',USER(),COALESCE(NULLIF(CURRENT_ROLE(),'NONE'),'NONE'),CONCAT('Usuario eliminado. ID=',OLD.ID),CURRENT_TIMESTAMP,b'1');
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `tbc_categories`
--

DROP TABLE IF EXISTS `tbc_categories`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `tbc_categories` (
  `ID` int unsigned NOT NULL AUTO_INCREMENT,
  `code` varchar(10) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `name` varchar(120) COLLATE utf8mb4_unicode_ci NOT NULL,
  `description` text COLLATE utf8mb4_unicode_ci,
  `status` bit(1) NOT NULL DEFAULT b'1',
  `creation_date` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `last_update` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `sup_id_category` int unsigned DEFAULT NULL,
  PRIMARY KEY (`ID`),
  UNIQUE KEY `uk_tb_categories_code` (`code`),
  UNIQUE KEY `uk_tb_categories_name` (`name`),
  KEY `fk_categories_parent` (`sup_id_category`),
  CONSTRAINT `fk_categories_parent` FOREIGN KEY (`sup_id_category`) REFERENCES `tbc_categories` (`ID`)
) ENGINE=InnoDB AUTO_INCREMENT=25 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_categories_before_insert` BEFORE INSERT ON `tbc_categories` FOR EACH ROW BEGIN
 IF NEW.code='' THEN SET NEW.code=LEFT(SHA2(NEW.name,256),10); END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_categories_after_insert` AFTER INSERT ON `tbc_categories` FOR EACH ROW BEGIN
 INSERT INTO tb_logs(table_name,table_operation,db_user,db_role,operation_description,operation_date,operation_status)
 VALUES('tb_categories','Create',USER(),COALESCE(NULLIF(CURRENT_ROLE(),'NONE'),'NONE'),CONCAT('Categoria creada. ID=',NEW.ID, ', nombre=',NEW.name),CURRENT_TIMESTAMP,b'1');
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_categories_after_update` AFTER UPDATE ON `tbc_categories` FOR EACH ROW BEGIN
 INSERT INTO tb_logs(table_name,table_operation,db_user,db_role,operation_description,operation_date,operation_status)
 VALUES('tb_categories','Update',USER(),COALESCE(NULLIF(CURRENT_ROLE(),'NONE'),'NONE'),CONCAT('Categoria actualizada. ID=',NEW.ID),CURRENT_TIMESTAMP,b'1');
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_categories_after_delete` AFTER DELETE ON `tbc_categories` FOR EACH ROW BEGIN
 INSERT INTO tb_logs(table_name,table_operation,db_user,db_role,operation_description,operation_date,operation_status)
 VALUES('tb_categories','Delete',USER(),COALESCE(NULLIF(CURRENT_ROLE(),'NONE'),'NONE'),CONCAT('Categoria eliminada. ID=',OLD.ID),CURRENT_TIMESTAMP,b'1');
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `tbd_products_categories`
--

DROP TABLE IF EXISTS `tbd_products_categories`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `tbd_products_categories` (
  `product_id` int unsigned NOT NULL,
  `category_id` int unsigned NOT NULL,
  `creation_date` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `status` bit(1) NOT NULL DEFAULT b'1',
  `last_update` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`product_id`,`category_id`),
  KEY `fk_product_categories_category` (`category_id`),
  CONSTRAINT `fk_product_categories_category` FOREIGN KEY (`category_id`) REFERENCES `tbc_categories` (`ID`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_product_categories_product` FOREIGN KEY (`product_id`) REFERENCES `tb_products` (`ID`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_product_categories_after_insert` AFTER INSERT ON `tbd_products_categories` FOR EACH ROW BEGIN
 INSERT INTO tb_logs(table_name,table_operation,db_user,db_role,operation_description,operation_date,operation_status)
 VALUES('tb_product_categories','Create',USER(),COALESCE(NULLIF(CURRENT_ROLE(),'NONE'),'NONE'),CONCAT('Producto ID: ',NEW.product_id, ', Categoria ID: ',NEW.category_id),CURRENT_TIMESTAMP,b'1');
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_product_categories_after_update` AFTER UPDATE ON `tbd_products_categories` FOR EACH ROW BEGIN
 INSERT INTO tb_logs(table_name,table_operation,db_user,db_role,operation_description,operation_date,operation_status)
 VALUES('tb_product_categories','Update',USER(),COALESCE(NULLIF(CURRENT_ROLE(),'NONE'),'NONE'),CONCAT('Producto ID: ',NEW.product_id, ', Categoria ID: ',NEW.category_id),CURRENT_TIMESTAMP,b'1');
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_product_categories_after_delete` AFTER DELETE ON `tbd_products_categories` FOR EACH ROW BEGIN
 INSERT INTO tb_logs(table_name,table_operation,db_user,db_role,operation_description,operation_date,operation_status)
 VALUES('tb_product_categories','Delete',USER(),COALESCE(NULLIF(CURRENT_ROLE(),'NONE'),'NONE'),CONCAT('Producto ID: ',OLD.product_id, ', Categoria ID: ',OLD.category_id),CURRENT_TIMESTAMP,b'1');
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Temporary view structure for view `vw_order_details`
--

DROP TABLE IF EXISTS `vw_order_details`;
/*!50001 DROP VIEW IF EXISTS `vw_order_details`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_order_details` AS SELECT 
 1 AS `order_detail_id`,
 1 AS `order_id`,
 1 AS `order_number`,
 1 AS `ordered_at`,
 1 AS `order_status`,
 1 AS `product_id`,
 1 AS `product_sku`,
 1 AS `product_name`,
 1 AS `quantity`,
 1 AS `unit_price`,
 1 AS `line_total`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_orders_active`
--

DROP TABLE IF EXISTS `vw_orders_active`;
/*!50001 DROP VIEW IF EXISTS `vw_orders_active`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_orders_active` AS SELECT 
 1 AS `ID`,
 1 AS `order_number`,
 1 AS `user_id`,
 1 AS `ordered_at`,
 1 AS `order_status`,
 1 AS `shipping_status`,
 1 AS `recipient_name`,
 1 AS `recipient_phone`,
 1 AS `address_line`,
 1 AS `neighborhood`,
 1 AS `city`,
 1 AS `state_region`,
 1 AS `postal_code`,
 1 AS `country_code`,
 1 AS `subtotal`,
 1 AS `shipping_cost`,
 1 AS `total_amount`,
 1 AS `notes`,
 1 AS `deleted_at`,
 1 AS `created_at`,
 1 AS `updated_at`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_orders_summary`
--

DROP TABLE IF EXISTS `vw_orders_summary`;
/*!50001 DROP VIEW IF EXISTS `vw_orders_summary`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_orders_summary` AS SELECT 
 1 AS `order_id`,
 1 AS `order_number`,
 1 AS `user_id`,
 1 AS `customer`,
 1 AS `ordered_at`,
 1 AS `order_status`,
 1 AS `shipping_status`,
 1 AS `recipient_name`,
 1 AS `city`,
 1 AS `state_region`,
 1 AS `subtotal`,
 1 AS `shipping_cost`,
 1 AS `total_amount`,
 1 AS `item_count`,
 1 AS `total_units`,
 1 AS `paid_amount`,
 1 AS `balance_due`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_payments_detail`
--

DROP TABLE IF EXISTS `vw_payments_detail`;
/*!50001 DROP VIEW IF EXISTS `vw_payments_detail`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_payments_detail` AS SELECT 
 1 AS `payment_id`,
 1 AS `order_id`,
 1 AS `order_number`,
 1 AS `user_id`,
 1 AS `payer`,
 1 AS `payment_method`,
 1 AS `payment_type`,
 1 AS `payment_status`,
 1 AS `amount`,
 1 AS `payment_reference`,
 1 AS `paid_at`,
 1 AS `created_at`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_product_audit`
--

DROP TABLE IF EXISTS `vw_product_audit`;
/*!50001 DROP VIEW IF EXISTS `vw_product_audit`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_product_audit` AS SELECT 
 1 AS `product_id`,
 1 AS `SKU`,
 1 AS `product_name`,
 1 AS `categorias`,
 1 AS `current_price`,
 1 AS `current_stock`,
 1 AS `inserted_by`,
 1 AS `insert_role`,
 1 AS `insertion_date`,
 1 AS `updated_by`,
 1 AS `update_role`,
 1 AS `last_update_date`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_product_category_summary`
--

DROP TABLE IF EXISTS `vw_product_category_summary`;
/*!50001 DROP VIEW IF EXISTS `vw_product_category_summary`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_product_category_summary` AS SELECT 
 1 AS `product_id`,
 1 AS `SKU`,
 1 AS `producto`,
 1 AS `current_price`,
 1 AS `current_stock`,
 1 AS `status`,
 1 AS `num_categorias`,
 1 AS `categorias`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_product_category_trace`
--

DROP TABLE IF EXISTS `vw_product_category_trace`;
/*!50001 DROP VIEW IF EXISTS `vw_product_category_trace`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_product_category_trace` AS SELECT 
 1 AS `product_id`,
 1 AS `SKU`,
 1 AS `producto`,
 1 AS `category_id`,
 1 AS `categoria`,
 1 AS `fecha_asignacion`,
 1 AS `categorizado_por`,
 1 AS `rol`,
 1 AS `fecha_registro`,
 1 AS `inserted_by`,
 1 AS `db_account`,
 1 AS `role_source`,
 1 AS `log_id`,
 1 AS `updated_by`,
 1 AS `update_roles`,
 1 AS `last_update_date`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_product_insertions`
--

DROP TABLE IF EXISTS `vw_product_insertions`;
/*!50001 DROP VIEW IF EXISTS `vw_product_insertions`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_product_insertions` AS SELECT 
 1 AS `product_id`,
 1 AS `SKU`,
 1 AS `product_name`,
 1 AS `description`,
 1 AS `categorias`,
 1 AS `current_price`,
 1 AS `current_stock`,
 1 AS `inserted_by`,
 1 AS `role_name`,
 1 AS `operation_description`,
 1 AS `insertion_date`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_purchases_summary`
--

DROP TABLE IF EXISTS `vw_purchases_summary`;
/*!50001 DROP VIEW IF EXISTS `vw_purchases_summary`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_purchases_summary` AS SELECT 
 1 AS `purchase_id`,
 1 AS `purchase_number`,
 1 AS `order_id`,
 1 AS `order_number`,
 1 AS `user_id`,
 1 AS `customer`,
 1 AS `purchased_at`,
 1 AS `purchase_status`,
 1 AS `amount`,
 1 AS `paid_amount`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_total_products_by_category`
--

DROP TABLE IF EXISTS `vw_total_products_by_category`;
/*!50001 DROP VIEW IF EXISTS `vw_total_products_by_category`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_total_products_by_category` AS SELECT 
 1 AS `category_ID`,
 1 AS `category_path`,
 1 AS `category_level`,
 1 AS `total_products`,
 1 AS `total_active_products`,
 1 AS `total_inactive_products`,
 1 AS `total_uncategorized_products`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_trazabilidad_categorias`
--

DROP TABLE IF EXISTS `vw_trazabilidad_categorias`;
/*!50001 DROP VIEW IF EXISTS `vw_trazabilidad_categorias`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_trazabilidad_categorias` AS SELECT 
 1 AS `log_id`,
 1 AS `category_id`,
 1 AS `operation`,
 1 AS `db_user`,
 1 AS `username`,
 1 AS `roles`,
 1 AS `operation_description`,
 1 AS `operation_date`,
 1 AS `operation_status`,
 1 AS `db_account`,
 1 AS `role_source`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_trazabilidad_productos`
--

DROP TABLE IF EXISTS `vw_trazabilidad_productos`;
/*!50001 DROP VIEW IF EXISTS `vw_trazabilidad_productos`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_trazabilidad_productos` AS SELECT 
 1 AS `ID`,
 1 AS `SKU`,
 1 AS `name`,
 1 AS `description`,
 1 AS `current_price`,
 1 AS `current_stock`,
 1 AS `inserted_by`,
 1 AS `roles`,
 1 AS `operation_description`,
 1 AS `operation_date`,
 1 AS `log_id`,
 1 AS `db_account`,
 1 AS `role_source`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_trazabilidad_usuarios`
--

DROP TABLE IF EXISTS `vw_trazabilidad_usuarios`;
/*!50001 DROP VIEW IF EXISTS `vw_trazabilidad_usuarios`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_trazabilidad_usuarios` AS SELECT 
 1 AS `ID`,
 1 AS `nick`,
 1 AS `nickname`,
 1 AS `email`,
 1 AS `rol`,
 1 AS `inserted_by`,
 1 AS `roles`,
 1 AS `operation_description`,
 1 AS `operation_date`,
 1 AS `log_id`,
 1 AS `db_account`,
 1 AS `role_source`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_user_insertions`
--

DROP TABLE IF EXISTS `vw_user_insertions`;
/*!50001 DROP VIEW IF EXISTS `vw_user_insertions`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_user_insertions` AS SELECT 
 1 AS `user_id`,
 1 AS `email`,
 1 AS `nickname`,
 1 AS `creation_date`,
 1 AS `inserted_by`,
 1 AS `role_name`,
 1 AS `operation_description`,
 1 AS `insertion_date`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_users_active`
--

DROP TABLE IF EXISTS `vw_users_active`;
/*!50001 DROP VIEW IF EXISTS `vw_users_active`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_users_active` AS SELECT 
 1 AS `user_id`,
 1 AS `email`,
 1 AS `nickname`,
 1 AS `creation_date`,
 1 AS `last_update`,
 1 AS `last_login`*/;
SET character_set_client = @saved_cs_client;

--
-- Dumping events for database 'db_test'
--

--
-- Dumping routines for database 'db_test'
--
/*!50003 DROP PROCEDURE IF EXISTS `sp_restore_product` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_restore_product`(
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

END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_soft_delete_product` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_soft_delete_product`(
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

END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_soft_delete_user` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_soft_delete_user`(IN p_user_id INT)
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
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Final view structure for view `tb_categories`
--

/*!50001 DROP VIEW IF EXISTS `tb_categories`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY INVOKER */
/*!50001 VIEW `tb_categories` AS select `tbc_categories`.`ID` AS `ID`,`tbc_categories`.`code` AS `code`,`tbc_categories`.`name` AS `name`,`tbc_categories`.`description` AS `description`,`tbc_categories`.`sup_id_category` AS `parent_id`,`tbc_categories`.`status` AS `status`,`tbc_categories`.`creation_date` AS `creation_date`,`tbc_categories`.`last_update` AS `last_update` from `tbc_categories` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `tb_product_categories`
--

/*!50001 DROP VIEW IF EXISTS `tb_product_categories`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY INVOKER */
/*!50001 VIEW `tb_product_categories` AS select `tbd_products_categories`.`product_id` AS `product_id`,`tbd_products_categories`.`category_id` AS `category_id`,`tbd_products_categories`.`creation_date` AS `assigned_at` from `tbd_products_categories` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_order_details`
--

/*!50001 DROP VIEW IF EXISTS `vw_order_details`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY INVOKER */
/*!50001 VIEW `vw_order_details` AS select `d`.`ID` AS `order_detail_id`,`o`.`ID` AS `order_id`,`o`.`order_number` AS `order_number`,`o`.`ordered_at` AS `ordered_at`,`o`.`order_status` AS `order_status`,`d`.`product_id` AS `product_id`,`d`.`product_sku` AS `product_sku`,`d`.`product_name` AS `product_name`,`d`.`quantity` AS `quantity`,`d`.`unit_price` AS `unit_price`,`d`.`line_total` AS `line_total` from (`tb_order_details` `d` join `tb_orders` `o` on((`o`.`ID` = `d`.`order_id`))) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_orders_active`
--

/*!50001 DROP VIEW IF EXISTS `vw_orders_active`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY INVOKER */
/*!50001 VIEW `vw_orders_active` AS select `tb_orders`.`ID` AS `ID`,`tb_orders`.`order_number` AS `order_number`,`tb_orders`.`user_id` AS `user_id`,`tb_orders`.`ordered_at` AS `ordered_at`,`tb_orders`.`order_status` AS `order_status`,`tb_orders`.`shipping_status` AS `shipping_status`,`tb_orders`.`recipient_name` AS `recipient_name`,`tb_orders`.`recipient_phone` AS `recipient_phone`,`tb_orders`.`address_line` AS `address_line`,`tb_orders`.`neighborhood` AS `neighborhood`,`tb_orders`.`city` AS `city`,`tb_orders`.`state_region` AS `state_region`,`tb_orders`.`postal_code` AS `postal_code`,`tb_orders`.`country_code` AS `country_code`,`tb_orders`.`subtotal` AS `subtotal`,`tb_orders`.`shipping_cost` AS `shipping_cost`,`tb_orders`.`total_amount` AS `total_amount`,`tb_orders`.`notes` AS `notes`,`tb_orders`.`deleted_at` AS `deleted_at`,`tb_orders`.`created_at` AS `created_at`,`tb_orders`.`updated_at` AS `updated_at` from `tb_orders` where (`tb_orders`.`deleted_at` is null) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_orders_summary`
--

/*!50001 DROP VIEW IF EXISTS `vw_orders_summary`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY INVOKER */
/*!50001 VIEW `vw_orders_summary` AS select `o`.`ID` AS `order_id`,`o`.`order_number` AS `order_number`,`o`.`user_id` AS `user_id`,substring_index(`u`.`email`,'@',1) AS `customer`,`o`.`ordered_at` AS `ordered_at`,`o`.`order_status` AS `order_status`,`o`.`shipping_status` AS `shipping_status`,`o`.`recipient_name` AS `recipient_name`,`o`.`city` AS `city`,`o`.`state_region` AS `state_region`,`o`.`subtotal` AS `subtotal`,`o`.`shipping_cost` AS `shipping_cost`,`o`.`total_amount` AS `total_amount`,coalesce(`d`.`item_count`,0) AS `item_count`,coalesce(`d`.`units`,0) AS `total_units`,coalesce(`pay`.`paid_amount`,0.00) AS `paid_amount`,(`o`.`total_amount` - coalesce(`pay`.`paid_amount`,0.00)) AS `balance_due` from (((`tb_orders` `o` join `tb_users` `u` on((`u`.`ID` = `o`.`user_id`))) left join (select `tb_order_details`.`order_id` AS `order_id`,count(0) AS `item_count`,sum(`tb_order_details`.`quantity`) AS `units` from `tb_order_details` group by `tb_order_details`.`order_id`) `d` on((`d`.`order_id` = `o`.`ID`))) left join (select `tb_payments`.`order_id` AS `order_id`,sum((case when ((`tb_payments`.`payment_status` = 'paid') and (`tb_payments`.`payment_type` <> 'refund')) then `tb_payments`.`amount` when ((`tb_payments`.`payment_status` = 'paid') and (`tb_payments`.`payment_type` = 'refund')) then -(`tb_payments`.`amount`) else 0 end)) AS `paid_amount` from `tb_payments` group by `tb_payments`.`order_id`) `pay` on((`pay`.`order_id` = `o`.`ID`))) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_payments_detail`
--

/*!50001 DROP VIEW IF EXISTS `vw_payments_detail`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY INVOKER */
/*!50001 VIEW `vw_payments_detail` AS select `p`.`ID` AS `payment_id`,`p`.`order_id` AS `order_id`,`o`.`order_number` AS `order_number`,`p`.`user_id` AS `user_id`,substring_index(`u`.`email`,'@',1) AS `payer`,`p`.`payment_method` AS `payment_method`,`p`.`payment_type` AS `payment_type`,`p`.`payment_status` AS `payment_status`,`p`.`amount` AS `amount`,`p`.`payment_reference` AS `payment_reference`,`p`.`paid_at` AS `paid_at`,`p`.`created_at` AS `created_at` from ((`tb_payments` `p` join `tb_orders` `o` on((`o`.`ID` = `p`.`order_id`))) join `tb_users` `u` on((`u`.`ID` = `p`.`user_id`))) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_product_audit`
--

/*!50001 DROP VIEW IF EXISTS `vw_product_audit`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY INVOKER */
/*!50001 VIEW `vw_product_audit` AS select `p`.`ID` AS `product_id`,`p`.`SKU` AS `SKU`,`p`.`name` AS `product_name`,coalesce(`cat`.`categorias`,'Sin categoría') AS `categorias`,`p`.`current_price` AS `current_price`,`p`.`current_stock` AS `current_stock`,`ins`.`db_user` AS `inserted_by`,`ins`.`db_role` AS `insert_role`,`ins`.`operation_date` AS `insertion_date`,`upd`.`db_user` AS `updated_by`,`upd`.`db_role` AS `update_role`,`upd`.`operation_date` AS `last_update_date` from (((`tb_products` `p` left join (select `pc`.`product_id` AS `product_id`,group_concat(`c`.`name` order by `c`.`name` ASC separator ', ') AS `categorias` from (`tb_product_categories` `pc` join `tb_categories` `c` on((`c`.`ID` = `pc`.`category_id`))) group by `pc`.`product_id`) `cat` on((`cat`.`product_id` = `p`.`ID`))) left join (select `y`.`ID` AS `ID`,`y`.`entity_id` AS `entity_id`,`y`.`db_user` AS `db_user`,`y`.`db_role` AS `db_role`,`y`.`operation_date` AS `operation_date` from (select `x`.`ID` AS `ID`,`x`.`entity_id` AS `entity_id`,`x`.`db_user` AS `db_user`,`x`.`db_role` AS `db_role`,`x`.`operation_date` AS `operation_date`,row_number() OVER (PARTITION BY `x`.`entity_id` ORDER BY `x`.`ID` desc )  AS `row_num` from `tb_logs` `x` where ((`x`.`table_name` = 'tb_products') and (`x`.`table_operation` = 'Create') and (`x`.`entity_id` is not null))) `y` where (`y`.`row_num` = 1)) `ins` on((`ins`.`entity_id` = `p`.`ID`))) left join (select `y`.`ID` AS `ID`,`y`.`entity_id` AS `entity_id`,`y`.`db_user` AS `db_user`,`y`.`db_role` AS `db_role`,`y`.`operation_date` AS `operation_date` from (select `x`.`ID` AS `ID`,`x`.`entity_id` AS `entity_id`,`x`.`db_user` AS `db_user`,`x`.`db_role` AS `db_role`,`x`.`operation_date` AS `operation_date`,row_number() OVER (PARTITION BY `x`.`entity_id` ORDER BY `x`.`ID` desc )  AS `row_num` from `tb_logs` `x` where ((`x`.`table_name` = 'tb_products') and (`x`.`table_operation` = 'Update') and (`x`.`entity_id` is not null))) `y` where (`y`.`row_num` = 1)) `upd` on(((`upd`.`entity_id` = `p`.`ID`) and (`upd`.`ID` > coalesce(`ins`.`ID`,0))))) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_product_category_summary`
--

/*!50001 DROP VIEW IF EXISTS `vw_product_category_summary`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY INVOKER */
/*!50001 VIEW `vw_product_category_summary` AS select `p`.`ID` AS `product_id`,`p`.`SKU` AS `SKU`,`p`.`name` AS `producto`,`p`.`current_price` AS `current_price`,`p`.`current_stock` AS `current_stock`,`p`.`status` AS `status`,coalesce(`cat`.`num_categorias`,0) AS `num_categorias`,coalesce(`cat`.`categorias`,_utf8mb4'Sin categoría') AS `categorias` from (`tb_products` `p` left join (select `pc`.`product_id` AS `product_id`,count(distinct `pc`.`category_id`) AS `num_categorias`,group_concat(distinct `c`.`name` order by `c`.`name` ASC separator ', ') AS `categorias` from (`tb_product_categories` `pc` join `tb_categories` `c` on((`c`.`ID` = `pc`.`category_id`))) group by `pc`.`product_id`) `cat` on((`cat`.`product_id` = `p`.`ID`))) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_product_category_trace`
--

/*!50001 DROP VIEW IF EXISTS `vw_product_category_trace`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY INVOKER */
/*!50001 VIEW `vw_product_category_trace` AS with `ranked` as (select `l`.`ID` AS `ID`,`l`.`table_name` AS `table_name`,`l`.`table_operation` AS `table_operation`,`l`.`db_user` AS `db_user`,`l`.`operation_description` AS `operation_description`,`l`.`operation_date` AS `operation_date`,`l`.`operation_status` AS `operation_status`,`l`.`db_role` AS `db_role`,`l`.`entity_id` AS `entity_id`,`l`.`related_id` AS `related_id`,`l`.`db_account` AS `db_account`,`l`.`role_source` AS `role_source`,row_number() OVER (PARTITION BY `l`.`entity_id`,`l`.`related_id`,`l`.`table_operation` ORDER BY `l`.`ID` desc )  AS `rn` from `tb_logs` `l` where ((`l`.`table_name` in ('tb_product_categories','tbd_products_categories')) and (`l`.`table_operation` in ('Create','Update')) and (`l`.`entity_id` is not null) and (`l`.`related_id` is not null))) select `p`.`ID` AS `product_id`,`p`.`SKU` AS `SKU`,`p`.`name` AS `producto`,`c`.`ID` AS `category_id`,`c`.`name` AS `categoria`,`pc`.`assigned_at` AS `fecha_asignacion`,substring_index(`l`.`db_user`,'@',1) AS `categorizado_por`,`l`.`db_role` AS `rol`,`l`.`operation_date` AS `fecha_registro`,`l`.`db_user` AS `inserted_by`,`l`.`db_account` AS `db_account`,`l`.`role_source` AS `role_source`,`l`.`ID` AS `log_id`,`upd`.`db_user` AS `updated_by`,`upd`.`db_role` AS `update_roles`,`upd`.`operation_date` AS `last_update_date` from ((((`tb_product_categories` `pc` join `tb_products` `p` on((`p`.`ID` = `pc`.`product_id`))) join `tb_categories` `c` on((`c`.`ID` = `pc`.`category_id`))) left join `ranked` `l` on(((`l`.`entity_id` = `pc`.`product_id`) and (`l`.`related_id` = `pc`.`category_id`) and (`l`.`table_operation` = 'Create') and (`l`.`rn` = 1)))) left join `ranked` `upd` on(((`upd`.`entity_id` = `pc`.`product_id`) and (`upd`.`related_id` = `pc`.`category_id`) and (`upd`.`table_operation` = 'Update') and (`upd`.`rn` = 1) and (`upd`.`ID` > coalesce(`l`.`ID`,0))))) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_product_insertions`
--

/*!50001 DROP VIEW IF EXISTS `vw_product_insertions`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY INVOKER */
/*!50001 VIEW `vw_product_insertions` AS select `p`.`ID` AS `product_id`,`p`.`SKU` AS `SKU`,`p`.`name` AS `product_name`,`p`.`description` AS `description`,coalesce(`cat`.`categorias`,'Sin categoría') AS `categorias`,`p`.`current_price` AS `current_price`,`p`.`current_stock` AS `current_stock`,`l`.`db_user` AS `inserted_by`,`l`.`db_role` AS `role_name`,`l`.`operation_description` AS `operation_description`,`l`.`operation_date` AS `insertion_date` from ((`tb_products` `p` left join (select `pc`.`product_id` AS `product_id`,group_concat(`c`.`name` order by `c`.`name` ASC separator ', ') AS `categorias` from (`tb_product_categories` `pc` join `tb_categories` `c` on((`c`.`ID` = `pc`.`category_id`))) group by `pc`.`product_id`) `cat` on((`cat`.`product_id` = `p`.`ID`))) left join (select `y`.`ID` AS `ID`,`y`.`entity_id` AS `entity_id`,`y`.`db_user` AS `db_user`,`y`.`db_role` AS `db_role`,`y`.`operation_description` AS `operation_description`,`y`.`operation_date` AS `operation_date` from (select `x`.`ID` AS `ID`,`x`.`entity_id` AS `entity_id`,`x`.`db_user` AS `db_user`,`x`.`db_role` AS `db_role`,`x`.`operation_description` AS `operation_description`,`x`.`operation_date` AS `operation_date`,row_number() OVER (PARTITION BY `x`.`entity_id` ORDER BY `x`.`ID` desc )  AS `row_num` from `tb_logs` `x` where ((`x`.`table_name` = 'tb_products') and (`x`.`table_operation` = 'Create') and (`x`.`entity_id` is not null))) `y` where (`y`.`row_num` = 1)) `l` on((`l`.`entity_id` = `p`.`ID`))) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_purchases_summary`
--

/*!50001 DROP VIEW IF EXISTS `vw_purchases_summary`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY INVOKER */
/*!50001 VIEW `vw_purchases_summary` AS select `p`.`ID` AS `purchase_id`,`p`.`purchase_number` AS `purchase_number`,`p`.`order_id` AS `order_id`,`o`.`order_number` AS `order_number`,`o`.`user_id` AS `user_id`,substring_index(`u`.`email`,'@',1) AS `customer`,`p`.`purchased_at` AS `purchased_at`,`p`.`purchase_status` AS `purchase_status`,`p`.`amount` AS `amount`,coalesce(`pay`.`paid_amount`,0.00) AS `paid_amount` from (((`tb_purchases` `p` join `tb_orders` `o` on((`o`.`ID` = `p`.`order_id`))) join `tb_users` `u` on((`u`.`ID` = `o`.`user_id`))) left join (select `tb_payments`.`order_id` AS `order_id`,sum((case when ((`tb_payments`.`payment_status` = 'paid') and (`tb_payments`.`payment_type` <> 'refund')) then `tb_payments`.`amount` when ((`tb_payments`.`payment_status` = 'paid') and (`tb_payments`.`payment_type` = 'refund')) then -(`tb_payments`.`amount`) else 0 end)) AS `paid_amount` from `tb_payments` group by `tb_payments`.`order_id`) `pay` on((`pay`.`order_id` = `p`.`order_id`))) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_total_products_by_category`
--

/*!50001 DROP VIEW IF EXISTS `vw_total_products_by_category`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY INVOKER */
/*!50001 VIEW `vw_total_products_by_category` AS with recursive `category_tree` as (select `c`.`ID` AS `category_ID`,`c`.`parent_id` AS `parent_id`,`c`.`name` AS `name`,(cast(`c`.`name` as char(1000) charset utf8mb4) collate utf8mb4_unicode_ci) AS `category_path`,1 AS `category_level` from `tb_categories` `c` where (`c`.`parent_id` is null) union all select `c`.`ID` AS `ID`,`c`.`parent_id` AS `parent_id`,`c`.`name` AS `name`,concat(`ct`.`category_path`,' -> ',`c`.`name`) AS `CONCAT(ct.category_path,' -> ',c.name)`,(`ct`.`category_level` + 1) AS `ct.category_level+1` from (`tb_categories` `c` join `category_tree` `ct` on((`c`.`parent_id` = `ct`.`category_ID`)))), `category_closure` as (select `tb_categories`.`ID` AS `ancestor_id`,`tb_categories`.`ID` AS `descendant_id` from `tb_categories` union all select `cc`.`ancestor_id` AS `ancestor_id`,`c`.`ID` AS `ID` from (`category_closure` `cc` join `tb_categories` `c` on((`c`.`parent_id` = `cc`.`descendant_id`)))), `category_totals` as (select `cc`.`ancestor_id` AS `category_ID`,count(distinct `p`.`ID`) AS `total_products`,count(distinct (case when (`p`.`status` = 0x01) then `p`.`ID` end)) AS `total_active_products`,count(distinct (case when (`p`.`status` = 0x00) then `p`.`ID` end)) AS `total_inactive_products` from ((`category_closure` `cc` left join `tb_product_categories` `pc` on((`pc`.`category_id` = `cc`.`descendant_id`))) left join `tb_products` `p` on((`p`.`ID` = `pc`.`product_id`))) group by `cc`.`ancestor_id`), `uncategorized` as (select count(distinct `p`.`ID`) AS `total_products`,count(distinct (case when (`p`.`status` = 0x01) then `p`.`ID` end)) AS `total_active_products`,count(distinct (case when (`p`.`status` = 0x00) then `p`.`ID` end)) AS `total_inactive_products` from (`tb_products` `p` left join `tb_product_categories` `pc` on((`pc`.`product_id` = `p`.`ID`))) where (`pc`.`product_id` is null)) select `ct`.`category_ID` AS `category_ID`,`ct`.`category_path` AS `category_path`,`ct`.`category_level` AS `category_level`,coalesce(`t`.`total_products`,0) AS `total_products`,coalesce(`t`.`total_active_products`,0) AS `total_active_products`,coalesce(`t`.`total_inactive_products`,0) AS `total_inactive_products`,0 AS `total_uncategorized_products` from (`category_tree` `ct` left join `category_totals` `t` on((`t`.`category_ID` = `ct`.`category_ID`))) union all select NULL AS `NULL`,'Sin categoría' AS `Sin categoría`,0 AS `0`,`u`.`total_products` AS `total_products`,`u`.`total_active_products` AS `total_active_products`,`u`.`total_inactive_products` AS `total_inactive_products`,`u`.`total_products` AS `total_products` from `uncategorized` `u` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_trazabilidad_categorias`
--

/*!50001 DROP VIEW IF EXISTS `vw_trazabilidad_categorias`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY INVOKER */
/*!50001 VIEW `vw_trazabilidad_categorias` AS select `l`.`ID` AS `log_id`,`l`.`entity_id` AS `category_id`,`l`.`table_operation` AS `operation`,`l`.`db_user` AS `db_user`,substring_index(`l`.`db_user`,'@',1) AS `username`,`l`.`db_role` AS `roles`,`l`.`operation_description` AS `operation_description`,`l`.`operation_date` AS `operation_date`,`l`.`operation_status` AS `operation_status`,`l`.`db_account` AS `db_account`,`l`.`role_source` AS `role_source` from `tb_logs` `l` where (`l`.`table_name` in ('tb_categories','tbc_categories')) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_trazabilidad_productos`
--

/*!50001 DROP VIEW IF EXISTS `vw_trazabilidad_productos`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY INVOKER */
/*!50001 VIEW `vw_trazabilidad_productos` AS with `insertions` as (select `l`.`ID` AS `ID`,`l`.`table_name` AS `table_name`,`l`.`table_operation` AS `table_operation`,`l`.`db_user` AS `db_user`,`l`.`operation_description` AS `operation_description`,`l`.`operation_date` AS `operation_date`,`l`.`operation_status` AS `operation_status`,`l`.`db_role` AS `db_role`,`l`.`entity_id` AS `entity_id`,`l`.`related_id` AS `related_id`,`l`.`db_account` AS `db_account`,`l`.`role_source` AS `role_source`,row_number() OVER (PARTITION BY `l`.`entity_id` ORDER BY `l`.`ID` desc )  AS `rn` from `tb_logs` `l` where ((`l`.`table_name` = 'tb_products') and (`l`.`table_operation` = 'Create') and (`l`.`entity_id` is not null))) select `p`.`ID` AS `ID`,`p`.`SKU` AS `SKU`,`p`.`name` AS `name`,`p`.`description` AS `description`,`p`.`current_price` AS `current_price`,`p`.`current_stock` AS `current_stock`,`l`.`db_user` AS `inserted_by`,`l`.`db_role` AS `roles`,`l`.`operation_description` AS `operation_description`,`l`.`operation_date` AS `operation_date`,`l`.`ID` AS `log_id`,`l`.`db_account` AS `db_account`,`l`.`role_source` AS `role_source` from (`tb_products` `p` left join `insertions` `l` on(((`l`.`entity_id` = `p`.`ID`) and (`l`.`rn` = 1)))) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_trazabilidad_usuarios`
--

/*!50001 DROP VIEW IF EXISTS `vw_trazabilidad_usuarios`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY INVOKER */
/*!50001 VIEW `vw_trazabilidad_usuarios` AS with `insertions` as (select `l`.`ID` AS `ID`,`l`.`table_name` AS `table_name`,`l`.`table_operation` AS `table_operation`,`l`.`db_user` AS `db_user`,`l`.`operation_description` AS `operation_description`,`l`.`operation_date` AS `operation_date`,`l`.`operation_status` AS `operation_status`,`l`.`db_role` AS `db_role`,`l`.`entity_id` AS `entity_id`,`l`.`related_id` AS `related_id`,`l`.`db_account` AS `db_account`,`l`.`role_source` AS `role_source`,row_number() OVER (PARTITION BY `l`.`entity_id` ORDER BY `l`.`ID` desc )  AS `rn` from `tb_logs` `l` where ((`l`.`table_name` = 'tb_users') and (`l`.`table_operation` = 'Create') and (`l`.`entity_id` is not null))) select `u`.`ID` AS `ID`,`u`.`nick` AS `nick`,`u`.`nick` AS `nickname`,`u`.`email` AS `email`,`u`.`rol` AS `rol`,`l`.`db_user` AS `inserted_by`,`l`.`db_role` AS `roles`,`l`.`operation_description` AS `operation_description`,`l`.`operation_date` AS `operation_date`,`l`.`ID` AS `log_id`,`l`.`db_account` AS `db_account`,`l`.`role_source` AS `role_source` from (`tb_users` `u` left join `insertions` `l` on(((`l`.`entity_id` = `u`.`ID`) and (`l`.`rn` = 1)))) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_user_insertions`
--

/*!50001 DROP VIEW IF EXISTS `vw_user_insertions`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY INVOKER */
/*!50001 VIEW `vw_user_insertions` AS select `u`.`ID` AS `user_id`,`u`.`email` AS `email`,`u`.`nickname` AS `nickname`,`u`.`creation_date` AS `creation_date`,`l`.`db_user` AS `inserted_by`,`l`.`db_role` AS `role_name`,`l`.`operation_description` AS `operation_description`,`l`.`operation_date` AS `insertion_date` from (`tb_users` `u` left join `tb_logs` `l` on((`l`.`ID` = (select max(`x`.`ID`) from `tb_logs` `x` where ((`x`.`table_name` = 'tb_users') and (`x`.`table_operation` = 'Create') and (`x`.`entity_id` = `u`.`ID`)))))) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_users_active`
--

/*!50001 DROP VIEW IF EXISTS `vw_users_active`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY INVOKER */
/*!50001 VIEW `vw_users_active` AS select `tb_users`.`ID` AS `user_id`,`tb_users`.`email` AS `email`,`tb_users`.`nickname` AS `nickname`,`tb_users`.`creation_date` AS `creation_date`,`tb_users`.`last_update` AS `last_update`,`tb_users`.`last_login` AS `last_login` from `tb_users` where (`tb_users`.`deleted_at` is null) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-10-07 15:10:09
