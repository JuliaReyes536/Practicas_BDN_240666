-- Vistas de consulta operacional. SECURITY INVOKER respeta permisos del usuario lector.
USE db_test;

CREATE OR REPLACE ALGORITHM=UNDEFINED SQL SECURITY INVOKER
VIEW vw_orders_summary AS
SELECT
    o.ID AS order_id,
    o.order_number,
    o.user_id,
    SUBSTRING_INDEX(u.email, '@', 1) AS customer,
    o.ordered_at,
    o.order_status,
    o.shipping_status,
    o.recipient_name,
    o.city,
    o.state_region,
    o.subtotal,
    o.shipping_cost,
    o.total_amount,
    COALESCE(d.item_count, 0) AS item_count,
    COALESCE(d.units, 0) AS total_units,
    COALESCE(pay.paid_amount, 0.00) AS paid_amount,
    o.total_amount - COALESCE(pay.paid_amount, 0.00) AS balance_due
FROM tb_orders AS o
JOIN tb_users AS u ON u.ID = o.user_id
LEFT JOIN (
    SELECT order_id, COUNT(*) AS item_count, SUM(quantity) AS units
    FROM tb_order_details GROUP BY order_id
) AS d ON d.order_id = o.ID
LEFT JOIN (
    SELECT order_id,
           SUM(CASE WHEN payment_status = 'paid' AND payment_type <> 'refund' THEN amount
                    WHEN payment_status = 'paid' AND payment_type = 'refund' THEN -amount
                    ELSE 0 END) AS paid_amount
    FROM tb_payments GROUP BY order_id
) AS pay ON pay.order_id = o.ID;

CREATE OR REPLACE ALGORITHM=UNDEFINED SQL SECURITY INVOKER
VIEW vw_order_details AS
SELECT
    d.ID AS order_detail_id,
    o.ID AS order_id,
    o.order_number,
    o.ordered_at,
    o.order_status,
    d.product_id,
    d.product_sku,
    d.product_name,
    d.quantity,
    d.unit_price,
    d.line_total
FROM tb_order_details AS d
JOIN tb_orders AS o ON o.ID = d.order_id;

CREATE OR REPLACE ALGORITHM=UNDEFINED SQL SECURITY INVOKER
VIEW vw_purchases_summary AS
SELECT
    p.ID AS purchase_id,
    p.purchase_number,
    p.order_id,
    o.order_number,
    o.user_id,
    SUBSTRING_INDEX(u.email, '@', 1) AS customer,
    p.purchased_at,
    p.purchase_status,
    p.amount,
    COALESCE(pay.paid_amount, 0.00) AS paid_amount
FROM tb_purchases AS p
JOIN tb_orders AS o ON o.ID = p.order_id
JOIN tb_users AS u ON u.ID = o.user_id
LEFT JOIN (
    SELECT order_id,
           SUM(CASE WHEN payment_status = 'paid' AND payment_type <> 'refund' THEN amount
                    WHEN payment_status = 'paid' AND payment_type = 'refund' THEN -amount
                    ELSE 0 END) AS paid_amount
    FROM tb_payments GROUP BY order_id
) AS pay ON pay.order_id = p.order_id;

CREATE OR REPLACE ALGORITHM=UNDEFINED SQL SECURITY INVOKER
VIEW vw_payments_detail AS
SELECT
    p.ID AS payment_id,
    p.order_id,
    o.order_number,
    p.user_id,
    SUBSTRING_INDEX(u.email, '@', 1) AS payer,
    p.payment_method,
    p.payment_type,
    p.payment_status,
    p.amount,
    p.payment_reference,
    p.paid_at,
    p.created_at
FROM tb_payments AS p
JOIN tb_orders AS o ON o.ID = p.order_id
JOIN tb_users AS u ON u.ID = p.user_id;

CREATE OR REPLACE ALGORITHM=UNDEFINED SQL SECURITY INVOKER
VIEW vw_orders_active AS
SELECT * FROM tb_orders WHERE deleted_at IS NULL;
