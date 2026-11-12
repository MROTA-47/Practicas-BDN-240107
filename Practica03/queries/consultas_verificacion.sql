-- ============================================================================
-- PRACTICA 03 - CONSULTAS SQL DE VERIFICACION Y VALIDACION
-- Alumno: Rene David Cabrera Gonzalez | Matricula: 240107
-- Base: db_test | Instancia: 127.0.0.1:40107 | MySQL 8.0.36
-- ============================================================================
-- Se ejecuta con una cuenta administradora:
--   mysql -u root -p -h 127.0.0.1 -P 40107 --default-character-set=utf8mb4
--   source queries/consultas_verificacion.sql
--
-- Cada bloque corresponde a un punto del apartado 8 del documento de la
-- practica y deja evidencia numerica del estado final de la base.
-- ============================================================================

USE db_test;

-- ============================================================================
-- 1. OBJETOS DE LA BASE: tablas, triggers, vistas, rutinas, eventos y llaves
-- ============================================================================
SELECT '1.1 CONTEO GLOBAL DE OBJETOS' AS bloque;

SELECT
  (SELECT COUNT(*) FROM information_schema.TABLES
    WHERE TABLE_SCHEMA = 'db_test' AND TABLE_TYPE = 'BASE TABLE')       AS tablas,
  (SELECT COUNT(*) FROM information_schema.TRIGGERS
    WHERE TRIGGER_SCHEMA = 'db_test')                                   AS triggers,
  (SELECT COUNT(*) FROM information_schema.VIEWS
    WHERE TABLE_SCHEMA = 'db_test')                                     AS vistas,
  (SELECT COUNT(*) FROM information_schema.ROUTINES
    WHERE ROUTINE_SCHEMA = 'db_test' AND ROUTINE_TYPE = 'PROCEDURE')     AS procedimientos,
  (SELECT COUNT(*) FROM information_schema.ROUTINES
    WHERE ROUTINE_SCHEMA = 'db_test' AND ROUTINE_TYPE = 'FUNCTION')      AS funciones,
  (SELECT COUNT(*) FROM information_schema.EVENTS
    WHERE EVENT_SCHEMA = 'db_test')                                     AS eventos,
  (SELECT COUNT(*) FROM information_schema.KEY_COLUMN_USAGE
    WHERE TABLE_SCHEMA = 'db_test' AND REFERENCED_TABLE_NAME IS NOT NULL) AS llaves_foraneas;

SELECT '1.2 TRIGGERS POR TABLA (deben ser 3: Create, Update y Delete)' AS bloque;

SELECT EVENT_OBJECT_TABLE AS tabla,
       SUM(EVENT_MANIPULATION = 'INSERT') AS create_,
       SUM(EVENT_MANIPULATION = 'UPDATE') AS update_,
       SUM(EVENT_MANIPULATION = 'DELETE') AS delete_,
       COUNT(*) AS total
FROM information_schema.TRIGGERS
WHERE TRIGGER_SCHEMA = 'db_test'
GROUP BY EVENT_OBJECT_TABLE
ORDER BY EVENT_OBJECT_TABLE;

SELECT '1.3 VISTAS DISPONIBLES' AS bloque;

SELECT TABLE_NAME AS vista
FROM information_schema.VIEWS
WHERE TABLE_SCHEMA = 'db_test'
ORDER BY TABLE_NAME;

SELECT '1.4 RUTINAS Y EVENTOS' AS bloque;

SELECT ROUTINE_TYPE, ROUTINE_NAME
FROM information_schema.ROUTINES
WHERE ROUTINE_SCHEMA = 'db_test'
ORDER BY ROUTINE_TYPE, ROUTINE_NAME;

SELECT EVENT_NAME, STATUS, INTERVAL_VALUE, INTERVAL_FIELD
FROM information_schema.EVENTS
WHERE EVENT_SCHEMA = 'db_test'
ORDER BY EVENT_NAME;

-- ============================================================================
-- 2. CONTEOS EXACTOS DE REGISTROS POR TABLA (25 TABLAS)
-- ============================================================================
SELECT '2. CONTEO DE REGISTROS POR TABLA' AS bloque;

