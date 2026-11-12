-- ============================================================================
-- PRACTICA 03 - 72 TRIGGERS DE AUDITORIA (3 POR CADA TABLA OPERATIVA)
-- Alumno: Rene David Cabrera Gonzalez | Matricula: 240107
-- Base: db_test | MySQL 8.0.36
-- ============================================================================
-- 24 tablas operativas x 3 eventos (AFTER INSERT / AFTER UPDATE / AFTER DELETE)
-- = 72 triggers. Todos escriben en tb_logs con: tabla afectada, operacion,
-- usuario de conexion, ID de la entidad, descripcion y fecha.
-- La tabla tb_logs queda excluida (no se audita a si misma).
-- ============================================================================

USE db_test;

DELIMITER ;;

-- ----------------------------------------------------------------------------
-- tb_countries
-- ----------------------------------------------------------------------------
DROP TRIGGER IF EXISTS trg_tb_countries_ai;;
CREATE TRIGGER trg_tb_countries_ai AFTER INSERT ON tb_countries FOR EACH ROW
BEGIN
  INSERT INTO tb_logs
    (table_name, table_operation, db_user, entity_id, operation_description, operation_date, operation_status)
  VALUES
    ('tb_countries', 'Create', USER(), NEW.ID,
     CONCAT('Pais creado. ID=', NEW.ID, ', ', NEW.name, ' (', NEW.iso_code, '), region ', NEW.region), NOW(), b'1');
END;;

DROP TRIGGER IF EXISTS trg_tb_countries_au;;
CREATE TRIGGER trg_tb_countries_au AFTER UPDATE ON tb_countries FOR EACH ROW
BEGIN
  INSERT INTO tb_logs
    (table_name, table_operation, db_user, entity_id, operation_description, operation_date, operation_status)
  VALUES
    ('tb_countries', 'Update', USER(), NEW.ID,
     CONCAT('Pais actualizado. ID=', NEW.ID, ', ', NEW.name, ', estado=', IF(NEW.status=b'1','activo','inactivo')), NOW(), b'1');
END;;

DROP TRIGGER IF EXISTS trg_tb_countries_ad;;
CREATE TRIGGER trg_tb_countries_ad AFTER DELETE ON tb_countries FOR EACH ROW
BEGIN
  INSERT INTO tb_logs
    (table_name, table_operation, db_user, entity_id, operation_description, operation_date, operation_status)
  VALUES
    ('tb_countries', 'Delete', USER(), OLD.ID,
     CONCAT('Pais eliminado. ID=', OLD.ID, ', ', OLD.name, ' (', OLD.iso_code, ')'), NOW(), b'1');
END;;

-- ----------------------------------------------------------------------------
-- tb_roles
-- ----------------------------------------------------------------------------
DROP TRIGGER IF EXISTS trg_tb_roles_ai;;
CREATE TRIGGER trg_tb_roles_ai AFTER INSERT ON tb_roles FOR EACH ROW
BEGIN
  INSERT INTO tb_logs
    (table_name, table_operation, db_user, entity_id, operation_description, operation_date, operation_status)
  VALUES
    ('tb_roles', 'Create', USER(), NEW.ID,
     CONCAT('Rol creado. ID=', NEW.ID, ', nombre=', NEW.name, ', descripcion=', NEW.description), NOW(), b'1');
END;;

DROP TRIGGER IF EXISTS trg_tb_roles_au;;
CREATE TRIGGER trg_tb_roles_au AFTER UPDATE ON tb_roles FOR EACH ROW
BEGIN
  INSERT INTO tb_logs
    (table_name, table_operation, db_user, entity_id, operation_description, operation_date, operation_status)
  VALUES
    ('tb_roles', 'Update', USER(), NEW.ID,
     CONCAT('Rol actualizado. ID=', NEW.ID, ', nombre=', NEW.name, ', estado=', IF(NEW.status=b'1','activo','inactivo')), NOW(), b'1');
END;;

DROP TRIGGER IF EXISTS trg_tb_roles_ad;;
CREATE TRIGGER trg_tb_roles_ad AFTER DELETE ON tb_roles FOR EACH ROW
BEGIN
  INSERT INTO tb_logs
    (table_name, table_operation, db_user, entity_id, operation_description, operation_date, operation_status)
  VALUES
    ('tb_roles', 'Delete', USER(), OLD.ID,
     CONCAT('Rol eliminado. ID=', OLD.ID, ', nombre=', OLD.name), NOW(), b'1');
END;;

-- ----------------------------------------------------------------------------
-- tb_users
-- ----------------------------------------------------------------------------
DROP TRIGGER IF EXISTS trg_tb_users_ai;;
CREATE TRIGGER trg_tb_users_ai AFTER INSERT ON tb_users FOR EACH ROW
BEGIN
  INSERT INTO tb_logs
    (table_name, table_operation, db_user, entity_id, operation_description, operation_date, operation_status)
  VALUES
    ('tb_users', 'Create', USER(), NEW.ID,
     CONCAT('Usuario creado. ID=', NEW.ID, ', nick=', NEW.nick, ', email=', NEW.email, ', estado=', IF(NEW.status=b'1','activo','inactivo')), NOW(), b'1');
END;;

DROP TRIGGER IF EXISTS trg_tb_users_au;;
CREATE TRIGGER trg_tb_users_au AFTER UPDATE ON tb_users FOR EACH ROW
BEGIN
  INSERT INTO tb_logs
    (table_name, table_operation, db_user, entity_id, operation_description, operation_date, operation_status)
  VALUES
    ('tb_users', 'Update', USER(), NEW.ID,
     CONCAT('Usuario actualizado. ID=', NEW.ID, ', nick=', NEW.nick, ', email=', NEW.email, ', estado=', IF(NEW.status=b'1','activo','inactivo')), NOW(), b'1');
END;;

DROP TRIGGER IF EXISTS trg_tb_users_ad;;
CREATE TRIGGER trg_tb_users_ad AFTER DELETE ON tb_users FOR EACH ROW
BEGIN
  INSERT INTO tb_logs
    (table_name, table_operation, db_user, entity_id, operation_description, operation_date, operation_status)
  VALUES
    ('tb_users', 'Delete', USER(), OLD.ID,
     CONCAT('Usuario eliminado. ID=', OLD.ID, ', nick=', OLD.nick, ', email=', OLD.email), NOW(), b'1');
