-- ============================================================================
-- PRACTICA 03 - PROCEDIMIENTOS ALMACENADOS
-- Alumno: Rene David Cabrera Gonzalez | Matricula: 240107
-- Base: db_test | MySQL 8.0.36
-- ============================================================================
-- Rutinas incluidas:
--   sp_simular_usuarios              -> procedimiento GENERAL de simulacion
--   sp_generar_direcciones           -> direcciones para usuarios simulados
--   sp_generar_productos             -> carga masiva por vendedor remoto
--   sp_generar_operaciones_comerciales -> carritos, ordenes, pagos y envios
--   sp_insert_product                -> alta individual validada
--   sp_actualizar_stock              -> ajuste de existencias
--   sp_soft_delete_user              -> baja logica de una cuenta
-- ============================================================================

USE db_test;

DROP PROCEDURE IF EXISTS sp_simular_usuarios;
DROP PROCEDURE IF EXISTS sp_generar_direcciones;
DROP PROCEDURE IF EXISTS sp_generar_productos;
DROP PROCEDURE IF EXISTS sp_generar_operaciones_comerciales;
DROP PROCEDURE IF EXISTS sp_insert_product;
DROP PROCEDURE IF EXISTS sp_actualizar_stock;
DROP PROCEDURE IF EXISTS sp_soft_delete_user;

DELIMITER ;;

