-- ============================================================================
-- PRACTICA 03 - 25 VISTAS SQL
-- Alumno: Rene David Cabrera Gonzalez | Matricula: 240107
-- Base: db_test | MySQL 8.0.36
-- ============================================================================
-- 24 vistas de trazabilidad (una por tabla operativa) +
-- 1 vista de Productos por Categoria y Subcategoria = 25 vistas.
-- Cada vista de trazabilidad cruza la bitacora tb_logs con el registro
-- actual de la tabla mediante entity_id, para identificar que usuario
-- remoto realizo la operacion y sobre que registro la hizo.
-- ============================================================================

USE db_test;

-- ----------------------------------------------------------------------------
-- vw_trazabilidad_tb_countries
-- ----------------------------------------------------------------------------
DROP VIEW IF EXISTS vw_trazabilidad_tb_countries;
CREATE VIEW vw_trazabilidad_tb_countries AS
SELECT
  l.id AS log_id,
  l.table_name,
  l.table_operation,
  l.db_user,
  l.entity_id,
  l.operation_description,
  l.operation_date,
  IF(l.operation_status = b'1', 'OK', 'ERROR') AS operation_status,
  t.name AS registro_nombre,
  t.iso_code AS registro_iso,
  t.region AS registro_region,
  IF(t.status=b'1','activo','inactivo') AS registro_estado
FROM tb_logs l
LEFT JOIN tb_countries t
  ON t.ID = l.entity_id
WHERE l.table_name = 'tb_countries';

-- ----------------------------------------------------------------------------
-- vw_trazabilidad_tb_roles
-- ----------------------------------------------------------------------------
DROP VIEW IF EXISTS vw_trazabilidad_tb_roles;
CREATE VIEW vw_trazabilidad_tb_roles AS
SELECT
  l.id AS log_id,
  l.table_name,
  l.table_operation,
  l.db_user,
  l.entity_id,
  l.operation_description,
  l.operation_date,
  IF(l.operation_status = b'1', 'OK', 'ERROR') AS operation_status,
  t.name AS registro_nombre,
  t.description AS registro_descripcion,
  IF(t.status=b'1','activo','inactivo') AS registro_estado
FROM tb_logs l
LEFT JOIN tb_roles t
  ON t.ID = l.entity_id
WHERE l.table_name = 'tb_roles';

-- ----------------------------------------------------------------------------
-- vw_trazabilidad_tb_users
-- ----------------------------------------------------------------------------
DROP VIEW IF EXISTS vw_trazabilidad_tb_users;
CREATE VIEW vw_trazabilidad_tb_users AS
SELECT
  l.id AS log_id,
  l.table_name,
  l.table_operation,
  l.db_user,
  l.entity_id,
  l.operation_description,
  l.operation_date,
  IF(l.operation_status = b'1', 'OK', 'ERROR') AS operation_status,
  t.email AS registro_email,
  t.nick AS registro_nick,
  IF(t.status=b'1','activo','inactivo') AS registro_estado,
  t.last_login AS registro_ultimo_acceso
FROM tb_logs l
LEFT JOIN tb_users t
  ON t.ID = l.entity_id
WHERE l.table_name = 'tb_users';

-- ----------------------------------------------------------------------------
-- vw_trazabilidad_tb_people
-- ----------------------------------------------------------------------------
DROP VIEW IF EXISTS vw_trazabilidad_tb_people;
CREATE VIEW vw_trazabilidad_tb_people AS
SELECT
  l.id AS log_id,
  l.table_name,
  l.table_operation,
  l.db_user,
  l.entity_id,
  l.operation_description,
  l.operation_date,
  IF(l.operation_status = b'1', 'OK', 'ERROR') AS operation_status,
  t.user_ID AS registro_usuario,
  CONCAT(t.first_name,' ',t.last_name) AS registro_nombre,
  t.gender AS registro_genero,
  t.birth_date AS registro_fecha_nacimiento,
  t.country_ID AS registro_pais
FROM tb_logs l
LEFT JOIN tb_people t
  ON t.ID = l.entity_id
WHERE l.table_name = 'tb_people';