END;;

-- ----------------------------------------------------------------------------
-- tb_people
-- ----------------------------------------------------------------------------
DROP TRIGGER IF EXISTS trg_tb_people_ai;;
CREATE TRIGGER trg_tb_people_ai AFTER INSERT ON tb_people FOR EACH ROW
BEGIN
  INSERT INTO tb_logs
    (table_name, table_operation, db_user, entity_id, operation_description, operation_date, operation_status)
  VALUES
    ('tb_people', 'Create', USER(), NEW.ID,
     CONCAT('Persona creada. ID=', NEW.ID, ', usuario=', NEW.user_ID, ', nombre=', NEW.first_name, ' ', NEW.last_name, ', genero=', NEW.gender), NOW(), b'1');
END;;

DROP TRIGGER IF EXISTS trg_tb_people_au;;
CREATE TRIGGER trg_tb_people_au AFTER UPDATE ON tb_people FOR EACH ROW
BEGIN
  INSERT INTO tb_logs
    (table_name, table_operation, db_user, entity_id, operation_description, operation_date, operation_status)
  VALUES
    ('tb_people', 'Update', USER(), NEW.ID,
     CONCAT('Persona actualizada. ID=', NEW.ID, ', usuario=', NEW.user_ID, ', nombre=', NEW.first_name, ' ', NEW.last_name, ', pais=', NEW.country_ID), NOW(), b'1');
END;;

DROP TRIGGER IF EXISTS trg_tb_people_ad;;
CREATE TRIGGER trg_tb_people_ad AFTER DELETE ON tb_people FOR EACH ROW
BEGIN
  INSERT INTO tb_logs
    (table_name, table_operation, db_user, entity_id, operation_description, operation_date, operation_status)
  VALUES
    ('tb_people', 'Delete', USER(), OLD.ID,
     CONCAT('Persona eliminada. ID=', OLD.ID, ', usuario=', OLD.user_ID, ', nombre=', OLD.first_name, ' ', OLD.last_name), NOW(), b'1');
END;;

-- ----------------------------------------------------------------------------
-- tbd_users_roles
-- ----------------------------------------------------------------------------
DROP TRIGGER IF EXISTS trg_tbd_users_roles_ai;;
CREATE TRIGGER trg_tbd_users_roles_ai AFTER INSERT ON tbd_users_roles FOR EACH ROW
BEGIN
  INSERT INTO tb_logs
    (table_name, table_operation, db_user, entity_id, operation_description, operation_date, operation_status)
  VALUES
    ('tbd_users_roles', 'Create', USER(), NEW.user_ID,
     CONCAT('Rol asignado. usuario=', NEW.user_ID, ', rol=', NEW.role_ID, ', predeterminado=', IF(NEW.is_default=b'1','si','no')), NOW(), b'1');
END;;

DROP TRIGGER IF EXISTS trg_tbd_users_roles_au;;
CREATE TRIGGER trg_tbd_users_roles_au AFTER UPDATE ON tbd_users_roles FOR EACH ROW
BEGIN
  INSERT INTO tb_logs
    (table_name, table_operation, db_user, entity_id, operation_description, operation_date, operation_status)
  VALUES
    ('tbd_users_roles', 'Update', USER(), NEW.user_ID,
     CONCAT('Asignacion de rol actualizada. usuario=', NEW.user_ID, ', rol=', NEW.role_ID, ', estado=', IF(NEW.status=b'1','activo','inactivo')), NOW(), b'1');
END;;

DROP TRIGGER IF EXISTS trg_tbd_users_roles_ad;;
CREATE TRIGGER trg_tbd_users_roles_ad AFTER DELETE ON tbd_users_roles FOR EACH ROW
BEGIN
  INSERT INTO tb_logs
    (table_name, table_operation, db_user, entity_id, operation_description, operation_date, operation_status)
  VALUES
    ('tbd_users_roles', 'Delete', USER(), OLD.user_ID,
     CONCAT('Rol retirado. usuario=', OLD.user_ID, ', rol=', OLD.role_ID), NOW(), b'1');
END;;

-- ----------------------------------------------------------------------------
-- tb_addresses
-- ----------------------------------------------------------------------------
DROP TRIGGER IF EXISTS trg_tb_addresses_ai;;
CREATE TRIGGER trg_tb_addresses_ai AFTER INSERT ON tb_addresses FOR EACH ROW
BEGIN
  INSERT INTO tb_logs
    (table_name, table_operation, db_user, entity_id, operation_description, operation_date, operation_status)
  VALUES
    ('tb_addresses', 'Create', USER(), NEW.ID,
     CONCAT('Direccion creada. ID=', NEW.ID, ', usuario=', NEW.user_ID, ', tipo=', NEW.address_type, ', ciudad=', NEW.city, ', pais=', NEW.country_ID), NOW(), b'1');
END;;

DROP TRIGGER IF EXISTS trg_tb_addresses_au;;
CREATE TRIGGER trg_tb_addresses_au AFTER UPDATE ON tb_addresses FOR EACH ROW
BEGIN
  INSERT INTO tb_logs
    (table_name, table_operation, db_user, entity_id, operation_description, operation_date, operation_status)
  VALUES
    ('tb_addresses', 'Update', USER(), NEW.ID,
     CONCAT('Direccion actualizada. ID=', NEW.ID, ', usuario=', NEW.user_ID, ', ciudad=', NEW.city, ', estado=', IF(NEW.status=b'1','activa','inactiva')), NOW(), b'1');
END;;

DROP TRIGGER IF EXISTS trg_tb_addresses_ad;;
CREATE TRIGGER trg_tb_addresses_ad AFTER DELETE ON tb_addresses FOR EACH ROW
BEGIN
  INSERT INTO tb_logs
    (table_name, table_operation, db_user, entity_id, operation_description, operation_date, operation_status)
  VALUES
    ('tb_addresses', 'Delete', USER(), OLD.ID,
     CONCAT('Direccion eliminada. ID=', OLD.ID, ', usuario=', OLD.user_ID, ', ciudad=', OLD.city), NOW(), b'1');
