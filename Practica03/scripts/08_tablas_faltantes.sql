-- ============================================================
-- PRACTICA 03 - 08 TABLAS FALTANTES (carrito, proveedores, wishlist)
-- Alumno: Rene David Cabrera | Matricula: 240107
-- Base: db_test | Local: puerto 40107
-- ============================================================
-- Agrega las 3 tablas que completan el modelo de e-commerce
-- (el modelo del docente tiene 8 tablas; db_test tenia 6):
--   tb_carts                      -> carrito de compra del usuario
--   tbd_products_users_providers  -> que proveedor vende cada producto
--   tbd_users_wishlist_products   -> lista de deseos del usuario
--
-- IMPORTANTE: las columnas user_ID y product_ID se declaran como
-- INT (NO int unsigned) porque tb_users.ID y tb_products.ID son INT.
-- Con int unsigned MySQL devuelve el Error 3780 al crear la llave
-- foranea ("Referencing column and referenced column are incompatible").
-- ============================================================

USE db_test;
SET FOREIGN_KEY_CHECKS = 0;

-- ------------------------------------------------------------
-- 1. tb_carts - carrito de compra (1 carrito activo por usuario)
-- ------------------------------------------------------------
DROP TABLE IF EXISTS tb_carts;
CREATE TABLE tb_carts (
  ID            INT NOT NULL AUTO_INCREMENT,
  user_ID       INT NOT NULL,
  status        BIT(1) DEFAULT b'1',
  creation_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  last_update   DATETIME DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (ID),
  UNIQUE KEY uk_cart_user (user_ID),
  CONSTRAINT tb_carts_ibfk_1 FOREIGN KEY (user_ID) REFERENCES tb_users (ID)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- ------------------------------------------------------------
-- 2. tbd_products_users_providers - quien ofrece cada producto
--    Relacion N:M entre usuarios (proveedores) y productos.
--    Clave primaria compuesta: (user_ID, product_ID).
-- ------------------------------------------------------------
DROP TABLE IF EXISTS tbd_products_users_providers;
CREATE TABLE tbd_products_users_providers (
  user_ID         INT NOT NULL,
  product_ID      INT NOT NULL,
  type_ownership  ENUM('Owner','Reseller','Distributor') DEFAULT NULL,
  status          BIT(1) NOT NULL DEFAULT b'1',
  avalaible_date  DATETIME NOT NULL,
  creation_date   DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  last_update     DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (user_ID, product_ID),
  KEY fk_products2 (product_ID),
  CONSTRAINT fk_products2 FOREIGN KEY (product_ID) REFERENCES tb_products (ID),
  CONSTRAINT fk_user1     FOREIGN KEY (user_ID)    REFERENCES tb_users (ID)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- ------------------------------------------------------------
-- 3. tbd_users_wishlist_products - lista de deseos
--    Relacion N:M entre usuarios y productos guardados.
-- ------------------------------------------------------------
DROP TABLE IF EXISTS tbd_users_wishlist_products;
CREATE TABLE tbd_users_wishlist_products (
  user_ID       INT NOT NULL,
  product_ID    INT NOT NULL,
  status        BIT(1) NOT NULL DEFAULT b'1',
  creation_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  last_update   DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (user_ID, product_ID),
  KEY fk_products3 (product_ID),
  CONSTRAINT fk_products3 FOREIGN KEY (product_ID) REFERENCES tb_products (ID),
  CONSTRAINT fk_user2     FOREIGN KEY (user_ID)    REFERENCES tb_users (ID)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

SET FOREIGN_KEY_CHECKS = 1;

-- ------------------------------------------------------------
-- 4. Bitacoras (triggers) para que tb_logs siga siendo la auditoria
--    del sistema, igual que en las otras tablas de la practica.
-- ------------------------------------------------------------
DROP TRIGGER IF EXISTS trg_carts_after_insert;
DROP TRIGGER IF EXISTS trg_carts_after_update;
DROP TRIGGER IF EXISTS trg_carts_after_delete;
DROP TRIGGER IF EXISTS trg_pup_after_insert;
DROP TRIGGER IF EXISTS trg_pup_after_update;
DROP TRIGGER IF EXISTS trg_pup_after_delete;
DROP TRIGGER IF EXISTS trg_wishlist_after_insert;
DROP TRIGGER IF EXISTS trg_wishlist_after_update;
DROP TRIGGER IF EXISTS trg_wishlist_after_delete;

DELIMITER //
CREATE TRIGGER trg_carts_after_insert AFTER INSERT ON tb_carts FOR EACH ROW
BEGIN
  INSERT INTO tb_logs (table_name, table_operation, db_user, entity_id,
                       operation_description, operation_date, operation_status)
  VALUES ('tb_carts','Create',CURRENT_USER(),NEW.ID,
          CONCAT('Carrito creado. ID=',NEW.ID,', user_ID=',NEW.user_ID),NOW(),b'1');
END //
CREATE TRIGGER trg_carts_after_update AFTER UPDATE ON tb_carts FOR EACH ROW
BEGIN
  INSERT INTO tb_logs (table_name, table_operation, db_user, entity_id,
                       operation_description, operation_date, operation_status)
  VALUES ('tb_carts','Update',CURRENT_USER(),NEW.ID,
          CONCAT('Carrito actualizado. ID=',NEW.ID,', status=',IF(NEW.status=b'1','activo','inactivo')),NOW(),b'1');
END //
CREATE TRIGGER trg_carts_after_delete AFTER DELETE ON tb_carts FOR EACH ROW
BEGIN
  INSERT INTO tb_logs (table_name, table_operation, db_user, entity_id,
                       operation_description, operation_date, operation_status)
  VALUES ('tb_carts','Delete',CURRENT_USER(),OLD.ID,
          CONCAT('Carrito eliminado. ID=',OLD.ID),NOW(),b'1');
END //

CREATE TRIGGER trg_pup_after_insert AFTER INSERT ON tbd_products_users_providers FOR EACH ROW
BEGIN
  INSERT INTO tb_logs (table_name, table_operation, db_user, entity_id,
                       operation_description, operation_date, operation_status)
  VALUES ('tbd_products_users_providers','Create',CURRENT_USER(),NEW.product_ID,
          CONCAT('Relacion producto-proveedor creada. user_ID=',NEW.user_ID,
                 ', product_ID=',NEW.product_ID,', tipo=',IFNULL(NEW.type_ownership,'(sin tipo)')),NOW(),b'1');
END //
CREATE TRIGGER trg_pup_after_update AFTER UPDATE ON tbd_products_users_providers FOR EACH ROW
BEGIN
  INSERT INTO tb_logs (table_name, table_operation, db_user, entity_id,
                       operation_description, operation_date, operation_status)
  VALUES ('tbd_products_users_providers','Update',CURRENT_USER(),NEW.product_ID,
          CONCAT('Relacion producto-proveedor actualizada. user_ID=',NEW.user_ID,
                 ', product_ID=',NEW.product_ID),NOW(),b'1');
END //
CREATE TRIGGER trg_pup_after_delete AFTER DELETE ON tbd_products_users_providers FOR EACH ROW
BEGIN
  INSERT INTO tb_logs (table_name, table_operation, db_user, entity_id,
                       operation_description, operation_date, operation_status)
  VALUES ('tbd_products_users_providers','Delete',CURRENT_USER(),OLD.product_ID,
          CONCAT('Relacion producto-proveedor eliminada. user_ID=',OLD.user_ID,
                 ', product_ID=',OLD.product_ID),NOW(),b'1');
END //

CREATE TRIGGER trg_wishlist_after_insert AFTER INSERT ON tbd_users_wishlist_products FOR EACH ROW
BEGIN
  INSERT INTO tb_logs (table_name, table_operation, db_user, entity_id,
                       operation_description, operation_date, operation_status)
  VALUES ('tbd_users_wishlist_products','Create',CURRENT_USER(),NEW.product_ID,
          CONCAT('Producto agregado a lista de deseos. user_ID=',NEW.user_ID,
                 ', product_ID=',NEW.product_ID),NOW(),b'1');
END //
CREATE TRIGGER trg_wishlist_after_update AFTER UPDATE ON tbd_users_wishlist_products FOR EACH ROW
BEGIN
  INSERT INTO tb_logs (table_name, table_operation, db_user, entity_id,
                       operation_description, operation_date, operation_status)
  VALUES ('tbd_users_wishlist_products','Update',CURRENT_USER(),NEW.product_ID,
          CONCAT('Lista de deseos actualizada. user_ID=',NEW.user_ID,
                 ', product_ID=',NEW.product_ID),NOW(),b'1');
END //
CREATE TRIGGER trg_wishlist_after_delete AFTER DELETE ON tbd_users_wishlist_products FOR EACH ROW
BEGIN
  INSERT INTO tb_logs (table_name, table_operation, db_user, entity_id,
                       operation_description, operation_date, operation_status)
  VALUES ('tbd_users_wishlist_products','Delete',CURRENT_USER(),OLD.product_ID,
          CONCAT('Producto quitado de lista de deseos. user_ID=',OLD.user_ID,
                 ', product_ID=',OLD.product_ID),NOW(),b'1');
END //
DELIMITER ;

-- ------------------------------------------------------------
-- 5. Datos de prueba (generados aqui, no copiados de otro lado)
--    Se toman usuarios y productos que YA existen en db_test.
-- ------------------------------------------------------------
-- Un carrito por cada usuario existente
INSERT IGNORE INTO tb_carts (user_ID, status)
SELECT u.ID, b'1' FROM tb_users u
WHERE NOT EXISTS (SELECT 1 FROM tb_carts c WHERE c.user_ID = u.ID);

-- Cada usuario ofrece 5 productos como proveedor
INSERT IGNORE INTO tbd_products_users_providers
  (user_ID, product_ID, type_ownership, status, avalaible_date)
SELECT u.ID, p.ID,
       ELT(1 + (p.ID % 3), 'Owner', 'Reseller', 'Distributor'),
       b'1', NOW()
FROM tb_users u
JOIN tb_products p ON p.ID BETWEEN 1 AND 5;

-- Cada usuario guarda 3 productos en su lista de deseos
INSERT IGNORE INTO tbd_users_wishlist_products (user_ID, product_ID, status)
SELECT u.ID, p.ID, b'1'
FROM tb_users u
JOIN tb_products p ON p.ID BETWEEN 10 AND 12;

-- ------------------------------------------------------------
-- 6. Refrescar los conteos del diccionario de datos
-- ------------------------------------------------------------
CALL sp_dd_actualizar_conteos();

SELECT 'TABLAS_FALTANTES_CREADAS' AS resultado;
SELECT TABLE_NAME, TABLE_ROWS FROM information_schema.TABLES
 WHERE TABLE_SCHEMA='db_test'
   AND TABLE_NAME IN ('tb_carts','tbd_products_users_providers','tbd_users_wishlist_products');
