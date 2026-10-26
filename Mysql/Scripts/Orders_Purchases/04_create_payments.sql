USE db_test;
-- Un pedido puede tener varios pagos (parcialidades, intentos o liquidación).
CREATE TABLE IF NOT EXISTS tb_payments (
    ID BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    order_id BIGINT UNSIGNED NOT NULL,
    user_id INT NOT NULL,
    payment_method ENUM('cash', 'card', 'bank_transfer', 'digital_wallet', 'other') NOT NULL,
    payment_type ENUM('one_time', 'deposit', 'installment', 'refund') NOT NULL DEFAULT 'one_time',
    payment_status ENUM('pending', 'authorized', 'paid', 'failed', 'refunded') NOT NULL DEFAULT 'pending',
    amount DECIMAL(12,2) NOT NULL,
    payment_reference VARCHAR(120) NULL,
    paid_at DATETIME NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (ID),
    KEY ix_tb_payments_order_created (order_id, created_at),
    KEY ix_tb_payments_user_created (user_id, created_at),
    KEY ix_tb_payments_status (payment_status),
    KEY ix_tb_payments_reference (payment_reference),
    CONSTRAINT fk_tb_payments_order
        FOREIGN KEY (order_id) REFERENCES tb_orders (ID)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_tb_payments_user
        FOREIGN KEY (user_id) REFERENCES tb_users (ID)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT chk_tb_payments_amount CHECK (amount > 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
