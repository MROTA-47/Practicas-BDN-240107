-- ============================================================================
-- PRACTICA 04 - CONSULTAS DE NEGOCIO Y TRAZABILIDAD
-- Alumno: Rene David Cabrera Gonzalez | Matricula: 240107
-- Base: db_test_p04
-- ============================================================================
-- Consultas de apoyo para revisar los cinco escenarios sin modificar datos.
-- ============================================================================

USE db_test_p04;

SELECT '1. ULTIMAS CORRIDAS POR CASO' AS consulta;
SELECT l.case_number, l.run_code, l.db_user, l.status,
       l.started_at, l.finished_at, l.notes
FROM vw_p04_ultimas_corridas l
ORDER BY l.case_number;

SELECT '2. ORDENES, DIRECCION Y PAGO' AS consulta;
SELECT o.ID AS order_ID, o.order_number, u.nick, o.status,
       a.label AS direccion, a.city, p.method, p.status AS pago_status,
       o.subtotal, o.tax, o.shipping_cost, o.total
FROM tb_orders o
JOIN vw_p04_ultimas_corridas l ON l.run_code = o.order_number
JOIN tb_users u ON u.ID = o.user_ID
LEFT JOIN tb_addresses a ON a.ID = o.shipping_address_ID
LEFT JOIN tb_payments p ON p.order_ID = o.ID
ORDER BY l.case_number;

SELECT '3. METODOS DE PAGO SIMULADOS' AS consulta;
SELECT pm.ID, pm.user_ID, pm.method_type, pm.alias, pm.account_number,
       pm.bank, pm.creation_date
FROM tb_payment_methods pm
ORDER BY pm.ID;

SELECT '4. MENSUALIDADES DEL CASO 2' AS consulta;
SELECT i.installment_no, i.due_date, i.amount, i.status,
       t.transaction_code, t.response_code
FROM tb_payment_installments i
JOIN tb_payments p ON p.ID = i.payment_ID
JOIN tb_orders o ON o.ID = p.order_ID
JOIN vw_p04_ultimas_corridas l ON l.run_code = o.order_number
LEFT JOIN tb_transactions t ON t.ID = i.transaction_ID
WHERE l.case_number = 2
ORDER BY i.installment_no;

SELECT '5. RECLAMOS Y REENVIOS' AS consulta;
SELECT c.claim_number, c.claim_type, c.status, c.description, c.resolution,
       ci.product_ID, ci.quantity, ci.reason, ci.status AS item_status,
       r.tracking_number, r.status AS reenvio_status
FROM tb_claims c
LEFT JOIN tb_claim_items ci ON ci.claim_ID = c.ID
LEFT JOIN tb_reshipments r ON r.claim_ID = c.ID
ORDER BY c.ID;

SELECT '6. AJUSTES Y REEMBOLSOS' AS consulta;
SELECT a.order_ID, a.adjustment_type, a.product_ID, a.quantity,
       a.amount, a.reason, r.refund_number, r.amount AS reembolso,
       r.status, r.processed_at
FROM tb_order_adjustments a
LEFT JOIN tb_refunds r ON r.adjustment_ID = a.ID
ORDER BY a.ID;

SELECT '7. CANJES DE CUPON' AS consulta;
SELECT cr.coupon_ID, c.code, cr.order_ID, cr.user_ID, cr.status,
       cr.redeemed_at, cr.reversed_at, c.used_count, c.status + 0 AS cupon_activo
FROM tb_coupon_redemptions cr
JOIN tb_coupons c ON c.ID = cr.coupon_ID
ORDER BY cr.ID;

SELECT '8. INVENTARIO DE PRODUCTOS USADOS EN P04' AS consulta;
SELECT oi.order_ID, oi.product_ID, pr.name, pr.supplier_ID,
       oi.quantity, i.stock, i.reserved_stock,
       (i.stock - i.reserved_stock) AS disponible
FROM tbd_orders_products oi
JOIN tb_orders o ON o.ID = oi.order_ID
JOIN vw_p04_ultimas_corridas l ON l.run_code = o.order_number
JOIN tb_products pr ON pr.ID = oi.product_ID
JOIN tb_inventory i ON i.product_ID = oi.product_ID
ORDER BY oi.order_ID, oi.product_ID;

SELECT '9. ROLES DE LOS USUARIOS DE LOS CASOS' AS consulta;
SELECT u.ID, u.nick, r.name AS rol, ur.status + 0 AS activo,
       ur.is_default + 0 AS predeterminado
FROM tb_users u
JOIN tbd_users_roles ur ON ur.user_ID = u.ID
JOIN tb_roles r ON r.ID = ur.role_ID
WHERE u.ID IN (9, 10, 11, 12, 7509)
ORDER BY u.ID, ur.is_default DESC, r.name;

SELECT '10. AUDITORIA DE LAS CONEXIONES DE APLICACION' AS consulta;
SELECT db_user, COUNT(*) AS registros,
       MIN(operation_date) AS primer_registro,
       MAX(operation_date) AS ultimo_registro
FROM tb_logs
WHERE db_user IN ('AppWeb@localhost', 'AppMobile@localhost')
GROUP BY db_user
ORDER BY db_user;

SELECT '11. CONTEO DE OBJETOS P04' AS consulta;
SELECT
  (SELECT COUNT(*) FROM information_schema.TABLES
   WHERE TABLE_SCHEMA = 'db_test_p04' AND TABLE_TYPE = 'BASE TABLE') AS tablas_base,
  (SELECT COUNT(*) FROM information_schema.VIEWS
   WHERE TABLE_SCHEMA = 'db_test_p04') AS vistas,
  (SELECT COUNT(*) FROM information_schema.KEY_COLUMN_USAGE
   WHERE TABLE_SCHEMA = 'db_test_p04' AND REFERENCED_TABLE_NAME IS NOT NULL) AS llaves_foraneas,
  (SELECT COUNT(*) FROM tb_p04_runs) AS corridas,
  (SELECT COUNT(*) FROM tb_logs
   WHERE db_user IN ('AppWeb@localhost', 'AppMobile@localhost')) AS logs_app;

SELECT '12. VISTA CONSOLIDADA DE LOS CINCO CASOS (db_test_doc)' AS consulta;
SELECT caso_numero, caso, orden_numero, orden_estado, pago_estado,
       usuario, productos_lineas, productos_piezas,
       cuotas_aprobadas, cuotas_rechazadas,
       reclamo_estado, reenvio_estado, reembolso_monto,
       cupon_canje_estado, envio_estado, resumen_caso
FROM db_test_doc.vw_casos
ORDER BY caso_numero;
