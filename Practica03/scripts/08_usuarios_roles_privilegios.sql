-- ============================================================================
-- PRACTICA 03 - USUARIOS REMOTOS, ROLES Y PRIVILEGIOS
-- Alumno: Rene David Cabrera Gonzalez | Matricula: 240107
-- Base: db_test | Instancia: 127.0.0.1:40107
-- ============================================================================
-- Los siete roles solicitados por la practica son:
--   superadmin, admin, support, seller, buyer, common_user, user_not_registered
-- Se crean cuentas reales de MySQL para cada rol, se asignan los privilegios
-- sobre las 24 tablas operativas y sobre las 25 vistas, y se establece el
-- rol predeterminado que se activa al iniciar cada conexion.
-- ============================================================================

-- ----------------------------------------------------------------------------
-- 1. Creacion de los siete roles
-- ----------------------------------------------------------------------------
CREATE ROLE IF NOT EXISTS 'superadmin';
CREATE ROLE IF NOT EXISTS 'admin';
CREATE ROLE IF NOT EXISTS 'support';
CREATE ROLE IF NOT EXISTS 'seller';
CREATE ROLE IF NOT EXISTS 'buyer';
CREATE ROLE IF NOT EXISTS 'common_user';
CREATE ROLE IF NOT EXISTS 'user_not_registered';

-- ----------------------------------------------------------------------------
-- 2. Cuentas de usuario remotas
-- ----------------------------------------------------------------------------
CREATE USER IF NOT EXISTS 'rene.cabrera'@'%' IDENTIFIED BY '240107';
CREATE USER IF NOT EXISTS 'marco.ramirez'@'%' IDENTIFIED BY 'qwerty123';
CREATE USER IF NOT EXISTS 'aaron'@'%' IDENTIFIED BY '240045';
CREATE USER IF NOT EXISTS 'seller1'@'%' IDENTIFIED BY '240108';
CREATE USER IF NOT EXISTS 'seller2'@'%' IDENTIFIED BY '240109';
CREATE USER IF NOT EXISTS 'karina.lopez'@'%' IDENTIFIED BY '240333';
CREATE USER IF NOT EXISTS 'paola.serrano'@'%' IDENTIFIED BY '240552';
CREATE USER IF NOT EXISTS 'invitado'@'%' IDENTIFIED BY '240000';

-- ----------------------------------------------------------------------------
-- 3. Privilegios de los roles administradores
-- ----------------------------------------------------------------------------
GRANT ALL PRIVILEGES ON *.* TO 'superadmin' WITH GRANT OPTION;
GRANT ALL PRIVILEGES ON db_test.* TO 'admin';

-- ----------------------------------------------------------------------------
-- 4. Rol SUPPORT: atencion a clientes, ordenes y envios (sin DELETE)
-- ----------------------------------------------------------------------------
GRANT SELECT ON db_test.* TO 'support';
GRANT INSERT, UPDATE ON db_test.tb_users TO 'support';
GRANT INSERT, UPDATE ON db_test.tb_people TO 'support';
GRANT INSERT, UPDATE ON db_test.tb_addresses TO 'support';
GRANT INSERT, UPDATE ON db_test.tbd_users_roles TO 'support';
GRANT INSERT, UPDATE ON db_test.tb_carts TO 'support';
GRANT INSERT, UPDATE ON db_test.tbd_carts_products TO 'support';
GRANT INSERT, UPDATE ON db_test.tb_orders TO 'support';
GRANT INSERT, UPDATE ON db_test.tbd_orders_products TO 'support';
GRANT INSERT, UPDATE ON db_test.tb_payments TO 'support';
GRANT INSERT, UPDATE ON db_test.tb_transactions TO 'support';
GRANT INSERT, UPDATE ON db_test.tb_shipments TO 'support';
GRANT INSERT, UPDATE ON db_test.tb_reviews TO 'support';
GRANT EXECUTE ON PROCEDURE db_test.sp_soft_delete_user TO 'support';
GRANT EXECUTE ON FUNCTION db_test.fn_edad TO 'support';
GRANT EXECUTE ON FUNCTION db_test.fn_categoria_total TO 'support';

