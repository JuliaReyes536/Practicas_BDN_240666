-- Comprueba que los triggers y vistas modulares estén registrados.
SELECT TRIGGER_NAME, EVENT_OBJECT_TABLE, ACTION_TIMING, EVENT_MANIPULATION
FROM INFORMATION_SCHEMA.TRIGGERS
WHERE TRIGGER_SCHEMA = DATABASE()
  AND EVENT_OBJECT_TABLE IN ('tb_orders', 'tb_order_details', 'tb_purchases', 'tb_payments')
ORDER BY EVENT_OBJECT_TABLE, EVENT_MANIPULATION;

SELECT TABLE_NAME AS view_name
FROM INFORMATION_SCHEMA.VIEWS
WHERE TABLE_SCHEMA = DATABASE()
  AND TABLE_NAME IN ('vw_orders_summary', 'vw_order_details', 'vw_purchases_summary', 'vw_payments_detail')
ORDER BY TABLE_NAME;

-- Muestras vacías válidas antes de cargar la seed:
SELECT * FROM vw_orders_summary LIMIT 5;
SELECT * FROM vw_order_details LIMIT 5;
SELECT * FROM vw_purchases_summary LIMIT 5;
SELECT * FROM vw_payments_detail LIMIT 5;

-- Auditoría reciente:
SELECT ID, table_name, table_operation, db_user, db_role, operation_description, operation_date
FROM tb_logs
WHERE table_name IN ('tb_orders', 'tb_order_details', 'tb_purchases', 'tb_payments')
ORDER BY ID DESC
LIMIT 20;
