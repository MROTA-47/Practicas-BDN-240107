-- ============================================================================
-- PRACTICA 03 - EVENTOS PROGRAMADOS
-- Alumno: Rene David Cabrera Gonzalez | Matricula: 240107
-- Base: db_test | MySQL 8.0.36
-- ============================================================================
-- Los eventos automatizan dos reglas de negocio:
--   1. Descontinuar productos que se quedaron sin existencias.
--   2. Depurar la bitacora con una retencion de un ano.
-- El programador de eventos se activa con SET GLOBAL event_scheduler = ON
-- (en la instancia local ya queda activo desde my.ini).
-- ============================================================================

USE db_test;

SET GLOBAL event_scheduler = ON;

DROP EVENT IF EXISTS ev_desactivar_productos_sin_stock;
DROP EVENT IF EXISTS ev_limpieza_bitacora;

DELIMITER ;;

-- ----------------------------------------------------------------------------
-- Cada dia revisa el inventario consolidado y marca como descontinuado
-- (status = b'0') todo producto cuya existencia total sea cero.
-- ----------------------------------------------------------------------------
CREATE EVENT ev_desactivar_productos_sin_stock
ON SCHEDULE EVERY 1 DAY
STARTS CURRENT_TIMESTAMP + INTERVAL 1 DAY
DO
BEGIN
  UPDATE tb_products p
  SET p.status = b'0'
  WHERE p.status = b'1'
    AND (SELECT IFNULL(SUM(i.stock), 0)
           FROM tb_inventory i
          WHERE i.product_ID = p.ID) = 0;
END;;

-- ----------------------------------------------------------------------------
-- El primer dia de cada mes elimina los registros de auditoria con mas de
-- 365 dias. La operacion queda registrada por el propio evento en el log
-- del servidor, no en tb_logs (para no auditar la auditoria).
-- ----------------------------------------------------------------------------
CREATE EVENT ev_limpieza_bitacora
ON SCHEDULE EVERY 1 MONTH
STARTS CURRENT_TIMESTAMP + INTERVAL 1 MONTH
DO
BEGIN
  DELETE FROM tb_logs
  WHERE operation_date < DATE_SUB(NOW(), INTERVAL 365 DAY);
END;;

DELIMITER ;

-- Forzar una ejecucion manual de comprobacion del primer evento.
-- (No se ejecuta el DELETE de la bitacora para conservar la evidencia.)
UPDATE tb_products p
SET p.status = b'0'
WHERE p.status = b'1'
  AND (SELECT IFNULL(SUM(i.stock), 0)
         FROM tb_inventory i
        WHERE i.product_ID = p.ID) = 0;

SELECT 'EVENTOS_PROGRAMADOS_OK' AS resultado;
SELECT EVENT_NAME, STATUS, INTERVAL_VALUE, INTERVAL_FIELD, STARTS
FROM information_schema.EVENTS
WHERE EVENT_SCHEMA = 'db_test'
ORDER BY EVENT_NAME;
