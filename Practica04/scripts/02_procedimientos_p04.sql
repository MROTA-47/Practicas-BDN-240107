-- ============================================================================
-- PRACTICA 04 - PROCEDIMIENTOS DE APOYO
-- Alumno: Rene David Cabrera Gonzalez | Matricula: 240107
-- Base: db_test_p04
-- ============================================================================
-- Estos procedimientos concentran las reglas que deben ser atomicas:
--   * reservar el inventario de todas las lineas de un carrito
--   * descontar inventario al entregar una orden
--   * liberar una reserva cuando el cliente cancela un producto
--   * activar el rol de negocio buyer despues de un pago autorizado
--
-- Los cuatro se ejecutan con SQL SECURITY INVOKER: la conexion AppWeb o
-- AppMobile conserva sus privilegios y la auditoria registra la operacion.
-- ============================================================================

USE db_test_p04;

DROP PROCEDURE IF EXISTS sp_p04_reservar_carrito;
DROP PROCEDURE IF EXISTS sp_p04_descontar_inventario_orden;
DROP PROCEDURE IF EXISTS sp_p04_liberar_reserva;
DROP PROCEDURE IF EXISTS sp_p04_activar_buyer;

DELIMITER ;;

-- ----------------------------------------------------------------------------
-- Reserva todas las lineas del carrito. Si una sola linea no tiene existencia
-- suficiente, revierte la transaccion completa y lanza un error de negocio.
-- ----------------------------------------------------------------------------
CREATE PROCEDURE sp_p04_reservar_carrito(
  IN p_cart_ID  INT,
  IN p_expected INT
)
BEGIN
  DECLARE v_count INT DEFAULT 0;

  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    ROLLBACK;
    RESIGNAL;
  END;

  UPDATE tb_inventory i
    JOIN tbd_carts_products cp
      ON cp.product_ID = i.product_ID
     AND cp.cart_ID = p_cart_ID
     AND cp.status = b'1'
  SET i.reserved_stock = i.reserved_stock + cp.quantity
  WHERE i.stock - i.reserved_stock >= cp.quantity;

  SET v_count = ROW_COUNT();

  IF v_count <> p_expected THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'P04: inventario insuficiente para completar el carrito';
  END IF;
END;;

-- ----------------------------------------------------------------------------
-- Descuenta las existencias de las lineas que quedaron en la orden y libera
-- la reserva correspondiente. Se usa al confirmar la entrega.
-- ----------------------------------------------------------------------------
CREATE PROCEDURE sp_p04_descontar_inventario_orden(
  IN p_order_ID INT
)
BEGIN
  DECLARE v_count INT DEFAULT 0;
  DECLARE v_expected INT DEFAULT 0;

  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    ROLLBACK;
    RESIGNAL;
  END;

  SELECT COUNT(*) INTO v_expected
  FROM tbd_orders_products
  WHERE order_ID = p_order_ID;

  UPDATE tb_inventory i
    JOIN tbd_orders_products oi
      ON oi.product_ID = i.product_ID
     AND oi.order_ID = p_order_ID
  SET i.stock = i.stock - oi.quantity,
      i.reserved_stock = i.reserved_stock - oi.quantity
  WHERE i.stock >= oi.quantity
    AND i.reserved_stock >= oi.quantity;

  SET v_count = ROW_COUNT();

  IF v_count <> v_expected THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'P04: no se pudo descontar el inventario de la orden';
  END IF;

  UPDATE tb_products p
    JOIN tbd_orders_products oi
      ON oi.product_ID = p.ID
     AND oi.order_ID = p_order_ID
  SET p.stock = p.stock - oi.quantity
  WHERE p.stock >= oi.quantity;
END;;

-- ----------------------------------------------------------------------------
-- Libera la reserva de un producto cancelado antes del envio.
-- ----------------------------------------------------------------------------
CREATE PROCEDURE sp_p04_liberar_reserva(
  IN p_product_ID INT,
  IN p_quantity   INT
)
BEGIN
  DECLARE v_count INT DEFAULT 0;

  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    ROLLBACK;
    RESIGNAL;
  END;

  UPDATE tb_inventory
  SET reserved_stock = reserved_stock - p_quantity
  WHERE product_ID = p_product_ID
    AND reserved_stock >= p_quantity;

  SET v_count = ROW_COUNT();

  IF v_count <> 1 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'P04: no se pudo liberar la reserva del producto';
  END IF;
END;;

-- ----------------------------------------------------------------------------
-- Activa el rol de negocio buyer. El rol user_not_registered se desactiva y
-- buyer queda como rol predeterminado. Es idempotente.
-- ----------------------------------------------------------------------------
CREATE PROCEDURE sp_p04_activar_buyer(
  IN p_user_ID INT
)
BEGIN
  DECLARE v_role_ID TINYINT DEFAULT NULL;

  SELECT ID INTO v_role_ID
  FROM tb_roles
  WHERE name = 'buyer'
  LIMIT 1;

  IF v_role_ID IS NULL THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'P04: no existe el rol buyer';
  END IF;

  UPDATE tbd_users_roles ur
    JOIN tb_roles r ON r.ID = ur.role_ID
  SET ur.is_default = b'0'
  WHERE ur.user_ID = p_user_ID;

  UPDATE tbd_users_roles ur
    JOIN tb_roles r ON r.ID = ur.role_ID
  SET ur.status = b'0', ur.is_default = b'0'
  WHERE ur.user_ID = p_user_ID
    AND r.name = 'user_not_registered';

  INSERT INTO tbd_users_roles (user_ID, role_ID, is_default, status, assigned_at)
  VALUES (p_user_ID, v_role_ID, b'1', b'1', NOW())
  ON DUPLICATE KEY UPDATE
    is_default = b'1',
    status = b'1',
    assigned_at = NOW();
END;;

DELIMITER ;

SELECT 'PROCEDIMIENTOS_P04_OK' AS resultado;