SELECT 'tb_countries' AS tabla, COUNT(*) AS registros FROM tb_countries
UNION ALL SELECT 'tb_roles', COUNT(*) FROM tb_roles
UNION ALL SELECT 'tb_users', COUNT(*) FROM tb_users
UNION ALL SELECT 'tb_people', COUNT(*) FROM tb_people
UNION ALL SELECT 'tbd_users_roles', COUNT(*) FROM tbd_users_roles
UNION ALL SELECT 'tb_addresses', COUNT(*) FROM tb_addresses
UNION ALL SELECT 'tbc_categories', COUNT(*) FROM tbc_categories
UNION ALL SELECT 'tb_suppliers', COUNT(*) FROM tb_suppliers
UNION ALL SELECT 'tb_products', COUNT(*) FROM tb_products
UNION ALL SELECT 'tbd_products_categories', COUNT(*) FROM tbd_products_categories
UNION ALL SELECT 'tbd_products_users_providers', COUNT(*) FROM tbd_products_users_providers
UNION ALL SELECT 'tb_warehouses', COUNT(*) FROM tb_warehouses
UNION ALL SELECT 'tb_inventory', COUNT(*) FROM tb_inventory
UNION ALL SELECT 'tb_carts', COUNT(*) FROM tb_carts
UNION ALL SELECT 'tbd_carts_products', COUNT(*) FROM tbd_carts_products
UNION ALL SELECT 'tb_coupons', COUNT(*) FROM tb_coupons
UNION ALL SELECT 'tb_orders', COUNT(*) FROM tb_orders
UNION ALL SELECT 'tbd_orders_products', COUNT(*) FROM tbd_orders_products
UNION ALL SELECT 'tb_payments', COUNT(*) FROM tb_payments
UNION ALL SELECT 'tb_transactions', COUNT(*) FROM tb_transactions
UNION ALL SELECT 'tb_carriers', COUNT(*) FROM tb_carriers
UNION ALL SELECT 'tb_shipments', COUNT(*) FROM tb_shipments
UNION ALL SELECT 'tb_reviews', COUNT(*) FROM tb_reviews
UNION ALL SELECT 'tbd_users_wishlist_products', COUNT(*) FROM tbd_users_wishlist_products
UNION ALL SELECT 'tb_logs', COUNT(*) FROM tb_logs;

-- ============================================================================
-- 3. VALIDACION DE LOS 7,500 USUARIOS SIMULADOS
-- ============================================================================
SELECT '3.1 TOTAL DE USUARIOS Y RELACION tb_users / tb_people' AS bloque;

SELECT
  (SELECT COUNT(*) FROM tb_users WHERE nick LIKE 'sim%')                 AS usuarios_simulados,
  (SELECT COUNT(*) FROM tb_users u
     JOIN tb_people p ON p.user_ID = u.ID
    WHERE u.nick LIKE 'sim%')                                            AS usuarios_con_persona,
  (SELECT COUNT(*) FROM tb_users u
     LEFT JOIN tb_people p ON p.user_ID = u.ID
    WHERE u.nick LIKE 'sim%' AND p.ID IS NULL)                           AS usuarios_sin_persona,
  (SELECT COUNT(*) FROM tb_people p
     LEFT JOIN tb_users u ON u.ID = p.user_ID
    WHERE u.ID IS NULL)                                                   AS personas_huerfanas;

SELECT '3.2 VALIDACION POR ESCENARIO DE PRUEBA' AS bloque;

SELECT
  'Test 1: 500 hombres de EUA' AS escenario,
  COUNT(*) AS total,
  SUM(p.gender = 'M') AS masculinos,
  SUM(c.name = 'Estados Unidos') AS de_estados_unidos,
  COUNT(DISTINCT c.name) AS paises_distintos,
  SUM(u.status + 0) AS activos,
  MIN(fn_edad(p.birth_date)) AS edad_minima,
  MAX(fn_edad(p.birth_date)) AS edad_maxima
FROM tb_users u
JOIN tb_people p ON p.user_ID = u.ID
JOIN tb_countries c ON c.ID = p.country_ID
WHERE u.ID BETWEEN 9 AND 508
UNION ALL
SELECT
  'Test 2: 2,000 mixtos de 19 a 35 anos',
  COUNT(*),
  SUM(p.gender = 'M'),
  SUM(c.name = 'Estados Unidos'),
  COUNT(DISTINCT c.name),
  SUM(u.status + 0),
  MIN(fn_edad(p.birth_date)),
  MAX(fn_edad(p.birth_date))
