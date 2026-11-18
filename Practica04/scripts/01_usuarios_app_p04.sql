-- ============================================================================
-- PRACTICA 04 - USUARIOS DE CONEXION Y PRIVILEGIOS
-- Alumno: Rene David Cabrera Gonzalez | Matricula: 240107
-- Base: db_test_p04
-- ============================================================================
-- Se crean dos cuentas de aplicacion: AppWeb y AppMobile. Ambas reciben el
-- rol tecnico app_ecommerce, que solo permite SELECT y EXECUTE sobre la base,
-- mas los DML necesarios para ejecutar los procesos de compra.
--
-- El rol de negocio buyer se activa en tbd_users_roles cuando el pago es
-- autorizado; no se debe confundir con el rol tecnico de conexion.
-- ============================================================================

CREATE ROLE IF NOT EXISTS 'app_ecommerce';

GRANT SELECT, EXECUTE ON db_test_p04.* TO 'app_ecommerce';

GRANT INSERT, UPDATE, DELETE ON db_test_p04.tb_users TO 'app_ecommerce';
GRANT INSERT, UPDATE, DELETE ON db_test_p04.tb_people TO 'app_ecommerce';
GRANT INSERT, UPDATE, DELETE ON db_test_p04.tbd_users_roles TO 'app_ecommerce';
GRANT INSERT, UPDATE, DELETE ON db_test_p04.tb_addresses TO 'app_ecommerce';
GRANT INSERT, UPDATE, DELETE ON db_test_p04.tb_carts TO 'app_ecommerce';
GRANT INSERT, UPDATE, DELETE ON db_test_p04.tbd_carts_products TO 'app_ecommerce';
GRANT INSERT, UPDATE, DELETE ON db_test_p04.tb_orders TO 'app_ecommerce';
GRANT INSERT, UPDATE, DELETE ON db_test_p04.tbd_orders_products TO 'app_ecommerce';
GRANT INSERT, UPDATE, DELETE ON db_test_p04.tb_payments TO 'app_ecommerce';
GRANT INSERT, UPDATE, DELETE ON db_test_p04.tb_transactions TO 'app_ecommerce';
GRANT INSERT, UPDATE, DELETE ON db_test_p04.tb_shipments TO 'app_ecommerce';
GRANT INSERT, UPDATE, DELETE ON db_test_p04.tb_coupons TO 'app_ecommerce';
GRANT INSERT, UPDATE, DELETE ON db_test_p04.tb_inventory TO 'app_ecommerce';
GRANT INSERT, UPDATE, DELETE ON db_test_p04.tb_products TO 'app_ecommerce';

GRANT INSERT, UPDATE, DELETE ON db_test_p04.tb_payment_methods TO 'app_ecommerce';
GRANT INSERT, UPDATE, DELETE ON db_test_p04.tb_payment_installments TO 'app_ecommerce';
GRANT INSERT, UPDATE, DELETE ON db_test_p04.tb_claims TO 'app_ecommerce';
GRANT INSERT, UPDATE, DELETE ON db_test_p04.tb_claim_items TO 'app_ecommerce';
GRANT INSERT, UPDATE, DELETE ON db_test_p04.tb_reshipments TO 'app_ecommerce';
GRANT INSERT, UPDATE, DELETE ON db_test_p04.tb_shipment_events TO 'app_ecommerce';
GRANT INSERT, UPDATE, DELETE ON db_test_p04.tb_order_adjustments TO 'app_ecommerce';
GRANT INSERT, UPDATE, DELETE ON db_test_p04.tb_refunds TO 'app_ecommerce';
GRANT INSERT, UPDATE, DELETE ON db_test_p04.tb_coupon_redemptions TO 'app_ecommerce';
GRANT INSERT, UPDATE, DELETE ON db_test_p04.tb_p04_runs TO 'app_ecommerce';

CREATE USER IF NOT EXISTS 'AppWeb'@'%' IDENTIFIED BY 'AppWeb#240107';
CREATE USER IF NOT EXISTS 'AppMobile'@'%' IDENTIFIED BY 'AppMobile#240107';

ALTER USER 'AppWeb'@'%' IDENTIFIED BY 'AppWeb#240107';
ALTER USER 'AppMobile'@'%' IDENTIFIED BY 'AppMobile#240107';

GRANT 'app_ecommerce' TO 'AppWeb'@'%';
GRANT 'app_ecommerce' TO 'AppMobile'@'%';

SET DEFAULT ROLE 'app_ecommerce' TO 'AppWeb'@'%';
SET DEFAULT ROLE 'app_ecommerce' TO 'AppMobile'@'%';

FLUSH PRIVILEGES;

SELECT 'USUARIOS_APP_P04_OK' AS resultado;
SHOW GRANTS FOR 'AppWeb'@'%';
SHOW GRANTS FOR 'AppMobile'@'%';