-- ----------------------------------------------------------------------------
-- 5. Rol SELLER: catalogo, inventario, categorias y resenas
-- ----------------------------------------------------------------------------
GRANT SELECT ON db_test.tb_countries TO 'seller';
-- El vendedor solo requiere identificar su propia cuenta; se otorga a nivel
-- de columna para no exponer hashes de contrasena ni datos personales.
GRANT SELECT (ID, email, nick, status) ON db_test.tb_users TO 'seller';
GRANT SELECT ON db_test.tbc_categories TO 'seller';
GRANT SELECT ON db_test.tb_suppliers TO 'seller';
GRANT SELECT ON db_test.tb_products TO 'seller';
GRANT SELECT ON db_test.tbd_products_categories TO 'seller';
GRANT SELECT ON db_test.tbd_products_users_providers TO 'seller';
GRANT SELECT ON db_test.tb_warehouses TO 'seller';
GRANT SELECT ON db_test.tb_inventory TO 'seller';
GRANT SELECT ON db_test.tb_reviews TO 'seller';
GRANT SELECT ON db_test.tb_carriers TO 'seller';
GRANT SELECT ON db_test.tb_orders TO 'seller';
GRANT SELECT ON db_test.tbd_orders_products TO 'seller';
GRANT INSERT, UPDATE ON db_test.tb_products TO 'seller';
GRANT INSERT, UPDATE ON db_test.tbd_products_categories TO 'seller';
GRANT INSERT, UPDATE ON db_test.tbd_products_users_providers TO 'seller';
GRANT INSERT, UPDATE ON db_test.tb_inventory TO 'seller';
GRANT INSERT, UPDATE ON db_test.tb_reviews TO 'seller';
GRANT EXECUTE ON PROCEDURE db_test.sp_generar_productos TO 'seller';
GRANT EXECUTE ON PROCEDURE db_test.sp_insert_product TO 'seller';
GRANT EXECUTE ON PROCEDURE db_test.sp_actualizar_stock TO 'seller';
GRANT EXECUTE ON FUNCTION db_test.fn_categoria_total TO 'seller';
GRANT EXECUTE ON FUNCTION db_test.fn_valor_inventario TO 'seller';
GRANT EXECUTE ON FUNCTION db_test.fn_promedio_rating TO 'seller';
GRANT EXECUTE ON FUNCTION db_test.fn_sku TO 'seller';

-- ----------------------------------------------------------------------------
-- 6. Rol BUYER: compra completa (carrito, orden, pago, envio y resena)
-- ----------------------------------------------------------------------------
GRANT SELECT ON db_test.tb_countries TO 'buyer';
GRANT SELECT ON db_test.tbc_categories TO 'buyer';
GRANT SELECT ON db_test.tb_suppliers TO 'buyer';
GRANT SELECT ON db_test.tb_products TO 'buyer';
GRANT SELECT ON db_test.tbd_products_categories TO 'buyer';
GRANT SELECT ON db_test.tb_carriers TO 'buyer';
GRANT SELECT ON db_test.tb_reviews TO 'buyer';
GRANT SELECT ON db_test.tb_coupons TO 'buyer';
GRANT SELECT, INSERT, UPDATE, DELETE ON db_test.tb_addresses TO 'buyer';
GRANT SELECT, INSERT, UPDATE, DELETE ON db_test.tb_carts TO 'buyer';
GRANT SELECT, INSERT, UPDATE, DELETE ON db_test.tbd_carts_products TO 'buyer';
GRANT SELECT, INSERT, UPDATE, DELETE ON db_test.tb_orders TO 'buyer';
GRANT SELECT, INSERT, UPDATE, DELETE ON db_test.tbd_orders_products TO 'buyer';
GRANT SELECT, INSERT, UPDATE, DELETE ON db_test.tb_payments TO 'buyer';
GRANT SELECT, INSERT, UPDATE, DELETE ON db_test.tb_transactions TO 'buyer';
GRANT SELECT, INSERT, UPDATE, DELETE ON db_test.tb_shipments TO 'buyer';
GRANT SELECT, INSERT, UPDATE, DELETE ON db_test.tb_reviews TO 'buyer';
GRANT SELECT, INSERT, UPDATE, DELETE ON db_test.tbd_users_wishlist_products TO 'buyer';
GRANT EXECUTE ON FUNCTION db_test.fn_categoria_total TO 'buyer';
GRANT EXECUTE ON FUNCTION db_test.fn_valor_inventario TO 'buyer';
GRANT EXECUTE ON FUNCTION db_test.fn_promedio_rating TO 'buyer';

