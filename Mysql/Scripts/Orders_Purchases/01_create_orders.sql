USE db_test;
-- Encabezado de orden de cliente. Ejecutar primero.
CREATE TABLE IF NOT EXISTS tb_orders (
    ID BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    order_number VARCHAR(32) NOT NULL,
    user_id INT NOT NULL,
    ordered_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    order_status ENUM('pending', 'confirmed', 'processing', 'shipped', 'delivered', 'cancelled')
        NOT NULL DEFAULT 'pending',
    shipping_status ENUM('pending', 'preparing', 'shipped', 'delivered', 'returned', 'not_applicable')
        NOT NULL DEFAULT 'pending',
    recipient_name VARCHAR(150) NOT NULL,
    recipient_phone VARCHAR(30) NOT NULL,
    address_line VARCHAR(220) NOT NULL,
    neighborhood VARCHAR(120) NOT NULL,
    city VARCHAR(120) NOT NULL,
    state_region VARCHAR(120) NOT NULL,
    postal_code VARCHAR(12) NOT NULL,
    country_code CHAR(2) NOT NULL DEFAULT 'MX',
    subtotal DECIMAL(12,2) NOT NULL,
    shipping_cost DECIMAL(12,2) NOT NULL DEFAULT 0.00,
    total_amount DECIMAL(12,2) NOT NULL,
    notes VARCHAR(500) NULL,
    deleted_at DATETIME NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (ID),
    UNIQUE KEY uq_tb_orders_order_number (order_number),
    KEY ix_tb_orders_user_ordered (user_id, ordered_at),
    KEY ix_tb_orders_status_ordered (order_status, ordered_at),
    KEY ix_tb_orders_shipping_status (shipping_status),
    CONSTRAINT fk_tb_orders_user
        FOREIGN KEY (user_id) REFERENCES tb_users (ID)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT chk_tb_orders_amounts
        CHECK (subtotal >= 0 AND shipping_cost >= 0 AND total_amount = subtotal + shipping_cost),
    CONSTRAINT chk_tb_orders_soft_delete CHECK (deleted_at IS NULL OR order_status = 'cancelled')
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
