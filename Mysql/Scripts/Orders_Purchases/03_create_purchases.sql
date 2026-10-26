USE db_test;
-- Compra confirmada/consolidada del cliente: como máximo una por orden.
CREATE TABLE IF NOT EXISTS tb_purchases (
    ID BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    purchase_number VARCHAR(32) NOT NULL,
    order_id BIGINT UNSIGNED NOT NULL,
    purchased_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    purchase_status ENUM('completed', 'refunded', 'disputed') NOT NULL DEFAULT 'completed',
    amount DECIMAL(12,2) NOT NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (ID),
    UNIQUE KEY uq_tb_purchases_purchase_number (purchase_number),
    UNIQUE KEY uq_tb_purchases_order (order_id),
    KEY ix_tb_purchases_date_status (purchased_at, purchase_status),
    CONSTRAINT fk_tb_purchases_order
        FOREIGN KEY (order_id) REFERENCES tb_orders (ID)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT chk_tb_purchases_amount CHECK (amount >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