-- ============================================================================
-- 1. PROCEDIMIENTO GENERAL DE SIMULACION MASIVA DE USUARIOS
-- ----------------------------------------------------------------------------
-- Parametros:
--   p_cantidad     OBLIGATORIO. Numero de usuarios a generar (> 0).
--   p_genero       OPCIONAL. 'M', 'F', 'Otro' o NULL/'Todos' = comodin.
--   p_pais         OPCIONAL. Nombre exacto del pais o NULL/'Todos' = comodin.
--   p_edad_min     OPCIONAL. Edad minima; NULL = 18.
--   p_edad_max     OPCIONAL. Edad maxima; NULL = 65.
--   p_prob_activo  OPCIONAL. Porcentaje de cuentas activas (b'1'); NULL = 90.
--   p_lote         OPCIONAL. Tamano de lote para COMMIT; NULL = 500.
--
-- El procedimiento genera SIEMPRE un registro en tb_users y su pareja
-- correspondiente en tb_people, respetando las restricciones del modelo.
-- ============================================================================
CREATE PROCEDURE sp_simular_usuarios(
  IN p_cantidad    INT,
  IN p_genero      VARCHAR(10),
  IN p_pais        VARCHAR(80),
  IN p_edad_min    INT,
  IN p_edad_max    INT,
  IN p_prob_activo DECIMAL(5,2),
  IN p_lote        INT
)
BEGIN
  DECLARE v_i          INT DEFAULT 0;
  DECLARE v_seq        INT DEFAULT 0;
  DECLARE v_genero     VARCHAR(10);
  DECLARE v_pais_id    INT;
  DECLARE v_pais_nom   VARCHAR(80);
  DECLARE v_nombre     VARCHAR(60);
  DECLARE v_apellido   VARCHAR(60);
  DECLARE v_fecha_nac  DATE;
  DECLARE v_status     BIT(1);
  DECLARE v_lote       INT;

  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    ROLLBACK;
    RESIGNAL;
  END;

  IF p_cantidad IS NULL OR p_cantidad < 1 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'sp_simular_usuarios: p_cantidad debe ser mayor que cero';
  END IF;

  IF p_edad_min IS NULL OR p_edad_min < 18 THEN SET p_edad_min = 18; END IF;
  IF p_edad_max IS NULL OR p_edad_max < p_edad_min THEN SET p_edad_max = 65; END IF;
  IF p_prob_activo IS NULL THEN SET p_prob_activo = 90; END IF;
  IF p_prob_activo < 0 THEN SET p_prob_activo = 0; END IF;
  IF p_prob_activo > 100 THEN SET p_prob_activo = 100; END IF;

  SET v_lote = IFNULL(p_lote, 500);
  IF v_lote < 1 THEN SET v_lote = 500; END IF;

  SELECT IFNULL(MAX(ID), 0) INTO v_seq FROM tb_users;

  START TRANSACTION;

  WHILE v_i < p_cantidad DO

    SET v_seq = v_seq + 1;

    -- 1. Genero: valor fijo o comodin aleatorio
    SET v_genero = CASE
      WHEN p_genero IS NULL OR p_genero IN ('', 'Todos', '*') THEN fn_genero_aleatorio()
      WHEN p_genero IN ('M', 'F', 'Otro') THEN p_genero
      ELSE fn_genero_aleatorio()
    END;

    -- 2. Pais: valor fijo o comodin aleatorio
    IF p_pais IS NULL OR p_pais IN ('', 'Todos', '*') THEN
      SET v_pais_id = fn_pais_aleatorio();
    ELSE
      SET v_pais_id = NULL;
      SELECT ID INTO v_pais_id FROM tb_countries WHERE name = p_pais LIMIT 1;
      IF v_pais_id IS NULL THEN
        SET v_pais_id = fn_pais_aleatorio();
      END IF;
    END IF;

    SELECT name INTO v_pais_nom FROM tb_countries WHERE ID = v_pais_id;

    -- 3. Datos personales sinteticos pero coherentes
    SET v_nombre    = fn_nombre_aleatorio(v_genero, v_pais_nom);
    SET v_apellido  = fn_apellido_aleatorio();
    SET v_fecha_nac = fn_fecha_nacimiento(p_edad_min, p_edad_max);
    SET v_status    = IF(fn_probabilidad(p_prob_activo) = 1, b'1', b'0');

    INSERT INTO tb_users
      (ID, email, nick, password, status, creation_date, last_login)
    VALUES
      (v_seq,
       CONCAT('sim', LPAD(v_seq, 6, '0'), '@correo.itc.mx'),
       CONCAT('sim', LPAD(v_seq, 6, '0')),
       SHA2(CONCAT('sim', LPAD(v_seq, 6, '0'), ':', '240107'), 256),
       v_status,
       DATE_SUB(NOW(), INTERVAL fn_aleatorio_entre(1, 365) DAY),
       IF(fn_probabilidad(60) = 1,
          DATE_SUB(NOW(), INTERVAL fn_aleatorio_entre(0, 45) DAY),
          NULL));

    INSERT INTO tb_people
      (user_ID, first_name, last_name, birth_date, gender, country_ID,
       phone, document_number, creation_date)
    VALUES
      (v_seq, v_nombre, v_apellido, v_fecha_nac, v_genero, v_pais_id,
       fn_telefono_aleatorio(), fn_documento_aleatorio(), NOW());

    SET v_i = v_i + 1;

    IF v_i % v_lote = 0 THEN
      COMMIT;
      START TRANSACTION;
    END IF;

  END WHILE;

  COMMIT;

  SELECT p_cantidad AS usuarios_generados,
         (SELECT COUNT(*) FROM tb_users WHERE nick LIKE 'sim%') AS usuarios_simulados_totales,
         (SELECT COUNT(*) FROM tb_people) AS personas_totales,
         (SELECT COUNT(*) FROM tb_users WHERE nick LIKE 'sim%' AND status = b'1') AS activos,
         (SELECT COUNT(*) FROM tb_users WHERE nick LIKE 'sim%' AND status = b'0') AS inactivos;

END;;

