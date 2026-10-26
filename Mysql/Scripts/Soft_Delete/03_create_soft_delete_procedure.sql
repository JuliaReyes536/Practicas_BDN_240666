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
