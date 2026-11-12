-- ============================================================================
-- PRACTICA 03 - SIMULACION MASIVA DE USUARIOS (7,500 REGISTROS)
-- Alumno: Rene David Cabrera Gonzalez | Matricula: 240107
-- ============================================================================
-- Este script se ejecuta con la cuenta remota rene.cabrera (rol superadmin):
--   mysql -u rene.cabrera -p -h 127.0.0.1 -P 40107 db_test
--   source scripts/09_simulacion_usuarios_7500.sql
--
-- Escenarios solicitados:
--   Test 1: 500 usuarios masculinos originarios de Estados Unidos.
--   Test 2: 2,000 usuarios de diferentes paises con edad entre 19 y 35.
--   Test 3: 5,000 usuarios con 80% de cuentas activas y 20% inactivas.
-- Total acumulado: 7,500 usuarios simulados + sus 7,500 datos personales.
-- ============================================================================

USE db_test;

-- ----------------------------------------------------------------------------
-- Test 1: 500 usuarios de genero masculino, originarios de Estados Unidos.
-- Todas las cuentas quedan activas (probabilidad 100%).
-- ----------------------------------------------------------------------------
CALL sp_simular_usuarios(
  500,                -- cantidad obligatoria
  'M',                -- genero fijo
  'Estados Unidos',   -- pais fijo
  18,                 -- edad minima
  65,                 -- edad maxima
  100,                -- probabilidad de cuenta activa
  500                 -- lote de COMMIT
);

-- ----------------------------------------------------------------------------
-- Test 2: 2,000 usuarios de diferentes paises, con edades entre 19 y 35.
-- El genero y el pais se generan al azar (comodines NULL / 'Todos').
-- ----------------------------------------------------------------------------
CALL sp_simular_usuarios(
  2000,
  NULL,               -- genero comodin
  'Todos',            -- pais comodin
  19,
  35,
  90,
  500
);

-- ----------------------------------------------------------------------------
-- Test 3: 5,000 usuarios con probabilidad del 80% de cuentas activas (b'1')
-- y 20% de cuentas inactivas (b'0'). Edad y pais son comodines.
-- ----------------------------------------------------------------------------
CALL sp_simular_usuarios(
  5000,
  NULL,               -- genero comodin
  'Todos',            -- pais comodin
  18,
  65,
  80,                 -- 80% activos / 20% inactivos
  500
);

-- ----------------------------------------------------------------------------
-- Resumen final de la simulacion
-- ----------------------------------------------------------------------------
SELECT 'SIMULACION_7500_USUARIOS_OK' AS resultado;

SELECT
  COUNT(*) AS usuarios_simulados,
  SUM(status = b'1') AS activos,
  SUM(status = b'0') AS inactivos,
  ROUND(SUM(status = b'1') * 100.0 / COUNT(*), 2) AS porcentaje_activos,
  ROUND(SUM(status = b'0') * 100.0 / COUNT(*), 2) AS porcentaje_inactivos
FROM tb_users
WHERE nick LIKE 'sim%';

-- Desglose por escenario (los IDs son consecutivos porque la simulacion
-- arranca despues de las 8 cuentas base).
SELECT
  CASE
    WHEN ID BETWEEN 9 AND 508     THEN 'Test 1: 500 hombres de EUA'
    WHEN ID BETWEEN 509 AND 2508  THEN 'Test 2: 2,000 mixtos de 19 a 35 anos'
    WHEN ID BETWEEN 2509 AND 7508 THEN 'Test 3: 5,000 con 80/20'
  END AS escenario,
  COUNT(*) AS total,
  SUM(status = b'1') AS activos,
  SUM(status = b'0') AS inactivos,
  ROUND(SUM(status = b'1') * 100.0 / COUNT(*), 2) AS porcentaje_activos
FROM tb_users
WHERE nick LIKE 'sim%'
GROUP BY escenario
ORDER BY MIN(ID);

SELECT
  p.gender AS genero,
  COUNT(*) AS total
FROM tb_users u
JOIN tb_people p ON p.user_ID = u.ID
WHERE u.nick LIKE 'sim%'
GROUP BY p.gender
ORDER BY total DESC;

SELECT
  c.name AS pais,
  COUNT(*) AS total
FROM tb_users u
JOIN tb_people p ON p.user_ID = u.ID
JOIN tb_countries c ON c.ID = p.country_ID
WHERE u.nick LIKE 'sim%'
GROUP BY c.name
ORDER BY total DESC
LIMIT 15;

SELECT
  MIN(fn_edad(p.birth_date)) AS edad_minima,
  ROUND(AVG(fn_edad(p.birth_date)), 1) AS edad_promedio,
  MAX(fn_edad(p.birth_date)) AS edad_maxima
FROM tb_users u
JOIN tb_people p ON p.user_ID = u.ID
WHERE u.nick LIKE 'sim%';
