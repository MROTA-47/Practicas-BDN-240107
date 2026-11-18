-- ============================================================================
-- PRACTICA 04 - CASO 1: COMPRA EXITOSA
-- Alumno: Rene David Cabrera Gonzalez | Matricula: 240107
-- Conexion: AppWeb (rol tecnico app_ecommerce)
-- Base: db_test_p04
-- ============================================================================
-- Flujo:
--   1. Alta de usuario nuevo con rol user_not_registered.
--   2. Carrito con 5 productos disponibles y cantidades 1,2,3,1,2.
--   3. Orden, domicilio de envio, tarjeta de debito simulada de 16 digitos.
--   4. Un solo pago; el sistema autoriza la transaccion y activa buyer.
--   5. Envio y entrega en el domicilio; descuento de inventario.
-- ============================================================================

USE db_test_p04;

SELECT USER() AS usuario_conexion, CURRENT_USER() AS usuario_autenticado;

SET @run_short = CONCAT(DATE_FORMAT(NOW(), '%Y%m%d%H%i%s'),
                        RIGHT(REPLACE(UUID(), '-', ''), 4));
SET @run   = CONCAT('P04-C1-', @run_short);
SET @email = CONCAT('p04.c1.', RIGHT(@run_short, 10), '@correo.itc.mx');
SET @nick  = CONCAT('p04c1', RIGHT(@run_short, 10));

START TRANSACTION;

INSERT INTO tb_p04_runs (run_code, case_number, db_user, status, notes)
VALUES (@run, 1, USER(), 'EnProceso', 'Compra exitosa con tarjeta de debito');

-- ----------------------------------------------------------------------------
-- 1. Usuario nuevo y rol user_not_registered
-- ----------------------------------------------------------------------------
INSERT INTO tb_users (email, nick, password, status)
VALUES (@email, @nick, SHA2(CONCAT(@nick, ':240107'), 256), b'1');
SET @user_id = LAST_INSERT_ID();

INSERT INTO tb_people
  (user_ID, first_name, last_name, birth_date, gender, country_ID, phone, document_number)
VALUES
  (@user_id, 'Rene David', 'Cabrera Gonzalez', '1998-05-14', 'M', 2,
   '555-0101', CONCAT('P04C1-', RIGHT(@run_short, 10)));

INSERT INTO tbd_users_roles (user_ID, role_ID, is_default, status, assigned_at)
SELECT @user_id, ID, b'1', b'1', NOW()
FROM tb_roles WHERE name = 'user_not_registered';

-- ----------------------------------------------------------------------------
-- 2. Carrito con 5 productos disponibles
-- ----------------------------------------------------------------------------
INSERT INTO tb_carts (user_ID, status) VALUES (@user_id, b'1');
SET @cart_id = LAST_INSERT_ID();

INSERT INTO tbd_carts_products (cart_ID, product_ID, quantity, unit_price, status)
SELECT @cart_id, p.ID, q.qty, p.price, b'1'
FROM (
  SELECT 1 AS product_ID, 1 AS qty UNION ALL
  SELECT 2, 2 UNION ALL
  SELECT 3, 3 UNION ALL
  SELECT 4, 1 UNION ALL
  SELECT 5, 2
) q
JOIN tb_products p ON p.ID = q.product_ID
WHERE p.status = b'1';

CALL sp_p04_reservar_carrito(@cart_id, 5);

SELECT 'Carrito caso 1' AS paso,
       COUNT(*) AS lineas,
       SUM(quantity) AS piezas,
       SUM(quantity * unit_price) AS subtotal
FROM tbd_carts_products WHERE cart_ID = @cart_id;

-- ----------------------------------------------------------------------------
-- 3. Orden y direccion de envio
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
  (@user_id, 2, 'Envio', 'Casa', 'Calle Pino 145, Col. Centro',
   'Tuxpan de Rodriguez Cano', 'Veracruz', '92800', b'1', b'1');
SET @address_id = LAST_INSERT_ID();