FROM tb_users u
JOIN tb_people p ON p.user_ID = u.ID
JOIN tb_countries c ON c.ID = p.country_ID
WHERE u.ID BETWEEN 509 AND 2508
UNION ALL
SELECT
  'Test 3: 5,000 con probabilidad 80/20',
  COUNT(*),
  SUM(p.gender = 'M'),
  SUM(c.name = 'Estados Unidos'),
  COUNT(DISTINCT c.name),
  SUM(u.status + 0),
  MIN(fn_edad(p.birth_date)),
  MAX(fn_edad(p.birth_date))
FROM tb_users u
JOIN tb_people p ON p.user_ID = u.ID
JOIN tb_countries c ON c.ID = p.country_ID
WHERE u.ID BETWEEN 2509 AND 7508;

SELECT '3.3 PROPORCION DE CUENTAS ACTIVAS E INACTIVAS (Test 3)' AS bloque;

SELECT
  COUNT(*) AS total_test3,
  SUM(status = b'1') AS activos,
  SUM(status = b'0') AS inactivos,
  ROUND(SUM(status = b'1') * 100.0 / COUNT(*), 2) AS porcentaje_activos,
  ROUND(SUM(status = b'0') * 100.0 / COUNT(*), 2) AS porcentaje_inactivos
FROM tb_users
WHERE ID BETWEEN 2509 AND 7508;

SELECT '3.4 DISTRIBUCION POR GENERO, PAIS Y EDAD' AS bloque;

SELECT p.gender AS genero, COUNT(*) AS total
FROM tb_users u
JOIN tb_people p ON p.user_ID = u.ID
WHERE u.nick LIKE 'sim%'
GROUP BY p.gender
ORDER BY total DESC;

SELECT c.name AS pais, COUNT(*) AS total
FROM tb_users u
JOIN tb_people p ON p.user_ID = u.ID
JOIN tb_countries c ON c.ID = p.country_ID
WHERE u.nick LIKE 'sim%'
GROUP BY c.name
ORDER BY total DESC
LIMIT 10;

SELECT MIN(fn_edad(p.birth_date)) AS edad_minima,
       ROUND(AVG(fn_edad(p.birth_date)), 1) AS edad_promedio,
       MAX(fn_edad(p.birth_date)) AS edad_maxima
FROM tb_users u
JOIN tb_people p ON p.user_ID = u.ID
WHERE u.nick LIKE 'sim%';

-- ============================================================================
-- 4. VALIDACION DE LOS 7,000 PRODUCTOS Y SU DISTRIBUCION
-- ============================================================================
SELECT '4.1 TOTAL DE PRODUCTOS Y REPARTO POR VENDEDOR REMOTO' AS bloque;

SELECT u.nick AS vendedor, COUNT(*) AS productos,
       SUM(p.status = b'1') AS activos,
       SUM(p.status = b'0') AS descontinuados,
       ROUND(AVG(p.price), 2) AS precio_promedio,
       SUM(p.stock) AS existencias
FROM tbd_products_users_providers pup
JOIN tb_users u ON u.ID = pup.user_ID
JOIN tb_products p ON p.ID = pup.product_ID
GROUP BY u.nick
ORDER BY productos DESC;

SELECT COUNT(*) AS productos_totales,
       SUM(status = b'1') AS activos,
       SUM(status = b'0') AS descontinuados,
       ROUND(SUM(status = b'0') * 100.0 / COUNT(*), 2) AS porcentaje_descontinuados
FROM tb_products;

SELECT '4.2 PRODUCTOS POR CATEGORIA Y SUBCATEGORIA (minimo 5)' AS bloque;

SELECT COUNT(*) AS categorias_y_subcategorias,
       SUM(total_productos >= 5) AS cumplen_minimo,
       SUM(total_productos < 5) AS no_cumplen,
       MIN(total_productos) AS minimo_productos,
       MAX(total_productos) AS maximo_productos
FROM vw_productos_por_categoria;

SELECT category_id, categoria, categoria_padre, tipo, total_productos,
       productos_disponibles, productos_descontinuados, minimo_cinco
