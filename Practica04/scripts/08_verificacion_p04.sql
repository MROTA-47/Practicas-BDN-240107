-- ============================================================================
-- PRACTICA 04 - VERIFICACION DE LOS CINCO CASOS
-- Alumno: Rene David Cabrera Gonzalez | Matricula: 240107
-- Base: db_test_p04
-- ============================================================================
-- Este script se ejecuta como root para leer todas las tablas. Genera:
--   * resumen de las ultimas corridas de cada caso
--   * pruebas PASS/FAIL de las reglas de negocio
--   * detalle de mensualidades, reclamacion, reenvio, reembolso y cupon
--   * integridad referencial y de inventario de los productos usados
-- ============================================================================

USE db_test_p04;

SELECT 'RESUMEN DE LAS ULTIMAS CORRIDAS' AS seccion;
SELECT l.case_number, l.run_code, l.db_user, l.status,
       o.ID AS order_ID, o.status AS order_status, o.total,
       p.method AS payment_method, p.status AS payment_status,
       COUNT(DISTINCT oi.product_ID) AS productos,
       COALESCE(SUM(oi.quantity), 0) AS piezas
FROM vw_p04_ultimas_corridas l
JOIN tb_orders o ON o.order_number = l.run_code
LEFT JOIN tb_payments p ON p.order_ID = o.ID
LEFT JOIN tbd_orders_products oi ON oi.order_ID = o.ID
GROUP BY l.case_number, l.run_code, l.db_user, l.status,
         o.ID, o.status, o.total, p.method, p.status
ORDER BY l.case_number;

SELECT 'PRUEBAS DE ACEPTACION' AS seccion;

SELECT '5 casos ejecutados y completados' AS prueba,
       IF(COUNT(*) = 5 AND SUM(status = 'Completado') = 5, 'PASS', 'FAIL') AS resultado,
       CONCAT(COUNT(*), ' corridas; ', SUM(status = 'Completado'), ' completadas') AS detalle
FROM vw_p04_ultimas_corridas;

SELECT 'Caso 1: 5 productos, pago aprobado y entrega' AS prueba,
       IF(
         (SELECT o.status FROM tb_orders o JOIN vw_p04_ultimas_corridas l ON l.run_code = o.order_number WHERE l.case_number = 1) = 'Entregada'
         AND (SELECT COUNT(*) FROM tbd_orders_products oi JOIN tb_orders o ON o.ID = oi.order_ID JOIN vw_p04_ultimas_corridas l ON l.run_code = o.order_number WHERE l.case_number = 1) = 5
         AND (SELECT p.status FROM tb_payments p JOIN tb_orders o ON o.ID = p.order_ID JOIN vw_p04_ultimas_corridas l ON l.run_code = o.order_number WHERE l.case_number = 1) = 'Aprobado'
         AND (SELECT COUNT(*) FROM tb_shipments s JOIN tb_orders o ON o.ID = s.order_ID JOIN vw_p04_ultimas_corridas l ON l.run_code = o.order_number WHERE l.case_number = 1 AND s.status = 'Entregado') = 1,
         'PASS', 'FAIL') AS resultado,
       'Orden entregada, 5 lineas, pago aprobado y envio entregado' AS detalle;

SELECT 'Caso 1: rol buyer activado' AS prueba,
       IF(
         (SELECT COUNT(*) FROM tbd_users_roles ur JOIN tb_roles r ON r.ID = ur.role_ID
          WHERE ur.user_ID = (SELECT o.user_ID FROM tb_orders o JOIN vw_p04_ultimas_corridas l ON l.run_code = o.order_number WHERE l.case_number = 1)
            AND r.name = 'buyer' AND ur.status = b'1' AND ur.is_default = b'1') = 1
         AND (SELECT COUNT(*) FROM tbd_users_roles ur JOIN tb_roles r ON r.ID = ur.role_ID
              WHERE ur.user_ID = (SELECT o.user_ID FROM tb_orders o JOIN vw_p04_ultimas_corridas l ON l.run_code = o.order_number WHERE l.case_number = 1)
                AND r.name = 'user_not_registered' AND ur.status = b'0') = 1,
         'PASS', 'FAIL') AS resultado,
       'buyer predeterminado y user_not_registered desactivado' AS detalle;