-- ----------------------------------------------------------------------------
-- vw_trazabilidad_tbd_users_roles
-- ----------------------------------------------------------------------------
DROP VIEW IF EXISTS vw_trazabilidad_tbd_users_roles;
CREATE VIEW vw_trazabilidad_tbd_users_roles AS
SELECT
  l.id AS log_id,
  l.table_name,
  l.table_operation,
  l.db_user,
  l.entity_id,
  l.operation_description,
  l.operation_date,
  IF(l.operation_status = b'1', 'OK', 'ERROR') AS operation_status,
  d.user_ID AS registro_usuario,
  d.roles AS registro_roles,
  d.total_roles AS registro_total_roles,
  IF(d.rol_predeterminado=b'1','si','no') AS registro_rol_predeterminado
FROM tb_logs l
LEFT JOIN (SELECT user_ID, COUNT(*) AS total_roles, GROUP_CONCAT(role_ID ORDER BY role_ID) AS roles, MAX(is_default) AS rol_predeterminado FROM tbd_users_roles GROUP BY user_ID) d
  ON d.user_ID = l.entity_id
WHERE l.table_name = 'tbd_users_roles';

-- ----------------------------------------------------------------------------
-- vw_trazabilidad_tb_addresses
-- ----------------------------------------------------------------------------
DROP VIEW IF EXISTS vw_trazabilidad_tb_addresses;
CREATE VIEW vw_trazabilidad_tb_addresses AS
SELECT
  l.id AS log_id,
  l.table_name,
  l.table_operation,
  l.db_user,
  l.entity_id,
  l.operation_description,
  l.operation_date,
  IF(l.operation_status = b'1', 'OK', 'ERROR') AS operation_status,
  t.user_ID AS registro_usuario,
  t.address_type AS registro_tipo,
  t.city AS registro_ciudad,
  t.state AS registro_estado_geo,
  t.country_ID AS registro_pais
FROM tb_logs l
LEFT JOIN tb_addresses t
  ON t.ID = l.entity_id
WHERE l.table_name = 'tb_addresses';

-- ----------------------------------------------------------------------------
-- vw_trazabilidad_tbc_categories
-- ----------------------------------------------------------------------------
DROP VIEW IF EXISTS vw_trazabilidad_tbc_categories;
CREATE VIEW vw_trazabilidad_tbc_categories AS
SELECT
  l.id AS log_id,
  l.table_name,
  l.table_operation,
  l.db_user,
  l.entity_id,
  l.operation_description,
  l.operation_date,
  IF(l.operation_status = b'1', 'OK', 'ERROR') AS operation_status,
  t.name AS registro_nombre,
  t.sup_id_category AS registro_padre,
  IF(t.status=b'1','activa','inactiva') AS registro_estado,
  fn_categoria_total(t.ID) AS registro_productos
FROM tb_logs l
LEFT JOIN tbc_categories t
  ON t.ID = l.entity_id
WHERE l.table_name = 'tbc_categories';

-- ----------------------------------------------------------------------------
-- vw_trazabilidad_tb_suppliers
-- ----------------------------------------------------------------------------
DROP VIEW IF EXISTS vw_trazabilidad_tb_suppliers;
CREATE VIEW vw_trazabilidad_tb_suppliers AS
SELECT
  l.id AS log_id,
  l.table_name,
  l.table_operation,
  l.db_user,
  l.entity_id,
  l.operation_description,
  l.operation_date,
  IF(l.operation_status = b'1', 'OK', 'ERROR') AS operation_status,
  t.name AS registro_nombre,
  t.tax_id AS registro_rfc,
  t.email AS registro_email,
  IF(t.status=b'1','activo','inactivo') AS registro_estado
FROM tb_logs l
LEFT JOIN tb_suppliers t
  ON t.ID = l.entity_id
WHERE l.table_name = 'tb_suppliers';

-- ----------------------------------------------------------------------------
-- vw_trazabilidad_tb_products
-- ----------------------------------------------------------------------------
DROP VIEW IF EXISTS vw_trazabilidad_tb_products;
CREATE VIEW vw_trazabilidad_tb_products AS
SELECT
  l.id AS log_id,
  l.table_name,
  l.table_operation,
  l.db_user,
  l.entity_id,
  l.operation_description,
  l.operation_date,
  IF(l.operation_status = b'1', 'OK', 'ERROR') AS operation_status,
  t.sku AS registro_sku,
  t.name AS registro_nombre,
  t.price AS registro_precio,
  t.stock AS registro_stock,
  IF(t.status=b'1','disponible','descontinuado') AS registro_estado,
  t.supplier_ID AS registro_proveedor
