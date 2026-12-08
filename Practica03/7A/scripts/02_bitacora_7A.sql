SET NAMES utf8mb4;
/* Doce triggers originales de Marco: guardar el nombre del usuario sin el host. */
USE db_test;
DROP TRIGGER IF EXISTS `trg_products_after_insert`;
DROP TRIGGER IF EXISTS `trg_products_after_update`;
DROP TRIGGER IF EXISTS `trg_products_after_delete`;
DROP TRIGGER IF EXISTS `trg_users_after_insert`;
DROP TRIGGER IF EXISTS `trg_users_after_update`;
DROP TRIGGER IF EXISTS `trg_users_after_delete`;
DROP TRIGGER IF EXISTS `trg_categories_after_insert`;
DROP TRIGGER IF EXISTS `trg_categories_after_update`;
DROP TRIGGER IF EXISTS `trg_categories_after_delete`;
DROP TRIGGER IF EXISTS `trg_products_categories_after_insert`;
DROP TRIGGER IF EXISTS `trg_products_categories_after_update`;
DROP TRIGGER IF EXISTS `trg_products_categories_after_delete`;
DELIMITER $$
CREATE TRIGGER `trg_products_after_insert` AFTER INSERT ON `tb_products` FOR EACH ROW BEGIN

    INSERT INTO tb_logs (
        table_name,
        table_operation,
        db_user,
        operation_date,
        operation_description,
        operation_status
    )
    VALUES (
        'tb_products',
        'Create',
        SUBSTRING_INDEX(USER(), '@', 1),
        CURRENT_TIMESTAMP,
        CONCAT(
            'Producto creado. ID=', NEW.ID,
            ', SKU=', NEW.SKU,
            ', nombre=', NEW.name,
            ', precio=', NEW.current_price,
            ', stock=', NEW.current_stock
        ),
        b'1'
    );

END$$
CREATE TRIGGER `trg_products_after_update` AFTER UPDATE ON `tb_products` FOR EACH ROW BEGIN

    INSERT INTO tb_logs (
        table_name,
        table_operation,
        db_user,
        operation_date,
        operation_description,
        operation_status
    )
    VALUES (
        'tb_products',
        'Update',
        SUBSTRING_INDEX(USER(), '@', 1),
        CURRENT_TIMESTAMP,

        CONCAT(
            'Producto actualizado. ID=', NEW.ID,
            ', Cambios: ',

            CONCAT_WS(
                ' | ',

                IF(
                    NOT (OLD.SKU <=> NEW.SKU),
                    CONCAT(
                        'SKU: ',
                        OLD.SKU,
                        ' -> ',
                        NEW.SKU
                    ),
                    NULL
                ),

                IF(
                    NOT (OLD.name <=> NEW.name),
                    CONCAT(
                        'Nombre: ',
                        OLD.name,
                        ' -> ',
                        NEW.name
                    ),
                    NULL
                ),

                IF(
                    NOT (OLD.description <=> NEW.description),
                    'Descripción modificada',
                    NULL
                ),

                IF(
                    NOT (OLD.current_price <=> NEW.current_price),
                    CONCAT(
                        'Precio: ',
                        OLD.current_price,
                        ' -> ',
                        NEW.current_price
                    ),
                    NULL
                ),

                IF(
                    NOT (OLD.current_stock <=> NEW.current_stock),
                    CONCAT(
                        'Stock: ',
                        OLD.current_stock,
                        ' -> ',
                        NEW.current_stock
                    ),
                    NULL
                ),

                IF(
                    NOT (OLD.status <=> NEW.status),
                    CONCAT(
                        'Status: ',
                        CAST(OLD.status AS UNSIGNED),
                        ' -> ',
                        CAST(NEW.status AS UNSIGNED)
                    ),
                    NULL
                )
            )
        ),

        b'1'
    );

END$$
CREATE TRIGGER `trg_products_after_delete` AFTER DELETE ON `tb_products` FOR EACH ROW BEGIN

    INSERT INTO tb_logs (
        table_name,
        table_operation,
        db_user,
        operation_date,
        operation_description,
        operation_status
    )
    VALUES (
        'tb_products',
        'Delete',
        SUBSTRING_INDEX(USER(), '@', 1),
        CURRENT_TIMESTAMP,
        CONCAT(
            'Producto eliminado. ID=', OLD.ID,
            ', SKU=', OLD.SKU,
            ', nombre=', OLD.name,
            ', precio=', OLD.current_price,
            ', stock=', OLD.current_stock
        ),
        b'1'
    );