SELECT 'Caso 2: 6 mensualidades, 5 aprobadas y 1 rechazada por limite' AS prueba,
       IF(
         (SELECT COUNT(*) FROM tb_payment_installments i JOIN tb_payments p ON p.ID = i.payment_ID
          JOIN tb_orders o ON o.ID = p.order_ID JOIN vw_p04_ultimas_corridas l ON l.run_code = o.order_number
          WHERE l.case_number = 2) = 6
         AND (SELECT COUNT(*) FROM tb_payment_installments i JOIN tb_payments p ON p.ID = i.payment_ID
              JOIN tb_orders o ON o.ID = p.order_ID JOIN vw_p04_ultimas_corridas l ON l.run_code = o.order_number
              WHERE l.case_number = 2 AND i.status = 'Aprobada') = 5
         AND (SELECT COUNT(*) FROM tb_transactions t JOIN tb_payments p ON p.ID = t.payment_ID
              JOIN tb_orders o ON o.ID = p.order_ID JOIN vw_p04_ultimas_corridas l ON l.run_code = o.order_number
              WHERE l.case_number = 2 AND t.status = 'Rechazada' AND t.response_code = 'LIMITE') = 1,
         'PASS', 'FAIL') AS resultado,
       '5 cuotas aprobadas; la sexta rechazada por limite excedido de credito (LIMITE)' AS detalle;

SELECT 'Caso 2: suma de cuotas igual al total del pago' AS prueba,
       IF(ABS(
         (SELECT p.amount FROM tb_payments p JOIN tb_orders o ON o.ID = p.order_ID
          JOIN vw_p04_ultimas_corridas l ON l.run_code = o.order_number WHERE l.case_number = 2)
         -
         (SELECT SUM(i.amount) FROM tb_payment_installments i JOIN tb_payments p ON p.ID = i.payment_ID
          JOIN tb_orders o ON o.ID = p.order_ID JOIN vw_p04_ultimas_corridas l ON l.run_code = o.order_number
          WHERE l.case_number = 2)
       ) < 0.01, 'PASS', 'FAIL') AS resultado,
       'La suma de las 6 cuotas coincide con el monto del pago' AS detalle;

SELECT 'Caso 2: reclamo resuelto y reenvio entregado' AS prueba,
       IF(
         (SELECT COUNT(*) FROM tb_claims c JOIN tb_orders o ON o.ID = c.order_ID
          JOIN vw_p04_ultimas_corridas l ON l.run_code = o.order_number
          WHERE l.case_number = 2 AND c.status = 'Resuelta' AND c.claim_type = 'ProductoDanado') = 1
         AND (SELECT COUNT(*) FROM tb_reshipments r JOIN tb_claims c ON c.ID = r.claim_ID
              JOIN tb_orders o ON o.ID = c.order_ID JOIN vw_p04_ultimas_corridas l ON l.run_code = o.order_number
              WHERE l.case_number = 2 AND r.status = 'Entregado') = 1,
         'PASS', 'FAIL') AS resultado,
       'Reclamo por producto danado y reenvio entregado' AS detalle;

SELECT 'Caso 3: cancelacion parcial y reembolso' AS prueba,
       IF(
         (SELECT COUNT(*) FROM tbd_orders_products oi JOIN tb_orders o ON o.ID = oi.order_ID
          JOIN vw_p04_ultimas_corridas l ON l.run_code = o.order_number WHERE l.case_number = 3) = 2
         AND (SELECT COUNT(*) FROM tb_order_adjustments a JOIN tb_orders o ON o.ID = a.order_ID
              JOIN vw_p04_ultimas_corridas l ON l.run_code = o.order_number
              WHERE l.case_number = 3 AND a.adjustment_type = 'CancelacionParcial') = 1
         AND (SELECT COUNT(*) FROM tb_refunds r JOIN tb_orders o ON o.ID = r.order_ID
              JOIN vw_p04_ultimas_corridas l ON l.run_code = o.order_number
              WHERE l.case_number = 3 AND r.status = 'Reembolsado') = 1,
         'PASS', 'FAIL') AS resultado,
       'Quedan 2 lineas, hay ajuste y reembolso aprobado' AS detalle;

