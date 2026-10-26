-- Solo lectura: ejecutar dentro de db_test antes de crear las tablas.
SELECT DATABASE() AS base_actual;

SELECT TABLE_NAME, COLUMN_NAME, COLUMN_TYPE, IS_NULLABLE, COLUMN_KEY
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = DATABASE()
  AND (
    (TABLE_NAME = 'tb_users' AND COLUMN_NAME IN ('ID', 'deleted_at'))
    OR (TABLE_NAME = 'tb_products' AND COLUMN_NAME IN ('ID', 'SKU', 'name', 'current_price', 'current_stock', 'status'))
    OR (TABLE_NAME = 'tb_logs' AND COLUMN_NAME IN ('ID', 'table_name', 'table_operation', 'db_user', 'db_role', 'operation_description', 'operation_date', 'operation_status'))
  )
ORDER BY TABLE_NAME, ORDINAL_POSITION;

SELECT TABLE_NAME
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_SCHEMA = DATABASE()
  AND TABLE_NAME IN ('tb_orders', 'tb_order_details', 'tb_purchases', 'tb_payments');

-- Esperado en la BD actual: tb_users.ID = INT firmado; tb_products.ID = INT UNSIGNED.
-- Si los tipos o nombres difieren, detenerse y ajustar las FK antes del CREATE.
