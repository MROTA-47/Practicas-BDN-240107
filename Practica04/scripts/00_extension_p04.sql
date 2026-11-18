-- ============================================================================
-- PRACTICA 04 - EXTENSION DEL MODELO PARA LOS PROCESOS DE COMPRA
-- Alumno: Rene David Cabrera Gonzalez | Matricula: 240107
-- Base de trabajo: db_test_p04 (copia de db_test_doc)
-- Motor: MySQL 8.0.46 / InnoDB / utf8mb4
-- ============================================================================
-- Esta extension es ADITIVA sobre la copia db_test_p04. Conserva las 25 tablas
-- de la Practica 03 y solo agrega lo necesario para los procesos de compra:
--   * agrega una etiqueta a las direcciones (Casa, Trabajo, Casa Papas, Pickup)
--   * agrega la tabla dependiente tb_payment_methods y su llave en tb_payments
--   * agrega tablas de apoyo para mensualidades, reclamaciones, reenvios,
--     cancelaciones parciales, reembolsos y reasignacion de cupones.
--
-- Se ejecuta UNA VEZ sobre una copia limpia de db_test_doc. El script
-- tools/preparar_p04.ps1 crea la copia db_test_p04 desde cero.
-- ============================================================================

USE db_test_p04;

-- ----------------------------------------------------------------------------
-- 1. Etiqueta de la direccion: permite distinguir Casa, Trabajo, Casa Papas
--    y Punto de recoleccion sin alterar el significado de street/city/state.
-- ----------------------------------------------------------------------------
ALTER TABLE tb_addresses
  ADD COLUMN label VARCHAR(50) DEFAULT NULL AFTER address_type;

