-- ============================================================================
-- PRACTICA 04 - CASO 2: RECHAZO PARCIAL A MSI, RECLAMO Y REENVIO
-- Alumno: Rene David Cabrera Gonzalez | Matricula: 240107
-- Conexion: AppMobile (rol tecnico app_ecommerce)
-- Base: db_test_p04
-- ============================================================================
-- Flujo:
--   1. Usuario ya registrado (ID 9) compra 10 productos, cantidades 1 a 5.
--   2. Domicilio de envio distinto al hogar (etiqueta Trabajo).
--   3. Tarjeta de credito simulada de 16 digitos y 6 pagos mensuales:
--      5 autorizados y el sexto rechazado por limite excedido de credito.
--   4. La orden se atiende y se entrega; el cliente reclama un producto danado.
--   5. El sistema autoriza el reenvio y entrega el producto en buen estado.
-- ============================================================================

USE db_test_p04;

SELECT USER() AS usuario_conexion, CURRENT_USER() AS usuario_autenticado;

SET @run_short = CONCAT(DATE_FORMAT(NOW(), '%Y%m%d%H%i%s'),
                        RIGHT(REPLACE(UUID(), '-', ''), 4));
SET @run = CONCAT('P04-C2-', @run_short);
SET @user_id = 9;

START TRANSACTION;

INSERT INTO tb_p04_runs (run_code, case_number, db_user, status, notes)
VALUES (@run, 2, USER(), 'EnProceso', 'Credito a 6 MSI, reclamo y reenvio');

SELECT country_ID INTO @country_id FROM tb_people WHERE user_ID = @user_id;

-- ----------------------------------------------------------------------------
-- 1. Carrito con 10 productos y cantidades variables
-- ----------------------------------------------------------------------------
INSERT INTO tb_carts (user_ID, status)
VALUES (@user_id, b'1')
ON DUPLICATE KEY UPDATE status = b'1', ID = LAST_INSERT_ID(ID);
SET @cart_id = LAST_INSERT_ID();

DELETE FROM tbd_carts_products WHERE cart_ID = @cart_id;

INSERT INTO tbd_carts_products (cart_ID, product_ID, quantity, unit_price, status)
SELECT @cart_id, x.ID, 1 + MOD(x.rn - 1, 5), x.price, b'1'
FROM (
  SELECT p.ID, p.price, ROW_NUMBER() OVER (ORDER BY p.ID) AS rn
  FROM tb_products p
  JOIN tb_inventory i ON i.product_ID = p.ID
  WHERE p.status = b'1'
    AND i.stock - i.reserved_stock >= 5
  ORDER BY p.ID
  LIMIT 10
) x;

CALL sp_p04_reservar_carrito(@cart_id, 10);

SELECT 'Carrito caso 2' AS paso,
       COUNT(*) AS lineas,
       SUM(quantity) AS piezas,
       SUM(quantity * unit_price) AS subtotal
FROM tbd_carts_products WHERE cart_ID = @cart_id;

-- ----------------------------------------------------------------------------
-- 2. Orden y direccion de trabajo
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
  (@user_id, @country_id, 'Envio', 'Trabajo',
   'Av. Corporativo 500, Piso 3, Col. Centro', 'Ciudad de Mexico', 'CDMX',
   '06600', b'0', b'1');
SET @address_id = LAST_INSERT_ID();

UPDATE tb_orders SET shipping_address_ID = @address_id WHERE ID = @order_id;

-- ----------------------------------------------------------------------------
-- 3. Tarjeta de credito y 6 mensualidades
-- ----------------------------------------------------------------------------
INSERT INTO tb_payment_methods
  (user_ID, method_type, alias, account_number, bank)
VALUES
  (@user_id, 'TarjetaCredito', 'Credito C2', '4111111111111111',
   'Banorte Simulado');
SET @pm_id = LAST_INSERT_ID();

INSERT INTO tb_payments
  (order_ID, payment_method_ID, method, amount, status, reference, paid_at)
VALUES
  (@order_id, @pm_id, 'Tarjeta', @total, 'Aprobado', CONCAT('PAY-', @run), NOW());
SET @payment_id = LAST_INSERT_ID();

SET @installment = ROUND(@total / 6, 2);
SET @last_installment = @total - (@installment * 5);

INSERT INTO tb_transactions
  (payment_ID, transaction_code, gateway, amount, status, response_code)
SELECT @payment_id,
       CONCAT('TRX-', @run, '-', LPAD(n, 2, '0')),
       'Banorte-Simulado',
       IF(n < 6, @installment, @last_installment),
       IF(n < 6, 'Aprobada', 'Rechazada'),
       IF(n < 6, '00', 'LIMITE')
FROM (
  SELECT 1 AS n UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL
  SELECT 4 UNION ALL SELECT 5 UNION ALL SELECT 6
) x;

INSERT INTO tb_payment_installments
  (payment_ID, installment_no, due_date, amount, status, transaction_ID)
SELECT @payment_id, x.rn, DATE_ADD(CURDATE(), INTERVAL x.rn MONTH),
       x.amount, IF(x.status = 'Aprobada', 'Aprobada', 'Rechazada'), x.ID