FROM tb_logs l
LEFT JOIN tb_products t
  ON t.ID = l.entity_id
WHERE l.table_name = 'tb_products';

-- ----------------------------------------------------------------------------
-- vw_trazabilidad_tbd_products_categories
-- ----------------------------------------------------------------------------
DROP VIEW IF EXISTS vw_trazabilidad_tbd_products_categories;
CREATE VIEW vw_trazabilidad_tbd_products_categories AS
SELECT
  l.id AS log_id,
  l.table_name,
  l.table_operation,
  l.db_user,
  l.entity_id,
  l.operation_description,
  l.operation_date,
  IF(l.operation_status = b'1', 'OK', 'ERROR') AS operation_status,
  d.product_ID AS registro_producto,
  d.categorias AS registro_categorias,
  d.total_categorias AS registro_total_categorias
FROM tb_logs l
LEFT JOIN (SELECT product_ID, COUNT(*) AS total_categorias, GROUP_CONCAT(category_ID ORDER BY category_ID) AS categorias FROM tbd_products_categories GROUP BY product_ID) d
  ON d.product_ID = l.entity_id
WHERE l.table_name = 'tbd_products_categories';

-- ----------------------------------------------------------------------------
-- vw_trazabilidad_tbd_products_users_providers
-- ----------------------------------------------------------------------------
DROP VIEW IF EXISTS vw_trazabilidad_tbd_products_users_providers;
CREATE VIEW vw_trazabilidad_tbd_products_users_providers AS
SELECT
  l.id AS log_id,
  l.table_name,
  l.table_operation,
  l.db_user,
  l.entity_id,
  l.operation_description,
  l.operation_date,
  IF(l.operation_status = b'1', 'OK', 'ERROR') AS operation_status,
  d.product_ID AS registro_producto,
  d.vendedores AS registro_vendedores,
  d.total_vendedores AS registro_total_vendedores,
  d.tipos AS registro_tipos
FROM tb_logs l
LEFT JOIN (SELECT product_ID, COUNT(*) AS total_vendedores, GROUP_CONCAT(user_ID ORDER BY user_ID) AS vendedores, GROUP_CONCAT(type_ownership ORDER BY user_ID) AS tipos FROM tbd_products_users_providers GROUP BY product_ID) d
  ON d.product_ID = l.entity_id
WHERE l.table_name = 'tbd_products_users_providers';

-- ----------------------------------------------------------------------------
-- vw_trazabilidad_tb_warehouses
-- ----------------------------------------------------------------------------
DROP VIEW IF EXISTS vw_trazabilidad_tb_warehouses;
CREATE VIEW vw_trazabilidad_tb_warehouses AS
SELECT
  l.id AS log_id,
  l.table_name,
  l.table_operation,
  l.db_user,
  l.entity_id,
  l.operation_description,
  l.operation_date,
  IF(l.operation_status = b'1', 'OK', 'ERROR') AS operation_status,
  t.name AS registro_nombre,
  t.location AS registro_ubicacion,
  t.capacity AS registro_capacidad,
  IF(t.status=b'1','activo','inactivo') AS registro_estado
FROM tb_logs l
LEFT JOIN tb_warehouses t
  ON t.ID = l.entity_id
WHERE l.table_name = 'tb_warehouses';

-- ----------------------------------------------------------------------------
-- vw_trazabilidad_tb_inventory
-- ----------------------------------------------------------------------------
DROP VIEW IF EXISTS vw_trazabilidad_tb_inventory;
CREATE VIEW vw_trazabilidad_tb_inventory AS
SELECT
  l.id AS log_id,
  l.table_name,
  l.table_operation,
  l.db_user,
  l.entity_id,
  l.operation_description,
  l.operation_date,
  IF(l.operation_status = b'1', 'OK', 'ERROR') AS operation_status,
  t.product_ID AS registro_producto,
  t.warehouse_ID AS registro_almacen,
  t.stock AS registro_stock,
  t.reserved_stock AS registro_reservado,
  t.reorder_level AS registro_punto_reorden