SELECT 'Caso 3: pago original = total restante + reembolso' AS prueba,
       IF(ABS(
         (SELECT p.amount FROM tb_payments p JOIN tb_orders o ON o.ID = p.order_ID
          JOIN vw_p04_ultimas_corridas l ON l.run_code = o.order_number WHERE l.case_number = 3)
         -
         ((SELECT o.total FROM tb_orders o JOIN vw_p04_ultimas_corridas l ON l.run_code = o.order_number WHERE l.case_number = 3)
          +
          (SELECT r.amount FROM tb_refunds r JOIN tb_orders o ON o.ID = r.order_ID
           JOIN vw_p04_ultimas_corridas l ON l.run_code = o.order_number WHERE l.case_number = 3))
       ) < 0.01, 'PASS', 'FAIL') AS resultado,
       'El reembolso compensa exactamente la reduccion de la orden' AS detalle;

SELECT 'Caso 4: 3 productos del mismo proveedor y recoleccion' AS prueba,
       IF(
         (SELECT COUNT(DISTINCT oi.product_ID) FROM tbd_orders_products oi
          JOIN tb_orders o ON o.ID = oi.order_ID JOIN vw_p04_ultimas_corridas l ON l.run_code = o.order_number
          WHERE l.case_number = 4) = 3
         AND (SELECT COUNT(DISTINCT p.supplier_ID) FROM tbd_orders_products oi
              JOIN tb_orders o ON o.ID = oi.order_ID JOIN tb_products p ON p.ID = oi.product_ID
              JOIN vw_p04_ultimas_corridas l ON l.run_code = o.order_number WHERE l.case_number = 4) = 1
         AND (SELECT COUNT(*) FROM tb_shipment_events e JOIN tb_shipments s ON s.ID = e.shipment_ID
              JOIN tb_orders o ON o.ID = s.order_ID JOIN vw_p04_ultimas_corridas l ON l.run_code = o.order_number
              WHERE l.case_number = 4 AND e.event_type IN ('IntentoEntrega','Recogido')) = 2,
         'PASS', 'FAIL') AS resultado,
       '3 lineas, un solo proveedor, intento fallido y recogida' AS detalle;

SELECT 'Caso 4: pago SPEI aprobado' AS prueba,
       IF(
         (SELECT COUNT(*) FROM tb_payment_methods pm JOIN tb_payments p ON p.payment_method_ID = pm.ID
          JOIN tb_orders o ON o.ID = p.order_ID JOIN vw_p04_ultimas_corridas l ON l.run_code = o.order_number
          WHERE l.case_number = 4 AND pm.method_type = 'SPEI'
            AND CHAR_LENGTH(pm.account_number) = 16 AND p.status = 'Aprobado') = 1,
         'PASS', 'FAIL') AS resultado,
       'Cuenta SPEI simulada de 16 digitos y pago aprobado' AS detalle;

SELECT 'Caso 5: orden cancelada por falta de inventario' AS prueba,
       IF(
         (SELECT o.status FROM tb_orders o JOIN vw_p04_ultimas_corridas l ON l.run_code = o.order_number WHERE l.case_number = 5) = 'Cancelada'
         AND (SELECT p.status FROM tb_payments p JOIN tb_orders o ON o.ID = p.order_ID
              JOIN vw_p04_ultimas_corridas l ON l.run_code = o.order_number WHERE l.case_number = 5) = 'Rechazado'
         AND (SELECT t.response_code FROM tb_transactions t JOIN tb_payments p ON p.ID = t.payment_ID
              JOIN tb_orders o ON o.ID = p.order_ID JOIN vw_p04_ultimas_corridas l ON l.run_code = o.order_number
              WHERE l.case_number = 5 AND t.status = 'Rechazada' LIMIT 1) = 'SIN_STOCK'
         AND (SELECT COUNT(*) FROM tb_shipments s JOIN tb_orders o ON o.ID = s.order_ID
              JOIN vw_p04_ultimas_corridas l ON l.run_code = o.order_number WHERE l.case_number = 5) = 0,
         'PASS', 'FAIL') AS resultado,
       'Orden Cancelada, pago Rechazado, transaccion SIN_STOCK y sin envio' AS detalle;

