-- ============================================================================
-- PRACTICA 03 - INTEGRACION DEL ESQUEMA DE E-COMMERCE (25 TABLAS)
-- Alumno: Rene David Cabrera Gonzalez
-- Matricula: 240107
-- Base: db_test | Instancia local: 127.0.0.1:40107
-- Motor: MySQL 8.0.36 / InnoDB / utf8mb4_0900_ai_ci
-- ============================================================================
-- Este script reconstruye la base completa de la practica:
--   * 24 tablas operativas
--   * 1 tabla de auditoria (tb_logs)
--   * llaves primarias, llaves foraneas, indices y restricciones CHECK
--
-- ADVERTENCIA: elimina y vuelve a crear db_test. Los respaldos historicos
-- de la Practica 02 se conservan en Backups/.
-- ============================================================================

DROP DATABASE IF EXISTS db_test;
CREATE DATABASE db_test
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_0900_ai_ci;
USE db_test;

SET FOREIGN_KEY_CHECKS = 0;
SET SQL_MODE = 'STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION';

-- ----------------------------------------------------------------------------
-- 01. tb_countries - catalogo de paises para personas y direcciones
-- ----------------------------------------------------------------------------
CREATE TABLE tb_countries (
  ID          INT NOT NULL AUTO_INCREMENT,
  iso_code    CHAR(3) NOT NULL,
  name        VARCHAR(80) NOT NULL,
  region      VARCHAR(50) NOT NULL,
  status      BIT(1) NOT NULL DEFAULT b'1',
  creation_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (ID),
  UNIQUE KEY uq_countries_iso (iso_code),
  UNIQUE KEY uq_countries_name (name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- ----------------------------------------------------------------------------
-- 02. tb_roles - catalogo de los siete roles del sistema
-- ----------------------------------------------------------------------------
CREATE TABLE tb_roles (
  ID          TINYINT NOT NULL AUTO_INCREMENT,
  name        VARCHAR(30) NOT NULL,
  description VARCHAR(180) NOT NULL,
  status      BIT(1) NOT NULL DEFAULT b'1',
  creation_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (ID),
  UNIQUE KEY uq_roles_name (name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- ----------------------------------------------------------------------------
-- 03. tb_users - cuentas de acceso a la tienda
-- ----------------------------------------------------------------------------
CREATE TABLE tb_users (
  ID            INT NOT NULL AUTO_INCREMENT,
  email         VARCHAR(120) NOT NULL,
  nick          VARCHAR(50) NOT NULL,
  password      VARCHAR(255) NOT NULL,
  status        BIT(1) NOT NULL DEFAULT b'1',
  creation_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  last_update   DATETIME DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP,
  last_login    DATETIME DEFAULT NULL,
  PRIMARY KEY (ID),
  UNIQUE KEY uq_users_email (email),
  UNIQUE KEY uq_users_nick (nick)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- ----------------------------------------------------------------------------
-- 04. tb_people - datos personales (relacion 1:1 con tb_users)
-- ----------------------------------------------------------------------------
CREATE TABLE tb_people (
  ID              INT NOT NULL AUTO_INCREMENT,
  user_ID         INT NOT NULL,
  first_name      VARCHAR(60) NOT NULL,
  last_name       VARCHAR(60) NOT NULL,
  birth_date      DATE NOT NULL,
  gender          ENUM('M','F','Otro') NOT NULL,
  country_ID      INT NOT NULL,
  phone           VARCHAR(25) DEFAULT NULL,
  document_number VARCHAR(30) DEFAULT NULL,
  creation_date   DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  last_update     DATETIME DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (ID),
  UNIQUE KEY uq_people_user (user_ID),
  KEY idx_people_country (country_ID),
  KEY idx_people_gender (gender),
  CONSTRAINT fk_people_user FOREIGN KEY (user_ID) REFERENCES tb_users (ID)
    ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT fk_people_country FOREIGN KEY (country_ID) REFERENCES tb_countries (ID)
    ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- ----------------------------------------------------------------------------
-- 05. tbd_users_roles - asignacion N:M de roles a usuarios
-- ----------------------------------------------------------------------------
CREATE TABLE tbd_users_roles (
  user_ID     INT NOT NULL,
  role_ID     TINYINT NOT NULL,
  is_default  BIT(1) NOT NULL DEFAULT b'0',
  status      BIT(1) NOT NULL DEFAULT b'1',
  assigned_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (user_ID, role_ID),
  KEY idx_user_roles_role (role_ID),
  CONSTRAINT fk_user_roles_user FOREIGN KEY (user_ID) REFERENCES tb_users (ID)
    ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT fk_user_roles_role FOREIGN KEY (role_ID) REFERENCES tb_roles (ID)
    ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- ----------------------------------------------------------------------------
-- 06. tb_addresses - direcciones de envio y facturacion
-- ----------------------------------------------------------------------------
CREATE TABLE tb_addresses (
  ID            INT NOT NULL AUTO_INCREMENT,
  user_ID       INT NOT NULL,
  country_ID    INT NOT NULL,
  address_type  ENUM('Envio','Facturacion') NOT NULL DEFAULT 'Envio',
  street        VARCHAR(150) NOT NULL,
  city          VARCHAR(80) NOT NULL,
  state         VARCHAR(80) NOT NULL,
  postal_code   VARCHAR(15) NOT NULL,
  is_default    BIT(1) NOT NULL DEFAULT b'0',
  status        BIT(1) NOT NULL DEFAULT b'1',
  creation_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  last_update   DATETIME DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (ID),
  KEY idx_addresses_user (user_ID),
  KEY idx_addresses_country (country_ID),
  CONSTRAINT fk_addresses_user FOREIGN KEY (user_ID) REFERENCES tb_users (ID)
    ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT fk_addresses_country FOREIGN KEY (country_ID) REFERENCES tb_countries (ID)
    ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- ----------------------------------------------------------------------------
-- 07. tbc_categories - categorias y subcategorias (jerarquia recursiva)
-- ----------------------------------------------------------------------------
CREATE TABLE tbc_categories (
  ID               INT UNSIGNED NOT NULL AUTO_INCREMENT,
  name             VARCHAR(120) NOT NULL,
  description      TEXT,
  sup_id_category  INT UNSIGNED DEFAULT NULL,
  status           BIT(1) NOT NULL DEFAULT b'1',
  creation_date    DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  last_update      DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (ID),
  UNIQUE KEY uq_categories_name (name),
  KEY idx_categories_parent (sup_id_category),
  CONSTRAINT fk_categories_parent FOREIGN KEY (sup_id_category) REFERENCES tbc_categories (ID)
    ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- ----------------------------------------------------------------------------
-- 08. tb_suppliers - proveedores del catalogo
-- ----------------------------------------------------------------------------
CREATE TABLE tb_suppliers (
  ID            INT NOT NULL AUTO_INCREMENT,
  name          VARCHAR(120) NOT NULL,
  tax_id        VARCHAR(20) NOT NULL,
  email         VARCHAR(120) NOT NULL,
  phone         VARCHAR(25) DEFAULT NULL,
  country_ID    INT NOT NULL,
  status        BIT(1) NOT NULL DEFAULT b'1',
  creation_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (ID),
  UNIQUE KEY uq_suppliers_tax (tax_id),
  UNIQUE KEY uq_suppliers_email (email),
  KEY idx_suppliers_country (country_ID),
  CONSTRAINT fk_suppliers_country FOREIGN KEY (country_ID) REFERENCES tb_countries (ID)
    ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- ----------------------------------------------------------------------------
-- 09. tb_products - catalogo de productos
-- ----------------------------------------------------------------------------
CREATE TABLE tb_products (
  ID            INT NOT NULL AUTO_INCREMENT,
  sku           VARCHAR(30) NOT NULL,
  name          VARCHAR(150) NOT NULL,
  description   VARCHAR(255) DEFAULT NULL,
  price         DECIMAL(10,2) NOT NULL,
  stock         INT NOT NULL DEFAULT 0,
  status        BIT(1) NOT NULL DEFAULT b'1',
  supplier_ID   INT NOT NULL,
  creation_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  last_update   DATETIME DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (ID),
  UNIQUE KEY uq_products_sku (sku),
  KEY idx_products_supplier (supplier_ID),
  KEY idx_products_status (status),
  CONSTRAINT fk_products_supplier FOREIGN KEY (supplier_ID) REFERENCES tb_suppliers (ID)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT ck_products_price CHECK (price >= 0),
  CONSTRAINT ck_products_stock CHECK (stock >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- ----------------------------------------------------------------------------
-- 10. tbd_products_categories - relacion N:M producto <-> categoria
-- ----------------------------------------------------------------------------
CREATE TABLE tbd_products_categories (
  product_ID   INT NOT NULL,
  category_ID  INT UNSIGNED NOT NULL,
  status       BIT(1) NOT NULL DEFAULT b'1',
  assigned_at  DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (product_ID, category_ID),
  KEY idx_prod_cat_category (category_ID),
  CONSTRAINT fk_prod_cat_product FOREIGN KEY (product_ID) REFERENCES tb_products (ID)
    ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT fk_prod_cat_category FOREIGN KEY (category_ID) REFERENCES tbc_categories (ID)
    ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- ----------------------------------------------------------------------------
-- 11. tbd_products_users_providers - producto ofrecido por un vendedor
-- ----------------------------------------------------------------------------
CREATE TABLE tbd_products_users_providers (
  user_ID         INT NOT NULL,
  product_ID      INT NOT NULL,
  type_ownership  ENUM('Owner','Reseller','Distributor') NOT NULL DEFAULT 'Owner',
  status          BIT(1) NOT NULL DEFAULT b'1',
  avalaible_date  DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  creation_date   DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  last_update     DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (user_ID, product_ID),
  KEY idx_pup_product (product_ID),
  CONSTRAINT fk_pup_user FOREIGN KEY (user_ID) REFERENCES tb_users (ID)
    ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT fk_pup_product FOREIGN KEY (product_ID) REFERENCES tb_products (ID)
    ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- ----------------------------------------------------------------------------
-- 12. tb_warehouses - almacenes fisicos
-- ----------------------------------------------------------------------------
CREATE TABLE tb_warehouses (
  ID            INT NOT NULL AUTO_INCREMENT,
  name          VARCHAR(80) NOT NULL,
  location      VARCHAR(150) NOT NULL,
  capacity      INT NOT NULL DEFAULT 0,
  status        BIT(1) NOT NULL DEFAULT b'1',
  creation_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (ID),
  UNIQUE KEY uq_warehouses_name (name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- ----------------------------------------------------------------------------
-- 13. tb_inventory - existencias por producto y almacen
-- ----------------------------------------------------------------------------
CREATE TABLE tb_inventory (
  ID             INT NOT NULL AUTO_INCREMENT,
  product_ID     INT NOT NULL,
  warehouse_ID   INT NOT NULL,
  stock          INT NOT NULL DEFAULT 0,
  reserved_stock INT NOT NULL DEFAULT 0,
  reorder_level  INT NOT NULL DEFAULT 10,
  last_restock   DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (ID),
  UNIQUE KEY uq_inventory_product_wh (product_ID, warehouse_ID),
  KEY idx_inventory_warehouse (warehouse_ID),
  CONSTRAINT fk_inventory_product FOREIGN KEY (product_ID) REFERENCES tb_products (ID)
    ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT fk_inventory_warehouse FOREIGN KEY (warehouse_ID) REFERENCES tb_warehouses (ID)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT ck_inventory_stock CHECK (stock >= 0),
  CONSTRAINT ck_inventory_reserved CHECK (reserved_stock >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- ----------------------------------------------------------------------------
-- 14. tb_carts - carrito de compra por usuario
-- ----------------------------------------------------------------------------
CREATE TABLE tb_carts (
  ID            INT NOT NULL AUTO_INCREMENT,
  user_ID       INT NOT NULL,
  status        BIT(1) NOT NULL DEFAULT b'1',
  creation_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  last_update   DATETIME DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (ID),
  UNIQUE KEY uq_carts_user (user_ID),
  CONSTRAINT fk_carts_user FOREIGN KEY (user_ID) REFERENCES tb_users (ID)
    ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- ----------------------------------------------------------------------------
-- 15. tbd_carts_products - lineas del carrito
-- ----------------------------------------------------------------------------
CREATE TABLE tbd_carts_products (
  cart_ID     INT NOT NULL,
  product_ID  INT NOT NULL,
  quantity    INT NOT NULL DEFAULT 1,
  unit_price  DECIMAL(10,2) NOT NULL,
  status      BIT(1) NOT NULL DEFAULT b'1',
  added_at    DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (cart_ID, product_ID),
  KEY idx_cart_items_product (product_ID),
  CONSTRAINT fk_cart_items_cart FOREIGN KEY (cart_ID) REFERENCES tb_carts (ID)
    ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT fk_cart_items_product FOREIGN KEY (product_ID) REFERENCES tb_products (ID)
    ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT ck_cart_items_qty CHECK (quantity > 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- ----------------------------------------------------------------------------
-- 16. tb_coupons - cupones de descuento
-- ----------------------------------------------------------------------------
CREATE TABLE tb_coupons (
  ID             INT NOT NULL AUTO_INCREMENT,
  code           VARCHAR(25) NOT NULL,
  description    VARCHAR(150) NOT NULL,
  discount_type  ENUM('Porcentaje','Monto') NOT NULL,
  discount_value DECIMAL(10,2) NOT NULL,
  valid_from     DATE NOT NULL,
  valid_to       DATE NOT NULL,
  usage_limit    INT NOT NULL DEFAULT 100,
  used_count     INT NOT NULL DEFAULT 0,
  status         BIT(1) NOT NULL DEFAULT b'1',
  creation_date  DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (ID),
  UNIQUE KEY uq_coupons_code (code),
  CONSTRAINT ck_coupons_value CHECK (discount_value > 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- ----------------------------------------------------------------------------
-- 17. tb_orders - ordenes de compra
-- ----------------------------------------------------------------------------
CREATE TABLE tb_orders (
  ID                   INT NOT NULL AUTO_INCREMENT,
  user_ID              INT NOT NULL,
  order_number         VARCHAR(25) NOT NULL,
  shipping_address_ID  INT DEFAULT NULL,
  coupon_ID            INT DEFAULT NULL,
  status               ENUM('Pendiente','Pagada','Enviada','Entregada','Cancelada') NOT NULL DEFAULT 'Pendiente',
  subtotal             DECIMAL(12,2) NOT NULL DEFAULT 0,
  tax                  DECIMAL(12,2) NOT NULL DEFAULT 0,
  shipping_cost        DECIMAL(10,2) NOT NULL DEFAULT 0,
  total                DECIMAL(12,2) NOT NULL DEFAULT 0,
  creation_date        DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  last_update          DATETIME DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (ID),
  UNIQUE KEY uq_orders_number (order_number),
  KEY idx_orders_user (user_ID),
  KEY idx_orders_status (status),
  KEY idx_orders_coupon (coupon_ID),
  KEY idx_orders_address (shipping_address_ID),
  CONSTRAINT fk_orders_user FOREIGN KEY (user_ID) REFERENCES tb_users (ID)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT fk_orders_address FOREIGN KEY (shipping_address_ID) REFERENCES tb_addresses (ID)
    ON UPDATE CASCADE ON DELETE SET NULL,
  CONSTRAINT fk_orders_coupon FOREIGN KEY (coupon_ID) REFERENCES tb_coupons (ID)
    ON UPDATE CASCADE ON DELETE SET NULL,
  CONSTRAINT ck_orders_total CHECK (total >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- ----------------------------------------------------------------------------
-- 18. tbd_orders_products - detalle de productos por orden
-- ----------------------------------------------------------------------------
CREATE TABLE tbd_orders_products (
  order_ID   INT NOT NULL,
  product_ID INT NOT NULL,
  quantity   INT NOT NULL,
  unit_price DECIMAL(10,2) NOT NULL,
  discount   DECIMAL(10,2) NOT NULL DEFAULT 0,
  subtotal   DECIMAL(12,2) NOT NULL,
  PRIMARY KEY (order_ID, product_ID),
  KEY idx_order_items_product (product_ID),
  CONSTRAINT fk_order_items_order FOREIGN KEY (order_ID) REFERENCES tb_orders (ID)
    ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT fk_order_items_product FOREIGN KEY (product_ID) REFERENCES tb_products (ID)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT ck_order_items_qty CHECK (quantity > 0),
  CONSTRAINT ck_order_items_subtotal CHECK (subtotal >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- ----------------------------------------------------------------------------
-- 19. tb_payments - pagos asociados a una orden
-- ----------------------------------------------------------------------------
CREATE TABLE tb_payments (
  ID            INT NOT NULL AUTO_INCREMENT,
  order_ID      INT NOT NULL,
  method        ENUM('Tarjeta','PayPal','Transferencia','Efectivo') NOT NULL,
  amount        DECIMAL(12,2) NOT NULL,
  status        ENUM('Pendiente','Aprobado','Rechazado','Reembolsado') NOT NULL DEFAULT 'Pendiente',
  reference     VARCHAR(50) NOT NULL,
  paid_at       DATETIME DEFAULT NULL,
  creation_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (ID),
  UNIQUE KEY uq_payments_order (order_ID),
  UNIQUE KEY uq_payments_reference (reference),
  CONSTRAINT fk_payments_order FOREIGN KEY (order_ID) REFERENCES tb_orders (ID)
    ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT ck_payments_amount CHECK (amount >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- ----------------------------------------------------------------------------
-- 20. tb_transactions - transacciones de la pasarela de pago
-- ----------------------------------------------------------------------------
CREATE TABLE tb_transactions (
  ID                INT NOT NULL AUTO_INCREMENT,
  payment_ID        INT NOT NULL,
  transaction_code  VARCHAR(50) NOT NULL,
  gateway           VARCHAR(40) NOT NULL,
  amount            DECIMAL(12,2) NOT NULL,
  status            ENUM('Aprobada','Rechazada','Pendiente') NOT NULL DEFAULT 'Pendiente',
  response_code     VARCHAR(10) NOT NULL,
  created_at        DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (ID),
  UNIQUE KEY uq_transactions_code (transaction_code),
  KEY idx_transactions_payment (payment_ID),
  CONSTRAINT fk_transactions_payment FOREIGN KEY (payment_ID) REFERENCES tb_payments (ID)
    ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT ck_transactions_amount CHECK (amount >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- ----------------------------------------------------------------------------
-- 21. tb_carriers - paqueterias
-- ----------------------------------------------------------------------------
CREATE TABLE tb_carriers (
  ID            INT NOT NULL AUTO_INCREMENT,
  name          VARCHAR(80) NOT NULL,
  tracking_url  VARCHAR(150) NOT NULL,
  phone         VARCHAR(25) DEFAULT NULL,
  status        BIT(1) NOT NULL DEFAULT b'1',
  creation_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (ID),
  UNIQUE KEY uq_carriers_name (name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- ----------------------------------------------------------------------------
-- 22. tb_shipments - envios por orden
-- ----------------------------------------------------------------------------
CREATE TABLE tb_shipments (
  ID               INT NOT NULL AUTO_INCREMENT,
  order_ID         INT NOT NULL,
  carrier_ID       INT NOT NULL,
  tracking_number  VARCHAR(50) NOT NULL,
  status           ENUM('Preparando','EnTransito','Entregado','Devuelto') NOT NULL DEFAULT 'Preparando',
  shipped_at       DATETIME DEFAULT NULL,
  delivered_at     DATETIME DEFAULT NULL,
  address_ID       INT DEFAULT NULL,
  creation_date    DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (ID),
  UNIQUE KEY uq_shipments_order (order_ID),
  UNIQUE KEY uq_shipments_tracking (tracking_number),
  KEY idx_shipments_carrier (carrier_ID),
  KEY idx_shipments_address (address_ID),
  CONSTRAINT fk_shipments_order FOREIGN KEY (order_ID) REFERENCES tb_orders (ID)
    ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT fk_shipments_carrier FOREIGN KEY (carrier_ID) REFERENCES tb_carriers (ID)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT fk_shipments_address FOREIGN KEY (address_ID) REFERENCES tb_addresses (ID)
    ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- ----------------------------------------------------------------------------
-- 23. tb_reviews - resenas de productos
-- ----------------------------------------------------------------------------
CREATE TABLE tb_reviews (
  ID            INT NOT NULL AUTO_INCREMENT,
  product_ID    INT NOT NULL,
  user_ID       INT NOT NULL,
  rating        TINYINT NOT NULL,
  comment       VARCHAR(500) DEFAULT NULL,
  status        BIT(1) NOT NULL DEFAULT b'1',
  creation_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (ID),
  UNIQUE KEY uq_reviews_product_user (product_ID, user_ID),
  KEY idx_reviews_user (user_ID),
  CONSTRAINT fk_reviews_product FOREIGN KEY (product_ID) REFERENCES tb_products (ID)
    ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT fk_reviews_user FOREIGN KEY (user_ID) REFERENCES tb_users (ID)
    ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT ck_reviews_rating CHECK (rating BETWEEN 1 AND 5)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- ----------------------------------------------------------------------------
-- 24. tbd_users_wishlist_products - lista de deseos
-- ----------------------------------------------------------------------------
CREATE TABLE tbd_users_wishlist_products (
  user_ID       INT NOT NULL,
  product_ID    INT NOT NULL,
  status        BIT(1) NOT NULL DEFAULT b'1',
  creation_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  last_update   DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (user_ID, product_ID),
  KEY idx_wishlist_product (product_ID),
  CONSTRAINT fk_wishlist_user FOREIGN KEY (user_ID) REFERENCES tb_users (ID)
    ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT fk_wishlist_product FOREIGN KEY (product_ID) REFERENCES tb_products (ID)
    ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- ----------------------------------------------------------------------------
-- 25. tb_logs - bitacora de auditoria (alimentada por los 72 triggers)
-- ----------------------------------------------------------------------------
CREATE TABLE tb_logs (
  ID                    INT NOT NULL AUTO_INCREMENT,
  table_name            VARCHAR(50) NOT NULL,
  table_operation       VARCHAR(20) NOT NULL,
  db_user               VARCHAR(100) NOT NULL,
  entity_id             INT DEFAULT NULL,
  operation_description TEXT NOT NULL,
  operation_date        DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  operation_status      BIT(1) NOT NULL DEFAULT b'1',
  PRIMARY KEY (ID),
  KEY idx_logs_table_op (table_name, table_operation),
  KEY idx_logs_user (db_user),
  KEY idx_logs_date (operation_date),
  KEY idx_logs_entity (entity_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

SET FOREIGN_KEY_CHECKS = 1;

-- ----------------------------------------------------------------------------
-- Comprobacion rapida de la integracion
-- ----------------------------------------------------------------------------
SELECT COUNT(*) AS total_tablas
FROM information_schema.TABLES
WHERE TABLE_SCHEMA = 'db_test' AND TABLE_TYPE = 'BASE TABLE';

SELECT COUNT(*) AS total_llaves_foraneas
FROM information_schema.KEY_COLUMN_USAGE
WHERE TABLE_SCHEMA = 'db_test' AND REFERENCED_TABLE_NAME IS NOT NULL;