FROM tb_logs l
LEFT JOIN tb_inventory t
  ON t.ID = l.entity_id
WHERE l.table_name = 'tb_inventory';

-- ----------------------------------------------------------------------------
-- vw_trazabilidad_tb_carts
-- ----------------------------------------------------------------------------
DROP VIEW IF EXISTS vw_trazabilidad_tb_carts;
CREATE VIEW vw_trazabilidad_tb_carts AS
SELECT
  l.id AS log_id,
  l.table_name,
  l.table_operation,
  l.db_user,
  l.entity_id,
  l.operation_description,
  l.operation_date,
  IF(l.operation_status = b'1', 'OK', 'ERROR') AS operation_status,
  t.user_ID AS registro_usuario,
  IF(t.status=b'1','activo','inactivo') AS registro_estado,
  t.creation_date AS registro_fecha_creacion
FROM tb_logs l
LEFT JOIN tb_carts t
  ON t.ID = l.entity_id
WHERE l.table_name = 'tb_carts';

-- ----------------------------------------------------------------------------
-- vw_trazabilidad_tbd_carts_products
-- ----------------------------------------------------------------------------
DROP VIEW IF EXISTS vw_trazabilidad_tbd_carts_products;
CREATE VIEW vw_trazabilidad_tbd_carts_products AS
SELECT
  l.id AS log_id,
  l.table_name,
  l.table_operation,
  l.db_user,
  l.entity_id,
  l.operation_description,
  l.operation_date,
  IF(l.operation_status = b'1', 'OK', 'ERROR') AS operation_status,
  d.cart_ID AS registro_carrito,
  d.total_lineas AS registro_lineas,
  d.articulos AS registro_articulos,
  d.importe AS registro_importe
FROM tb_logs l
LEFT JOIN (SELECT cart_ID, COUNT(*) AS total_lineas, SUM(quantity) AS articulos, SUM(quantity*unit_price) AS importe FROM tbd_carts_products GROUP BY cart_ID) d
  ON d.cart_ID = l.entity_id
WHERE l.table_name = 'tbd_carts_products';

-- ----------------------------------------------------------------------------
-- vw_trazabilidad_tb_coupons
-- ----------------------------------------------------------------------------
DROP VIEW IF EXISTS vw_trazabilidad_tb_coupons;
CREATE VIEW vw_trazabilidad_tb_coupons AS
SELECT
  l.id AS log_id,
  l.table_name,
  l.table_operation,
  l.db_user,
  l.entity_id,
  l.operation_description,
  l.operation_date,
  IF(l.operation_status = b'1', 'OK', 'ERROR') AS operation_status,
  t.code AS registro_codigo,
  t.discount_type AS registro_tipo,
  t.discount_value AS registro_valor,
  t.used_count AS registro_usos,
  IF(t.status=b'1','activo','inactivo') AS registro_estado
FROM tb_logs l
LEFT JOIN tb_coupons t
  ON t.ID = l.entity_id
WHERE l.table_name = 'tb_coupons';

-- ----------------------------------------------------------------------------
-- vw_trazabilidad_tb_orders
-- ----------------------------------------------------------------------------
DROP VIEW IF EXISTS vw_trazabilidad_tb_orders;
CREATE VIEW vw_trazabilidad_tb_orders AS
SELECT
  l.id AS log_id,
  l.table_name,
  l.table_operation,
  l.db_user,
  l.entity_id,
  l.operation_description,
  l.operation_date,
  IF(l.operation_status = b'1', 'OK', 'ERROR') AS operation_status,
  t.user_ID AS registro_usuario,
  t.order_number AS registro_folio,
  t.total AS registro_total,
  t.status AS registro_estado,
  t.coupon_ID AS registro_cupon
FROM tb_logs l
LEFT JOIN tb_orders t
  ON t.ID = l.entity_id
WHERE l.table_name = 'tb_orders';

