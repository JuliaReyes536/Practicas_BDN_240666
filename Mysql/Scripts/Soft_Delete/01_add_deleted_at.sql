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
