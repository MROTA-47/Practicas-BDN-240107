-- ============================================================================
-- PRACTICA 04 - CASO 3: CANCELACION PARCIAL Y REEMBOLSO
-- Alumno: Rene David Cabrera Gonzalez | Matricula: 240107
-- Conexion: AppWeb (rol tecnico app_ecommerce)
-- Base: db_test_p04
-- ============================================================================
-- Flujo:
--   1. Usuario ya registrado (ID 10) compra 3 productos de la misma categoria.
--   2. Domicilio de envio distinto al hogar, etiqueta Casa Papas.
--   3. Tarjeta digital Spin simulada de 16 digitos, un solo pago por el total.
--   4. El cliente cancela uno de los productos antes del envio.
--   5. Se actualiza la orden, se libera la reserva, se reembolsa la parte
--      proporcional y se envia/entrega el resto del pedido.
-- ============================================================================

USE db_test_p04;

SELECT USER() AS usuario_conexion, CURRENT_USER() AS usuario_autenticado;

SET @run_short = CONCAT(DATE_FORMAT(NOW(), '%Y%m%d%H%i%s'),
                        RIGHT(REPLACE(UUID(), '-', ''), 4));
SET @run = CONCAT('P04-C3-', @run_short);
SET @user_id = 10;

START TRANSACTION;

INSERT INTO tb_p04_runs (run_code, case_number, db_user, status, notes)
VALUES (@run, 3, USER(), 'EnProceso', 'Cancelacion parcial y reembolso');

SELECT country_ID INTO @country_id FROM tb_people WHERE user_ID = @user_id;

-- ----------------------------------------------------------------------------
-- 1. Carrito con 3 productos de una misma categoria
-- ----------------------------------------------------------------------------
INSERT INTO tb_carts (user_ID, status)
VALUES (@user_id, b'1')
ON DUPLICATE KEY UPDATE status = b'1', ID = LAST_INSERT_ID(ID);
SET @cart_id = LAST_INSERT_ID();

DELETE FROM tbd_carts_products WHERE cart_ID = @cart_id;

INSERT INTO tbd_carts_products (cart_ID, product_ID, quantity, unit_price, status)
SELECT @cart_id, x.ID, ELT(x.rn, 1, 5, 10), x.price, b'1'
FROM (
  SELECT p.ID, p.price, ROW_NUMBER() OVER (ORDER BY p.ID) AS rn
  FROM tb_products p
  JOIN tbd_products_categories pc
    ON pc.product_ID = p.ID AND pc.category_ID = 2
  JOIN tb_inventory i ON i.product_ID = p.ID
  WHERE p.status = b'1'
    AND i.stock - i.reserved_stock >= 10
  ORDER BY p.ID
  LIMIT 3
) x;

CALL sp_p04_reservar_carrito(@cart_id, 3);

SELECT 'Carrito caso 3' AS paso,
       COUNT(*) AS lineas,
       SUM(quantity) AS piezas,
       SUM(quantity * unit_price) AS subtotal
FROM tbd_carts_products WHERE cart_ID = @cart_id;

-- ----------------------------------------------------------------------------
-- 2. Orden y direccion Casa Papas
-- ----------------------------------------------------------------------------
SELECT SUM(quantity * unit_price) INTO @subtotal
FROM tbd_carts_products WHERE cart_ID = @cart_id;
SET @tax      = ROUND(@subtotal * 0.16, 2);
SET @shipping = 99.00;
SET @total    = @subtotal + @tax + @shipping;

INSERT INTO tb_orders
  (user_ID, order_number, status, subtotal, tax, shipping_cost, total)
VALUES
  (@user_id, @run, 'Pendiente', @subtotal, @tax, @shipping, @total);
SET @order_id = LAST_INSERT_ID();

INSERT INTO tbd_orders_products
  (order_ID, product_ID, quantity, unit_price, discount, subtotal)
SELECT @order_id, cp.product_ID, cp.quantity, cp.unit_price, 0.00,
       cp.quantity * cp.unit_price
FROM tbd_carts_products cp
WHERE cp.cart_ID = @cart_id;

INSERT INTO tb_addresses
  (user_ID, country_ID, address_type, label, street, city, state, postal_code,
   is_default, status)
VALUES
  (@user_id, @country_id, 'Envio', 'Casa Papas',
   'Calle Frambuesa 22, Col. Las Flores', 'Puebla', 'Puebla',
   '72000', b'0', b'1');
SET @address_id = LAST_INSERT_ID();

UPDATE tb_orders SET shipping_address_ID = @address_id WHERE ID = @order_id;

-- ----------------------------------------------------------------------------
-- 3. Tarjeta digital Spin y pago unico por el total
-- ----------------------------------------------------------------------------
INSERT INTO tb_payment_methods
  (user_ID, method_type, alias, account_number, bank)
VALUES
  (@user_id, 'TarjetaDigital', 'Spin C3', '5555555555554444', 'Spin Simulado');
SET @pm_id = LAST_INSERT_ID();

INSERT INTO tb_payments
  (order_ID, payment_method_ID, method, amount, status, reference, paid_at)
VALUES
  (@order_id, @pm_id, 'Tarjeta', @total, 'Aprobado', CONCAT('PAY-', @run), NOW());
SET @payment_id = LAST_INSERT_ID();