-- ----------------------------------------------------------------------------
-- vw_trazabilidad_tbd_orders_products
-- ----------------------------------------------------------------------------
DROP VIEW IF EXISTS vw_trazabilidad_tbd_orders_products;
CREATE VIEW vw_trazabilidad_tbd_orders_products AS
SELECT
  l.id AS log_id,
  l.table_name,
  l.table_operation,
  l.db_user,
  l.entity_id,
  l.operation_description,
  l.operation_date,
  IF(l.operation_status = b'1', 'OK', 'ERROR') AS operation_status,
  d.order_ID AS registro_orden,
  d.total_lineas AS registro_lineas,
  d.articulos AS registro_articulos,
  d.importe AS registro_importe
FROM tb_logs l
LEFT JOIN (SELECT order_ID, COUNT(*) AS total_lineas, SUM(quantity) AS articulos, SUM(subtotal) AS importe FROM tbd_orders_products GROUP BY order_ID) d
  ON d.order_ID = l.entity_id
WHERE l.table_name = 'tbd_orders_products';

-- ----------------------------------------------------------------------------
-- vw_trazabilidad_tb_payments
-- ----------------------------------------------------------------------------
DROP VIEW IF EXISTS vw_trazabilidad_tb_payments;
CREATE VIEW vw_trazabilidad_tb_payments AS
SELECT
  l.id AS log_id,
  l.table_name,
  l.table_operation,
  l.db_user,
  l.entity_id,
  l.operation_description,
  l.operation_date,
  IF(l.operation_status = b'1', 'OK', 'ERROR') AS operation_status,
  t.order_ID AS registro_orden,
  t.method AS registro_metodo,
  t.amount AS registro_monto,
  t.status AS registro_estado,
  t.reference AS registro_referencia
FROM tb_logs l
LEFT JOIN tb_payments t
  ON t.ID = l.entity_id
WHERE l.table_name = 'tb_payments';

-- ----------------------------------------------------------------------------
-- vw_trazabilidad_tb_transactions
-- ----------------------------------------------------------------------------
DROP VIEW IF EXISTS vw_trazabilidad_tb_transactions;
CREATE VIEW vw_trazabilidad_tb_transactions AS
SELECT
  l.id AS log_id,
  l.table_name,
  l.table_operation,
  l.db_user,
  l.entity_id,
  l.operation_description,
  l.operation_date,
  IF(l.operation_status = b'1', 'OK', 'ERROR') AS operation_status,
  t.payment_ID AS registro_pago,
  t.transaction_code AS registro_codigo,
  t.gateway AS registro_pasarela,
  t.status AS registro_estado,
  t.response_code AS registro_codigo_respuesta
FROM tb_logs l
LEFT JOIN tb_transactions t
  ON t.ID = l.entity_id
WHERE l.table_name = 'tb_transactions';

-- ----------------------------------------------------------------------------
-- vw_trazabilidad_tb_carriers
-- ----------------------------------------------------------------------------
DROP VIEW IF EXISTS vw_trazabilidad_tb_carriers;
CREATE VIEW vw_trazabilidad_tb_carriers AS
SELECT
  l.id AS log_id,
  l.table_name,
  l.table_operation,
  l.db_user,
  l.entity_id,
  l.operation_description,
  l.operation_date,
  IF(l.operation_status = b'1', 'OK', 'ERROR') AS operation_status,
  t.name AS registro_nombre,
  t.tracking_url AS registro_url_rastreo,
  t.phone AS registro_telefono,
  IF(t.status=b'1','activa','inactiva') AS registro_estado
FROM tb_logs l
LEFT JOIN tb_carriers t
  ON t.ID = l.entity_id
WHERE l.table_name = 'tb_carriers';

-- ----------------------------------------------------------------------------
-- vw_trazabilidad_tb_shipments
-- ----------------------------------------------------------------------------
DROP VIEW IF EXISTS vw_trazabilidad_tb_shipments;
CREATE VIEW vw_trazabilidad_tb_shipments AS
SELECT
  l.id AS log_id,
  l.table_name,
  l.table_operation,
  l.db_user,
  l.entity_id,
  l.operation_description,
  l.operation_date,
  IF(l.operation_status = b'1', 'OK', 'ERROR') AS operation_status,
  t.order_ID AS registro_orden,
  t.carrier_ID AS registro_paqueteria,
  t.tracking_number AS registro_guia,
  t.status AS registro_estado,
  t.shipped_at AS registro_fecha_envio,
  t.delivered_at AS registro_fecha_entrega