END;;

-- ----------------------------------------------------------------------------
-- tbc_categories
-- ----------------------------------------------------------------------------
DROP TRIGGER IF EXISTS trg_tbc_categories_ai;;
CREATE TRIGGER trg_tbc_categories_ai AFTER INSERT ON tbc_categories FOR EACH ROW
BEGIN
  INSERT INTO tb_logs
    (table_name, table_operation, db_user, entity_id, operation_description, operation_date, operation_status)
  VALUES
    ('tbc_categories', 'Create', USER(), NEW.ID,
     CONCAT('Categoria creada. ID=', NEW.ID, ', nombre=', NEW.name, ', padre=', IFNULL(NEW.sup_id_category, 'raiz')), NOW(), b'1');
END;;

DROP TRIGGER IF EXISTS trg_tbc_categories_au;;
CREATE TRIGGER trg_tbc_categories_au AFTER UPDATE ON tbc_categories FOR EACH ROW
BEGIN
  INSERT INTO tb_logs
    (table_name, table_operation, db_user, entity_id, operation_description, operation_date, operation_status)
  VALUES
    ('tbc_categories', 'Update', USER(), NEW.ID,
     CONCAT('Categoria actualizada. ID=', NEW.ID, ', nombre=', NEW.name, ', padre=', IFNULL(NEW.sup_id_category, 'raiz'), ', estado=', IF(NEW.status=b'1','activa','inactiva')), NOW(), b'1');
END;;

DROP TRIGGER IF EXISTS trg_tbc_categories_ad;;
CREATE TRIGGER trg_tbc_categories_ad AFTER DELETE ON tbc_categories FOR EACH ROW
BEGIN
  INSERT INTO tb_logs
    (table_name, table_operation, db_user, entity_id, operation_description, operation_date, operation_status)
  VALUES
    ('tbc_categories', 'Delete', USER(), OLD.ID,
     CONCAT('Categoria eliminada. ID=', OLD.ID, ', nombre=', OLD.name), NOW(), b'1');
END;;

-- ----------------------------------------------------------------------------
-- tb_suppliers
-- ----------------------------------------------------------------------------
DROP TRIGGER IF EXISTS trg_tb_suppliers_ai;;
CREATE TRIGGER trg_tb_suppliers_ai AFTER INSERT ON tb_suppliers FOR EACH ROW
BEGIN
  INSERT INTO tb_logs
    (table_name, table_operation, db_user, entity_id, operation_description, operation_date, operation_status)
  VALUES
    ('tb_suppliers', 'Create', USER(), NEW.ID,
     CONCAT('Proveedor creado. ID=', NEW.ID, ', nombre=', NEW.name, ', RFC=', NEW.tax_id, ', email=', NEW.email), NOW(), b'1');
END;;

DROP TRIGGER IF EXISTS trg_tb_suppliers_au;;
CREATE TRIGGER trg_tb_suppliers_au AFTER UPDATE ON tb_suppliers FOR EACH ROW
BEGIN
  INSERT INTO tb_logs
    (table_name, table_operation, db_user, entity_id, operation_description, operation_date, operation_status)
  VALUES
    ('tb_suppliers', 'Update', USER(), NEW.ID,
     CONCAT('Proveedor actualizado. ID=', NEW.ID, ', nombre=', NEW.name, ', email=', NEW.email, ', estado=', IF(NEW.status=b'1','activo','inactivo')), NOW(), b'1');
END;;

DROP TRIGGER IF EXISTS trg_tb_suppliers_ad;;
CREATE TRIGGER trg_tb_suppliers_ad AFTER DELETE ON tb_suppliers FOR EACH ROW
BEGIN
  INSERT INTO tb_logs
    (table_name, table_operation, db_user, entity_id, operation_description, operation_date, operation_status)
  VALUES
    ('tb_suppliers', 'Delete', USER(), OLD.ID,
     CONCAT('Proveedor eliminado. ID=', OLD.ID, ', nombre=', OLD.name, ', RFC=', OLD.tax_id), NOW(), b'1');
END;;

-- ----------------------------------------------------------------------------
-- tb_products
-- ----------------------------------------------------------------------------
DROP TRIGGER IF EXISTS trg_tb_products_ai;;
CREATE TRIGGER trg_tb_products_ai AFTER INSERT ON tb_products FOR EACH ROW
BEGIN
  INSERT INTO tb_logs
    (table_name, table_operation, db_user, entity_id, operation_description, operation_date, operation_status)
  VALUES
    ('tb_products', 'Create', USER(), NEW.ID,
     CONCAT('Producto creado. ID=', NEW.ID, ', SKU=', NEW.sku, ', nombre=', NEW.name, ', precio=', NEW.price, ', stock=', NEW.stock, ', estado=', IF(NEW.status=b'1','disponible','descontinuado')), NOW(), b'1');
END;;

DROP TRIGGER IF EXISTS trg_tb_products_au;;
CREATE TRIGGER trg_tb_products_au AFTER UPDATE ON tb_products FOR EACH ROW
BEGIN
  INSERT INTO tb_logs
    (table_name, table_operation, db_user, entity_id, operation_description, operation_date, operation_status)
  VALUES
    ('tb_products', 'Update', USER(), NEW.ID,
     CONCAT('Producto actualizado. ID=', NEW.ID, ', SKU=', NEW.sku, ', precio=', NEW.price, ', stock=', NEW.stock, ', estado=', IF(NEW.status=b'1','disponible','descontinuado')), NOW(), b'1');
END;;

DROP TRIGGER IF EXISTS trg_tb_products_ad;;
CREATE TRIGGER trg_tb_products_ad AFTER DELETE ON tb_products FOR EACH ROW
BEGIN
  INSERT INTO tb_logs
    (table_name, table_operation, db_user, entity_id, operation_description, operation_date, operation_status)
  VALUES
    ('tb_products', 'Delete', USER(), OLD.ID,
     CONCAT('Producto eliminado. ID=', OLD.ID, ', SKU=', OLD.sku, ', nombre=', OLD.name), NOW(), b'1');