-- ----------------------------------------------------------------------------
-- 2. Metodos de pago del usuario (tabla dependiente de tb_users)
--    El numero de cuenta es SIMULADO y tiene exactamente 16 digitos.
-- ----------------------------------------------------------------------------
CREATE TABLE tb_payment_methods (
  ID             INT NOT NULL AUTO_INCREMENT,
  user_ID        INT NOT NULL,
  method_type    ENUM('TarjetaDebito','TarjetaCredito','TarjetaDigital','SPEI','CuponRegalo') NOT NULL,
  alias          VARCHAR(50) NOT NULL,
  account_number CHAR(16) DEFAULT NULL,
  bank           VARCHAR(50) DEFAULT NULL,
  status         BIT(1) NOT NULL DEFAULT b'1',
  creation_date  DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (ID),
  UNIQUE KEY uq_payment_methods_user_alias (user_ID, alias),
  KEY idx_payment_methods_user (user_ID),
  CONSTRAINT fk_payment_methods_user FOREIGN KEY (user_ID) REFERENCES tb_users (ID)
    ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT ck_payment_methods_account
    CHECK (account_number IS NULL OR CHAR_LENGTH(account_number) = 16)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- ----------------------------------------------------------------------------
-- 3. Vinculo del pago con el metodo registrado por el usuario.
--    Tambien se amplia el ENUM para representar el pago con cupon regalo.
-- ----------------------------------------------------------------------------
ALTER TABLE tb_payments
  MODIFY COLUMN method ENUM('Tarjeta','PayPal','Transferencia','Efectivo','Cupon')
    NOT NULL,
  ADD COLUMN payment_method_ID INT DEFAULT NULL AFTER order_ID,
  ADD KEY idx_payments_method (payment_method_ID),
  ADD CONSTRAINT fk_payments_method FOREIGN KEY (payment_method_ID)
    REFERENCES tb_payment_methods (ID)
    ON UPDATE CASCADE ON DELETE SET NULL;

-- ----------------------------------------------------------------------------
-- 4. Mensualidades de un pago (caso 2: 6 pagos mensuales)
-- ----------------------------------------------------------------------------
CREATE TABLE tb_payment_installments (
  ID             INT NOT NULL AUTO_INCREMENT,
  payment_ID     INT NOT NULL,
  installment_no TINYINT NOT NULL,
  due_date       DATE NOT NULL,
  amount         DECIMAL(12,2) NOT NULL,
  status         ENUM('Pendiente','Aprobada','Rechazada') NOT NULL DEFAULT 'Pendiente',
  transaction_ID INT DEFAULT NULL,
  created_at     DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (ID),
  UNIQUE KEY uq_installments_payment_no (payment_ID, installment_no),
  KEY idx_installments_transaction (transaction_ID),
  CONSTRAINT fk_installments_payment FOREIGN KEY (payment_ID) REFERENCES tb_payments (ID)
    ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT fk_installments_transaction FOREIGN KEY (transaction_ID) REFERENCES tb_transactions (ID)
    ON UPDATE CASCADE ON DELETE SET NULL,
  CONSTRAINT ck_installments_amount CHECK (amount >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- ----------------------------------------------------------------------------
-- 5. Reclamaciones y detalle de productos reclamados (caso 2)
-- ----------------------------------------------------------------------------
CREATE TABLE tb_claims (
  ID            INT NOT NULL AUTO_INCREMENT,
  claim_number  VARCHAR(30) NOT NULL,
  order_ID      INT NOT NULL,
  user_ID       INT NOT NULL,
  claim_type    ENUM('ProductoDanado','Devolucion','Reembolso','Reenvio') NOT NULL,
  description   VARCHAR(255) NOT NULL,
  status        ENUM('Abierta','EnRevision','Aprobada','Resuelta','Rechazada')
                  NOT NULL DEFAULT 'Abierta',
  resolution    VARCHAR(255) DEFAULT NULL,
  creation_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  resolved_at   DATETIME DEFAULT NULL,
  PRIMARY KEY (ID),
  UNIQUE KEY uq_claims_number (claim_number),
  KEY idx_claims_order (order_ID),
  KEY idx_claims_user (user_ID),
  CONSTRAINT fk_claims_order FOREIGN KEY (order_ID) REFERENCES tb_orders (ID)
    ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT fk_claims_user FOREIGN KEY (user_ID) REFERENCES tb_users (ID)
    ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE tb_claim_items (
  claim_ID   INT NOT NULL,
  product_ID INT NOT NULL,
  quantity   INT NOT NULL,
  reason     VARCHAR(150) NOT NULL,
  status     ENUM('Reportado','Aprobado','Rechazado','Reenviado')
               NOT NULL DEFAULT 'Reportado',
  PRIMARY KEY (claim_ID, product_ID),
  KEY idx_claim_items_product (product_ID),
  CONSTRAINT fk_claim_items_claim FOREIGN KEY (claim_ID) REFERENCES tb_claims (ID)
    ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT fk_claim_items_product FOREIGN KEY (product_ID) REFERENCES tb_products (ID)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT ck_claim_items_qty CHECK (quantity > 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- ----------------------------------------------------------------------------
-- 6. Reenvios: una orden solo admite un envio original en tb_shipments,
--    por eso el reenvio se guarda en su propia tabla dependiente del reclamo.
-- ----------------------------------------------------------------------------
CREATE TABLE tb_reshipments (
  ID                   INT NOT NULL AUTO_INCREMENT,
  claim_ID             INT NOT NULL,
  original_shipment_ID INT DEFAULT NULL,
  carrier_ID           INT NOT NULL,
  tracking_number      VARCHAR(50) NOT NULL,
  status               ENUM('Preparando','EnTransito','Entregado','Devuelto')
                         NOT NULL DEFAULT 'Preparando',
  address_ID           INT DEFAULT NULL,
  shipped_at           DATETIME DEFAULT NULL,
  delivered_at         DATETIME DEFAULT NULL,
  creation_date        DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (ID),
  UNIQUE KEY uq_reshipments_tracking (tracking_number),
  KEY idx_reshipments_claim (claim_ID),
  KEY idx_reshipments_original (original_shipment_ID),
  KEY idx_reshipments_carrier (carrier_ID),
  KEY idx_reshipments_address (address_ID),
  CONSTRAINT fk_reshipments_claim FOREIGN KEY (claim_ID) REFERENCES tb_claims (ID)
    ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT fk_reshipments_original FOREIGN KEY (original_shipment_ID) REFERENCES tb_shipments (ID)
    ON UPDATE CASCADE ON DELETE SET NULL,
  CONSTRAINT fk_reshipments_carrier FOREIGN KEY (carrier_ID) REFERENCES tb_carriers (ID)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT fk_reshipments_address FOREIGN KEY (address_ID) REFERENCES tb_addresses (ID)
    ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- ----------------------------------------------------------------------------
-- 7. Eventos logisticos: entrega, intento fallido, recoleccion en punto.
-- ----------------------------------------------------------------------------
CREATE TABLE tb_shipment_events (
  ID            INT NOT NULL AUTO_INCREMENT,
  shipment_ID   INT DEFAULT NULL,
  reshipment_ID INT DEFAULT NULL,
  event_type    ENUM('Preparando','EnTransito','IntentoEntrega','Entregado',
                     'Devuelto','Recogido','Reenvio') NOT NULL,
  description   VARCHAR(255) NOT NULL,
  location      VARCHAR(150) DEFAULT NULL,
  event_at      DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (ID),
  KEY idx_shipment_events_shipment (shipment_ID),
  KEY idx_shipment_events_reshipment (reshipment_ID),
  CONSTRAINT fk_shipment_events_shipment FOREIGN KEY (shipment_ID) REFERENCES tb_shipments (ID)
    ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT fk_shipment_events_reshipment FOREIGN KEY (reshipment_ID) REFERENCES tb_reshipments (ID)
    ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- ----------------------------------------------------------------------------
-- 8. Ajustes de orden y reembolsos (caso 3: cancelacion parcial)
-- ----------------------------------------------------------------------------
CREATE TABLE tb_order_adjustments (
  ID               INT NOT NULL AUTO_INCREMENT,
  order_ID         INT NOT NULL,
  adjustment_type  ENUM('CancelacionParcial','CancelacionTotal',
                         'ReembolsoParcial','ReasignacionCupon') NOT NULL,
  product_ID       INT DEFAULT NULL,
  quantity         INT DEFAULT NULL,
  amount           DECIMAL(12,2) NOT NULL DEFAULT 0,
  reason           VARCHAR(255) NOT NULL,
  created_at       DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (ID),
  KEY idx_adjustments_order (order_ID),
  KEY idx_adjustments_product (product_ID),
  CONSTRAINT fk_adjustments_order FOREIGN KEY (order_ID) REFERENCES tb_orders (ID)
    ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT fk_adjustments_product FOREIGN KEY (product_ID) REFERENCES tb_products (ID)
    ON UPDATE CASCADE ON DELETE SET NULL,
  CONSTRAINT ck_adjustments_amount CHECK (amount >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE tb_refunds (
  ID             INT NOT NULL AUTO_INCREMENT,
  refund_number  VARCHAR(30) NOT NULL,
  order_ID       INT NOT NULL,
  payment_ID     INT DEFAULT NULL,
  adjustment_ID  INT DEFAULT NULL,
  amount         DECIMAL(12,2) NOT NULL,
  status         ENUM('Pendiente','Aprobado','Reembolsado','Rechazado')
                   NOT NULL DEFAULT 'Pendiente',
  reason         VARCHAR(255) NOT NULL,
  creation_date  DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  processed_at   DATETIME DEFAULT NULL,
  PRIMARY KEY (ID),
  UNIQUE KEY uq_refunds_number (refund_number),
  KEY idx_refunds_order (order_ID),
  KEY idx_refunds_payment (payment_ID),
  KEY idx_refunds_adjustment (adjustment_ID),
  CONSTRAINT fk_refunds_order FOREIGN KEY (order_ID) REFERENCES tb_orders (ID)
    ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT fk_refunds_payment FOREIGN KEY (payment_ID) REFERENCES tb_payments (ID)
    ON UPDATE CASCADE ON DELETE SET NULL,
  CONSTRAINT fk_refunds_adjustment FOREIGN KEY (adjustment_ID) REFERENCES tb_order_adjustments (ID)
    ON UPDATE CASCADE ON DELETE SET NULL,
  CONSTRAINT ck_refunds_amount CHECK (amount >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- ----------------------------------------------------------------------------
-- 9. Trazabilidad de cupones aplicados y reasignados (caso 5)
-- ----------------------------------------------------------------------------
CREATE TABLE tb_coupon_redemptions (
  ID           INT NOT NULL AUTO_INCREMENT,
  coupon_ID    INT NOT NULL,
  order_ID     INT NOT NULL,
  user_ID      INT NOT NULL,
  status       ENUM('Aplicado','Reversado') NOT NULL DEFAULT 'Aplicado',
  redeemed_at  DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  reversed_at  DATETIME DEFAULT NULL,
  PRIMARY KEY (ID),
  UNIQUE KEY uq_coupon_redemptions (coupon_ID, order_ID),
  KEY idx_coupon_redemptions_order (order_ID),
  KEY idx_coupon_redemptions_user (user_ID),
  CONSTRAINT fk_coupon_redemptions_coupon FOREIGN KEY (coupon_ID) REFERENCES tb_coupons (ID)
    ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT fk_coupon_redemptions_order FOREIGN KEY (order_ID) REFERENCES tb_orders (ID)
    ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT fk_coupon_redemptions_user FOREIGN KEY (user_ID) REFERENCES tb_users (ID)
    ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- ----------------------------------------------------------------------------
-- 10. Bitacora de ejecuciones de la practica (una fila por caso ejecutado).
-- ----------------------------------------------------------------------------
CREATE TABLE tb_p04_runs (
  ID          INT NOT NULL AUTO_INCREMENT,
  run_code    VARCHAR(30) NOT NULL,
  case_number TINYINT NOT NULL,
  db_user     VARCHAR(100) NOT NULL,
  status      ENUM('EnProceso','Completado','Fallido') NOT NULL DEFAULT 'EnProceso',
  started_at  DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  finished_at DATETIME DEFAULT NULL,
  notes       VARCHAR(255) DEFAULT NULL,
  PRIMARY KEY (ID),
  UNIQUE KEY uq_p04_runs_code (run_code),
  KEY idx_p04_runs_case (case_number)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- Vista de apoyo: ultima corrida de cada caso, sin duplicar filas si se
-- ejecuta varias veces el mismo escenario.
CREATE OR REPLACE VIEW vw_p04_ultimas_corridas AS
SELECT r.*
FROM tb_p04_runs r
JOIN (
  SELECT case_number, MAX(ID) AS max_id
  FROM tb_p04_runs
  GROUP BY case_number
) m ON m.max_id = r.ID;

SELECT 'EXTENSION_P04_OK' AS resultado;
SELECT COUNT(*) AS tablas_nuevas
FROM information_schema.TABLES
WHERE TABLE_SCHEMA = 'db_test_p04'
  AND TABLE_NAME IN ('tb_payment_methods','tb_payment_installments','tb_claims',
                     'tb_claim_items','tb_reshipments','tb_shipment_events',
                     'tb_order_adjustments','tb_refunds','tb_coupon_redemptions',
                     'tb_p04_runs');