-- ----------------------------------------------------------------------------
-- 7. Rol COMMON_USER: usuario registrado sin modulo de pagos
-- ----------------------------------------------------------------------------
GRANT SELECT ON db_test.tb_countries TO 'common_user';
GRANT SELECT ON db_test.tbc_categories TO 'common_user';
GRANT SELECT ON db_test.tb_suppliers TO 'common_user';
GRANT SELECT ON db_test.tb_products TO 'common_user';
GRANT SELECT ON db_test.tbd_products_categories TO 'common_user';
GRANT SELECT ON db_test.tb_carriers TO 'common_user';
GRANT SELECT ON db_test.tb_reviews TO 'common_user';
GRANT SELECT ON db_test.tb_coupons TO 'common_user';
GRANT SELECT, INSERT, UPDATE, DELETE ON db_test.tb_addresses TO 'common_user';
GRANT SELECT, INSERT, UPDATE, DELETE ON db_test.tb_carts TO 'common_user';
GRANT SELECT, INSERT, UPDATE, DELETE ON db_test.tbd_carts_products TO 'common_user';
GRANT SELECT, INSERT, UPDATE, DELETE ON db_test.tbd_users_wishlist_products TO 'common_user';
GRANT SELECT, INSERT, UPDATE, DELETE ON db_test.tb_reviews TO 'common_user';
GRANT SELECT, INSERT, UPDATE, DELETE ON db_test.tb_orders TO 'common_user';
GRANT SELECT, INSERT, UPDATE, DELETE ON db_test.tbd_orders_products TO 'common_user';
GRANT EXECUTE ON FUNCTION db_test.fn_categoria_total TO 'common_user';
GRANT EXECUTE ON FUNCTION db_test.fn_valor_inventario TO 'common_user';
GRANT EXECUTE ON FUNCTION db_test.fn_promedio_rating TO 'common_user';

-- ----------------------------------------------------------------------------
-- 8. Rol USER_NOT_REGISTERED: visitante, solo catalogo publico
-- ----------------------------------------------------------------------------
GRANT SELECT ON db_test.tb_countries TO 'user_not_registered';
GRANT SELECT ON db_test.tbc_categories TO 'user_not_registered';
GRANT SELECT ON db_test.tb_suppliers TO 'user_not_registered';
GRANT SELECT ON db_test.tb_products TO 'user_not_registered';
GRANT SELECT ON db_test.tbd_products_categories TO 'user_not_registered';
GRANT SELECT ON db_test.tb_carriers TO 'user_not_registered';
GRANT SELECT ON db_test.tb_reviews TO 'user_not_registered';
GRANT EXECUTE ON FUNCTION db_test.fn_categoria_total TO 'user_not_registered';
GRANT EXECUTE ON FUNCTION db_test.fn_valor_inventario TO 'user_not_registered';
GRANT EXECUTE ON FUNCTION db_test.fn_promedio_rating TO 'user_not_registered';