FROM (
  SELECT ID, amount, status,
         ROW_NUMBER() OVER (ORDER BY ID) AS rn
  FROM tb_transactions
  WHERE payment_ID = @payment_id
) x;

CALL sp_p04_activar_buyer(@user_id);
UPDATE tb_orders SET status = 'Pagada' WHERE ID = @order_id;

-- ----------------------------------------------------------------------------
-- 4. Envio y entrega de la orden
-- ----------------------------------------------------------------------------
CALL sp_p04_descontar_inventario_orden(@order_id);

INSERT INTO tb_shipments
  (order_ID, carrier_ID, tracking_number, status, shipped_at, delivered_at, address_ID)
VALUES
  (@order_id, 2, CONCAT('TRK-', @run), 'Entregado', NOW(), NOW(), @address_id);
SET @shipment_id = LAST_INSERT_ID();

INSERT INTO tb_shipment_events
  (shipment_ID, event_type, description, location, event_at)
VALUES
  (@shipment_id, 'Entregado', 'Entrega inicial en la direccion de trabajo',
   'Av. Corporativo 500, Piso 3', NOW());

UPDATE tb_orders SET status = 'Entregada' WHERE ID = @order_id;

-- ----------------------------------------------------------------------------
-- 5. Reclamo por producto danado y reenvio
-- ----------------------------------------------------------------------------
SELECT product_ID, quantity
INTO @claim_product, @claim_qty
FROM tbd_orders_products
WHERE order_ID = @order_id
ORDER BY product_ID
LIMIT 1;

INSERT INTO tb_claims
  (claim_number, order_ID, user_ID, claim_type, description, status,
   resolution, resolved_at)
VALUES
  (CONCAT('CLM-', RIGHT(@run_short, 16)), @order_id, @user_id,
   'ProductoDanado',
   'El cliente reporta que el producto llego danado y solicita reenvio.',
   'Resuelta',
   'Reclamo aprobado; se autoriza el reenvio de una unidad en buen estado.',
   NOW());
SET @claim_id = LAST_INSERT_ID();

INSERT INTO tb_claim_items (claim_ID, product_ID, quantity, reason, status)
VALUES (@claim_id, @claim_product, 1,
        'Empaque danado y producto con golpes.', 'Reenviado');

INSERT INTO tb_reshipments
  (claim_ID, original_shipment_ID, carrier_ID, tracking_number, status,
   address_ID, shipped_at, delivered_at)
VALUES
  (@claim_id, @shipment_id, 3, CONCAT('RSH-', @run), 'Entregado',
   @address_id, NOW(), NOW());
SET @reshipment_id = LAST_INSERT_ID();

INSERT INTO tb_shipment_events
  (reshipment_ID, event_type, description, location, event_at)
VALUES
  (@reshipment_id, 'Reenvio', 'Reenvio autorizado por producto danado',
   'Centro de distribucion', NOW()),
  (@reshipment_id, 'Entregado', 'Producto de reemplazo entregado al cliente',
   'Av. Corporativo 500, Piso 3', NOW());

UPDATE tb_p04_runs
SET status = 'Completado', finished_at = NOW(),
    notes = CONCAT('Orden ', @run, ': 5 MSI aprobados, 6o rechazado por limite excedido de credito, reenvio entregado')
WHERE run_code = @run;

COMMIT;

-- ----------------------------------------------------------------------------
-- Resumen verificable
-- ----------------------------------------------------------------------------
SELECT @run AS run_code, @user_id AS user_ID, @order_id AS order_ID,
       @payment_id AS payment_ID, @claim_id AS claim_ID,
       @reshipment_id AS reshipment_ID;

SELECT o.order_number, o.status, o.total
FROM tb_orders o WHERE o.ID = @order_id;

SELECT pm.method_type, pm.alias, pm.account_number, pm.bank
FROM tb_payment_methods pm WHERE pm.ID = @pm_id;

SELECT installment_no, due_date, amount, status
FROM tb_payment_installments
WHERE payment_ID = @payment_id
ORDER BY installment_no;

SELECT t.transaction_code, t.amount, t.status, t.response_code,
       CASE WHEN t.response_code = 'LIMITE'
            THEN 'Limite excedido de credito'
            ELSE 'Autorizado' END AS motivo
FROM tb_transactions t
WHERE t.payment_ID = @payment_id
ORDER BY t.ID;

SELECT c.claim_number, c.claim_type, c.status, c.resolution,
       ci.product_ID, ci.quantity, ci.status AS item_status
FROM tb_claims c
JOIN tb_claim_items ci ON ci.claim_ID = c.ID
WHERE c.ID = @claim_id;

SELECT r.tracking_number, r.status, r.shipped_at, r.delivered_at,
       e.event_type, e.description
FROM tb_reshipments r
LEFT JOIN tb_shipment_events e ON e.reshipment_ID = r.ID
WHERE r.ID = @reshipment_id;

SELECT u.ID, u.nick, ro.name AS rol, ur.is_default + 0 AS is_default
FROM tb_users u
JOIN tbd_users_roles ur ON ur.user_ID = u.ID
JOIN tb_roles ro ON ro.ID = ur.role_ID
WHERE u.ID = @user_id
ORDER BY ur.is_default DESC, ro.name;
