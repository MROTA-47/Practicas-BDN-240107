-- ============================================================================
-- PRACTICA 03 - POBLACION DE PRODUCTOS DEL VENDEDOR REMOTO seller1
-- Alumno: Rene David Cabrera Gonzalez | Matricula: 240107
-- ============================================================================
-- Se ejecuta con la cuenta remota seller1 (rol seller):
--   mysql -u seller1 -p -h 127.0.0.1 -P 40107 db_test
--   source scripts/10_poblacion_productos_seller1.sql
-- Genera 5,000 productos y los distribuye entre las 100 categorias.
-- ============================================================================

USE db_test;

CALL sp_generar_productos('seller1', 5000, 'S1', 500);

SELECT 'SELLER1_5000_PRODUCTOS_OK' AS resultado;

SELECT u.nick AS vendedor, COUNT(*) AS productos
FROM tbd_products_users_providers p
JOIN tb_users u ON u.ID = p.user_ID
WHERE u.nick = 'seller1'
GROUP BY u.nick;
