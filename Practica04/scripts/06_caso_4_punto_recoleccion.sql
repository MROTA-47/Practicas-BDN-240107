-- ============================================================================
-- PRACTICA 04 - CASO 4: ENTREGA EN PUNTO DE RECOLECCION
-- Alumno: Rene David Cabrera Gonzalez | Matricula: 240107
-- Conexion: AppMobile (rol tecnico app_ecommerce)
-- Base: db_test_p04
-- ============================================================================
-- Flujo:
--   1. Usuario ya registrado (ID 11) compra 3 productos del mismo proveedor.
--   2. Domicilio de envio en un punto de recoleccion (no es el hogar).
--   3. Pago unico por SPEI con cuenta simulada de 16 digitos.
--   4. La orden se atiende y se envia; no hay quien reciba en el domicilio.
--   5. El cliente recoge el pedido en el punto de recoleccion.
-- ============================================================================

USE db_test_p04;

SELECT USER() AS usuario_conexion, CURRENT_USER() AS usuario_autenticado;

SET @run_short = CONCAT(DATE_FORMAT(NOW(), '%Y%m%d%H%i%s'),
                        RIGHT(REPLACE(UUID(), '-', ''), 4));
SET @run = CONCAT('P04-C4-', @run_short);
SET @user_id = 11;

START TRANSACTION;

INSERT INTO tb_p04_runs (run_code, case_number, db_user, status, notes)
VALUES (@run, 4, USER(), 'EnProceso', 'Pago SPEI y recoleccion en punto');

SELECT country_ID INTO @country_id FROM tb_people WHERE user_ID = @user_id;

-- ----------------------------------------------------------------------------
-- 1. Carrito con 3 productos del mismo proveedor
-- ----------------------------------------------------------------------------
INSERT INTO tb_carts (user_ID, status)
VALUES (@user_id, b'1')
ON DUPLICATE KEY UPDATE status = b'1', ID = LAST_INSERT_ID(ID);
SET @cart_id = LAST_INSERT_ID();

DELETE FROM tbd_carts_products WHERE cart_ID = @cart_id;

INSERT INTO tbd_carts_products (cart_ID, product_ID, quantity, unit_price, status)
SELECT @cart_id, x.ID, ELT(x.rn, 1, 2, 3), x.price, b'1'
FROM (
  SELECT p.ID, p.price, ROW_NUMBER() OVER (ORDER BY p.ID) AS rn
  FROM tb_products p
  JOIN tb_inventory i ON i.product_ID = p.ID
  WHERE p.status = b'1'
    AND p.supplier_ID = 1
    AND i.stock - i.reserved_stock >= 3
  ORDER BY p.ID
  LIMIT 3
) x;

CALL sp_p04_reservar_carrito(@cart_id, 3);

SELECT 'Carrito caso 4' AS paso,
       COUNT(*) AS lineas,
       SUM(quantity) AS piezas,
       SUM(quantity * unit_price) AS subtotal
FROM tbd_carts_products WHERE cart_ID = @cart_id;

-- ----------------------------------------------------------------------------
-- 2. Orden y direccion en punto de recoleccion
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
  (@user_id, @country_id, 'Envio', 'Punto de recoleccion',
   'Sucursal Pickup 12, Av. Reforma 222', 'Ciudad de Mexico', 'CDMX',
   '06600', b'0', b'1');
SET @address_id = LAST_INSERT_ID();

UPDATE tb_orders SET shipping_address_ID = @address_id WHERE ID = @order_id;

-- ----------------------------------------------------------------------------
-- 3. Pago unico por SPEI con cuenta simulada de 16 digitos
-- ----------------------------------------------------------------------------
INSERT INTO tb_payment_methods
  (user_ID, method_type, alias, account_number, bank)
VALUES
  (@user_id, 'SPEI', 'SPEI C4', '0123456789012345', 'STP Simulado');
SET @pm_id = LAST_INSERT_ID();

INSERT INTO tb_payments
  (order_ID, payment_method_ID, method, amount, status, reference, paid_at)
VALUES
  (@order_id, @pm_id, 'Transferencia', @total, 'Aprobado',
   CONCAT('PAY-', @run), NOW());
SET @payment_id = LAST_INSERT_ID();

INSERT INTO tb_transactions
  (payment_ID, transaction_code, gateway, amount, status, response_code)
VALUES
  (@payment_id, CONCAT('TRX-', @run, '-01'), 'SPEI-Simulado', @total,
   'Aprobada', '00');
SET @transaction_id = LAST_INSERT_ID();

INSERT INTO tb_payment_installments
  (payment_ID, installment_no, due_date, amount, status, transaction_ID)
VALUES
  (@payment_id, 1, CURDATE(), @total, 'Aprobada', @transaction_id);

CALL sp_p04_activar_buyer(@user_id);
UPDATE tb_orders SET status = 'Pagada' WHERE ID = @order_id;

-- ----------------------------------------------------------------------------
-- 4. Envio, intento fallido y recoleccion
-- ----------------------------------------------------------------------------
CALL sp_p04_descontar_inventario_orden(@order_id);

INSERT INTO tb_shipments
  (order_ID, carrier_ID, tracking_number, status, shipped_at, delivered_at, address_ID)
VALUES
  (@order_id, 5, CONCAT('TRK-', @run), 'Entregado', NOW(), NOW(), @address_id);
SET @shipment_id = LAST_INSERT_ID();

INSERT INTO tb_shipment_events
  (shipment_ID, event_type, description, location, event_at)
VALUES
  (@shipment_id, 'EnTransito', 'Pedido en ruta al punto de recoleccion',
   'Centro logistico', NOW()),
  (@shipment_id, 'IntentoEntrega',
   'No hubo quien recibiera el pedido en el domicilio; se resguarda en el punto de recoleccion',
   'Domicilio del cliente', NOW()),
  (@shipment_id, 'Recogido',
   'El cliente recoge el pedido en el punto de recoleccion',
   'Sucursal Pickup 12, Av. Reforma 222', NOW());

UPDATE tb_orders SET status = 'Entregada' WHERE ID = @order_id;

UPDATE tb_p04_runs
SET status = 'Completado', finished_at = NOW(),
    notes = CONCAT('Orden ', @run, ': recogida en punto de recoleccion')
WHERE run_code = @run;

COMMIT;

-- ----------------------------------------------------------------------------
-- Resumen verificable
-- ----------------------------------------------------------------------------
SELECT @run AS run_code, @user_id AS user_ID, @order_id AS order_ID,
       @payment_id AS payment_ID, @address_id AS address_ID;

SELECT o.order_number, o.status, o.total
FROM tb_orders o WHERE o.ID = @order_id;

SELECT pm.method_type, pm.alias, pm.account_number, pm.bank,
       p.method, p.status AS pago_status, p.amount
FROM tb_payment_methods pm
JOIN tb_payments p ON p.payment_method_ID = pm.ID
WHERE pm.ID = @pm_id;

SELECT t.transaction_code, t.gateway, t.amount, t.status, t.response_code
FROM tb_transactions t WHERE t.payment_ID = @payment_id;

SELECT s.tracking_number, s.status AS envio_status, s.delivered_at,
       e.event_type, e.description, e.location
FROM tb_shipments s
JOIN tb_shipment_events e ON e.shipment_ID = s.ID
WHERE s.ID = @shipment_id
ORDER BY e.ID;

SELECT a.label, a.street, a.city, a.state
FROM tb_addresses a WHERE a.ID = @address_id;