END;;

-- ----------------------------------------------------------------------------
-- tbd_products_categories
-- ----------------------------------------------------------------------------
DROP TRIGGER IF EXISTS trg_tbd_products_categories_ai;;
CREATE TRIGGER trg_tbd_products_categories_ai AFTER INSERT ON tbd_products_categories FOR EACH ROW
BEGIN
  INSERT INTO tb_logs
    (table_name, table_operation, db_user, entity_id, operation_description, operation_date, operation_status)
  VALUES
    ('tbd_products_categories', 'Create', USER(), NEW.product_ID,
     CONCAT('Categoria asignada. producto=', NEW.product_ID, ', categoria=', NEW.category_ID), NOW(), b'1');
END;;

DROP TRIGGER IF EXISTS trg_tbd_products_categories_au;;
CREATE TRIGGER trg_tbd_products_categories_au AFTER UPDATE ON tbd_products_categories FOR EACH ROW
BEGIN
  INSERT INTO tb_logs
    (table_name, table_operation, db_user, entity_id, operation_description, operation_date, operation_status)
  VALUES
    ('tbd_products_categories', 'Update', USER(), NEW.product_ID,
     CONCAT('Asignacion de categoria actualizada. producto=', NEW.product_ID, ', categoria=', NEW.category_ID, ', estado=', IF(NEW.status=b'1','activa','inactiva')), NOW(), b'1');
END;;

DROP TRIGGER IF EXISTS trg_tbd_products_categories_ad;;
CREATE TRIGGER trg_tbd_products_categories_ad AFTER DELETE ON tbd_products_categories FOR EACH ROW
BEGIN
  INSERT INTO tb_logs
    (table_name, table_operation, db_user, entity_id, operation_description, operation_date, operation_status)
  VALUES
    ('tbd_products_categories', 'Delete', USER(), OLD.product_ID,
     CONCAT('Categoria retirada. producto=', OLD.product_ID, ', categoria=', OLD.category_ID), NOW(), b'1');
END;;

-- ----------------------------------------------------------------------------
-- tbd_products_users_providers
-- ----------------------------------------------------------------------------
DROP TRIGGER IF EXISTS trg_tbd_products_users_providers_ai;;
CREATE TRIGGER trg_tbd_products_users_providers_ai AFTER INSERT ON tbd_products_users_providers FOR EACH ROW
BEGIN
  INSERT INTO tb_logs
    (table_name, table_operation, db_user, entity_id, operation_description, operation_date, operation_status)
  VALUES
    ('tbd_products_users_providers', 'Create', USER(), NEW.product_ID,
     CONCAT('Producto asignado a vendedor. vendedor=', NEW.user_ID, ', producto=', NEW.product_ID, ', tipo=', NEW.type_ownership), NOW(), b'1');
END;;

DROP TRIGGER IF EXISTS trg_tbd_products_users_providers_au;;
CREATE TRIGGER trg_tbd_products_users_providers_au AFTER UPDATE ON tbd_products_users_providers FOR EACH ROW
BEGIN
  INSERT INTO tb_logs
    (table_name, table_operation, db_user, entity_id, operation_description, operation_date, operation_status)
  VALUES
    ('tbd_products_users_providers', 'Update', USER(), NEW.product_ID,
     CONCAT('Relacion producto-vendedor actualizada. vendedor=', NEW.user_ID, ', producto=', NEW.product_ID, ', tipo=', NEW.type_ownership) , NOW(), b'1');
END;;

DROP TRIGGER IF EXISTS trg_tbd_products_users_providers_ad;;
CREATE TRIGGER trg_tbd_products_users_providers_ad AFTER DELETE ON tbd_products_users_providers FOR EACH ROW
BEGIN
  INSERT INTO tb_logs
    (table_name, table_operation, db_user, entity_id, operation_description, operation_date, operation_status)
  VALUES
    ('tbd_products_users_providers', 'Delete', USER(), OLD.product_ID,
     CONCAT('Relacion producto-vendedor eliminada. vendedor=', OLD.user_ID, ', producto=', OLD.product_ID), NOW(), b'1');
END;;

-- ----------------------------------------------------------------------------
-- tb_warehouses
-- ----------------------------------------------------------------------------
DROP TRIGGER IF EXISTS trg_tb_warehouses_ai;;
CREATE TRIGGER trg_tb_warehouses_ai AFTER INSERT ON tb_warehouses FOR EACH ROW
BEGIN
  INSERT INTO tb_logs
    (table_name, table_operation, db_user, entity_id, operation_description, operation_date, operation_status)
  VALUES
    ('tb_warehouses', 'Create', USER(), NEW.ID,
     CONCAT('Almacen creado. ID=', NEW.ID, ', nombre=', NEW.name, ', ubicacion=', NEW.location, ', capacidad=', NEW.capacity), NOW(), b'1');
END;;

DROP TRIGGER IF EXISTS trg_tb_warehouses_au;;
CREATE TRIGGER trg_tb_warehouses_au AFTER UPDATE ON tb_warehouses FOR EACH ROW
BEGIN
  INSERT INTO tb_logs
    (table_name, table_operation, db_user, entity_id, operation_description, operation_date, operation_status)
  VALUES
    ('tb_warehouses', 'Update', USER(), NEW.ID,
     CONCAT('Almacen actualizado. ID=', NEW.ID, ', nombre=', NEW.name, ', capacidad=', NEW.capacity, ', estado=', IF(NEW.status=b'1','activo','inactivo')), NOW(), b'1');
END;;

DROP TRIGGER IF EXISTS trg_tb_warehouses_ad;;
CREATE TRIGGER trg_tb_warehouses_ad AFTER DELETE ON tb_warehouses FOR EACH ROW
BEGIN
  INSERT INTO tb_logs
    (table_name, table_operation, db_user, entity_id, operation_description, operation_date, operation_status)
  VALUES
    ('tb_warehouses', 'Delete', USER(), OLD.ID,
     CONCAT('Almacen eliminado. ID=', OLD.ID, ', nombre=', OLD.name), NOW(), b'1');