FROM vw_productos_por_categoria
ORDER BY total_productos ASC, category_id ASC
LIMIT 10;

SELECT category_id, categoria, categoria_padre, tipo, total_productos,
       productos_disponibles, productos_descontinuados, minimo_cinco
FROM vw_productos_por_categoria
ORDER BY total_productos DESC, category_id ASC
LIMIT 10;

SELECT '4.3 CATEGORIAS QUE NO CUMPLEN EL MINIMO DE CINCO PRODUCTOS' AS bloque;

SELECT category_id, categoria, categoria_padre, total_productos
FROM vw_productos_por_categoria
WHERE total_productos < 5;

SELECT '4.4 PRODUCTOS DESCONTINUADOS (status = b\'0\')' AS bloque;

SELECT COUNT(*) AS productos_descontinuados,
       SUM(stock = 0) AS sin_existencias,
       SUM(stock > 0) AS con_existencias
FROM tb_products
WHERE status = b'0';

SELECT ID, sku, name, price, stock, status + 0 AS status
FROM tb_products
WHERE status = b'0'
ORDER BY ID
LIMIT 10;

-- ============================================================================
-- 5. TRAZABILIDAD: QUIEN HIZO CADA OPERACION
-- ============================================================================
SELECT '5.1 BITACORA POR USUARIO DE CONEXION' AS bloque;

SELECT db_user, COUNT(*) AS operaciones,
       SUM(table_operation = 'Create') AS create_,
       SUM(table_operation = 'Update') AS update_,
       SUM(table_operation = 'Delete') AS delete_
FROM tb_logs
GROUP BY db_user
ORDER BY operaciones DESC;

SELECT '5.2 BITACORA POR TABLA AUDITADA' AS bloque;

SELECT table_name, COUNT(*) AS operaciones
FROM tb_logs
GROUP BY table_name
ORDER BY operaciones DESC;

SELECT '5.3 TRAZABILIDAD DE LOS PRODUCTOS CARGADOS POR LOS VENDEDORES' AS bloque;

SELECT db_user, COUNT(*) AS productos_registrados
FROM vw_trazabilidad_tb_products
WHERE db_user LIKE 'seller%'
GROUP BY db_user
ORDER BY productos_registrados DESC;

SELECT log_id, table_name, table_operation, db_user, entity_id,
       operation_date, registro_sku, registro_nombre, registro_estado
FROM vw_trazabilidad_tb_products
WHERE db_user LIKE 'seller%'
ORDER BY log_id
LIMIT 10;

SELECT '5.4 TRAZABILIDAD DE USUARIOS INSERTADOS POR SUPERADMIN' AS bloque;

SELECT db_user, COUNT(*) AS usuarios_insertados
FROM vw_trazabilidad_tb_users
WHERE table_operation = 'Create'
GROUP BY db_user
ORDER BY usuarios_insertados DESC;

SELECT log_id, db_user, entity_id, operation_date,
       registro_email, registro_nick, registro_estado
FROM vw_trazabilidad_tb_users
WHERE table_operation = 'Create'
ORDER BY log_id
LIMIT 10;

SELECT '5.5 OPERACIONES DIRECTAS DE PRUEBA (UPDATE / DELETE AUDITADOS)' AS bloque;

SELECT ID AS log_id, table_name, table_operation, db_user, entity_id,
       operation_description, operation_date
FROM tb_logs
WHERE table_operation IN ('Update', 'Delete')
ORDER BY log_id DESC
LIMIT 15;

-- ============================================================================
-- 6. OPERACIONES COMERCIALES GENERADAS
-- ============================================================================
SELECT '6.1 RESUMEN DE CARRITOS, ORDENES, PAGOS Y ENVIOS' AS bloque;

SELECT
  (SELECT COUNT(*) FROM tb_carts)                    AS carritos,
  (SELECT COUNT(*) FROM tbd_carts_products)          AS lineas_carrito,
  (SELECT COUNT(*) FROM tb_orders)                   AS ordenes,
  (SELECT COUNT(*) FROM tbd_orders_products)         AS lineas_orden,
  (SELECT COUNT(*) FROM tb_payments)                 AS pagos,
  (SELECT COUNT(*) FROM tb_transactions)             AS transacciones,
  (SELECT COUNT(*) FROM tb_shipments)                AS envios,
  (SELECT COUNT(*) FROM tb_reviews)                  AS resenas,
  (SELECT COUNT(*) FROM tbd_users_wishlist_products) AS lista_deseos;