SELECT 'Caso 5: cupon reasignado' AS prueba,
       IF(
         (SELECT c.used_count FROM tb_coupons c JOIN tb_orders o ON o.coupon_ID = c.ID
          JOIN vw_p04_ultimas_corridas l ON l.run_code = o.order_number WHERE l.case_number = 5) = 0
         AND (SELECT c.status FROM tb_coupons c JOIN tb_orders o ON o.coupon_ID = c.ID
              JOIN vw_p04_ultimas_corridas l ON l.run_code = o.order_number WHERE l.case_number = 5) = b'1'
         AND (SELECT cr.status FROM tb_coupon_redemptions cr JOIN tb_orders o ON o.ID = cr.order_ID
              JOIN vw_p04_ultimas_corridas l ON l.run_code = o.order_number WHERE l.case_number = 5) = 'Reversado',
         'PASS', 'FAIL') AS resultado,
       'used_count = 0, cupon activo y canje reversado' AS detalle;

SELECT 'Caso 5: el usuario no obtiene rol buyer' AS prueba,
       IF(
         (SELECT COUNT(*) FROM tbd_users_roles ur JOIN tb_roles r ON r.ID = ur.role_ID
          WHERE ur.user_ID = (SELECT o.user_ID FROM tb_orders o JOIN vw_p04_ultimas_corridas l ON l.run_code = o.order_number WHERE l.case_number = 5)
            AND r.name = 'buyer') = 0,
         'PASS', 'FAIL') AS resultado,
       'Un pago rechazado no activa el rol de comprador' AS detalle;

SELECT 'Conexiones AppWeb y AppMobile utilizadas' AS prueba,
       IF(COUNT(DISTINCT db_user) = 2 AND SUM(db_user LIKE 'AppWeb%') > 0
          AND SUM(db_user LIKE 'AppMobile%') > 0, 'PASS', 'FAIL') AS resultado,
       CONCAT('Usuarios de conexion: ', GROUP_CONCAT(DISTINCT db_user ORDER BY db_user)) AS detalle
FROM vw_p04_ultimas_corridas;

SELECT 'Auditoria de las conexiones de aplicacion' AS prueba,
       IF(SUM(db_user LIKE 'AppWeb%' OR db_user LIKE 'AppMobile%') > 0, 'PASS', 'FAIL') AS resultado,
       CONCAT(SUM(db_user LIKE 'AppWeb%' OR db_user LIKE 'AppMobile%'), ' registros de auditoria de AppWeb/AppMobile') AS detalle
FROM tb_logs;

SELECT 'Inventario de productos usados sin negativos' AS prueba,
       IF(COUNT(*) = 0, 'PASS', 'FAIL') AS resultado,
       CONCAT(COUNT(*), ' productos usados con stock/reserva inconsistente') AS detalle
FROM tb_inventory i
WHERE i.product_ID IN (
  SELECT oi.product_ID
  FROM tbd_orders_products oi
  JOIN tb_orders o ON o.ID = oi.order_ID
  JOIN vw_p04_ultimas_corridas l ON l.run_code = o.order_number
)
AND (i.stock < 0 OR i.reserved_stock < 0 OR i.reserved_stock > i.stock);

SELECT 'Integridad referencial de las tablas P04' AS prueba,
       IF(
         (SELECT COUNT(*) FROM tb_payments p LEFT JOIN tb_orders o ON o.ID = p.order_ID WHERE o.ID IS NULL) = 0
         AND (SELECT COUNT(*) FROM tb_transactions t LEFT JOIN tb_payments p ON p.ID = t.payment_ID WHERE p.ID IS NULL) = 0
         AND (SELECT COUNT(*) FROM tb_shipments s LEFT JOIN tb_orders o ON o.ID = s.order_ID WHERE o.ID IS NULL) = 0
         AND (SELECT COUNT(*) FROM tb_claims c LEFT JOIN tb_orders o ON o.ID = c.order_ID WHERE o.ID IS NULL) = 0
         AND (SELECT COUNT(*) FROM tb_reshipments r LEFT JOIN tb_claims c ON c.ID = r.claim_ID WHERE c.ID IS NULL) = 0
         AND (SELECT COUNT(*) FROM tb_refunds r LEFT JOIN tb_orders o ON o.ID = r.order_ID WHERE o.ID IS NULL) = 0,
         'PASS', 'FAIL') AS resultado,
       'Sin pagos, transacciones, envios, reclamos, reenvios ni reembolsos huerfanos' AS detalle;

