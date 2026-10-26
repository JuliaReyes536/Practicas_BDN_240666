USE db_test;
-- Prueba controlada; revisar que las columnas *_ok devuelvan 1. Revertir siempre.
START TRANSACTION;
SET @audit_start = (SELECT COALESCE(MAX(ID),0) FROM tb_logs);
SET @buyer = (SELECT MIN(ID) FROM tb_users WHERE deleted_at IS NULL);
SET @product = (SELECT MIN(ID) FROM tb_products);
INSERT INTO tb_orders(order_number,user_id,recipient_name,recipient_phone,address_line,
 neighborhood,city,state_region,postal_code,subtotal,total_amount)
VALUES('VERIFY-PARITY',@buyer,'Verificacion','000','Prueba','Prueba','Prueba','Prueba','00000',20,20);
SET @ord = LAST_INSERT_ID();
INSERT INTO tb_order_details(order_id,product_id,product_sku,product_name,quantity,unit_price)
VALUES(@ord,@product,'VERIFY','Verificacion',2,10);
SELECT line_total=20 AS line_total_ok FROM tb_order_details WHERE order_id=@ord;
INSERT INTO tb_purchases(purchase_number,order_id,amount) VALUES('VERIFY-PURCHASE',@ord,20);
INSERT INTO tb_payments(order_id,user_id,payment_method,payment_status,amount)
VALUES(@ord,@buyer,'cash','paid',20);
INSERT INTO tb_payments(order_id,user_id,payment_method,payment_type,payment_status,amount)
VALUES(@ord,@buyer,'cash','refund','failed',3);
SELECT paid_amount=20 AS saldo_ok FROM vw_orders_summary WHERE order_id=@ord;
UPDATE tb_orders SET order_status='cancelled',deleted_at=CURRENT_TIMESTAMP WHERE ID=@ord;
SELECT COUNT(*)=0 AS baja_orden_ok FROM vw_orders_active WHERE ID=@ord;
UPDATE tb_order_details SET quantity=3 WHERE order_id=@ord;
UPDATE tb_purchases SET purchase_status='refunded' WHERE order_id=@ord;
UPDATE tb_payments SET payment_status='refunded' WHERE order_id=@ord AND payment_status='paid';
CALL sp_soft_delete_user(@buyer);
SELECT COUNT(*)=0 AS baja_usuario_ok FROM vw_users_active WHERE user_id=@buyer;
DELETE FROM tb_payments WHERE order_id=@ord;
DELETE FROM tb_purchases WHERE order_id=@ord;
DELETE FROM tb_order_details WHERE order_id=@ord;
DELETE FROM tb_orders WHERE ID=@ord;
SELECT table_name,table_operation,COUNT(*) AS eventos
FROM tb_logs WHERE ID>@audit_start GROUP BY table_name,table_operation ORDER BY table_name,table_operation;
SELECT COUNT(*)=0 AS entidades_comercio_auditadas_ok FROM tb_logs
WHERE ID>@audit_start AND table_name IN ('tb_orders','tb_order_details','tb_purchases','tb_payments')
AND (entity_id IS NULL OR db_account IS NULL OR role_source <> 'ASSIGNED_ROLES_AT_EVENT');
ROLLBACK;
SELECT COUNT(*)=0 AS pruebas_revertidas_ok FROM tb_orders WHERE order_number='VERIFY-PARITY';
