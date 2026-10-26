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