-- ============================================================================
-- 2. DIRECCIONES PARA LOS USUARIOS SIMULADOS
-- ============================================================================
CREATE PROCEDURE sp_generar_direcciones(IN p_cantidad INT)
BEGIN
  DECLARE v_i        INT DEFAULT 0;
  DECLARE v_offset   INT;
  DECLARE v_total    INT;
  DECLARE v_user_id  INT;
  DECLARE v_pais_id  INT;

  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    ROLLBACK;
    RESIGNAL;
  END;

  IF p_cantidad IS NULL OR p_cantidad < 1 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'sp_generar_direcciones: p_cantidad debe ser mayor que cero';
  END IF;

  SELECT COUNT(*) INTO v_total FROM tb_people;

  START TRANSACTION;

  WHILE v_i < p_cantidad DO
    SET v_offset = (v_i * 7) % v_total;

    SELECT p.user_ID, p.country_ID
      INTO v_user_id, v_pais_id
    FROM tb_people p
    ORDER BY p.user_ID
    LIMIT v_offset, 1;

    IF NOT EXISTS (SELECT 1 FROM tb_addresses
                    WHERE user_ID = v_user_id AND address_type = 'Envio') THEN
      INSERT INTO tb_addresses
        (user_ID, country_ID, address_type, street, city, state,
         postal_code, is_default, status)
      VALUES
        (v_user_id, v_pais_id, 'Envio',
         CONCAT('Calle ', fn_aleatorio_entre(1, 250), ' #',
                fn_aleatorio_entre(1, 999), ', Col. ',
                ELT(fn_aleatorio_entre(1, 6), 'Centro', 'Las Flores',
                    'Revolucion', 'Juarez', 'Independencia', 'Vista Hermosa')),
         fn_ciudad_aleatoria(v_pais_id),
         fn_estado_geografico(v_pais_id),
         LPAD(fn_aleatorio_entre(1000, 99999), 5, '0'),
         b'1', b'1');
    END IF;

    -- Una parte de los usuarios tambien registra direccion de facturacion
    IF v_i % 4 = 0 AND NOT EXISTS (SELECT 1 FROM tb_addresses
                    WHERE user_ID = v_user_id AND address_type = 'Facturacion') THEN
      INSERT INTO tb_addresses
        (user_ID, country_ID, address_type, street, city, state,
         postal_code, is_default, status)
      VALUES
        (v_user_id, v_pais_id, 'Facturacion',
         CONCAT('Av. ', fn_aleatorio_entre(1, 500), ' #',
                fn_aleatorio_entre(1, 999)),
         fn_ciudad_aleatoria(v_pais_id),
         fn_estado_geografico(v_pais_id),
         LPAD(fn_aleatorio_entre(1000, 99999), 5, '0'),
         b'0', b'1');
    END IF;

    SET v_i = v_i + 1;

    IF v_i % 500 = 0 THEN
      COMMIT;
      START TRANSACTION;
    END IF;

  END WHILE;

  COMMIT;

  SELECT p_cantidad AS direcciones_solicitadas,
         (SELECT COUNT(*) FROM tb_addresses) AS direcciones_totales;

END;;

