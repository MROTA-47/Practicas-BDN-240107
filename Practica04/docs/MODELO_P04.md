# Modelo P04 — Extensión de la base E-Commerce para los procesos de compra

**Alumno:** Rene David Cabrera Gonzalez · **Matrícula:** 240107  
**Base:** `db_test_p04` (copia aislada de `db_test_doc`) · **Motor:** MySQL 8.0.46 · **InnoDB / utf8mb4**

> **Diccionario de Datos y MERE publicados (Práctica 03):**  
> [Abrir la página interactiva del diccionario y el diagrama E-R](https://htmlpreview.github.io/?https://gist.githubusercontent.com/MROTA-47/a4b4b5c37fab55b014785c938757bc1e/raw/da99a92bb3860e1dae9f77e14fc2ec38a39429e3/index.html)  
> Enlace corto: [https://is.gd/pBhRHS](https://is.gd/pBhRHS)

La Práctica 04 **no reemplaza** el modelo de la Práctica 03. Conserva las 25 tablas y 32 llaves
foráneas originales y agrega una extensión aditiva de 10 tablas, 22 llaves foráneas, dos vistas
y tres cambios de columnas/ENUM. Todo vive en `db_test_p04`; las tablas y los datos publicados
de P03 siguen intactos. La vista de consulta `db_test_doc.vw_casos` se publica en la base
principal y lee los cinco casos desde `db_test_p04`.

---

## 1. Alcance de la extensión

| Cambio | Tipo | Motivo |
|---|---|---|
| `tb_addresses.label` | Columna nueva | Distinguir `Casa`, `Trabajo`, `Casa Papas` y `Punto de recoleccion`. |
| `tb_payment_methods` | Tabla nueva | Registrar tarjetas, SPEI y cupón del usuario; cuenta simulada de 16 dígitos. |
| `tb_payments.payment_method_ID` | Columna y FK nuevas | Vincular cada pago con el método registrado. |
| `tb_payments.method` | ENUM ampliado | Agregar `Cupon` a los métodos del núcleo. |
| `tb_payment_installments` | Tabla nueva | Mensualidades del caso 2. |
| `tb_claims` | Tabla nueva | Reclamo del caso 2. |
| `tb_claim_items` | Tabla nueva | Producto y cantidad reclamados. |
| `tb_reshipments` | Tabla nueva | Reenvío autorizado. |
| `tb_shipment_events` | Tabla nueva | Intentos, entregas y recolección. |
| `tb_order_adjustments` | Tabla nueva | Cancelación parcial o total. |
| `tb_refunds` | Tabla nueva | Reembolso del caso 3. |
| `tb_coupon_redemptions` | Tabla nueva | Canje y reversión del cupón del caso 5. |
| `tb_p04_runs` | Tabla nueva | Bitácora de las cinco corridas. |
| `vw_p04_ultimas_corridas` | Vista nueva | Última corrida de cada caso sin duplicados. |
| `vw_casos` | Vista nueva | Una fila por caso con todo el detalle consolidado; se publica en `db_test_doc`. |

---

## 2. Diagrama de relaciones de la extensión

```mermaid
erDiagram
    tb_users ||--o{ tb_addresses : registra
    tb_users ||--o{ tb_payment_methods : posee
    tb_payment_methods ||--o{ tb_payments : paga_con
    tb_orders ||--o{ tb_payments : genera
    tb_payments ||--o{ tb_payment_installments : divide
    tb_transactions ||--o{ tb_payment_installments : autoriza

    tb_orders ||--o{ tb_claims : recibe
    tb_users ||--o{ tb_claims : presenta
    tb_claims ||--o{ tb_claim_items : detalla
    tb_products ||--o{ tb_claim_items : reclamado
    tb_claims ||--o{ tb_reshipments : origina
    tb_shipments ||--o{ tb_reshipments : original
    tb_carriers ||--o{ tb_reshipments : transporta
    tb_addresses ||--o{ tb_reshipments : destino
    tb_shipments ||--o{ tb_shipment_events : registra
    tb_reshipments ||--o{ tb_shipment_events : registra

    tb_orders ||--o{ tb_order_adjustments : ajusta
    tb_products ||--o{ tb_order_adjustments : afecta
    tb_orders ||--o{ tb_refunds : reembolsa
    tb_payments ||--o{ tb_refunds : devuelve
    tb_order_adjustments ||--o{ tb_refunds : compensa

    tb_coupons ||--o{ tb_coupon_redemptions : canjea
    tb_orders ||--o{ tb_coupon_redemptions : aplica
    tb_users ||--o{ tb_coupon_redemptions : usa

    tb_p04_runs {
        int ID PK
        varchar run_code UK
        tinyint case_number
        varchar db_user
        enum status
    }
```

`tb_p04_runs` no depende de las tablas de negocio: es una bitácora técnica de la práctica.
La vista `vw_p04_ultimas_corridas` selecciona la fila de mayor `ID` por `case_number`.
La vista `db_test_doc.vw_casos` consolida los cinco casos en una fila por caso y se apoya en
`db_test_p04.vw_casos`; no duplica datos.

---

## 3. Tablas y reglas

### 3.1 `tb_payment_methods`

Métodos de pago del usuario. `method_type` admite `TarjetaDebito`, `TarjetaCredito`,
`TarjetaDigital`, `SPEI` y `CuponRegalo`.

- PK `ID`; FK `user_ID` → `tb_users.ID` (`ON DELETE CASCADE`).
- `UNIQUE (user_ID, alias)` evita dos métodos con el mismo alias para un usuario.
- `account_number` es `CHAR(16)` y el CHECK `ck_payment_methods_account` exige exactamente
  16 caracteres cuando no es `NULL`; el cupón puede quedar sin número.
- `status BIT(1)` indica si el método está activo.

### 3.2 `tb_payments.payment_method_ID` y `tb_payments.method`

- `payment_method_ID` → `tb_payment_methods.ID` (`ON DELETE SET NULL`).
- El ENUM del núcleo se amplía con `Cupon`; los valores anteriores se conservan.
- Un pago aprobado se vincula al método que lo originó. Los pagos del núcleo que no tengan
  método registrado pueden quedar con `NULL`.

### 3.3 `tb_payment_installments`

Una fila por mensualidad. En el caso 2 hay 6 filas para un solo pago.

- FK `payment_ID` → `tb_payments.ID` (`ON DELETE CASCADE`).
- FK `transaction_ID` → `tb_transactions.ID` (`ON DELETE SET NULL`).
- `UNIQUE (payment_ID, installment_no)`.
- `status`: `Pendiente`, `Aprobada`, `Rechazada`.
- `amount >= 0`.
- La suma de las cuotas debe coincidir con el monto del pago; la verificación `06` lo comprueba
  para el caso 2. La regla se valida en la aplicación, no con un trigger.

### 3.4 `tb_claims` y `tb_claim_items`

Reclamo del caso 2 por producto defectuoso.

- `tb_claims`: FK `order_ID` → `tb_orders.ID` (`CASCADE`); FK `user_ID` → `tb_users.ID`
  (`RESTRICT`); `claim_number` único; estados `Abierta`, `EnRevision`, `Aprobada`,
  `Resuelta`, `Rechazada`.
- `tb_claim_items`: PK compuesta `(claim_ID, product_ID)`; FK al reclamo (`CASCADE`) y al
  producto (`RESTRICT`); `quantity > 0`; estado del artículo `Reportado`, `Aprobado`,
  `Rechazado` o `Reenviado`.

### 3.5 `tb_reshipments`

Reenvío de un reclamo. Se separa de `tb_shipments` porque el modelo base está pensado para un
envío original por orden.

- FK `claim_ID` → `tb_claims.ID` (`CASCADE`).
- FK `original_shipment_ID` → `tb_shipments.ID` (`SET NULL`).
- FK `carrier_ID` → `tb_carriers.ID` (`RESTRICT`).
- FK `address_ID` → `tb_addresses.ID` (`SET NULL`).
- `tracking_number` único; estados `Preparando`, `EnTransito`, `Entregado`, `Devuelto`.

### 3.6 `tb_shipment_events`

Bitácora logística de un envío o de un reenvío.

- FK `shipment_ID` → `tb_shipments.ID` (`CASCADE`).
- FK `reshipment_ID` → `tb_reshipments.ID` (`CASCADE`).
- `event_type`: `Preparando`, `EnTransito`, `IntentoEntrega`, `Entregado`, `Devuelto`,
  `Recogido`, `Reenvio`.
- Por diseño, cada evento se asocia a un envío **o** a un reenvío; la aplicación controla que
  no se usen ambos a la vez. Ambas llaves son opcionales para permitir el registro histórico.

### 3.7 `tb_order_adjustments` y `tb_refunds`

Cancelación parcial del caso 3 y su reembolso.

- `tb_order_adjustments`: FK `order_ID` (`CASCADE`) y `product_ID` (`SET NULL`); tipo
  `CancelacionParcial`, `CancelacionTotal`, `ReembolsoParcial` o `ReasignacionCupon`;
  `amount >= 0`.
- `tb_refunds`: FK `order_ID` (`CASCADE`), `payment_ID` (`SET NULL`) y `adjustment_ID`
  (`SET NULL`); `refund_number` único; estados `Pendiente`, `Aprobado`, `Reembolsado`,
  `Rechazado`; `amount >= 0`.
- En el caso 3 el ajuste y el reembolso son 1:1. La base permite más de un reembolso por
  ajuste; la aplicación genera uno solo.

### 3.8 `tb_coupon_redemptions`

Trazabilidad del cupón del caso 5.

- FK `coupon_ID` → `tb_coupons.ID` (`CASCADE`).
- FK `order_ID` → `tb_orders.ID` (`CASCADE`).
- FK `user_ID` → `tb_users.ID` (`RESTRICT`).
- `UNIQUE (coupon_ID, order_ID)` evita el doble canje en la misma orden.
- `status`: `Aplicado` o `Reversado`; `reversed_at` guarda la fecha de reversión.
- El caso 5 deja el canje en `Reversado` y devuelve `tb_coupons.used_count` a `0`.

### 3.9 `tb_p04_runs` y `vw_p04_ultimas_corridas`

- `run_code` único; `case_number` identifica el escenario; `db_user` registra la conexión
  (`AppWeb@localhost` o `AppMobile@localhost`); `status` es `EnProceso`, `Completado` o
  `Fallido`.
- La vista devuelve la última fila de cada caso, de modo que una nueva ejecución no duplica el
  resumen.

### 3.10 `vw_casos`

Vista de consulta para revisar toda la información de los cinco casos en una sola consulta.

- Se publica como `db_test_doc.vw_casos` y su definición base está en `db_test_p04.vw_casos`.
- Devuelve **una fila por caso** (5 filas) con: corrida, usuario y roles, orden y dirección,
  pago y método simulado, productos, cuotas, transacciones, reclamo, reenvío, reembolso,
  ajustes, cupón, envío, eventos e inventario.
- Se genera con `scripts/10_vista_casos.sql`; la evidencia `09` muestra el resultado completo.
- Es de solo lectura: no modifica tablas ni datos de `db_test_doc`.

---

## 4. Correspondencia con los cinco casos

| Caso | Tablas nuevas o columnas usadas | Resultado |
|---:|---|---|
| 1 | `tb_addresses.label`, `tb_payment_methods`, `tb_payments.payment_method_ID` | Compra con débito, `buyer` activo y entrega. |
| 2 | `tb_payment_installments`, `tb_claims`, `tb_claim_items`, `tb_reshipments`, `tb_shipment_events` | 6 cuotas, rechazo `LIMITE`, reclamo y reenvío. |
| 3 | `tb_order_adjustments`, `tb_refunds` | Cancelación parcial y reembolso. |
| 4 | `tb_addresses.label`, `tb_shipment_events` | SPEI, intento fallido y recolección. |
| 5 | `tb_order_adjustments`, `tb_coupon_redemptions` | Cancelación total y cupón reasignado. |

---

## 5. Integridad y verificaciones

La evidencia `06_verificacion_general.txt` comprueba, entre otras reglas:

- 5 corridas completadas y 5 órdenes P04.
- Pago aprobado en los casos 1–4; pago rechazado en el caso 5.
- 6 cuotas del caso 2: 5 aprobadas, 1 rechazada y suma igual al pago.
- Reclamo resuelto y reenvío entregado.
- Pago original del caso 3 = total final + reembolso.
- 3 líneas del caso 4 con un solo proveedor, pago SPEI e intento fallido con recogida.
- Caso 5 sin envío, con transacción `SIN_STOCK` y cupón reasignado.
- La vista `db_test_doc.vw_casos` devuelve 5 filas, una por caso, con el detalle consolidado.
- Sin pagos, transacciones, envíos, reclamos, reenvíos ni reembolsos huérfanos.
- Productos usados sin stock o reserva negativos.
- 170 registros de auditoría de `AppWeb` y `AppMobile`.

---

## 6. Conservación del modelo publicado

- El diccionario y el MERE publicados conservan las 25 tablas de `db_test_doc` (Práctica 03)
  y su snapshot verificado de **101,718 registros**. El HTML regenerado para documentar
  `vw_casos` muestra 101,730 registros y 51,119 auditorías porque el `event_scheduler` agregó
  12 registros después de ese snapshot; las tablas y los datos de P03 no se modificaron.
- La vista `db_test_doc.vw_casos` es de solo lectura y sí se publica en el diccionario. Las
  tablas de apoyo de P04 no se publican en ese gist; se mantienen en la copia `db_test_p04`
  y en los scripts de esta práctica.
- Las 25 tablas base no se renombraron ni se eliminaron. Los cambios son aditivos y están
  documentados en `scripts/00_extension_p04.sql`.