SELECT '6.2 DISTRIBUCION DE ORDENES, PAGOS Y ENVIOS' AS bloque;

SELECT status AS estado_orden, COUNT(*) AS total
FROM tb_orders GROUP BY status ORDER BY total DESC;

SELECT method AS metodo_pago, status AS estado_pago, COUNT(*) AS total
FROM tb_payments GROUP BY method, status ORDER BY total DESC;

SELECT status AS estado_envio, COUNT(*) AS total
FROM tb_shipments GROUP BY status ORDER BY total DESC;

SELECT '6.3 VENTAS POR CATEGORIA (TOP 10)' AS bloque;

SELECT c.name AS categoria,
       COUNT(DISTINCT o.ID) AS ordenes,
       SUM(oi.quantity) AS piezas_vendidas,
       ROUND(SUM(oi.subtotal), 2) AS importe
FROM tbd_orders_products oi
JOIN tb_orders o ON o.ID = oi.order_ID
JOIN tbd_products_categories pc ON pc.product_ID = oi.product_ID
JOIN tbc_categories c ON c.ID = pc.category_ID
GROUP BY c.name
ORDER BY importe DESC
LIMIT 10;

-- ============================================================================
-- 7. INTEGRIDAD REFERENCIAL: BUSQUEDA DE REGISTROS HUERFANOS
-- ============================================================================
SELECT '7. HUERFANOS POR RELACION (todos deben ser 0)' AS bloque;