END$$
CREATE TRIGGER `trg_users_after_insert` AFTER INSERT ON `tb_users` FOR EACH ROW BEGIN
    INSERT INTO tb_logs (
        table_name,
        table_operation,
        db_user,
        operation_description,
        operation_date,
        operation_status
    )
    VALUES (
        'tb_users',
        'Create',
        SUBSTRING_INDEX(USER(), '@', 1),
        CONCAT(
            'Usuario creado. ID=', NEW.ID,
            ', email=', NEW.email,
            ', nick=', NEW.nick
        ),
        CURRENT_TIMESTAMP,
        b'1'
    );
END$$
CREATE TRIGGER `trg_users_after_update` AFTER UPDATE ON `tb_users` FOR EACH ROW BEGIN
    INSERT INTO tb_logs (
        table_name,
        table_operation,
        db_user,
        operation_description,
        operation_date,
        operation_status
    )
    VALUES (
        'tb_users',
        'Update',
        SUBSTRING_INDEX(USER(), '@', 1),
        CONCAT(
            'Usuario actualizado. ID=', NEW.ID,
            '. Cambios: ',
            CONCAT_WS(
                ', ',

                IF(
                    NOT (OLD.email <=> NEW.email),
                    CONCAT(
                        'email: [',
                        COALESCE(OLD.email, 'NULL'),
                        '] -> [',
                        COALESCE(NEW.email, 'NULL'),
                        ']'
                    ),
                    NULL
                ),

                IF(
                    NOT (OLD.nick <=> NEW.nick),
                    CONCAT(
                        'nick: [',
                        COALESCE(OLD.nick, 'NULL'),
                        '] -> [',
                        COALESCE(NEW.nick, 'NULL'),
                        ']'
                    ),
                    NULL
                )
            )
        ),
        CURRENT_TIMESTAMP,
        b'1'
    );
END$$
CREATE TRIGGER `trg_users_after_delete` AFTER DELETE ON `tb_users` FOR EACH ROW BEGIN
    INSERT INTO tb_logs (
        table_name,
        table_operation,
        db_user,
        operation_description,
        operation_date,
        operation_status
    )
    VALUES (
        'tb_users',
        'Delete',
        SUBSTRING_INDEX(USER(), '@', 1),
        CONCAT(
            'Usuario eliminado. ID=', OLD.ID,
            ', email=', COALESCE(OLD.email, 'NULL'),
            ', nick=', COALESCE(OLD.nick, 'NULL')
        ),
        CURRENT_TIMESTAMP,
        b'1'
    );
END$$
CREATE TRIGGER `trg_categories_after_insert` AFTER INSERT ON `tbc_categories` FOR EACH ROW BEGIN

    INSERT INTO tb_logs (
        table_name,
        table_operation,
        db_user,
        operation_description,
        operation_date,
        operation_status
    )
    VALUES (
        'tbc_categories',
        'Create',
        SUBSTRING_INDEX(USER(), '@', 1),

        CONCAT(
            'Categoría creada. ',
            'ID=', NEW.ID,
            ', name=', NEW.name,
            ', description=', COALESCE(NEW.description, 'NULL'),
            ', sup_id_category=', COALESCE(NEW.sup_id_category, 'NULL'),
            ', status=', NEW.status + 0
        ),

        CURRENT_TIMESTAMP,
        b'1'
    );

END$$
CREATE TRIGGER `trg_categories_after_update` AFTER UPDATE ON `tbc_categories` FOR EACH ROW BEGIN

    DECLARE cambios TEXT DEFAULT '';

    

    IF NOT (OLD.name <=> NEW.name) THEN
        SET cambios = CONCAT(
            cambios,
            'name: [',
            COALESCE(OLD.name, 'NULL'),
            '] -> [',
            COALESCE(NEW.name, 'NULL'),
            ']; '
        );
    END IF;


    

    IF NOT (OLD.description <=> NEW.description) THEN
        SET cambios = CONCAT(
            cambios,
            'description: [',
            COALESCE(OLD.description, 'NULL'),
            '] -> [',
            COALESCE(NEW.description, 'NULL'),
            ']; '
        );
    END IF;


    

    IF NOT (OLD.sup_id_category <=> NEW.sup_id_category) THEN
        SET cambios = CONCAT(
            cambios,
            'sup_id_category: [',
            COALESCE(OLD.sup_id_category, 'NULL'),
            '] -> [',
            COALESCE(NEW.sup_id_category, 'NULL'),
            ']; '
        );
    END IF;


    

    IF NOT (OLD.status <=> NEW.status) THEN
        SET cambios = CONCAT(
            cambios,
            'status: [',
            OLD.status + 0,
            '] -> [',
            NEW.status + 0,
            ']; '
        );
    END IF;


    

    IF cambios <> '' THEN

        INSERT INTO tb_logs (
            table_name,
            table_operation,
            db_user,
            operation_description,
            operation_date,
            operation_status
        )
        VALUES (
            'tbc_categories',
            'Update',
            SUBSTRING_INDEX(USER(), '@', 1),

            CONCAT(
                'Categoría actualizada. ',
                'ID=', NEW.ID,
                ', Cambios: ',
                cambios
            ),

            CURRENT_TIMESTAMP,
            b'1'
        );

    END IF;