-- ============================================================================
-- 3. GENERACION MASIVA DE PRODUCTOS PARA UN VENDEDOR REMOTO
-- ----------------------------------------------------------------------------
-- Se ejecuta con la cuenta seller1 o seller2. El vendedor queda registrado
-- en tbd_products_users_providers y en tb_logs (USER() de la conexion).
-- ============================================================================
CREATE PROCEDURE sp_generar_productos(
  IN p_seller_nick VARCHAR(50),
  IN p_cantidad    INT,
  IN p_prefijo     VARCHAR(10),
  IN p_lote        INT
)
BEGIN
  DECLARE v_i          INT DEFAULT 0;
  DECLARE v_seq        INT DEFAULT 0;
  DECLARE v_seller_id  INT;
  DECLARE v_total_cat  INT;
  DECLARE v_total_sup  INT;
  DECLARE v_total_wh   INT;
  DECLARE v_cat_idx    INT;
  DECLARE v_cat_id     INT UNSIGNED;
  DECLARE v_cat_name   VARCHAR(120);
  DECLARE v_leaf_id    INT UNSIGNED;
  DECLARE v_sup_idx    INT;
  DECLARE v_sup_id     INT;
  DECLARE v_sup_name   VARCHAR(120);
  DECLARE v_wh_idx     INT;
  DECLARE v_wh_id      INT;
  DECLARE v_price      DECIMAL(10,2);
  DECLARE v_stock      INT;
  DECLARE v_status     BIT(1);
  DECLARE v_sku        VARCHAR(30);
  DECLARE v_name       VARCHAR(150);
  DECLARE v_lote       INT;

  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    ROLLBACK;
    RESIGNAL;
  END;

  IF p_cantidad IS NULL OR p_cantidad < 1 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'sp_generar_productos: p_cantidad debe ser mayor que cero';
  END IF;

  SELECT ID INTO v_seller_id FROM tb_users WHERE nick = p_seller_nick LIMIT 1;
  IF v_seller_id IS NULL THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'sp_generar_productos: el vendedor no existe en tb_users';
  END IF;

  SELECT COUNT(*) INTO v_total_cat FROM tbc_categories WHERE status = b'1';
  SELECT COUNT(*) INTO v_total_sup FROM tb_suppliers WHERE status = b'1';
  SELECT COUNT(*) INTO v_total_wh  FROM tb_warehouses WHERE status = b'1';

  IF v_total_cat = 0 OR v_total_sup = 0 OR v_total_wh = 0 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'sp_generar_productos: faltan categorias, proveedores o almacenes';
  END IF;

  SET v_lote = IFNULL(p_lote, 500);
  IF v_lote < 1 THEN SET v_lote = 500; END IF;

  SELECT IFNULL(MAX(ID), 0) INTO v_seq FROM tb_products;

  START TRANSACTION;

  WHILE v_i < p_cantidad DO

    SET v_seq = v_seq + 1;

    -- Categoria principal: reparto round-robin para cubrir las 100 categorias
    SET v_cat_idx = (v_seq - 1) % v_total_cat;
    SELECT ID, name INTO v_cat_id, v_cat_name
      FROM tbc_categories WHERE status = b'1'
      ORDER BY ID LIMIT v_cat_idx, 1;

    -- Subcategoria hoja: si la categoria ya es hoja se usa la misma
    SET v_leaf_id = NULL;
    SELECT ID INTO v_leaf_id
      FROM tbc_categories
      WHERE sup_id_category = v_cat_id AND status = b'1'
      ORDER BY ID LIMIT 1;
    IF v_leaf_id IS NULL THEN SET v_leaf_id = v_cat_id; END IF;

    SET v_sup_idx = (v_seq - 1) % v_total_sup;
    SELECT ID, name INTO v_sup_id, v_sup_name
      FROM tb_suppliers WHERE status = b'1'
      ORDER BY ID LIMIT v_sup_idx, 1;

    SET v_wh_idx = (v_seq - 1) % v_total_wh;
    SELECT ID INTO v_wh_id
      FROM tb_warehouses WHERE status = b'1'
      ORDER BY ID LIMIT v_wh_idx, 1;

    SET v_price  = fn_precio_aleatorio();
    SET v_stock  = fn_aleatorio_entre(0, 600);
    SET v_status = IF(v_seq % 13 = 0, b'0', b'1');
    SET v_sku    = fn_sku(p_prefijo, v_seq);
    SET v_name   = fn_nombre_producto(v_cat_name, v_seq);

    INSERT INTO tb_products
      (ID, sku, name, description, price, stock, status, supplier_ID, creation_date)
    VALUES
      (v_seq, v_sku, v_name,
       CONCAT('Producto de ', v_cat_name, ' suministrado por ', v_sup_name,
              '. Disponible para envio inmediato.'),
       v_price, v_stock, v_status, v_sup_id,
       DATE_SUB(NOW(), INTERVAL fn_aleatorio_entre(1, 180) DAY));

    INSERT INTO tbd_products_categories (product_ID, category_ID, status)
    VALUES (v_seq, v_cat_id, b'1');

    IF v_leaf_id <> v_cat_id THEN
      INSERT IGNORE INTO tbd_products_categories (product_ID, category_ID, status)
      VALUES (v_seq, v_leaf_id, b'1');
    END IF;

    INSERT INTO tbd_products_users_providers
      (user_ID, product_ID, type_ownership, status, avalaible_date)
    VALUES (v_seller_id, v_seq, 'Owner', b'1', NOW());

    INSERT INTO tb_inventory
      (product_ID, warehouse_ID, stock, reserved_stock, reorder_level, last_restock)
    VALUES (v_seq, v_wh_id, v_stock,
            IF(fn_probabilidad(15) = 1, fn_aleatorio_entre(0, 20), 0),
            fn_aleatorio_entre(5, 25),
            DATE_SUB(NOW(), INTERVAL fn_aleatorio_entre(1, 60) DAY));

    SET v_i = v_i + 1;

    IF v_i % v_lote = 0 THEN
      COMMIT;
      START TRANSACTION;
    END IF;

  END WHILE;

  COMMIT;

  SELECT p_seller_nick AS vendedor,
         p_cantidad AS productos_generados,
         (SELECT COUNT(*) FROM tbd_products_users_providers x
           WHERE x.user_ID = v_seller_id) AS productos_del_vendedor,
         (SELECT COUNT(*) FROM tb_products) AS productos_totales;