SELECT 'tb_people -> tb_users' AS relacion, COUNT(*) AS huerfanos
FROM tb_people p LEFT JOIN tb_users u ON u.ID = p.user_ID WHERE u.ID IS NULL
UNION ALL
SELECT 'tb_addresses -> tb_users', COUNT(*)
FROM tb_addresses a LEFT JOIN tb_users u ON u.ID = a.user_ID WHERE u.ID IS NULL
UNION ALL
SELECT 'tb_addresses -> tb_countries', COUNT(*)
FROM tb_addresses a LEFT JOIN tb_countries c ON c.ID = a.country_ID WHERE c.ID IS NULL
UNION ALL
SELECT 'tb_products -> tb_suppliers', COUNT(*)
FROM tb_products p LEFT JOIN tb_suppliers s ON s.ID = p.supplier_ID WHERE s.ID IS NULL
UNION ALL
SELECT 'tbd_products_categories -> tb_products', COUNT(*)
FROM tbd_products_categories pc LEFT JOIN tb_products p ON p.ID = pc.product_ID WHERE p.ID IS NULL
UNION ALL
SELECT 'tbd_products_categories -> tbc_categories', COUNT(*)
FROM tbd_products_categories pc LEFT JOIN tbc_categories c ON c.ID = pc.category_ID WHERE c.ID IS NULL
UNION ALL
SELECT 'tbd_products_users_providers -> tb_users', COUNT(*)
FROM tbd_products_users_providers pup LEFT JOIN tb_users u ON u.ID = pup.user_ID WHERE u.ID IS NULL
UNION ALL
SELECT 'tbd_products_users_providers -> tb_products', COUNT(*)
FROM tbd_products_users_providers pup LEFT JOIN tb_products p ON p.ID = pup.product_ID WHERE p.ID IS NULL
UNION ALL
SELECT 'tb_inventory -> tb_products', COUNT(*)
FROM tb_inventory i LEFT JOIN tb_products p ON p.ID = i.product_ID WHERE p.ID IS NULL
UNION ALL
SELECT 'tb_inventory -> tb_warehouses', COUNT(*)
FROM tb_inventory i LEFT JOIN tb_warehouses w ON w.ID = i.warehouse_ID WHERE w.ID IS NULL
UNION ALL
SELECT 'tbd_carts_products -> tb_carts', COUNT(*)
FROM tbd_carts_products cp LEFT JOIN tb_carts c ON c.ID = cp.cart_ID WHERE c.ID IS NULL
UNION ALL
SELECT 'tbd_carts_products -> tb_products', COUNT(*)
FROM tbd_carts_products cp LEFT JOIN tb_products p ON p.ID = cp.product_ID WHERE p.ID IS NULL
UNION ALL
SELECT 'tb_orders -> tb_users', COUNT(*)
FROM tb_orders o LEFT JOIN tb_users u ON u.ID = o.user_ID WHERE u.ID IS NULL
UNION ALL
SELECT 'tb_orders -> tb_addresses', COUNT(*)
FROM tb_orders o LEFT JOIN tb_addresses a ON a.ID = o.shipping_address_ID WHERE a.ID IS NULL
UNION ALL
SELECT 'tbd_orders_products -> tb_orders', COUNT(*)
FROM tbd_orders_products oi LEFT JOIN tb_orders o ON o.ID = oi.order_ID WHERE o.ID IS NULL
UNION ALL
SELECT 'tbd_orders_products -> tb_products', COUNT(*)
FROM tbd_orders_products oi LEFT JOIN tb_products p ON p.ID = oi.product_ID WHERE p.ID IS NULL
UNION ALL
SELECT 'tb_payments -> tb_orders', COUNT(*)
FROM tb_payments pay LEFT JOIN tb_orders o ON o.ID = pay.order_ID WHERE o.ID IS NULL
UNION ALL
SELECT 'tb_transactions -> tb_payments', COUNT(*)
FROM tb_transactions t LEFT JOIN tb_payments pay ON pay.ID = t.payment_ID WHERE pay.ID IS NULL
UNION ALL
SELECT 'tb_shipments -> tb_orders', COUNT(*)
FROM tb_shipments s LEFT JOIN tb_orders o ON o.ID = s.order_ID WHERE o.ID IS NULL
UNION ALL
SELECT 'tb_shipments -> tb_carriers', COUNT(*)
FROM tb_shipments s LEFT JOIN tb_carriers c ON c.ID = s.carrier_ID WHERE c.ID IS NULL
UNION ALL
SELECT 'tb_reviews -> tb_products', COUNT(*)
FROM tb_reviews r LEFT JOIN tb_products p ON p.ID = r.product_ID WHERE p.ID IS NULL
UNION ALL
SELECT 'tb_reviews -> tb_users', COUNT(*)
FROM tb_reviews r LEFT JOIN tb_users u ON u.ID = r.user_ID WHERE u.ID IS NULL
UNION ALL
SELECT 'tbd_users_wishlist_products -> tb_users', COUNT(*)
FROM tbd_users_wishlist_products w LEFT JOIN tb_users u ON u.ID = w.user_ID WHERE u.ID IS NULL
UNION ALL
SELECT 'tbd_users_wishlist_products -> tb_products', COUNT(*)
FROM tbd_users_wishlist_products w LEFT JOIN tb_products p ON p.ID = w.product_ID WHERE p.ID IS NULL
UNION ALL
SELECT 'tbd_users_roles -> tb_users', COUNT(*)
FROM tbd_users_roles ur LEFT JOIN tb_users u ON u.ID = ur.user_ID WHERE u.ID IS NULL
UNION ALL
SELECT 'tbd_users_roles -> tb_roles', COUNT(*)
FROM tbd_users_roles ur LEFT JOIN tb_roles r ON r.ID = ur.role_ID WHERE r.ID IS NULL
UNION ALL
SELECT 'tbc_categories -> tbc_categories (padre)', COUNT(*)
FROM tbc_categories c LEFT JOIN tbc_categories p ON p.ID = c.sup_id_category
WHERE c.sup_id_category IS NOT NULL AND p.ID IS NULL;

SELECT '7.2 REGLAS DE NEGOCIO Y RESTRICCIONES' AS bloque;

SELECT
  (SELECT COUNT(*) FROM tb_products WHERE price < 0)             AS precios_negativos,
  (SELECT COUNT(*) FROM tb_products WHERE stock < 0)             AS existencias_negativas,
  (SELECT COUNT(*) FROM tb_inventory WHERE stock < 0)            AS inventario_negativo,
  (SELECT COUNT(*) FROM tb_reviews WHERE rating NOT BETWEEN 1 AND 5) AS ratings_invalidos,
  (SELECT COUNT(*) FROM tb_orders WHERE total < 0)               AS totales_negativos,
  (SELECT COUNT(*) FROM tb_products p
     LEFT JOIN tbd_products_categories pc ON pc.product_ID = p.ID
    WHERE pc.product_ID IS NULL)                                  AS productos_sin_categoria,
  (SELECT COUNT(*) FROM tb_products p
     LEFT JOIN tb_inventory i ON i.product_ID = p.ID
    WHERE i.product_ID IS NULL)                                   AS productos_sin_inventario,
  (SELECT COUNT(*) FROM tb_products p
     LEFT JOIN tbd_products_users_providers pup ON pup.product_ID = p.ID
    WHERE pup.product_ID IS NULL)                                 AS productos_sin_vendedor;

