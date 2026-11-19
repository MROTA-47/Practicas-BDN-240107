-- ============================================================================
-- PRACTICA 04 - VISTA CONSOLIDADA DE CASOS
-- Alumno: Rene David Cabrera Gonzalez | Matricula: 240107
-- Base de consulta: db_test_doc | Datos: db_test_p04
-- ============================================================================
-- Objetivo: mostrar en UNA SOLA CONSULTA toda la informacion relevante de cada
-- uno de los cinco casos: corrida, usuario, orden, direccion, pago, metodo,
-- productos, cuotas, transacciones, reclamo, reenvio, reembolso, ajustes,
-- cupon, envio, eventos e inventario.
--
-- La vista que se consulta se publica en la base principal db_test_doc.
-- Su definicion base vive en db_test_p04, que es donde estan los cinco casos.
--
-- Uso:
--   USE db_test_doc;
--   SET SESSION group_concat_max_len = 100000;
--   SELECT * FROM vw_casos ORDER BY caso_numero;
-- ============================================================================

USE db_test_p04;

SET SESSION group_concat_max_len = 100000;

CREATE OR REPLACE VIEW vw_casos AS
SELECT
  l.case_number AS caso_numero,
  CASE l.case_number
    WHEN 1 THEN 'Caso 1 - Compra exitosa con debito'
    WHEN 2 THEN 'Caso 2 - Credito 6 MSI, reclamo y reenvio'
    WHEN 3 THEN 'Caso 3 - Cancelacion parcial y reembolso'
    WHEN 4 THEN 'Caso 4 - SPEI y recoleccion en punto'
    WHEN 5 THEN 'Caso 5 - Sin inventario y cupon reasignado'
    ELSE 'Caso P04'
  END AS caso,
  l.run_code,
  l.db_user AS conexion,
  l.status AS corrida_estado,
  l.started_at AS corrida_inicio,
  l.finished_at AS corrida_fin,
  l.notes AS corrida_notas,

  o.ID AS orden_ID,
  o.order_number AS orden_numero,
  o.status AS orden_estado,
  o.creation_date AS orden_fecha,
  o.subtotal AS orden_subtotal,
  o.tax AS orden_impuesto,
  o.shipping_cost AS orden_envio_costo,
  o.total AS orden_total,

  u.ID AS usuario_ID,
  u.nick AS usuario,
  u.email AS usuario_correo,
  u.status + 0 AS usuario_activo,
  COALESCE((
    SELECT GROUP_CONCAT(
             CONCAT(r.name,
                    CASE WHEN ur.status + 0 = 1 THEN ' [activo]' ELSE ' [inactivo]' END,
                    CASE WHEN ur.is_default + 0 = 1 THEN ' [default]' ELSE '' END)
             ORDER BY ur.is_default DESC, r.name SEPARATOR ' | ')
    FROM tbd_users_roles ur
    JOIN tb_roles r ON r.ID = ur.role_ID
    WHERE ur.user_ID = u.ID
  ), 'Sin roles') AS usuario_roles,

  a.ID AS direccion_ID,
  a.label AS direccion_etiqueta,
  a.address_type AS direccion_tipo,
  a.street AS direccion_calle,
  a.city AS direccion_ciudad,
  a.state AS direccion_estado,
  a.postal_code AS direccion_cp,

  pay.ID AS pago_ID,
  pay.method AS pago_metodo,
  pay.status AS pago_estado,
  pay.amount AS pago_monto,
  pay.reference AS pago_referencia,
  pay.paid_at AS pago_fecha,
  pm.method_type AS metodo_tipo,
  pm.alias AS metodo_alias,
  pm.account_number AS cuenta_simulada,
  pm.bank AS banco,

  prd.lineas AS productos_lineas,
  prd.piezas AS productos_piezas,
  prd.proveedores AS productos_proveedores,
  prd.subtotal_productos AS productos_subtotal,
  prd.productos AS productos_detalle,

  ins.cuotas AS cuotas_total,
  ins.aprobadas AS cuotas_aprobadas,
  ins.rechazadas AS cuotas_rechazadas,
  ins.pendientes AS cuotas_pendientes,
  ins.cuotas_detalle AS cuotas_detalle,
  trx.transacciones AS transacciones_detalle,

  cl.claim_number AS reclamo_numero,
  cl.claim_type AS reclamo_tipo,
  cl.status AS reclamo_estado,
  cl.description AS reclamo_descripcion,
  cl.resolution AS reclamo_resolucion,
  cl.resolved_at AS reclamo_fecha_resolucion,
  (
    SELECT GROUP_CONCAT(
             CONCAT(ci.product_ID, ':', p.name, ' x', ci.quantity, ' (', ci.status, ')')
             ORDER BY ci.product_ID SEPARATOR ' | ')
    FROM tb_claim_items ci
    JOIN tb_products p ON p.ID = ci.product_ID
    WHERE ci.claim_ID = cl.ID
  ) AS reclamo_productos,

  rs.tracking_number AS reenvio_guia,
  rs.status AS reenvio_estado,
  rs.shipped_at AS reenvio_fecha_envio,
  rs.delivered_at AS reenvio_fecha_entrega,
  rc.name AS reenvio_transportista,

  rf.refund_number AS reembolso_numero,
  rf.amount AS reembolso_monto,
  rf.status AS reembolso_estado,
  rf.reason AS reembolso_motivo,
  rf.processed_at AS reembolso_fecha,

  adj.ajustes_total AS ajustes_total,
  adj.ajuste_monto AS ajustes_monto,
  adj.ajustes_detalle AS ajustes_detalle,

  cp.code AS cupon_codigo,
  cp.discount_type AS cupon_tipo,
  cp.discount_value AS cupon_valor,
  cp.used_count AS cupon_usos,
  cp.status + 0 AS cupon_activo,
  cru.status AS cupon_canje_estado,
  cru.redeemed_at AS cupon_canje_fecha,
  cru.reversed_at AS cupon_reversion_fecha,

  sh.tracking_number AS envio_guia,
  sh.status AS envio_estado,
  sh.shipped_at AS envio_fecha_envio,
  sh.delivered_at AS envio_fecha_entrega,
  sc.name AS envio_transportista,
  evs.eventos_envio AS envio_eventos,
  evr.eventos_reenvio AS reenvio_eventos,

  inv.inventario AS inventario_productos,

  CONCAT('Orden: ', o.status, ' | Pago: ', pay.status, ' | Total: ', o.total) AS resultado_operativo,
  CASE l.case_number
    WHEN 1 THEN 'Compra exitosa con tarjeta de debito; pago aprobado y entrega'
    WHEN 2 THEN 'Credito a 6 MSI; 5 cuotas aprobadas y 1 rechazada por limite; reclamo y reenvio'
    WHEN 3 THEN 'Cancelacion parcial; ajuste, reembolso y entrega del saldo'
    WHEN 4 THEN 'Pago SPEI; intento de entrega fallido y recoleccion en punto'
    WHEN 5 THEN 'Orden cancelada por falta de inventario; cupon reasignado'
    ELSE 'Caso P04'
  END AS resumen_caso