INSERT INTO tb_transactions
  (payment_ID, transaction_code, gateway, amount, status, response_code)
VALUES
  (@payment_id, CONCAT('TRX-', @run, '-01'), 'Spin-Simulado', @total,
   'Aprobada', '00');
SET @transaction_id = LAST_INSERT_ID();

INSERT INTO tb_payment_installments
  (payment_ID, installment_no, due_date, amount, status, transaction_ID)
VALUES
  (@payment_id, 1, CURDATE(), @total, 'Aprobada', @transaction_id);

CALL sp_p04_activar_buyer(@user_id);
UPDATE tb_orders SET status = 'Pagada' WHERE ID = @order_id;

-- ----------------------------------------------------------------------------
-- 4. Cancelacion de un producto y reembolso parcial
-- ----------------------------------------------------------------------------
SELECT product_ID, quantity, subtotal
INTO @cancel_product, @cancel_qty, @cancel_subtotal
FROM tbd_orders_products
WHERE order_ID = @order_id
ORDER BY product_ID
LIMIT 1;

INSERT INTO tb_order_adjustments
  (order_ID, adjustment_type, product_ID, quantity, amount, reason)
VALUES
  (@order_id, 'CancelacionParcial', @cancel_product, @cancel_qty,
   @cancel_subtotal, 'El cliente cancela uno de los productos antes del envio');
SET @adjustment_id = LAST_INSERT_ID();

DELETE FROM tbd_orders_products
WHERE order_ID = @order_id AND product_ID = @cancel_product;

CALL sp_p04_liberar_reserva(@cancel_product, @cancel_qty);

SET @cancel_tax   = ROUND(@cancel_subtotal * 0.16, 2);
SET @refund       = @cancel_subtotal + @cancel_tax;
SET @new_subtotal = @subtotal - @cancel_subtotal;
SET @new_tax      = ROUND(@new_subtotal * 0.16, 2);
SET @new_total    = @new_subtotal + @new_tax + @shipping;

UPDATE tb_orders
SET subtotal = @new_subtotal,
    tax = @new_tax,
    total = @new_total
WHERE ID = @order_id;

INSERT INTO tb_refunds
  (refund_number, order_ID, payment_ID, adjustment_ID, amount, status, reason,
   processed_at)
VALUES
  (CONCAT('REF-', RIGHT(@run_short, 16)), @order_id, @payment_id,
   @adjustment_id, @refund, 'Reembolsado',
   'Reembolso proporcional del producto cancelado (producto + IVA)',
   NOW());
SET @refund_id = LAST_INSERT_ID();

-- ----------------------------------------------------------------------------
-- 5. Envio y entrega del resto del pedido
-- ----------------------------------------------------------------------------
CALL sp_p04_descontar_inventario_orden(@order_id);

INSERT INTO tb_shipments
  (order_ID, carrier_ID, tracking_number, status, shipped_at, delivered_at, address_ID)
VALUES
  (@order_id, 4, CONCAT('TRK-', @run), 'Entregado', NOW(), NOW(), @address_id);
SET @shipment_id = LAST_INSERT_ID();

INSERT INTO tb_shipment_events
  (shipment_ID, event_type, description, location, event_at)
VALUES
  (@shipment_id, 'Entregado', 'Entrega del pedido restante en Casa Papas',
   'Calle Frambuesa 22, Col. Las Flores', NOW());

UPDATE tb_orders SET status = 'Entregada' WHERE ID = @order_id;

UPDATE tb_p04_runs
SET status = 'Completado', finished_at = NOW(),
    notes = CONCAT('Orden ', @run, ': producto cancelado y reembolsado')
WHERE run_code = @run;

COMMIT;

-- ----------------------------------------------------------------------------
-- Resumen verificable
-- ----------------------------------------------------------------------------
SELECT @run AS run_code, @user_id AS user_ID, @order_id AS order_ID,
       @payment_id AS payment_ID, @cancel_product AS producto_cancelado,
       @refund AS reembolso;

SELECT o.order_number, o.status, o.subtotal, o.tax, o.shipping_cost, o.total
FROM tb_orders o WHERE o.ID = @order_id;

SELECT pm.method_type, pm.alias, pm.account_number, pm.bank
FROM tb_payment_methods pm WHERE pm.ID = @pm_id;

SELECT p.method, p.status AS pago_status, p.amount,
       t.transaction_code, t.gateway, t.status AS trx_status, t.response_code
FROM tb_payments p
JOIN tb_transactions t ON t.payment_ID = p.ID
WHERE p.ID = @payment_id;

SELECT oi.product_ID, oi.quantity, oi.subtotal
FROM tbd_orders_products oi
WHERE oi.order_ID = @order_id
ORDER BY oi.product_ID;

SELECT a.adjustment_type, a.product_ID, a.quantity, a.amount, a.reason
FROM tb_order_adjustments a WHERE a.ID = @adjustment_id;

SELECT r.refund_number, r.amount, r.status, r.reason, r.processed_at
FROM tb_refunds r WHERE r.ID = @refund_id;

SELECT s.tracking_number, s.status AS envio_status, s.delivered_at,
       e.event_type, e.description
FROM tb_shipments s
LEFT JOIN tb_shipment_events e ON e.shipment_ID = s.ID
WHERE s.ID = @shipment_id;