SELECT 'DETALLE CASO 2: MENSUALIDADES' AS seccion;
SELECT i.installment_no, i.due_date, i.amount, i.status,
       t.transaction_code, t.response_code
FROM tb_payment_installments i
JOIN tb_payments p ON p.ID = i.payment_ID
JOIN tb_orders o ON o.ID = p.order_ID
JOIN vw_p04_ultimas_corridas l ON l.run_code = o.order_number
LEFT JOIN tb_transactions t ON t.ID = i.transaction_ID
WHERE l.case_number = 2
ORDER BY i.installment_no;

SELECT 'DETALLE CASO 2: RECLAMO Y REENVIO' AS seccion;
SELECT c.claim_number, c.claim_type, c.status, c.resolution,
       ci.product_ID, ci.quantity, ci.status AS item_status,
       r.tracking_number, r.status AS reshipment_status,
       r.shipped_at, r.delivered_at
FROM tb_claims c
JOIN tb_claim_items ci ON ci.claim_ID = c.ID
JOIN tb_reshipments r ON r.claim_ID = c.ID
JOIN tb_orders o ON o.ID = c.order_ID
JOIN vw_p04_ultimas_corridas l ON l.run_code = o.order_number
WHERE l.case_number = 2;

SELECT 'DETALLE CASO 3: AJUSTE Y REEMBOLSO' AS seccion;
SELECT o.order_number, o.total AS total_actual,
       a.adjustment_type, a.product_ID, a.quantity, a.amount AS importe_ajuste,
       r.refund_number, r.amount AS importe_reembolso, r.status
FROM tb_orders o
JOIN vw_p04_ultimas_corridas l ON l.run_code = o.order_number
JOIN tb_order_adjustments a ON a.order_ID = o.ID
JOIN tb_refunds r ON r.adjustment_ID = a.ID
WHERE l.case_number = 3;

SELECT 'DETALLE CASO 4: EVENTOS DE ENTREGA' AS seccion;
SELECT o.order_number, s.tracking_number, s.status AS envio_status,
       e.event_type, e.description, e.location, e.event_at
FROM tb_orders o
JOIN vw_p04_ultimas_corridas l ON l.run_code = o.order_number
JOIN tb_shipments s ON s.order_ID = o.ID
JOIN tb_shipment_events e ON e.shipment_ID = s.ID
WHERE l.case_number = 4
ORDER BY e.ID;

SELECT 'DETALLE CASO 5: CUPON Y AJUSTE' AS seccion;
SELECT o.order_number, o.status AS orden_status, o.total,
       c.code, c.discount_value, c.used_count, c.status + 0 AS cupon_status,
       cr.status AS canje_status, cr.reversed_at,
       p.status AS pago_status, t.response_code
FROM tb_orders o
JOIN vw_p04_ultimas_corridas l ON l.run_code = o.order_number
JOIN tb_coupons c ON c.ID = o.coupon_ID
JOIN tb_coupon_redemptions cr ON cr.coupon_ID = c.ID AND cr.order_ID = o.ID
JOIN tb_payments p ON p.order_ID = o.ID
JOIN tb_transactions t ON t.payment_ID = p.ID
WHERE l.case_number = 5;

SELECT 'CONEXIONES REGISTRADAS' AS seccion;
SELECT db_user, COUNT(*) AS registros_auditoria,
       MIN(operation_date) AS primer_registro, MAX(operation_date) AS ultimo_registro
FROM tb_logs
WHERE db_user LIKE 'AppWeb%' OR db_user LIKE 'AppMobile%'
GROUP BY db_user
ORDER BY db_user;