END;;

-- ----------------------------------------------------------------------------
-- tb_inventory
-- ----------------------------------------------------------------------------
DROP TRIGGER IF EXISTS trg_tb_inventory_ai;;
CREATE TRIGGER trg_tb_inventory_ai AFTER INSERT ON tb_inventory FOR EACH ROW
BEGIN
  INSERT INTO tb_logs
    (table_name, table_operation, db_user, entity_id, operation_description, operation_date, operation_status)
  VALUES
    ('tb_inventory', 'Create', USER(), NEW.ID,
     CONCAT('Inventario creado. ID=', NEW.ID, ', producto=', NEW.product_ID, ', almacen=', NEW.warehouse_ID, ', stock=', NEW.stock, ', reservado=', NEW.reserved_stock), NOW(), b'1');
END;;

DROP TRIGGER IF EXISTS trg_tb_inventory_au;;
CREATE TRIGGER trg_tb_inventory_au AFTER UPDATE ON tb_inventory FOR EACH ROW
BEGIN
  INSERT INTO tb_logs
    (table_name, table_operation, db_user, entity_id, operation_description, operation_date, operation_status)
  VALUES
    ('tb_inventory', 'Update', USER(), NEW.ID,
     CONCAT('Inventario actualizado. ID=', NEW.ID, ', producto=', NEW.product_ID, ', almacen=', NEW.warehouse_ID, ', stock=', NEW.stock, ', reservado=', NEW.reserved_stock), NOW(), b'1');
END;;

DROP TRIGGER IF EXISTS trg_tb_inventory_ad;;
CREATE TRIGGER trg_tb_inventory_ad AFTER DELETE ON tb_inventory FOR EACH ROW
BEGIN
  INSERT INTO tb_logs
    (table_name, table_operation, db_user, entity_id, operation_description, operation_date, operation_status)
  VALUES
    ('tb_inventory', 'Delete', USER(), OLD.ID,
     CONCAT('Inventario eliminado. ID=', OLD.ID, ', producto=', OLD.product_ID, ', almacen=', OLD.warehouse_ID), NOW(), b'1');
END;;

-- ----------------------------------------------------------------------------
-- tb_carts
-- ----------------------------------------------------------------------------
DROP TRIGGER IF EXISTS trg_tb_carts_ai;;
CREATE TRIGGER trg_tb_carts_ai AFTER INSERT ON tb_carts FOR EACH ROW
BEGIN
  INSERT INTO tb_logs
    (table_name, table_operation, db_user, entity_id, operation_description, operation_date, operation_status)
  VALUES
    ('tb_carts', 'Create', USER(), NEW.ID,
     CONCAT('Carrito creado. ID=', NEW.ID, ', usuario=', NEW.user_ID, ', estado=', IF(NEW.status=b'1','activo','inactivo')), NOW(), b'1');
END;;

DROP TRIGGER IF EXISTS trg_tb_carts_au;;
CREATE TRIGGER trg_tb_carts_au AFTER UPDATE ON tb_carts FOR EACH ROW
BEGIN
  INSERT INTO tb_logs
    (table_name, table_operation, db_user, entity_id, operation_description, operation_date, operation_status)
  VALUES
    ('tb_carts', 'Update', USER(), NEW.ID,
     CONCAT('Carrito actualizado. ID=', NEW.ID, ', usuario=', NEW.user_ID, ', estado=', IF(NEW.status=b'1','activo','inactivo')), NOW(), b'1');
END;;

DROP TRIGGER IF EXISTS trg_tb_carts_ad;;
CREATE TRIGGER trg_tb_carts_ad AFTER DELETE ON tb_carts FOR EACH ROW
BEGIN
  INSERT INTO tb_logs
    (table_name, table_operation, db_user, entity_id, operation_description, operation_date, operation_status)
  VALUES
    ('tb_carts', 'Delete', USER(), OLD.ID,
     CONCAT('Carrito eliminado. ID=', OLD.ID, ', usuario=', OLD.user_ID), NOW(), b'1');
END;;

-- ----------------------------------------------------------------------------
-- tbd_carts_products
-- ----------------------------------------------------------------------------
DROP TRIGGER IF EXISTS trg_tbd_carts_products_ai;;
CREATE TRIGGER trg_tbd_carts_products_ai AFTER INSERT ON tbd_carts_products FOR EACH ROW
BEGIN
  INSERT INTO tb_logs
    (table_name, table_operation, db_user, entity_id, operation_description, operation_date, operation_status)
  VALUES
    ('tbd_carts_products', 'Create', USER(), NEW.cart_ID,
     CONCAT('Linea agregada al carrito. carrito=', NEW.cart_ID, ', producto=', NEW.product_ID, ', cantidad=', NEW.quantity, ', precio=', NEW.unit_price), NOW(), b'1');
END;;

DROP TRIGGER IF EXISTS trg_tbd_carts_products_au;;
CREATE TRIGGER trg_tbd_carts_products_au AFTER UPDATE ON tbd_carts_products FOR EACH ROW
BEGIN
  INSERT INTO tb_logs
    (table_name, table_operation, db_user, entity_id, operation_description, operation_date, operation_status)
  VALUES
    ('tbd_carts_products', 'Update', USER(), NEW.cart_ID,
     CONCAT('Linea de carrito actualizada. carrito=', NEW.cart_ID, ', producto=', NEW.product_ID, ', cantidad=', NEW.quantity), NOW(), b'1');
END;;

DROP TRIGGER IF EXISTS trg_tbd_carts_products_ad;;
CREATE TRIGGER trg_tbd_carts_products_ad AFTER DELETE ON tbd_carts_products FOR EACH ROW
BEGIN
  INSERT INTO tb_logs
    (table_name, table_operation, db_user, entity_id, operation_description, operation_date, operation_status)
  VALUES
    ('tbd_carts_products', 'Delete', USER(), OLD.cart_ID,
     CONCAT('Linea retirada del carrito. carrito=', OLD.cart_ID, ', producto=', OLD.product_ID), NOW(), b'1');
END;;