FROM tb_logs l
LEFT JOIN tb_shipments t
  ON t.ID = l.entity_id
WHERE l.table_name = 'tb_shipments';

-- ----------------------------------------------------------------------------
-- vw_trazabilidad_tb_reviews
-- ----------------------------------------------------------------------------
DROP VIEW IF EXISTS vw_trazabilidad_tb_reviews;
CREATE VIEW vw_trazabilidad_tb_reviews AS
SELECT
  l.id AS log_id,
  l.table_name,
  l.table_operation,
  l.db_user,
  l.entity_id,
  l.operation_description,
  l.operation_date,
  IF(l.operation_status = b'1', 'OK', 'ERROR') AS operation_status,
  t.product_ID AS registro_producto,
  t.user_ID AS registro_usuario,
  t.rating AS registro_calificacion,
  t.comment AS registro_comentario,
  IF(t.status=b'1','visible','oculta') AS registro_estado
FROM tb_logs l
LEFT JOIN tb_reviews t
  ON t.ID = l.entity_id
WHERE l.table_name = 'tb_reviews';

-- ----------------------------------------------------------------------------
-- vw_trazabilidad_tbd_users_wishlist_products
-- ----------------------------------------------------------------------------
DROP VIEW IF EXISTS vw_trazabilidad_tbd_users_wishlist_products;
CREATE VIEW vw_trazabilidad_tbd_users_wishlist_products AS
SELECT
  l.id AS log_id,
  l.table_name,
  l.table_operation,
  l.db_user,
  l.entity_id,
  l.operation_description,
  l.operation_date,
  IF(l.operation_status = b'1', 'OK', 'ERROR') AS operation_status,
  d.product_ID AS registro_producto,
  d.usuarios AS registro_usuarios,
  d.total_usuarios AS registro_total_usuarios
FROM tb_logs l
LEFT JOIN (SELECT product_ID, COUNT(*) AS total_usuarios, GROUP_CONCAT(user_ID ORDER BY user_ID) AS usuarios FROM tbd_users_wishlist_products GROUP BY product_ID) d
  ON d.product_ID = l.entity_id
WHERE l.table_name = 'tbd_users_wishlist_products';

-- ----------------------------------------------------------------------------
-- Vista 25: clasificacion de productos por categoria y subcategoria
-- ----------------------------------------------------------------------------
DROP VIEW IF EXISTS vw_productos_por_categoria;
CREATE VIEW vw_productos_por_categoria AS
SELECT
  c.ID AS category_id,
  c.name AS categoria,
  IFNULL(parent.name, '(sin categoria padre)') AS categoria_padre,
  IF(c.sup_id_category IS NULL, 'Categoria', 'Subcategoria') AS tipo,
  COUNT(DISTINCT pc.product_ID) AS total_productos,
  COUNT(DISTINCT CASE WHEN p.status = b'1' THEN p.ID END) AS productos_disponibles,
  COUNT(DISTINCT CASE WHEN p.status = b'0' THEN p.ID END) AS productos_descontinuados,
  IFNULL(SUM(i.stock), 0) AS stock_total,
  ROUND(IFNULL(AVG(p.price), 0), 2) AS precio_promedio,
  CASE WHEN COUNT(DISTINCT pc.product_ID) >= 5 THEN 'CUMPLE' ELSE 'REVISAR' END AS minimo_cinco
FROM tbc_categories c
LEFT JOIN tbc_categories parent ON parent.ID = c.sup_id_category
LEFT JOIN tbd_products_categories pc ON pc.category_ID = c.ID AND pc.status = b'1'
LEFT JOIN tb_products p ON p.ID = pc.product_ID
LEFT JOIN tb_inventory i ON i.product_ID = p.ID
GROUP BY c.ID, c.name, c.sup_id_category, parent.name
ORDER BY c.ID;

-- Verificacion: 25 vistas en total
SELECT COUNT(*) AS total_vistas
FROM information_schema.VIEWS
WHERE TABLE_SCHEMA = 'db_test';

SELECT TABLE_NAME AS vista
FROM information_schema.VIEWS
WHERE TABLE_SCHEMA = 'db_test'
ORDER BY TABLE_NAME;