-- ============================================================================
-- 8. ROLES, USUARIOS REMOTOS, ROLES ACTIVOS Y PRIVILEGIOS
-- ============================================================================
SELECT '8.1 USUARIOS REMOTOS CREADOS' AS bloque;

SELECT User, Host FROM mysql.user
WHERE User IN ('rene.cabrera','marco.ramirez','aaron','seller1','seller2',
               'karina.lopez','paola.serrano','invitado')
ORDER BY User;

SELECT '8.2 ROLES ASIGNADOS Y ROL PREDETERMINADO' AS bloque;

SELECT FROM_USER AS usuario, FROM_HOST AS host, TO_USER AS rol
FROM mysql.role_edges
WHERE TO_USER IN ('rene.cabrera','marco.ramirez','aaron','seller1','seller2',
                  'karina.lopez','paola.serrano','invitado')
ORDER BY usuario;

SELECT USER AS usuario, HOST AS host, DEFAULT_ROLE_USER AS rol_predeterminado
FROM mysql.default_roles
ORDER BY usuario;

SELECT '8.3 PRIVILEGIOS EFECTIVOS DE seller1' AS bloque;

SHOW GRANTS FOR 'seller1'@'%';

SELECT '8.3b PRIVILEGIOS DEL ROL seller' AS bloque;

SHOW GRANTS FOR 'seller'@'%';

SELECT '8.3c PRIVILEGIOS DEL ROL superadmin' AS bloque;

SHOW GRANTS FOR 'superadmin'@'%';

SELECT '8.3d PRIVILEGIOS DEL ROL buyer' AS bloque;

SHOW GRANTS FOR 'buyer'@'%';

SELECT '8.4 PRIVILEGIOS EFECTIVOS DE buyer (karina.lopez)' AS bloque;

SHOW GRANTS FOR 'karina.lopez'@'%';

SELECT '8.5 ROLES ACTIVOS EN LA CONEXION ACTUAL' AS bloque;

SELECT CURRENT_USER() AS usuario_conectado, CURRENT_ROLE() AS rol_activo;

-- ============================================================================
-- 9. CIERRE: RESUMEN EJECUTIVO DE CUMPLIMIENTO
-- ============================================================================
SELECT '9. RESUMEN EJECUTIVO' AS bloque;

SELECT
  (SELECT COUNT(*) FROM information_schema.TABLES
    WHERE TABLE_SCHEMA='db_test' AND TABLE_TYPE='BASE TABLE') AS tablas_25,
  (SELECT COUNT(*) FROM information_schema.TRIGGERS
    WHERE TRIGGER_SCHEMA='db_test') AS triggers_72,
  (SELECT COUNT(*) FROM information_schema.VIEWS
    WHERE TABLE_SCHEMA='db_test') AS vistas_25,
  (SELECT COUNT(*) FROM information_schema.ROUTINES
    WHERE ROUTINE_SCHEMA='db_test' AND ROUTINE_TYPE='PROCEDURE') AS procedimientos_7,
  (SELECT COUNT(*) FROM information_schema.ROUTINES
    WHERE ROUTINE_SCHEMA='db_test' AND ROUTINE_TYPE='FUNCTION') AS funciones_18,
  (SELECT COUNT(*) FROM information_schema.EVENTS
    WHERE EVENT_SCHEMA='db_test') AS eventos_2,
  (SELECT COUNT(*) FROM tb_users WHERE nick LIKE 'sim%') AS usuarios_7500,
  (SELECT COUNT(*) FROM tb_products) AS productos_7000,
  (SELECT COUNT(*) FROM vw_productos_por_categoria
    WHERE total_productos < 5) AS categorias_bajo_minimo;
