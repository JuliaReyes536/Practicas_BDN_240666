USE db_test;
-- Renglones de cada orden. Conserva datos del producto y precio al momento de la venta.
CREATE TABLE IF NOT EXISTS tb_order_details (
    ID BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    order_id BIGINT UNSIGNED NOT NULL,
    product_id INT UNSIGNED NOT NULL,
    product_sku VARCHAR(80) NOT NULL,
    product_name VARCHAR(255) NOT NULL,
    quantity INT UNSIGNED NOT NULL,
    unit_price DECIMAL(10,2) NOT NULL,
    line_total DECIMAL(12,2) GENERATED ALWAYS AS (quantity * unit_price) STORED,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (ID),
    UNIQUE KEY uq_tb_order_details_order_product (order_id, product_id),
    KEY ix_tb_order_details_product (product_id),
    CONSTRAINT fk_tb_order_details_order
        FOREIGN KEY (order_id) REFERENCES tb_orders (ID)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_tb_order_details_product
        FOREIGN KEY (product_id) REFERENCES tb_products (ID)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT chk_tb_order_details_quantity CHECK (quantity > 0),
    CONSTRAINT chk_tb_order_details_unit_price CHECK (unit_price >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