-- ----------------------------------------------------------------------------
-- 9. Acceso a las 25 vistas de trazabilidad y de productos por categoria
-- ----------------------------------------------------------------------------
GRANT SELECT ON db_test.vw_trazabilidad_tb_countries TO 'seller';
GRANT SELECT ON db_test.vw_trazabilidad_tb_roles TO 'seller';
GRANT SELECT ON db_test.vw_trazabilidad_tb_users TO 'seller';
GRANT SELECT ON db_test.vw_trazabilidad_tb_people TO 'seller';
GRANT SELECT ON db_test.vw_trazabilidad_tbd_users_roles TO 'seller';
GRANT SELECT ON db_test.vw_trazabilidad_tb_addresses TO 'seller';
GRANT SELECT ON db_test.vw_trazabilidad_tbc_categories TO 'seller';
GRANT SELECT ON db_test.vw_trazabilidad_tb_suppliers TO 'seller';
GRANT SELECT ON db_test.vw_trazabilidad_tb_products TO 'seller';
GRANT SELECT ON db_test.vw_trazabilidad_tbd_products_categories TO 'seller';
GRANT SELECT ON db_test.vw_trazabilidad_tbd_products_users_providers TO 'seller';
GRANT SELECT ON db_test.vw_trazabilidad_tb_warehouses TO 'seller';
GRANT SELECT ON db_test.vw_trazabilidad_tb_inventory TO 'seller';
GRANT SELECT ON db_test.vw_trazabilidad_tb_carts TO 'seller';
GRANT SELECT ON db_test.vw_trazabilidad_tbd_carts_products TO 'seller';
GRANT SELECT ON db_test.vw_trazabilidad_tb_coupons TO 'seller';
GRANT SELECT ON db_test.vw_trazabilidad_tb_orders TO 'seller';
GRANT SELECT ON db_test.vw_trazabilidad_tbd_orders_products TO 'seller';
GRANT SELECT ON db_test.vw_trazabilidad_tb_payments TO 'seller';
GRANT SELECT ON db_test.vw_trazabilidad_tb_transactions TO 'seller';
GRANT SELECT ON db_test.vw_trazabilidad_tb_carriers TO 'seller';
GRANT SELECT ON db_test.vw_trazabilidad_tb_shipments TO 'seller';
GRANT SELECT ON db_test.vw_trazabilidad_tb_reviews TO 'seller';
GRANT SELECT ON db_test.vw_trazabilidad_tbd_users_wishlist_products TO 'seller';
GRANT SELECT ON db_test.vw_productos_por_categoria TO 'seller';
GRANT SELECT ON db_test.vw_trazabilidad_tb_countries TO 'buyer';
GRANT SELECT ON db_test.vw_trazabilidad_tb_roles TO 'buyer';
GRANT SELECT ON db_test.vw_trazabilidad_tb_users TO 'buyer';
GRANT SELECT ON db_test.vw_trazabilidad_tb_people TO 'buyer';
GRANT SELECT ON db_test.vw_trazabilidad_tbd_users_roles TO 'buyer';
GRANT SELECT ON db_test.vw_trazabilidad_tb_addresses TO 'buyer';
GRANT SELECT ON db_test.vw_trazabilidad_tbc_categories TO 'buyer';
GRANT SELECT ON db_test.vw_trazabilidad_tb_suppliers TO 'buyer';
GRANT SELECT ON db_test.vw_trazabilidad_tb_products TO 'buyer';
GRANT SELECT ON db_test.vw_trazabilidad_tbd_products_categories TO 'buyer';
GRANT SELECT ON db_test.vw_trazabilidad_tbd_products_users_providers TO 'buyer';
GRANT SELECT ON db_test.vw_trazabilidad_tb_warehouses TO 'buyer';
GRANT SELECT ON db_test.vw_trazabilidad_tb_inventory TO 'buyer';
GRANT SELECT ON db_test.vw_trazabilidad_tb_carts TO 'buyer';
GRANT SELECT ON db_test.vw_trazabilidad_tbd_carts_products TO 'buyer';
GRANT SELECT ON db_test.vw_trazabilidad_tb_coupons TO 'buyer';
GRANT SELECT ON db_test.vw_trazabilidad_tb_orders TO 'buyer';
GRANT SELECT ON db_test.vw_trazabilidad_tbd_orders_products TO 'buyer';
GRANT SELECT ON db_test.vw_trazabilidad_tb_payments TO 'buyer';
GRANT SELECT ON db_test.vw_trazabilidad_tb_transactions TO 'buyer';
GRANT SELECT ON db_test.vw_trazabilidad_tb_carriers TO 'buyer';
GRANT SELECT ON db_test.vw_trazabilidad_tb_shipments TO 'buyer';
GRANT SELECT ON db_test.vw_trazabilidad_tb_reviews TO 'buyer';
GRANT SELECT ON db_test.vw_trazabilidad_tbd_users_wishlist_products TO 'buyer';
GRANT SELECT ON db_test.vw_productos_por_categoria TO 'buyer';
GRANT SELECT ON db_test.vw_trazabilidad_tb_countries TO 'common_user';
GRANT SELECT ON db_test.vw_trazabilidad_tb_roles TO 'common_user';
GRANT SELECT ON db_test.vw_trazabilidad_tb_users TO 'common_user';
GRANT SELECT ON db_test.vw_trazabilidad_tb_people TO 'common_user';
GRANT SELECT ON db_test.vw_trazabilidad_tbd_users_roles TO 'common_user';
GRANT SELECT ON db_test.vw_trazabilidad_tb_addresses TO 'common_user';
GRANT SELECT ON db_test.vw_trazabilidad_tbc_categories TO 'common_user';
GRANT SELECT ON db_test.vw_trazabilidad_tb_suppliers TO 'common_user';
GRANT SELECT ON db_test.vw_trazabilidad_tb_products TO 'common_user';
GRANT SELECT ON db_test.vw_trazabilidad_tbd_products_categories TO 'common_user';
GRANT SELECT ON db_test.vw_trazabilidad_tbd_products_users_providers TO 'common_user';
GRANT SELECT ON db_test.vw_trazabilidad_tb_warehouses TO 'common_user';
GRANT SELECT ON db_test.vw_trazabilidad_tb_inventory TO 'common_user';
GRANT SELECT ON db_test.vw_trazabilidad_tb_carts TO 'common_user';
GRANT SELECT ON db_test.vw_trazabilidad_tbd_carts_products TO 'common_user';
GRANT SELECT ON db_test.vw_trazabilidad_tb_coupons TO 'common_user';
GRANT SELECT ON db_test.vw_trazabilidad_tb_orders TO 'common_user';
GRANT SELECT ON db_test.vw_trazabilidad_tbd_orders_products TO 'common_user';
GRANT SELECT ON db_test.vw_trazabilidad_tb_payments TO 'common_user';
GRANT SELECT ON db_test.vw_trazabilidad_tb_transactions TO 'common_user';
GRANT SELECT ON db_test.vw_trazabilidad_tb_carriers TO 'common_user';
GRANT SELECT ON db_test.vw_trazabilidad_tb_shipments TO 'common_user';
GRANT SELECT ON db_test.vw_trazabilidad_tb_reviews TO 'common_user';
GRANT SELECT ON db_test.vw_trazabilidad_tbd_users_wishlist_products TO 'common_user';
GRANT SELECT ON db_test.vw_productos_por_categoria TO 'common_user';
GRANT SELECT ON db_test.vw_trazabilidad_tb_countries TO 'user_not_registered';
GRANT SELECT ON db_test.vw_trazabilidad_tb_roles TO 'user_not_registered';
GRANT SELECT ON db_test.vw_trazabilidad_tb_users TO 'user_not_registered';
GRANT SELECT ON db_test.vw_trazabilidad_tb_people TO 'user_not_registered';
GRANT SELECT ON db_test.vw_trazabilidad_tbd_users_roles TO 'user_not_registered';
GRANT SELECT ON db_test.vw_trazabilidad_tb_addresses TO 'user_not_registered';
GRANT SELECT ON db_test.vw_trazabilidad_tbc_categories TO 'user_not_registered';
GRANT SELECT ON db_test.vw_trazabilidad_tb_suppliers TO 'user_not_registered';
GRANT SELECT ON db_test.vw_trazabilidad_tb_products TO 'user_not_registered';
GRANT SELECT ON db_test.vw_trazabilidad_tbd_products_categories TO 'user_not_registered';
GRANT SELECT ON db_test.vw_trazabilidad_tbd_products_users_providers TO 'user_not_registered';
GRANT SELECT ON db_test.vw_trazabilidad_tb_warehouses TO 'user_not_registered';
GRANT SELECT ON db_test.vw_trazabilidad_tb_inventory TO 'user_not_registered';
GRANT SELECT ON db_test.vw_trazabilidad_tb_carts TO 'user_not_registered';
GRANT SELECT ON db_test.vw_trazabilidad_tbd_carts_products TO 'user_not_registered';
GRANT SELECT ON db_test.vw_trazabilidad_tb_coupons TO 'user_not_registered';
GRANT SELECT ON db_test.vw_trazabilidad_tb_orders TO 'user_not_registered';
GRANT SELECT ON db_test.vw_trazabilidad_tbd_orders_products TO 'user_not_registered';
GRANT SELECT ON db_test.vw_trazabilidad_tb_payments TO 'user_not_registered';
GRANT SELECT ON db_test.vw_trazabilidad_tb_transactions TO 'user_not_registered';
GRANT SELECT ON db_test.vw_trazabilidad_tb_carriers TO 'user_not_registered';
GRANT SELECT ON db_test.vw_trazabilidad_tb_shipments TO 'user_not_registered';
GRANT SELECT ON db_test.vw_trazabilidad_tb_reviews TO 'user_not_registered';
GRANT SELECT ON db_test.vw_trazabilidad_tbd_users_wishlist_products TO 'user_not_registered';
GRANT SELECT ON db_test.vw_productos_por_categoria TO 'user_not_registered';

