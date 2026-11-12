-- ============================================================================
-- PRACTICA 03 - OPERACIONES COMERCIALES Y DIRECCIONES
-- Alumno: Rene David Cabrera Gonzalez | Matricula: 240107
-- Base: db_test | Instancia: 127.0.0.1:40107
-- ============================================================================
-- Se ejecuta con la cuenta remota rene.cabrera (rol superadmin):
--   mysql -u rene.cabrera -p -h 127.0.0.1 -P 40107 db_test
--   source scripts/12_operaciones_comerciales.sql
--
-- Genera:
--   * 1,500 direcciones de envio y facturacion para usuarios simulados.
--   * 400 operaciones completas: carrito, orden, detalle, pago,
--     transaccion, envio, resena y lista de deseos.
--   * Un ajuste de inventario y una consulta de cierre.
-- ============================================================================

USE db_test;

-- ----------------------------------------------------------------------------
-- 1. Direcciones para los compradores simulados
-- ----------------------------------------------------------------------------
CALL sp_generar_direcciones(1500);

-- ----------------------------------------------------------------------------
-- 2. Carritos, ordenes, pagos, envios y resenas
-- ----------------------------------------------------------------------------
CALL sp_generar_operaciones_comerciales(400);

-- ----------------------------------------------------------------------------
-- 3. Ajuste de existencias sobre un producto real (regla de negocio)
-- ----------------------------------------------------------------------------
SET @producto_ajuste = (SELECT ID FROM tb_products ORDER BY ID LIMIT 1);
SET @almacen_ajuste  = (SELECT warehouse_ID FROM tb_inventory
                         WHERE product_ID = @producto_ajuste LIMIT 1);

CALL sp_actualizar_stock(@producto_ajuste, @almacen_ajuste, 750);

-- ----------------------------------------------------------------------------
-- 4. Resumen de las operaciones comerciales
-- ----------------------------------------------------------------------------
SELECT 'OPERACIONES_COMERCIALES_OK' AS resultado;

SELECT
  (SELECT COUNT(*) FROM tb_addresses)                AS direcciones,
  (SELECT COUNT(*) FROM tb_carts)                    AS carritos,
  (SELECT COUNT(*) FROM tbd_carts_products)          AS lineas_carrito,
  (SELECT COUNT(*) FROM tb_orders)                   AS ordenes,
  (SELECT COUNT(*) FROM tbd_orders_products)         AS lineas_orden,
  (SELECT COUNT(*) FROM tb_payments)                 AS pagos,
  (SELECT COUNT(*) FROM tb_transactions)             AS transacciones,
  (SELECT COUNT(*) FROM tb_shipments)                AS envios,
  (SELECT COUNT(*) FROM tb_reviews)                  AS resenas,
  (SELECT COUNT(*) FROM tbd_users_wishlist_products) AS lista_deseos;

SELECT status AS estado_orden, COUNT(*) AS total
FROM tb_orders
GROUP BY status
ORDER BY total DESC;

SELECT method AS metodo_pago, status AS estado_pago, COUNT(*) AS total
FROM tb_payments
GROUP BY method, status
ORDER BY total DESC;