UPDATE tb_orders SET shipping_address_ID = @address_id WHERE ID = @order_id;

-- ----------------------------------------------------------------------------
-- 4. Metodo de pago y pago unico con tarjeta de debito
-- ----------------------------------------------------------------------------
INSERT INTO tb_payment_methods
  (user_ID, method_type, alias, account_number, bank)
VALUES
  (@user_id, 'TarjetaDebito', 'Debito C1', '4242424242424242', 'BBVA Simulado');
SET @pm_id = LAST_INSERT_ID();

INSERT INTO tb_payments
  (order_ID, payment_method_ID, method, amount, status, reference, paid_at)
VALUES
  (@order_id, @pm_id, 'Tarjeta', @total, 'Aprobado', CONCAT('PAY-', @run), NOW());
SET @payment_id = LAST_INSERT_ID();

INSERT INTO tb_transactions
  (payment_ID, transaction_code, gateway, amount, status, response_code)
VALUES
  (@payment_id, CONCAT('TRX-', @run, '-01'), 'BBVA-Simulado', @total,
   'Aprobada', '00');
SET @transaction_id = LAST_INSERT_ID();

INSERT INTO tb_payment_installments
  (payment_ID, installment_no, due_date, amount, status, transaction_ID)
VALUES
  (@payment_id, 1, CURDATE(), @total, 'Aprobada', @transaction_id);

CALL sp_p04_activar_buyer(@user_id);

UPDATE tb_orders SET status = 'Pagada' WHERE ID = @order_id;

-- ----------------------------------------------------------------------------
-- 5. Envio, entrega y descuento de inventario
-- ----------------------------------------------------------------------------
CALL sp_p04_descontar_inventario_orden(@order_id);

INSERT INTO tb_shipments
  (order_ID, carrier_ID, tracking_number, status, shipped_at, delivered_at, address_ID)
VALUES
  (@order_id, 1, CONCAT('TRK-', @run), 'Entregado', NOW(), NOW(), @address_id);
SET @shipment_id = LAST_INSERT_ID();

INSERT INTO tb_shipment_events
  (shipment_ID, event_type, description, location, event_at)
VALUES
  (@shipment_id, 'Entregado', 'Pedido entregado al cliente en su domicilio',
   'Calle Pino 145, Col. Centro', NOW());

UPDATE tb_orders SET status = 'Entregada' WHERE ID = @order_id;

UPDATE tb_p04_runs
SET status = 'Completado', finished_at = NOW(),
    notes = CONCAT('Orden ', @run, ' pagada y entregada')
WHERE run_code = @run;

COMMIT;

-- ----------------------------------------------------------------------------
-- Resumen verificable
-- ----------------------------------------------------------------------------
SELECT @run AS run_code, @user_id AS user_ID, @order_id AS order_ID,
       @total AS total, @address_id AS address_ID;

SELECT u.ID, u.email, u.nick, r.name AS rol, ur.is_default + 0 AS is_default
FROM tb_users u
JOIN tbd_users_roles ur ON ur.user_ID = u.ID
JOIN tb_roles r ON r.ID = ur.role_ID
WHERE u.ID = @user_id
ORDER BY ur.is_default DESC, r.name;

SELECT o.order_number, o.status, o.subtotal, o.tax, o.shipping_cost, o.total
FROM tb_orders o WHERE o.ID = @order_id;

SELECT pm.method_type, pm.alias, pm.account_number, pm.bank
FROM tb_payment_methods pm WHERE pm.ID = @pm_id;

SELECT p.method, p.status AS pago_status, p.amount,
       t.transaction_code, t.gateway, t.status AS trx_status, t.response_code
FROM tb_payments p
JOIN tb_transactions t ON t.payment_ID = p.ID
WHERE p.ID = @payment_id;

SELECT s.tracking_number, s.status AS envio_status, s.delivered_at,
       e.event_type, e.description
FROM tb_shipments s
LEFT JOIN tb_shipment_events e ON e.shipment_ID = s.ID
WHERE s.ID = @shipment_id;