FROM vw_p04_ultimas_corridas l
JOIN tb_orders o ON o.order_number = l.run_code
JOIN tb_users u ON u.ID = o.user_ID
LEFT JOIN tb_addresses a ON a.ID = o.shipping_address_ID
LEFT JOIN tb_payments pay ON pay.order_ID = o.ID
LEFT JOIN tb_payment_methods pm ON pm.ID = pay.payment_method_ID

LEFT JOIN (
  SELECT oi.order_ID,
         COUNT(*) AS lineas,
         SUM(oi.quantity) AS piezas,
         COUNT(DISTINCT p.supplier_ID) AS proveedores,
         SUM(oi.subtotal) AS subtotal_productos,
         GROUP_CONCAT(
           CONCAT(p.ID, ':', p.name, ' x', oi.quantity, ' = ', oi.subtotal)
           ORDER BY p.ID SEPARATOR ' | '
         ) AS productos
  FROM tbd_orders_products oi
  JOIN tb_products p ON p.ID = oi.product_ID
  GROUP BY oi.order_ID
) prd ON prd.order_ID = o.ID

LEFT JOIN (
  SELECT payment_ID,
         COUNT(*) AS cuotas,
         SUM(status = 'Aprobada') AS aprobadas,
         SUM(status = 'Rechazada') AS rechazadas,
         SUM(status = 'Pendiente') AS pendientes,
         GROUP_CONCAT(
           CONCAT(installment_no, ':', status, ':', amount)
           ORDER BY installment_no SEPARATOR ' | '
         ) AS cuotas_detalle
  FROM tb_payment_installments
  GROUP BY payment_ID
) ins ON ins.payment_ID = pay.ID

