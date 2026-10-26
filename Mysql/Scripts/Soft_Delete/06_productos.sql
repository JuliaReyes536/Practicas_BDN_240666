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
