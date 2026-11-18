-- ============================================================================
-- PRACTICA 04 - EVIDENCIA DE CONEXIONES Y PRIVILEGIOS
-- Alumno: Rene David Cabrera Gonzalez | Matricula: 240107
-- Base: db_test_p04
-- ============================================================================
-- Se ejecuta como root para poder consultar mysql.user y los grants.
-- ============================================================================

USE db_test_p04;

SELECT 'CUENTAS DE APLICACION' AS seccion;
SELECT user, host, plugin
FROM mysql.user
WHERE user IN ('AppWeb', 'AppMobile')
ORDER BY user;

SELECT 'PRIVILEGIOS DE AppWeb' AS seccion;
SHOW GRANTS FOR 'AppWeb'@'%';

SELECT 'PRIVILEGIOS DE AppMobile' AS seccion;
SHOW GRANTS FOR 'AppMobile'@'%';

SELECT 'PRIVILEGIOS DEL ROL app_ecommerce' AS seccion;
SHOW GRANTS FOR 'app_ecommerce'@'%';

SELECT 'ROLES TECNICOS Y DE NEGOCIO' AS seccion;
SELECT ID, name, description FROM tb_roles ORDER BY ID;

SELECT 'CORRIDAS P04 Y CONEXION UTILIZADA' AS seccion;
SELECT case_number, run_code, db_user, status, started_at, finished_at
FROM tb_p04_runs
ORDER BY ID;

SELECT 'AUDITORIA POR USUARIO DE CONEXION' AS seccion;
SELECT db_user, COUNT(*) AS registros,
       MIN(operation_date) AS primer_registro,
       MAX(operation_date) AS ultimo_registro
FROM tb_logs
WHERE db_user IN ('AppWeb@localhost', 'AppMobile@localhost')
GROUP BY db_user
ORDER BY db_user;
