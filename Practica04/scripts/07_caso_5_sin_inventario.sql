-- ============================================================================
-- PRACTICA 04 - CASO 5: ORDEN NO ATENDIDA POR FALTA DE INVENTARIO
-- Alumno: Rene David Cabrera Gonzalez | Matricula: 240107
-- Conexion: AppWeb (rol tecnico app_ecommerce)
-- Base: db_test_p04
-- ============================================================================
-- Flujo:
--   1. Usuario ya registrado (ID 12) intenta comprar 5 unidades del producto
--      5061, del mismo proveedor que el caso 4, que solo tiene 1 unidad.
--   2. Domicilio de envio distinto al hogar (etiqueta Trabajo).
--   3. Metodo de pago: cupon de regalo que cubre el total.
--   4. El sistema marca la orden como no atendida por falta de inventario.
--   5. Se cancela la orden, se rechaza el pago y se reasigna el cupon.
-- ============================================================================

USE db_test_p04;

SELECT USER() AS usuario_conexion, CURRENT_USER() AS usuario_autenticado;

SET @run_short = CONCAT(DATE_FORMAT(NOW(), '%Y%m%d%H%i%s'),
                        RIGHT(REPLACE(UUID(), '-', ''), 4));
SET @run = CONCAT('P04-C5-', @run_short);
SET @user_id = 12;
SET @product_id = 5061;
SET @qty = 5;

START TRANSACTION;

INSERT INTO tb_p04_runs (run_code, case_number, db_user, status, notes)
VALUES (@run, 5, USER(), 'EnProceso', 'Sin inventario y reasignacion de cupon');

SELECT country_ID INTO @country_id FROM tb_people WHERE user_ID = @user_id;

-- ----------------------------------------------------------------------------
-- 1. Carrito con un producto insuficiente
-- ----------------------------------------------------------------------------
INSERT INTO tb_carts (user_ID, status)
VALUES (@user_id, b'1')
ON DUPLICATE KEY UPDATE status = b'1', ID = LAST_INSERT_ID(ID);
SET @cart_id = LAST_INSERT_ID();

DELETE FROM tbd_carts_products WHERE cart_ID = @cart_id;

INSERT INTO tbd_carts_products (cart_ID, product_ID, quantity, unit_price, status)
SELECT @cart_id, p.ID, @qty, p.price, b'1'
FROM tb_products p
WHERE p.ID = @product_id AND p.status = b'1';

SELECT p.ID, p.name, p.stock AS stock_producto, i.stock AS stock_inventario,
       i.reserved_stock, @qty AS cantidad_solicitada
FROM tb_products p
JOIN tb_inventory i ON i.product_ID = p.ID
WHERE p.ID = @product_id;

-- ----------------------------------------------------------------------------
-- 2. Orden y direccion de trabajo
-- ----------------------------------------------------------------------------
SELECT SUM(quantity * unit_price) INTO @subtotal
FROM tbd_carts_products WHERE cart_ID = @cart_id;
SET @tax      = ROUND(@subtotal * 0.16, 2);
SET @shipping = 99.00;
SET @total_before_coupon = @subtotal + @tax + @shipping;

INSERT INTO tb_orders
  (user_ID, order_number, status, subtotal, tax, shipping_cost, total)
VALUES
  (@user_id, @run, 'Pendiente', @subtotal, @tax, @shipping, @total_before_coupon);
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
  (@user_id, @country_id, 'Envio', 'Trabajo',
   'Blvd. Industrial 140, Col. Parque', 'Queretaro', 'Queretaro',
   '76000', b'0', b'1');
SET @address_id = LAST_INSERT_ID();

UPDATE tb_orders SET shipping_address_ID = @address_id WHERE ID = @order_id;

-- ----------------------------------------------------------------------------
-- 3. Cupon de regalo que cubre el total
-- ----------------------------------------------------------------------------
INSERT INTO tb_coupons
  (code, description, discount_type, discount_value, valid_from, valid_to,
   usage_limit, used_count, status)
VALUES
  (CONCAT('GIFT-', RIGHT(@run_short, 12)),
   'Cupon de regalo caso 5: cubre el total de la compra',
   'Monto', @total_before_coupon, CURDATE(), DATE_ADD(CURDATE(), INTERVAL 30 DAY),
   1, 1, b'1');
SET @coupon_id = LAST_INSERT_ID();

UPDATE tb_orders
SET coupon_ID = @coupon_id, total = 0.00
WHERE ID = @order_id;