END;;

-- ============================================================================
-- 4. OPERACIONES COMERCIALES: CARRITOS, ORDENES, PAGOS, ENVIOS Y RESENAS
-- ============================================================================
CREATE PROCEDURE sp_generar_operaciones_comerciales(IN p_cantidad INT)
BEGIN
  DECLARE v_i             INT DEFAULT 0;
  DECLARE v_total_addr    INT;
  DECLARE v_total_prod    INT;
  DECLARE v_offset        INT;
  DECLARE v_user_id       INT;
  DECLARE v_addr_id       INT;
  DECLARE v_cart_id       INT;
  DECLARE v_order_id      INT;
  DECLARE v_payment_id    INT;
  DECLARE v_product_id    INT;
  DECLARE v_price         DECIMAL(10,2);
  DECLARE v_qty           INT;
  DECLARE v_items         INT;
  DECLARE v_j             INT;
  DECLARE v_subtotal      DECIMAL(12,2);
  DECLARE v_tax           DECIMAL(12,2);
  DECLARE v_discount      DECIMAL(12,2);
  DECLARE v_total         DECIMAL(12,2);
  DECLARE v_order_number  VARCHAR(25);
  DECLARE v_order_status  VARCHAR(20);
  DECLARE v_pay_method    VARCHAR(20);
  DECLARE v_pay_status    VARCHAR(20);
  DECLARE v_reference     VARCHAR(50);
  DECLARE v_coupon_id     INT;
  DECLARE v_carrier_id    INT;
  DECLARE v_tracking      VARCHAR(50);
  DECLARE v_ship_status   VARCHAR(20);
  DECLARE v_rating        TINYINT;
  DECLARE v_date          DATETIME;

  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    ROLLBACK;
    RESIGNAL;
  END;

  IF p_cantidad IS NULL OR p_cantidad < 1 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'sp_generar_operaciones_comerciales: p_cantidad invalida';
  END IF;

  SELECT COUNT(*) INTO v_total_addr
    FROM tb_addresses WHERE address_type = 'Envio' AND status = b'1';
  SELECT COUNT(*) INTO v_total_prod
    FROM tb_products WHERE status = b'1';

  IF v_total_addr = 0 OR v_total_prod = 0 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'sp_generar_operaciones_comerciales: faltan direcciones o productos';
  END IF;

  START TRANSACTION;

  WHILE v_i < p_cantidad DO

    SET v_offset = (v_i * 13) % v_total_addr;
    SELECT a.user_ID, a.ID INTO v_user_id, v_addr_id
      FROM tb_addresses a
      WHERE a.address_type = 'Envio' AND a.status = b'1'
      ORDER BY a.ID LIMIT v_offset, 1;

    -- Carrito activo del comprador
    INSERT INTO tb_carts (user_ID, status)
    VALUES (v_user_id, b'1')
    ON DUPLICATE KEY UPDATE status = b'1', last_update = NOW();

    SELECT ID INTO v_cart_id FROM tb_carts WHERE user_ID = v_user_id LIMIT 1;

    SET v_order_number = CONCAT('ORD-2026-', LPAD(v_i + 1, 6, '0'));
    SET v_date         = DATE_SUB(NOW(), INTERVAL (v_i % 120) DAY);
    SET v_order_status = ELT(1 + (v_i % 5),
                             'Pendiente', 'Pagada', 'Enviada', 'Entregada', 'Cancelada');
    SET v_coupon_id    = IF(v_i % 9 = 0, 1 + (v_i % 8), NULL);

    INSERT INTO tb_orders
      (user_ID, order_number, shipping_address_ID, coupon_ID, status,
       subtotal, tax, shipping_cost, total, creation_date)
    VALUES
      (v_user_id, v_order_number, v_addr_id, v_coupon_id, v_order_status,
       0, 0, 99, 0, v_date);

    SELECT ID INTO v_order_id FROM tb_orders WHERE order_number = v_order_number LIMIT 1;

    SET v_subtotal = 0;
    SET v_items    = 1 + (v_i % 3);
    SET v_j        = 0;

    WHILE v_j < v_items DO
      SET v_offset = (v_i * 37 + v_j * 101) % v_total_prod;
      SELECT ID, price INTO v_product_id, v_price
        FROM tb_products WHERE status = b'1'
        ORDER BY ID LIMIT v_offset, 1;

      SET v_qty = 1 + fn_aleatorio_entre(0, 4);

      INSERT IGNORE INTO tbd_carts_products
        (cart_ID, product_ID, quantity, unit_price, status, added_at)
      VALUES (v_cart_id, v_product_id, v_qty, v_price, b'1', v_date);

      INSERT IGNORE INTO tbd_orders_products
        (order_ID, product_ID, quantity, unit_price, discount, subtotal)
      VALUES (v_order_id, v_product_id, v_qty, v_price, 0,
              ROUND(v_qty * v_price, 2));

      SET v_subtotal = v_subtotal + ROUND(v_qty * v_price, 2);
      SET v_j = v_j + 1;
    END WHILE;

    SET v_discount = 0;
    IF v_coupon_id IS NOT NULL THEN
      SELECT CASE
               WHEN discount_type = 'Porcentaje'
                 THEN ROUND(v_subtotal * discount_value / 100, 2)
               ELSE discount_value
             END
        INTO v_discount
        FROM tb_coupons WHERE ID = v_coupon_id;
      SET v_discount = IFNULL(v_discount, 0);
      UPDATE tb_coupons SET used_count = used_count + 1 WHERE ID = v_coupon_id;
    END IF;

    SET v_tax   = ROUND((v_subtotal - v_discount) * 0.16, 2);
    SET v_total = ROUND(v_subtotal - v_discount + v_tax + 99, 2);

    UPDATE tb_orders
       SET subtotal = v_subtotal, tax = v_tax, total = v_total
     WHERE ID = v_order_id;

    IF v_order_status IN ('Pagada', 'Enviada', 'Entregada') THEN
      SET v_pay_method = ELT(1 + (v_i % 4),
                             'Tarjeta', 'PayPal', 'Transferencia', 'Efectivo');
      SET v_pay_status = IF(v_i % 17 = 0, 'Rechazado', 'Aprobado');
      SET v_reference  = CONCAT('PAY-2026-', LPAD(v_i + 1, 6, '0'));

      INSERT INTO tb_payments
        (order_ID, method, amount, status, reference, paid_at, creation_date)
      VALUES
        (v_order_id, v_pay_method, v_total, v_pay_status, v_reference,
         IF(v_pay_status = 'Aprobado', DATE_ADD(v_date, INTERVAL 1 DAY), NULL),
         v_date);

      SELECT ID INTO v_payment_id FROM tb_payments WHERE reference = v_reference LIMIT 1;

      INSERT INTO tb_transactions
        (payment_ID, transaction_code, gateway, amount, status, response_code, created_at)
      VALUES
        (v_payment_id,
         CONCAT('TRX-2026-', LPAD(v_i + 1, 6, '0')),
         ELT(1 + (v_i % 3), 'Stripe', 'PayPal', 'MercadoPago'),
         v_total,
         IF(v_pay_status = 'Aprobado', 'Aprobada', 'Rechazada'),
         IF(v_pay_status = 'Aprobado', '00', '51'),
         DATE_ADD(v_date, INTERVAL 1 DAY));

      -- Si la pasarela rechaza el pago, la orden no puede quedar pagada ni
      -- generar un envio: se regresa a Pendiente para reintento del cliente.
      IF v_pay_status = 'Rechazado' THEN
        UPDATE tb_orders SET status = 'Pendiente' WHERE ID = v_order_id;
        SET v_order_status = 'Pendiente';
      END IF;
    END IF;

    IF v_order_status IN ('Enviada', 'Entregada') THEN
      SET v_carrier_id  = 1 + (v_i % 5);
      SET v_tracking    = CONCAT('TRK', LPAD(v_i + 1, 9, '0'));
      SET v_ship_status = IF(v_order_status = 'Entregada', 'Entregado', 'EnTransito');

      INSERT INTO tb_shipments
        (order_ID, carrier_ID, tracking_number, status, shipped_at,
         delivered_at, address_ID, creation_date)
      VALUES
        (v_order_id, v_carrier_id, v_tracking, v_ship_status,
         DATE_ADD(v_date, INTERVAL 2 DAY),
         IF(v_ship_status = 'Entregado', DATE_ADD(v_date, INTERVAL 6 DAY), NULL),
         v_addr_id, v_date);
    END IF;

    IF v_i % 3 = 0 THEN
      SET v_rating = 1 + (v_i % 5);

      INSERT IGNORE INTO tb_reviews
        (product_ID, user_ID, rating, comment, status, creation_date)
      VALUES
        (v_product_id, v_user_id, v_rating,
         ELT(fn_aleatorio_entre(1, 5),
             'Excelente producto, cumplio todas las expectativas.',
             'Muy buena calidad y llego antes de lo esperado.',
             'Cumple lo que promete la descripcion.',
             'Buena relacion calidad-precio.',
             'El empaque llego en perfecto estado.'),
         b'1', DATE_ADD(v_date, INTERVAL 8 DAY));

      INSERT IGNORE INTO tbd_users_wishlist_products (user_ID, product_ID, status)
      VALUES (v_user_id, v_product_id, b'1');
    END IF;

    SET v_i = v_i + 1;

    IF v_i % 50 = 0 THEN
      COMMIT;
      START TRANSACTION;
    END IF;

  END WHILE;

  COMMIT;

  SELECT p_cantidad AS operaciones_generadas,
         (SELECT COUNT(*) FROM tb_orders) AS ordenes_totales,
         (SELECT COUNT(*) FROM tb_payments) AS pagos_totales,
         (SELECT COUNT(*) FROM tb_shipments) AS envios_totales,
         (SELECT COUNT(*) FROM tb_reviews) AS resenas_totales;