-- ----------------------------------------------------------------------------
-- tb_coupons
-- ----------------------------------------------------------------------------
DROP TRIGGER IF EXISTS trg_tb_coupons_ai;;
CREATE TRIGGER trg_tb_coupons_ai AFTER INSERT ON tb_coupons FOR EACH ROW
BEGIN
  INSERT INTO tb_logs
    (table_name, table_operation, db_user, entity_id, operation_description, operation_date, operation_status)
  VALUES
    ('tb_coupons', 'Create', USER(), NEW.ID,
     CONCAT('Cupon creado. ID=', NEW.ID, ', codigo=', NEW.code, ', tipo=', NEW.discount_type, ', valor=', NEW.discount_value), NOW(), b'1');
END;;

DROP TRIGGER IF EXISTS trg_tb_coupons_au;;
CREATE TRIGGER trg_tb_coupons_au AFTER UPDATE ON tb_coupons FOR EACH ROW
BEGIN
  INSERT INTO tb_logs
    (table_name, table_operation, db_user, entity_id, operation_description, operation_date, operation_status)
  VALUES
    ('tb_coupons', 'Update', USER(), NEW.ID,
     CONCAT('Cupon actualizado. ID=', NEW.ID, ', codigo=', NEW.code, ', usos=', NEW.used_count, ', estado=', IF(NEW.status=b'1','activo','inactivo')), NOW(), b'1');
END;;

DROP TRIGGER IF EXISTS trg_tb_coupons_ad;;
CREATE TRIGGER trg_tb_coupons_ad AFTER DELETE ON tb_coupons FOR EACH ROW
BEGIN
  INSERT INTO tb_logs
    (table_name, table_operation, db_user, entity_id, operation_description, operation_date, operation_status)
  VALUES
    ('tb_coupons', 'Delete', USER(), OLD.ID,
     CONCAT('Cupon eliminado. ID=', OLD.ID, ', codigo=', OLD.code), NOW(), b'1');
END;;

-- ----------------------------------------------------------------------------
-- tb_orders
-- ----------------------------------------------------------------------------
DROP TRIGGER IF EXISTS trg_tb_orders_ai;;
CREATE TRIGGER trg_tb_orders_ai AFTER INSERT ON tb_orders FOR EACH ROW
BEGIN
  INSERT INTO tb_logs
    (table_name, table_operation, db_user, entity_id, operation_description, operation_date, operation_status)
  VALUES
    ('tb_orders', 'Create', USER(), NEW.ID,
     CONCAT('Orden creada. ID=', NEW.ID, ', folio=', NEW.order_number, ', usuario=', NEW.user_ID, ', total=', NEW.total, ', estado=', NEW.status), NOW(), b'1');
END;;

DROP TRIGGER IF EXISTS trg_tb_orders_au;;
CREATE TRIGGER trg_tb_orders_au AFTER UPDATE ON tb_orders FOR EACH ROW
BEGIN
  INSERT INTO tb_logs
    (table_name, table_operation, db_user, entity_id, operation_description, operation_date, operation_status)
  VALUES
    ('tb_orders', 'Update', USER(), NEW.ID,
     CONCAT('Orden actualizada. ID=', NEW.ID, ', folio=', NEW.order_number, ', total=', NEW.total, ', estado=', NEW.status), NOW(), b'1');
END;;

DROP TRIGGER IF EXISTS trg_tb_orders_ad;;
CREATE TRIGGER trg_tb_orders_ad AFTER DELETE ON tb_orders FOR EACH ROW
BEGIN
  INSERT INTO tb_logs
    (table_name, table_operation, db_user, entity_id, operation_description, operation_date, operation_status)
  VALUES
    ('tb_orders', 'Delete', USER(), OLD.ID,
     CONCAT('Orden eliminada. ID=', OLD.ID, ', folio=', OLD.order_number, ', usuario=', OLD.user_ID), NOW(), b'1');
END;;

-- ----------------------------------------------------------------------------
-- tbd_orders_products
-- ----------------------------------------------------------------------------
DROP TRIGGER IF EXISTS trg_tbd_orders_products_ai;;
CREATE TRIGGER trg_tbd_orders_products_ai AFTER INSERT ON tbd_orders_products FOR EACH ROW
BEGIN
  INSERT INTO tb_logs
    (table_name, table_operation, db_user, entity_id, operation_description, operation_date, operation_status)
  VALUES
    ('tbd_orders_products', 'Create', USER(), NEW.order_ID,
     CONCAT('Detalle agregado a la orden. orden=', NEW.order_ID, ', producto=', NEW.product_ID, ', cantidad=', NEW.quantity, ', subtotal=', NEW.subtotal), NOW(), b'1');
END;;

DROP TRIGGER IF EXISTS trg_tbd_orders_products_au;;
CREATE TRIGGER trg_tbd_orders_products_au AFTER UPDATE ON tbd_orders_products FOR EACH ROW
BEGIN
  INSERT INTO tb_logs
    (table_name, table_operation, db_user, entity_id, operation_description, operation_date, operation_status)
  VALUES
    ('tbd_orders_products', 'Update', USER(), NEW.order_ID,
     CONCAT('Detalle de orden actualizado. orden=', NEW.order_ID, ', producto=', NEW.product_ID, ', cantidad=', NEW.quantity, ', subtotal=', NEW.subtotal), NOW(), b'1');
END;;

DROP TRIGGER IF EXISTS trg_tbd_orders_products_ad;;
CREATE TRIGGER trg_tbd_orders_products_ad AFTER DELETE ON tbd_orders_products FOR EACH ROW
BEGIN
  INSERT INTO tb_logs
    (table_name, table_operation, db_user, entity_id, operation_description, operation_date, operation_status)
  VALUES
    ('tbd_orders_products', 'Delete', USER(), OLD.order_ID,
     CONCAT('Detalle retirado de la orden. orden=', OLD.order_ID, ', producto=', OLD.product_ID), NOW(), b'1');
END;;