INSERT INTO tb_coupon_redemptions (coupon_ID, order_ID, user_ID, status)
VALUES (@coupon_id, @order_id, @user_id, 'Aplicado');

INSERT INTO tb_payment_methods
  (user_ID, method_type, alias, account_number, bank)
VALUES
  (@user_id, 'CuponRegalo', 'Cupon C5', NULL, 'Tienda');
SET @pm_id = LAST_INSERT_ID();

INSERT INTO tb_payments
  (order_ID, payment_method_ID, method, amount, status, reference)
VALUES
  (@order_id, @pm_id, 'Cupon', 0.00, 'Pendiente', CONCAT('PAY-', @run));
SET @payment_id = LAST_INSERT_ID();

-- ----------------------------------------------------------------------------
-- 4. El sistema detecta la falta de inventario y no atiende la orden
-- ----------------------------------------------------------------------------
INSERT INTO tb_transactions
  (payment_ID, transaction_code, gateway, amount, status, response_code)
VALUES
  (@payment_id, CONCAT('TRX-', @run, '-01'), 'Cupon-Simulado', 0.00,
   'Rechazada', 'SIN_STOCK');

UPDATE tb_payments SET status = 'Rechazado' WHERE ID = @payment_id;
UPDATE tb_orders SET status = 'Cancelada' WHERE ID = @order_id;

INSERT INTO tb_order_adjustments
  (order_ID, adjustment_type, product_ID, quantity, amount, reason)
VALUES
  (@order_id, 'CancelacionTotal', @product_id, @qty, 0.00,
   'Orden no atendida: inventario insuficiente para la cantidad solicitada');

-- Reasignacion del cupon: vuelve a quedar disponible y se reversa el canje.
UPDATE tb_coupons
SET used_count = 0, status = b'1'
WHERE ID = @coupon_id;

UPDATE tb_coupon_redemptions
SET status = 'Reversado', reversed_at = NOW()
WHERE coupon_ID = @coupon_id AND order_ID = @order_id;

UPDATE tb_p04_runs
SET status = 'Completado', finished_at = NOW(),
    notes = CONCAT('Orden ', @run, ': cancelada por falta de inventario')
WHERE run_code = @run;

COMMIT;

-- ----------------------------------------------------------------------------
-- Resumen verificable
-- ----------------------------------------------------------------------------
SELECT @run AS run_code, @user_id AS user_ID, @order_id AS order_ID,
       @payment_id AS payment_ID, @coupon_id AS coupon_ID,
       @product_id AS product_ID, @qty AS cantidad_solicitada;

SELECT o.order_number, o.status, o.subtotal, o.tax, o.shipping_cost,
       o.total, o.coupon_ID
FROM tb_orders o WHERE o.ID = @order_id;

SELECT p.stock AS stock_producto, i.stock AS stock_inventario,
       i.reserved_stock
FROM tb_products p
JOIN tb_inventory i ON i.product_ID = p.ID
WHERE p.ID = @product_id;

SELECT c.code, c.discount_type, c.discount_value, c.usage_limit,
       c.used_count, c.status + 0 AS cupon_status
FROM tb_coupons c WHERE c.ID = @coupon_id;

SELECT cr.status AS canje_status, cr.redeemed_at, cr.reversed_at
FROM tb_coupon_redemptions cr
WHERE cr.coupon_ID = @coupon_id AND cr.order_ID = @order_id;

SELECT pm.method_type, pm.alias, pm.account_number, pm.bank,
       p.method, p.status AS pago_status, p.amount
FROM tb_payment_methods pm
JOIN tb_payments p ON p.payment_method_ID = pm.ID
WHERE pm.ID = @pm_id;

SELECT t.transaction_code, t.gateway, t.amount, t.status, t.response_code
FROM tb_transactions t WHERE t.payment_ID = @payment_id;

SELECT a.adjustment_type, a.product_ID, a.quantity, a.reason
FROM tb_order_adjustments a
WHERE a.order_ID = @order_id;

SELECT COUNT(*) AS envios_registrados
FROM tb_shipments s WHERE s.order_ID = @order_id;

SELECT u.ID, u.nick, ro.name AS rol, ur.is_default + 0 AS is_default
FROM tb_users u
LEFT JOIN tbd_users_roles ur ON ur.user_ID = u.ID
LEFT JOIN tb_roles ro ON ro.ID = ur.role_ID
WHERE u.ID = @user_id
ORDER BY ur.is_default DESC, ro.name;
