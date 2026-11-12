-- ============================================================================
-- PRACTICA 03 - POBLACION DE PRODUCTOS DEL VENDEDOR REMOTO seller2
-- Alumno: Rene David Cabrera Gonzalez | Matricula: 240107
-- ============================================================================
-- Se ejecuta con la cuenta remota seller2 (rol seller):
--   mysql -u seller2 -p -h 127.0.0.1 -P 40107 db_test
--   source scripts/11_poblacion_productos_seller2.sql
-- Genera 2,000 productos y los distribuye entre las 100 categorias.
-- ============================================================================

USE db_test;

CALL sp_generar_productos('seller2', 2000, 'S2', 500);

SELECT 'SELLER2_2000_PRODUCTOS_OK' AS resultado;

SELECT u.nick AS vendedor, COUNT(*) AS productos
FROM tbd_products_users_providers p
JOIN tb_users u ON u.ID = p.user_ID
WHERE u.nick = 'seller2'
GROUP BY u.nick;