-- ----------------------------------------------------------------------------
-- tb_payments
-- ----------------------------------------------------------------------------
DROP TRIGGER IF EXISTS trg_tb_payments_ai;;
CREATE TRIGGER trg_tb_payments_ai AFTER INSERT ON tb_payments FOR EACH ROW
BEGIN
  INSERT INTO tb_logs
    (table_name, table_operation, db_user, entity_id, operation_description, operation_date, operation_status)
  VALUES
    ('tb_payments', 'Create', USER(), NEW.ID,
     CONCAT('Pago registrado. ID=', NEW.ID, ', orden=', NEW.order_ID, ', metodo=', NEW.method, ', monto=', NEW.amount, ', estado=', NEW.status), NOW(), b'1');
END;;

DROP TRIGGER IF EXISTS trg_tb_payments_au;;
CREATE TRIGGER trg_tb_payments_au AFTER UPDATE ON tb_payments FOR EACH ROW
BEGIN
  INSERT INTO tb_logs
    (table_name, table_operation, db_user, entity_id, operation_description, operation_date, operation_status)
  VALUES
    ('tb_payments', 'Update', USER(), NEW.ID,
     CONCAT('Pago actualizado. ID=', NEW.ID, ', orden=', NEW.order_ID, ', monto=', NEW.amount, ', estado=', NEW.status), NOW(), b'1');
END;;

DROP TRIGGER IF EXISTS trg_tb_payments_ad;;
CREATE TRIGGER trg_tb_payments_ad AFTER DELETE ON tb_payments FOR EACH ROW
BEGIN
  INSERT INTO tb_logs
    (table_name, table_operation, db_user, entity_id, operation_description, operation_date, operation_status)
  VALUES
    ('tb_payments', 'Delete', USER(), OLD.ID,
     CONCAT('Pago eliminado. ID=', OLD.ID, ', orden=', OLD.order_ID, ', referencia=', OLD.reference), NOW(), b'1');
END;;

-- ----------------------------------------------------------------------------
-- tb_transactions
-- ----------------------------------------------------------------------------
DROP TRIGGER IF EXISTS trg_tb_transactions_ai;;
CREATE TRIGGER trg_tb_transactions_ai AFTER INSERT ON tb_transactions FOR EACH ROW
BEGIN
  INSERT INTO tb_logs
    (table_name, table_operation, db_user, entity_id, operation_description, operation_date, operation_status)
  VALUES
    ('tb_transactions', 'Create', USER(), NEW.ID,
     CONCAT('Transaccion registrada. ID=', NEW.ID, ', pago=', NEW.payment_ID, ', codigo=', NEW.transaction_code, ', pasarela=', NEW.gateway, ', estado=', NEW.status), NOW(), b'1');
END;;

DROP TRIGGER IF EXISTS trg_tb_transactions_au;;
CREATE TRIGGER trg_tb_transactions_au AFTER UPDATE ON tb_transactions FOR EACH ROW
BEGIN
  INSERT INTO tb_logs
    (table_name, table_operation, db_user, entity_id, operation_description, operation_date, operation_status)
  VALUES
    ('tb_transactions', 'Update', USER(), NEW.ID,
     CONCAT('Transaccion actualizada. ID=', NEW.ID, ', pago=', NEW.payment_ID, ', estado=', NEW.status, ', codigo_respuesta=', NEW.response_code), NOW(), b'1');
END;;

DROP TRIGGER IF EXISTS trg_tb_transactions_ad;;
CREATE TRIGGER trg_tb_transactions_ad AFTER DELETE ON tb_transactions FOR EACH ROW
BEGIN
  INSERT INTO tb_logs
    (table_name, table_operation, db_user, entity_id, operation_description, operation_date, operation_status)
  VALUES
    ('tb_transactions', 'Delete', USER(), OLD.ID,
     CONCAT('Transaccion eliminada. ID=', OLD.ID, ', codigo=', OLD.transaction_code), NOW(), b'1');
END;;

-- ----------------------------------------------------------------------------
-- tb_carriers
-- ----------------------------------------------------------------------------
DROP TRIGGER IF EXISTS trg_tb_carriers_ai;;
CREATE TRIGGER trg_tb_carriers_ai AFTER INSERT ON tb_carriers FOR EACH ROW
BEGIN
  INSERT INTO tb_logs
    (table_name, table_operation, db_user, entity_id, operation_description, operation_date, operation_status)
  VALUES
    ('tb_carriers', 'Create', USER(), NEW.ID,
     CONCAT('Paqueteria creada. ID=', NEW.ID, ', nombre=', NEW.name, ', telefono=', IFNULL(NEW.phone,'sin telefono')), NOW(), b'1');
END;;

DROP TRIGGER IF EXISTS trg_tb_carriers_au;;
CREATE TRIGGER trg_tb_carriers_au AFTER UPDATE ON tb_carriers FOR EACH ROW
BEGIN
  INSERT INTO tb_logs
    (table_name, table_operation, db_user, entity_id, operation_description, operation_date, operation_status)
  VALUES
    ('tb_carriers', 'Update', USER(), NEW.ID,
     CONCAT('Paqueteria actualizada. ID=', NEW.ID, ', nombre=', NEW.name, ', estado=', IF(NEW.status=b'1','activa','inactiva')), NOW(), b'1');
END;;

DROP TRIGGER IF EXISTS trg_tb_carriers_ad;;
CREATE TRIGGER trg_tb_carriers_ad AFTER DELETE ON tb_carriers FOR EACH ROW
BEGIN
  INSERT INTO tb_logs
    (table_name, table_operation, db_user, entity_id, operation_description, operation_date, operation_status)
  VALUES
    ('tb_carriers', 'Delete', USER(), OLD.ID,
     CONCAT('Paqueteria eliminada. ID=', OLD.ID, ', nombre=', OLD.name), NOW(), b'1');
END;;

-- ----------------------------------------------------------------------------
-- tb_shipments
-- ----------------------------------------------------------------------------
DROP TRIGGER IF EXISTS trg_tb_shipments_ai;;
CREATE TRIGGER trg_tb_shipments_ai AFTER INSERT ON tb_shipments FOR EACH ROW
BEGIN
  INSERT INTO tb_logs
    (table_name, table_operation, db_user, entity_id, operation_description, operation_date, operation_status)
  VALUES
    ('tb_shipments', 'Create', USER(), NEW.ID,
     CONCAT('Envio creado. ID=', NEW.ID, ', orden=', NEW.order_ID, ', guia=', NEW.tracking_number, ', estado=', NEW.status), NOW(), b'1');
