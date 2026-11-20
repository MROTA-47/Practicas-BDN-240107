-- =====================================================================
-- Practica 04 - Vistas por caso en db_test_doc
-- =====================================================================
-- Ejecutar con la base db_test_doc seleccionada (o con nombres calificados).
-- Crea una vista base de trazabilidad y cinco vistas publicas, una por caso:
--   db_test_doc.vw_practica04_caso_1 ... vw_practica04_caso_5
--
-- Consultas de uso:
--   SELECT * FROM vw_practica04_caso_1 ORDER BY fecha_evento;
--   SELECT * FROM vw_practica04_caso_2 ORDER BY fecha_evento;
--   SELECT * FROM vw_practica04_caso_3 ORDER BY fecha_evento;
--   SELECT * FROM vw_practica04_caso_4 ORDER BY fecha_evento;
--   SELECT * FROM vw_practica04_caso_5 ORDER BY fecha_evento;
-- =====================================================================

USE db_test_doc;

-- ---------------------------------------------------------------------
-- 1) Vista base: eventos reales de db_test_p04.tb_logs asignados a cada caso
-- ---------------------------------------------------------------------
CREATE OR REPLACE VIEW db_test_doc.vw_practica04_eventos_base AS
WITH casos AS (
    SELECT
        caso_numero,
        caso,
        run_code,
        orden_ID,
        usuario_ID,
        direccion_ID,
        pago_ID,
        cupon_codigo,
        usuario_roles,
        conexion
    FROM db_test_doc.vw_casos
    WHERE caso_numero BETWEEN 1 AND 5
),
marcadores AS (
    SELECT
        c.caso_numero,
        MIN(l.ID) AS min_id,
        MAX(l.ID) AS max_id
    FROM casos c
    JOIN db_test_p04.tb_logs l
      ON l.db_user LIKE 'App%'
     AND (
            (l.table_name IN ('tb_users', 'tb_people', 'tbd_users_roles')
             AND l.entity_id = c.usuario_ID)
         OR (l.table_name IN ('tb_carts', 'tbd_carts_products')
             AND l.entity_id IN (
                 SELECT ID FROM db_test_p04.tb_carts WHERE user_ID = c.usuario_ID
             ))
         OR (l.table_name IN ('tb_orders', 'tbd_orders_products')
             AND l.entity_id = c.orden_ID)
         OR (l.table_name = 'tb_addresses'
             AND l.entity_id = c.direccion_ID)
         OR (l.table_name = 'tb_payments'
             AND l.entity_id = c.pago_ID)
         OR (l.table_name = 'tb_transactions'
             AND l.entity_id IN (
                 SELECT ID FROM db_test_p04.tb_transactions WHERE payment_ID = c.pago_ID
             ))
         OR (l.table_name = 'tb_shipments'
             AND l.entity_id IN (
                 SELECT ID FROM db_test_p04.tb_shipments WHERE order_ID = c.orden_ID
             ))
         OR (l.table_name = 'tb_coupons'
             AND l.entity_id IN (
                 SELECT ID FROM db_test_p04.tb_coupons WHERE code = c.cupon_codigo
             ))
         OR (l.operation_description LIKE CONCAT('%', c.run_code, '%'))
     )
    GROUP BY c.caso_numero
)
SELECT
    c.caso_numero,
    c.caso,
    CASE
        WHEN l.table_name IN ('tb_users', 'tb_people', 'tbd_users_roles') THEN 'Registro'
        WHEN l.table_name IN ('tb_carts', 'tbd_carts_products')          THEN 'Carrito'
        WHEN l.table_name = 'tb_addresses'                               THEN 'Direccion'
        WHEN l.table_name IN ('tb_orders', 'tbd_orders_products')        THEN 'Compra'
        WHEN l.table_name IN ('tb_payments', 'tb_transactions')          THEN 'Pago'
        WHEN l.table_name = 'tb_shipments'                               THEN 'Envio'
        WHEN l.table_name = 'tb_coupons'                                 THEN 'Cupon'
        WHEN l.table_name IN ('tb_products', 'tb_inventory')             THEN 'Inventario'
        ELSE 'Evento'
    END AS fase,
    CASE
        WHEN c.usuario_roles LIKE 'Sin roles%' THEN 'sin_roles'
        ELSE SUBSTRING_INDEX(c.usuario_roles, ' ', 1)
    END AS rol,
    l.db_user AS conexion_bd,
    l.operation_date AS fecha_evento,
    l.table_name AS tabla,
    l.table_operation AS operacion,
    l.operation_description AS detalle
FROM db_test_p04.tb_logs l
JOIN marcadores m
  ON l.ID BETWEEN m.min_id AND m.max_id
JOIN casos c
  ON c.caso_numero = m.caso_numero
WHERE l.db_user LIKE 'App%';

-- ---------------------------------------------------------------------
-- 2) Vistas publicas por caso (columnas visibles: caso, fase, rol,
--    conexion_bd, fecha_evento, tabla, operacion, detalle)
-- ---------------------------------------------------------------------
CREATE OR REPLACE VIEW db_test_doc.vw_practica04_caso_1 AS
SELECT caso, fase, rol, conexion_bd, fecha_evento, tabla, operacion, detalle
FROM db_test_doc.vw_practica04_eventos_base
WHERE caso_numero = 1;

CREATE OR REPLACE VIEW db_test_doc.vw_practica04_caso_2 AS
SELECT caso, fase, rol, conexion_bd, fecha_evento, tabla, operacion, detalle
FROM db_test_doc.vw_practica04_eventos_base
WHERE caso_numero = 2;

CREATE OR REPLACE VIEW db_test_doc.vw_practica04_caso_3 AS
SELECT caso, fase, rol, conexion_bd, fecha_evento, tabla, operacion, detalle
FROM db_test_doc.vw_practica04_eventos_base
WHERE caso_numero = 3;

CREATE OR REPLACE VIEW db_test_doc.vw_practica04_caso_4 AS
SELECT caso, fase, rol, conexion_bd, fecha_evento, tabla, operacion, detalle
FROM db_test_doc.vw_practica04_eventos_base
WHERE caso_numero = 4;

CREATE OR REPLACE VIEW db_test_doc.vw_practica04_caso_5 AS
SELECT caso, fase, rol, conexion_bd, fecha_evento, tabla, operacion, detalle
FROM db_test_doc.vw_practica04_eventos_base
WHERE caso_numero = 5;
