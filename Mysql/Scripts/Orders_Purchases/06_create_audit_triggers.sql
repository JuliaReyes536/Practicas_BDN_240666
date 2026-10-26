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