END;;

DROP TRIGGER IF EXISTS trg_tb_shipments_au;;
CREATE TRIGGER trg_tb_shipments_au AFTER UPDATE ON tb_shipments FOR EACH ROW
BEGIN
  INSERT INTO tb_logs
    (table_name, table_operation, db_user, entity_id, operation_description, operation_date, operation_status)
  VALUES
    ('tb_shipments', 'Update', USER(), NEW.ID,
     CONCAT('Envio actualizado. ID=', NEW.ID, ', orden=', NEW.order_ID, ', guia=', NEW.tracking_number, ', estado=', NEW.status), NOW(), b'1');
END;;

DROP TRIGGER IF EXISTS trg_tb_shipments_ad;;
CREATE TRIGGER trg_tb_shipments_ad AFTER DELETE ON tb_shipments FOR EACH ROW
BEGIN
  INSERT INTO tb_logs
    (table_name, table_operation, db_user, entity_id, operation_description, operation_date, operation_status)
  VALUES
    ('tb_shipments', 'Delete', USER(), OLD.ID,
     CONCAT('Envio eliminado. ID=', OLD.ID, ', orden=', OLD.order_ID, ', guia=', OLD.tracking_number), NOW(), b'1');
END;;

-- ----------------------------------------------------------------------------
-- tb_reviews
-- ----------------------------------------------------------------------------
DROP TRIGGER IF EXISTS trg_tb_reviews_ai;;
CREATE TRIGGER trg_tb_reviews_ai AFTER INSERT ON tb_reviews FOR EACH ROW
BEGIN
  INSERT INTO tb_logs
    (table_name, table_operation, db_user, entity_id, operation_description, operation_date, operation_status)
  VALUES
    ('tb_reviews', 'Create', USER(), NEW.ID,
     CONCAT('Resena creada. ID=', NEW.ID, ', producto=', NEW.product_ID, ', usuario=', NEW.user_ID, ', calificacion=', NEW.rating), NOW(), b'1');
END;;

DROP TRIGGER IF EXISTS trg_tb_reviews_au;;
CREATE TRIGGER trg_tb_reviews_au AFTER UPDATE ON tb_reviews FOR EACH ROW
BEGIN
  INSERT INTO tb_logs
    (table_name, table_operation, db_user, entity_id, operation_description, operation_date, operation_status)
  VALUES
    ('tb_reviews', 'Update', USER(), NEW.ID,
     CONCAT('Resena actualizada. ID=', NEW.ID, ', producto=', NEW.product_ID, ', calificacion=', NEW.rating, ', estado=', IF(NEW.status=b'1','visible','oculta')), NOW(), b'1');
END;;

DROP TRIGGER IF EXISTS trg_tb_reviews_ad;;
CREATE TRIGGER trg_tb_reviews_ad AFTER DELETE ON tb_reviews FOR EACH ROW
BEGIN
  INSERT INTO tb_logs
    (table_name, table_operation, db_user, entity_id, operation_description, operation_date, operation_status)
  VALUES
    ('tb_reviews', 'Delete', USER(), OLD.ID,
     CONCAT('Resena eliminada. ID=', OLD.ID, ', producto=', OLD.product_ID, ', usuario=', OLD.user_ID), NOW(), b'1');
END;;

-- ----------------------------------------------------------------------------
-- tbd_users_wishlist_products
-- ----------------------------------------------------------------------------
DROP TRIGGER IF EXISTS trg_tbd_users_wishlist_products_ai;;
CREATE TRIGGER trg_tbd_users_wishlist_products_ai AFTER INSERT ON tbd_users_wishlist_products FOR EACH ROW
BEGIN
  INSERT INTO tb_logs
    (table_name, table_operation, db_user, entity_id, operation_description, operation_date, operation_status)
  VALUES
    ('tbd_users_wishlist_products', 'Create', USER(), NEW.product_ID,
     CONCAT('Producto agregado a lista de deseos. usuario=', NEW.user_ID, ', producto=', NEW.product_ID), NOW(), b'1');
END;;

DROP TRIGGER IF EXISTS trg_tbd_users_wishlist_products_au;;
CREATE TRIGGER trg_tbd_users_wishlist_products_au AFTER UPDATE ON tbd_users_wishlist_products FOR EACH ROW
BEGIN
  INSERT INTO tb_logs
    (table_name, table_operation, db_user, entity_id, operation_description, operation_date, operation_status)
  VALUES
    ('tbd_users_wishlist_products', 'Update', USER(), NEW.product_ID,
     CONCAT('Lista de deseos actualizada. usuario=', NEW.user_ID, ', producto=', NEW.product_ID, ', estado=', IF(NEW.status=b'1','activa','inactiva')), NOW(), b'1');
END;;

DROP TRIGGER IF EXISTS trg_tbd_users_wishlist_products_ad;;
CREATE TRIGGER trg_tbd_users_wishlist_products_ad AFTER DELETE ON tbd_users_wishlist_products FOR EACH ROW
BEGIN
  INSERT INTO tb_logs
    (table_name, table_operation, db_user, entity_id, operation_description, operation_date, operation_status)
  VALUES
    ('tbd_users_wishlist_products', 'Delete', USER(), OLD.product_ID,
     CONCAT('Producto retirado de lista de deseos. usuario=', OLD.user_ID, ', producto=', OLD.product_ID), NOW(), b'1');
END;;

DELIMITER ;

-- Verificacion: deben aparecer exactamente 72 triggers
SELECT COUNT(*) AS total_triggers
FROM information_schema.TRIGGERS
WHERE TRIGGER_SCHEMA = 'db_test';

SELECT EVENT_OBJECT_TABLE AS tabla, COUNT(*) AS triggers_por_tabla
FROM information_schema.TRIGGERS
WHERE TRIGGER_SCHEMA = 'db_test'
GROUP BY EVENT_OBJECT_TABLE
ORDER BY EVENT_OBJECT_TABLE;