-- ----------------------------------------------------------------------------
-- 10. Asignacion de roles y rol predeterminado
-- ----------------------------------------------------------------------------
GRANT 'superadmin' TO 'rene.cabrera'@'%';
GRANT 'admin' TO 'marco.ramirez'@'%';
GRANT 'support' TO 'aaron'@'%';
GRANT 'seller' TO 'seller1'@'%';
GRANT 'seller' TO 'seller2'@'%';
GRANT 'buyer' TO 'karina.lopez'@'%';
GRANT 'common_user' TO 'paola.serrano'@'%';
GRANT 'user_not_registered' TO 'invitado'@'%';
SET DEFAULT ROLE 'superadmin' TO 'rene.cabrera'@'%';
SET DEFAULT ROLE 'admin' TO 'marco.ramirez'@'%';
SET DEFAULT ROLE 'support' TO 'aaron'@'%';
SET DEFAULT ROLE 'seller' TO 'seller1'@'%';
SET DEFAULT ROLE 'seller' TO 'seller2'@'%';
SET DEFAULT ROLE 'buyer' TO 'karina.lopez'@'%';
SET DEFAULT ROLE 'common_user' TO 'paola.serrano'@'%';
SET DEFAULT ROLE 'user_not_registered' TO 'invitado'@'%';

-- ----------------------------------------------------------------------------
-- 11. Verificacion de la configuracion
-- ----------------------------------------------------------------------------
SELECT 'USUARIOS_ROLES_PRIVILEGIOS_OK' AS resultado;
SELECT User, Host FROM mysql.user WHERE User IN (
  'rene.cabrera',
  'marco.ramirez',
  'aaron',
  'seller1',
  'seller2',
  'karina.lopez',
  'paola.serrano',
  'invitado');

SELECT FROM_USER, FROM_HOST, TO_USER, TO_HOST
FROM mysql.role_edges
WHERE TO_USER IN ('rene.cabrera','marco.ramirez','aaron','seller1','seller2','karina.lopez','paola.serrano','invitado')
ORDER BY TO_USER;

SELECT USER, HOST, DEFAULT_ROLE_USER, DEFAULT_ROLE_HOST
FROM mysql.default_roles
ORDER BY USER;

SELECT ROUTINE_NAME, ROUTINE_TYPE
FROM information_schema.ROUTINES
WHERE ROUTINE_SCHEMA = 'db_test'
ORDER BY ROUTINE_TYPE, ROUTINE_NAME;