END;;

-- ============================================================================
-- 5. ALTA INDIVIDUAL DE PRODUCTO (validaciones de negocio)
-- ============================================================================
CREATE PROCEDURE sp_insert_product(
  IN p_seller_nick  VARCHAR(50),
  IN p_sku          VARCHAR(30),
  IN p_name         VARCHAR(150),
  IN p_description  VARCHAR(255),
  IN p_price        DECIMAL(10,2),
  IN p_stock        INT,
  IN p_category_ID  INT UNSIGNED,
  IN p_supplier_ID  INT
)
BEGIN
  DECLARE v_seller_id INT;
  DECLARE v_new_product INT;

  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    ROLLBACK;
    RESIGNAL;
  END;

  IF p_sku IS NULL OR p_name IS NULL OR p_price IS NULL OR p_price <= 0 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'sp_insert_product: SKU, nombre y precio valido son obligatorios';
  END IF;

  SELECT ID INTO v_seller_id FROM tb_users WHERE nick = p_seller_nick LIMIT 1;
  IF v_seller_id IS NULL THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'sp_insert_product: el vendedor no existe';
  END IF;

  START TRANSACTION;

  INSERT INTO tb_products
    (sku, name, description, price, stock, status, supplier_ID)
  VALUES
    (p_sku, p_name, p_description, p_price, IFNULL(p_stock, 0), b'1', p_supplier_ID);

  SET v_new_product = (SELECT ID FROM tb_products WHERE sku = p_sku LIMIT 1);

  INSERT INTO tbd_products_categories (product_ID, category_ID, status)
  VALUES (v_new_product, p_category_ID, b'1');

  INSERT INTO tbd_products_users_providers
    (user_ID, product_ID, type_ownership, status, avalaible_date)
  VALUES (v_seller_id, v_new_product, 'Owner', b'1', NOW());

  INSERT INTO tb_inventory
    (product_ID, warehouse_ID, stock, reserved_stock, reorder_level, last_restock)
  VALUES (v_new_product, 1, IFNULL(p_stock, 0), 0, 10, NOW());

  COMMIT;

  SELECT v_new_product AS producto_creado, p_sku AS sku;