LEFT JOIN (
  SELECT payment_ID,
         GROUP_CONCAT(
           CONCAT(transaction_code, ':', status, ':', response_code)
           ORDER BY ID SEPARATOR ' | '
         ) AS transacciones
  FROM tb_transactions
  GROUP BY payment_ID
) trx ON trx.payment_ID = pay.ID

LEFT JOIN (
  SELECT c.*
  FROM tb_claims c
  JOIN (
    SELECT order_ID, MAX(ID) AS max_id
    FROM tb_claims
    GROUP BY order_ID
  ) m ON m.max_id = c.ID
) cl ON cl.order_ID = o.ID

LEFT JOIN (
  SELECT r.*
  FROM tb_reshipments r
  JOIN (
    SELECT claim_ID, MAX(ID) AS max_id
    FROM tb_reshipments
    GROUP BY claim_ID
  ) m ON m.max_id = r.ID
) rs ON rs.claim_ID = cl.ID
LEFT JOIN tb_carriers rc ON rc.ID = rs.carrier_ID

LEFT JOIN (
  SELECT r.*
  FROM tb_refunds r
  JOIN (
    SELECT order_ID, MAX(ID) AS max_id
    FROM tb_refunds
    GROUP BY order_ID
  ) m ON m.max_id = r.ID
) rf ON rf.order_ID = o.ID

LEFT JOIN (
  SELECT order_ID,
         COUNT(*) AS ajustes_total,
         SUM(amount) AS ajuste_monto,
         GROUP_CONCAT(
           CONCAT(adjustment_type, ':', amount)
           ORDER BY ID SEPARATOR ' | '
         ) AS ajustes_detalle
  FROM tb_order_adjustments
  GROUP BY order_ID
) adj ON adj.order_ID = o.ID

LEFT JOIN tb_coupons cp ON cp.ID = o.coupon_ID

LEFT JOIN (
  SELECT cr.*
  FROM tb_coupon_redemptions cr
  JOIN (
    SELECT order_ID, MAX(ID) AS max_id
    FROM tb_coupon_redemptions
    GROUP BY order_ID
  ) m ON m.max_id = cr.ID
) cru ON cru.order_ID = o.ID

LEFT JOIN tb_shipments sh ON sh.order_ID = o.ID
LEFT JOIN tb_carriers sc ON sc.ID = sh.carrier_ID

LEFT JOIN (
  SELECT shipment_ID,
         GROUP_CONCAT(
           CONCAT(event_type, ':', description)
           ORDER BY ID SEPARATOR ' | '
         ) AS eventos_envio
  FROM tb_shipment_events
  WHERE shipment_ID IS NOT NULL
  GROUP BY shipment_ID
) evs ON evs.shipment_ID = sh.ID

LEFT JOIN (
  SELECT reshipment_ID,
         GROUP_CONCAT(
           CONCAT(event_type, ':', description)
           ORDER BY ID SEPARATOR ' | '
         ) AS eventos_reenvio
  FROM tb_shipment_events
  WHERE reshipment_ID IS NOT NULL
  GROUP BY reshipment_ID
) evr ON evr.reshipment_ID = rs.ID

LEFT JOIN (
  SELECT oi.order_ID,
         GROUP_CONCAT(
           CONCAT(p.ID, ':', p.name, ' stock=', i.stock, ', reservado=', i.reserved_stock)
           ORDER BY p.ID SEPARATOR ' | '
         ) AS inventario
  FROM tbd_orders_products oi
  JOIN tb_inventory i ON i.product_ID = oi.product_ID
  JOIN tb_products p ON p.ID = i.product_ID
  GROUP BY oi.order_ID
) inv ON inv.order_ID = o.ID;

SELECT 'VISTA_CASOS_OK' AS resultado;
SELECT COUNT(*) AS casos_en_vista FROM vw_casos;

-- ----------------------------------------------------------------------------
-- 2. Vista publicada en la base principal db_test_doc.
--    Lee la vista consolidada de db_test_p04 para no duplicar la logica.
-- ----------------------------------------------------------------------------
CREATE OR REPLACE VIEW db_test_doc.vw_casos AS
SELECT * FROM db_test_p04.vw_casos;

SELECT 'VISTA_CASOS_DB_TEST_DOC_OK' AS resultado;
SELECT COUNT(*) AS casos_en_vista FROM db_test_doc.vw_casos;

SELECT 'DETALLE CONSOLIDADO DE LOS CINCO CASOS (db_test_doc)' AS seccion;
SELECT * FROM db_test_doc.vw_casos ORDER BY caso_numero\G