END$$
CREATE TRIGGER `trg_categories_after_delete` AFTER DELETE ON `tbc_categories` FOR EACH ROW BEGIN

    INSERT INTO tb_logs (
        table_name,
        table_operation,
        db_user,
        operation_description,
        operation_date,
        operation_status
    )
    VALUES (
        'tbc_categories',
        'Delete',
        SUBSTRING_INDEX(USER(), '@', 1),

        CONCAT(
            'Categoría eliminada. ',
            'ID=', OLD.ID,
            ', name=', OLD.name,
            ', description=', COALESCE(OLD.description, 'NULL'),
            ', sup_id_category=', COALESCE(OLD.sup_id_category, 'NULL'),
            ', status=', OLD.status + 0
        ),

        CURRENT_TIMESTAMP,
        b'1'
    );

END$$
CREATE TRIGGER `trg_products_categories_after_insert` AFTER INSERT ON `tbd_products_categories` FOR EACH ROW BEGIN

    INSERT INTO tb_logs (
        table_name,
        table_operation,
        db_user,
        operation_description,
        operation_date,
        operation_status
    )
    VALUES (
        'tbd_products_categories',
        'Create',
        SUBSTRING_INDEX(USER(), '@', 1),
        CONCAT(
            'Relación producto-categoría creada. ',
            'category_ID=', NEW.category_ID,
            ', product_ID=', NEW.product_ID,
            ', status=', NEW.status + 0
        ),
        CURRENT_TIMESTAMP,
        b'1'
    );

END$$
CREATE TRIGGER `trg_products_categories_after_update` AFTER UPDATE ON `tbd_products_categories` FOR EACH ROW BEGIN

    INSERT INTO tb_logs (
        table_name,
        table_operation,
        db_user,
        operation_description,
        operation_date,
        operation_status
    )
    VALUES (
        'tbd_products_categories',
        'Update',
        SUBSTRING_INDEX(USER(), '@', 1),
        CONCAT(
            'Relación producto-categoría actualizada. ',
            'Registro original [category_ID=', OLD.category_ID,
            ', product_ID=', OLD.product_ID,
            ']. Cambios: ',

            CONCAT_WS(
                ', ',

                IF(
                    NOT (OLD.category_ID <=> NEW.category_ID),
                    CONCAT(
                        'category_ID: ',
                        OLD.category_ID,
                        ' -> ',
                        NEW.category_ID
                    ),
                    NULL
                ),

                IF(
                    NOT (OLD.product_ID <=> NEW.product_ID),
                    CONCAT(
                        'product_ID: ',
                        OLD.product_ID,
                        ' -> ',
                        NEW.product_ID
                    ),
                    NULL
                ),

                IF(
                    NOT (OLD.status <=> NEW.status),
                    CONCAT(
                        'status: ',
                        OLD.status + 0,
                        ' -> ',
                        NEW.status + 0
                    ),
                    NULL
                )

            )
        ),
        CURRENT_TIMESTAMP,
        b'1'
    );

END$$
CREATE TRIGGER `trg_products_categories_after_delete` AFTER DELETE ON `tbd_products_categories` FOR EACH ROW BEGIN

    INSERT INTO tb_logs (
        table_name,
        table_operation,
        db_user,
        operation_description,
        operation_date,
        operation_status
    )
    VALUES (
        'tbd_products_categories',
        'Delete',
        SUBSTRING_INDEX(USER(), '@', 1),
        CONCAT(
            'Relación producto-categoría eliminada. ',
            'category_ID=', OLD.category_ID,
            ', product_ID=', OLD.product_ID,
            ', status=', OLD.status + 0
        ),
        CURRENT_TIMESTAMP,
        b'1'
    );

END$$
DELIMITER ;