END;;

-- ============================================================================
-- 6. ACTUALIZACION DE EXISTENCIAS
-- ============================================================================
CREATE PROCEDURE sp_actualizar_stock(
  IN p_product_ID   INT,
  IN p_warehouse_ID INT,
  IN p_cantidad     INT
)
BEGIN
  IF p_cantidad IS NULL OR p_cantidad < 0 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'sp_actualizar_stock: la cantidad no puede ser negativa';
  END IF;

  UPDATE tb_inventory
     SET stock = p_cantidad, last_restock = NOW()
   WHERE product_ID = p_product_ID AND warehouse_ID = p_warehouse_ID;

  IF ROW_COUNT() = 0 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'sp_actualizar_stock: no existe inventario para ese producto y almacen';
  END IF;

  SELECT p_product_ID AS producto, p_warehouse_ID AS almacen, p_cantidad AS nuevo_stock;
END;;

-- ============================================================================
-- 7. BAJA LOGICA DE USUARIO (apoyo al rol support)
-- ============================================================================
CREATE PROCEDURE sp_soft_delete_user(IN p_user_ID INT)
BEGIN
  UPDATE tb_users
     SET status = b'0', last_update = NOW()
   WHERE ID = p_user_ID;

  IF ROW_COUNT() = 0 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'sp_soft_delete_user: el usuario no existe';
  END IF;

  SELECT p_user_ID AS usuario_desactivado;
END;;

DELIMITER ;

SELECT 'PROCEDIMIENTOS_ALMACENADOS_OK' AS resultado;
SELECT ROUTINE_NAME, ROUTINE_TYPE
FROM information_schema.ROUTINES
WHERE ROUTINE_SCHEMA = 'db_test' AND ROUTINE_TYPE = 'PROCEDURE'
ORDER BY ROUTINE_NAME;
