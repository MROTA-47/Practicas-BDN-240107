# Práctica 04 — Simulación de Procesos de Compra en la Base de E-Commerce

**Alumno:** Rene David Cabrera Gonzalez · **Matrícula:** 240107  
**Materia:** Bases de Datos en la Nube · **Motor:** MySQL 8.0.46 · **Instancia:** `127.0.0.1:40107`  
**Base de trabajo:** `db_test_p04` (copia aislada de `db_test_doc`) · **Repositorio:** privado, rama `main`

> **Diccionario de Datos y MERE renderizados:**  
> [Abrir la página interactiva del diccionario y el diagrama E-R](https://htmlpreview.github.io/?https://gist.githubusercontent.com/MROTA-47/a4b4b5c37fab55b014785c938757bc1e/raw/6b891eda8af79c2cb40d71b18de9d8fae8f0a31b/index.html)  
> Enlace corto: [https://is.gd/pBhRHS](https://is.gd/pBhRHS)

La Práctica 04 ejecuta **cinco casos completos de compra** sobre una copia de la base de la
Práctica 03. Las conexiones se hacen con las cuentas de aplicación **`AppWeb`** y **`AppMobile`**;
los usuarios nuevos comienzan con el rol de negocio **`user_not_registered`** y solo se activa
**`buyer`** cuando el pago es autorizado. La extensión P04 es **aditiva** y vive únicamente en
`db_test_p04`; el diccionario de P03 conserva sus 25 tablas y solo se le añadió la vista de
consulta `db_test_doc.vw_casos`; los respaldos no se modificaron.

| Resultado global | Valor |
|---|---:|
| Casos ejecutados | **5 / 5** |
| Pruebas de aceptación | **17 / 17 PASS** |
| Tablas base en `db_test_p04` | **35** = 25 de P03 + 10 de apoyo P04 |
| Vistas en `db_test_p04` | **27** = 25 de P03 + 2 de P04 (`vw_p04_ultimas_corridas`, `vw_casos`) |
| Vista consolidada en `db_test_doc` | **1** (`vw_casos`, 5 filas) |
| Llaves foráneas | **54** = 32 de P03 + 22 de P04 |
| Usuarios | **7,509** |
| Productos | **7,000** (6,450 activos) |
| Órdenes | **405** = 400 de P03 + 5 de P04 |
| Registros de auditoría | **51,289** |

---

## 1. Entregables

| # | Entregable | Archivo / evidencia |
|---:|---|---|
| 1 | Caso 1: compra exitosa con tarjeta de débito | `scripts/03_caso_1_compra_exitosa.sql` · evidencia `01` |
| 2 | Caso 2: crédito a 6 MSI, reclamo y reenvío | `scripts/04_caso_2_reclamo_reenvio.sql` · evidencia `02` |
| 3 | Caso 3: cancelación parcial y reembolso | `scripts/05_caso_3_cancelacion_parcial.sql` · evidencia `03` |
| 4 | Caso 4: pago SPEI y recolección en punto | `scripts/06_caso_4_punto_recoleccion.sql` · evidencia `04` |
| 5 | Caso 5: sin inventario y reasignación de cupón | `scripts/07_caso_5_sin_inventario.sql` · evidencia `05` |
| 6 | Extensión aditiva del modelo | `scripts/00_extension_p04.sql` |
| 7 | Procedimientos de apoyo | `scripts/02_procedimientos_p04.sql` |
| 8 | Cuentas `AppWeb` / `AppMobile`, rol técnico y privilegios | `scripts/01_usuarios_app_p04.sql` · evidencia `07` |
| 9 | Verificación PASS/FAIL de los cinco casos | `scripts/08_verificacion_p04.sql` · evidencia `06` |
| 10 | Consultas de negocio y trazabilidad | `queries/consultas_negocio_p04.sql` · evidencia `08` |
| 11 | Vista consolidada de los cinco casos | `scripts/10_vista_casos.sql` · vista `db_test_doc.vw_casos` · evidencia `09` |
| 12 | Preparación y ejecución reproducibles | `tools/preparar_p04.ps1`, `tools/ejecutar_p04.ps1` |
| 13 | Documentación y checklist de entrega | `README.md`, `docs/MODELO_P04.md`, `ENTREGA.md` |

Checklist detallado: [`ENTREGA.md`](ENTREGA.md). Modelo P04: [`docs/MODELO_P04.md`](docs/MODELO_P04.md).

---

## 2. Los cinco casos

### Caso 1 — Compra exitosa con tarjeta de débito

- Usuario nuevo con rol inicial `user_not_registered` y conexión **`AppWeb`**.
- Carrito con **5 productos activos** y **9 piezas**.
- Domicilio de envío **Casa**; tarjeta de débito simulada de **16 dígitos**.
- Un solo pago aprobado; se activa `buyer`, se descuenta inventario y se entrega.
- Resultado: orden `401`, total **$177,631.07**, pago `241`, envío entregado.

Evidencia: [`docs/evidencias/01_caso_1_compra_exitosa.txt`](docs/evidencias/01_caso_1_compra_exitosa.txt)  
Corrida documentada: `P04-C1-202611181454174ac4`.

### Caso 2 — Crédito a 6 MSI, reclamo y reenvío

- Usuario existente `ID 9`; conexión **`AppMobile`**.
- **10 productos**, **30 piezas**; domicilio de envío **Trabajo** (distinto al hogar).
- Tarjeta de crédito simulada de 16 dígitos y **6 mensualidades**.
- Las primeras **5** se autorizan; la **sexta** se rechaza con código `LIMITE`
  (límite excedido de crédito). La suma de las 6 cuotas coincide con el pago.
- La orden se entrega; el cliente reporta un producto defectuoso y se autoriza un
  **reenvío** que queda entregado.
- Resultado: orden `402`, total **$427,083.08**, pago `242`, reclamo y reenvío `1`.

Evidencia: [`docs/evidencias/02_caso_2_reclamo_reenvio.txt`](docs/evidencias/02_caso_2_reclamo_reenvio.txt)  
Corrida documentada: `P04-C2-202611181454174ac4`.

### Caso 3 — Cancelación parcial y reembolso

- Usuario existente `ID 10`; conexión **`AppWeb`**.
- **3 productos de la misma categoría** (`Hombre`, categoría 2); **16 piezas**.
- Domicilio de envío **Casa Papas**; tarjeta digital **Spin** simulada de 16 dígitos.
- Un solo pago por el total; el cliente cancela **uno** de los productos antes del envío.
- Se actualiza la orden, se libera la reserva, se reembolsa la parte proporcional
  (producto + IVA) y se entrega el resto.
- Resultado: orden `403`; pago original **$246,201.31**; total final **$223,085.80**;
  reembolso **$23,115.51**; pago `243`.

Evidencia: [`docs/evidencias/03_caso_3_cancelacion_parcial.txt`](docs/evidencias/03_caso_3_cancelacion_parcial.txt)  
Corrida documentada: `P04-C3-202611181454174ac4`.

### Caso 4 — Pago SPEI y recolección en punto

- Usuario existente `ID 11`; conexión **`AppMobile`**.
- **3 productos del mismo proveedor** (`supplier_ID = 1`); **6 piezas**.
- Dirección de envío **Punto de recolección** (no es el hogar).
- Pago único por **SPEI** con cuenta simulada de 16 dígitos.
- Se registra el intento de entrega sin persona que reciba y la posterior
  **recolección** en el punto.
- Resultado: orden `404`, total **$56,943.00**, pago `244`, envío entregado.

Evidencia: [`docs/evidencias/04_caso_4_punto_recoleccion.txt`](docs/evidencias/04_caso_4_punto_recoleccion.txt)  
Corrida documentada: `P04-C4-202611181454174ac4`.

### Caso 5 — Orden no atendida por falta de inventario

- Usuario existente `ID 12`; conexión **`AppWeb`**.
- Producto **`5061`** (`Maquillaje Eco 5061`), del mismo proveedor del caso 4; se piden
  **5 unidades** y solo hay **1** disponibles.
- Domicilio de envío **Trabajo**; pago con **cupón de regalo** que cubre el total.
- El sistema marca la orden como no atendida por falta de inventario, la cancela,
  rechaza el pago y **reasigna el cupón** (canje reversado y `used_count = 0`).
- Resultado: orden `405`, total **$0.00**, pago `245` rechazado, sin envío y sin rol `buyer`.

Evidencia: [`docs/evidencias/05_caso_5_sin_inventario.txt`](docs/evidencias/05_caso_5_sin_inventario.txt)  
Corrida documentada: `P04-C5-202611181454174ac4`.

---

## 3. Modelo y extensión P04

La base conserva las **25 tablas** de la Práctica 03 y sus 32 llaves foráneas. La extensión
agrega **10 tablas de apoyo**, **dos vistas** y 22 llaves foráneas, sin reemplazar el modelo base:

| Tabla / columna nueva | Propósito |
|---|---|
| `tb_addresses.label` | Distinguir `Casa`, `Trabajo`, `Casa Papas` y `Punto de recoleccion`. |
| `tb_payment_methods` | Métodos de pago del usuario; tarjetas/SPEI/cupón simulados. |
| `tb_payments.payment_method_ID` | Vincular cada pago con el método registrado. |
| `tb_payments.method` (ENUM) | Agregar `Cupon` a los métodos del pago. |
| `tb_payment_installments` | Mensualidades del caso 2 y su transacción. |
| `tb_claims` / `tb_claim_items` | Reclamo por producto defectuoso y detalle. |
| `tb_reshipments` | Reenvío autorizado, con transporte y dirección. |
| `tb_shipment_events` | Eventos logísticos: intento fallido, entrega, recolección. |
| `tb_order_adjustments` | Cancelación parcial o total de una orden. |
| `tb_refunds` | Reembolso y su vínculo con pago/ajuste. |
| `tb_coupon_redemptions` | Canje y reversión del cupón del caso 5. |
| `tb_p04_runs` / `vw_p04_ultimas_corridas` | Bitácora y última corrida de cada caso. |
| `vw_casos` | Vista consolidada: una fila por caso con orden, usuario, dirección, pago, productos, cuotas, reclamo, reenvío, reembolso, ajustes, cupón, envío, eventos e inventario. Se publica en `db_test_doc.vw_casos` y su definición base vive en `db_test_p04.vw_casos`. |

El detalle de relaciones, reglas y diagrama Mermaid está en
[`docs/MODELO_P04.md`](docs/MODELO_P04.md).

> **Nota de alcance:** el diccionario publicado conserva las 25 tablas del snapshot verificado
> de la Práctica 03 y ahora incluye la vista de solo lectura `db_test_doc.vw_casos`. Al
> regenerarlo, la copia viva reporta 101,730 registros y 51,119 auditorías porque el
> `event_scheduler` de P03 agregó 12 registros después del snapshot de 101,718/51,107; no se
> modificó ninguna tabla ni dato de P03. Las tablas de apoyo de P04 siguen aisladas en
> `db_test_p04` y no se publican en el gist.

---

## 4. Conexiones, roles y privilegios

| Cuenta MySQL | Rol técnico | Uso |
|---|---|---|
| `AppWeb` | `app_ecommerce` | Casos 1, 3 y 5 (navegador). |
| `AppMobile` | `app_ecommerce` | Casos 2 y 4 (aplicación móvil). |

`app_ecommerce` tiene `SELECT` y `EXECUTE` sobre `db_test_p04`, más los DML necesarios en las
tablas de compra. No es administrador ni puede alterar la estructura.

El rol **`buyer`** es un rol de negocio en `tbd_users_roles`, no una cuenta MySQL. El
procedimiento `sp_p04_activar_buyer` lo activa como predeterminado y desactiva
`user_not_registered` después de un pago autorizado. Un pago rechazado no activa `buyer`
(caso 5). Los privilegios y la auditoría de las conexiones están en la evidencia `07`.

---

## 5. Estructura del paquete

```text
Practica04/
├── scripts/
│   ├── 00_extension_p04.sql              # 10 tablas, vista de corridas, label y vínculo de pago
│   ├── 01_usuarios_app_p04.sql           # AppWeb, AppMobile, app_ecommerce y grants
│   ├── 02_procedimientos_p04.sql         # reserva, inventario, liberación y buyer
│   ├── 03_caso_1_compra_exitosa.sql
│   ├── 04_caso_2_reclamo_reenvio.sql
│   ├── 05_caso_3_cancelacion_parcial.sql
│   ├── 06_caso_4_punto_recoleccion.sql
│   ├── 07_caso_5_sin_inventario.sql
│   ├── 08_verificacion_p04.sql           # 17 pruebas PASS/FAIL y detalles
│   ├── 09_conexiones_privilegios.sql     # cuentas, grants, roles y auditoría
│   └── 10_vista_casos.sql                # vista consolidada vw_casos
├── queries/
│   └── consultas_negocio_p04.sql         # 12 consultas de consulta y trazabilidad
├── tools/
│   ├── preparar_p04.ps1                  # clona db_test_doc y aplica P04
│   └── ejecutar_p04.ps1                  # ejecuta casos y genera evidencias
├── docs/
│   ├── MODELO_P04.md                     # modelo, relaciones y diagrama
│   └── evidencias/                       # salidas reales 00–09
├── README.md
└── ENTREGA.md
```

---

## 6. Reproducción

Requisitos: MySQL 8.0.46 en `127.0.0.1:40107`, cliente `mysql`, PowerShell 5.1+ y la base
`db_test_doc` de la Práctica 03.

```powershell
$env:MYSQL_PWD = "<password-root>"
cd "ruta\a\Practicas-BDN-240107\Practica04"

# Clona db_test_doc -> db_test_p04, aplica extensión, procedimientos y usuarios,
# ejecuta los cinco casos y genera todas las evidencias.
powershell -ExecutionPolicy Bypass -File .\tools\ejecutar_p04.ps1
```

Si `db_test_p04` ya está preparada:

```powershell
powershell -ExecutionPolicy Bypass -File .\tools\ejecutar_p04.ps1 -SkipPrepare
```

Las contraseñas de `AppWeb` y `AppMobile` son de laboratorio
(`AppWeb#240107`, `AppMobile#240107`). **Rótalas antes de exponer la instancia fuera de la red
local**; no son credenciales de producción.

---

## 7. Resultados verificados

La evidencia `06` ejecuta 17 pruebas y no reporta ningún `FAIL`:

- 5 corridas completadas y 5 órdenes registradas.
- Caso 1: orden entregada, 5 líneas, pago aprobado y `buyer` predeterminado.
- Caso 2: 6 cuotas, 5 aprobadas, 1 rechazada con `LIMITE`, suma de cuotas = pago,
  reclamo resuelto y reenvío entregado.
- Caso 3: quedan 2 líneas, ajuste y reembolso; pago original = total final + reembolso.
- Caso 4: 3 líneas de un solo proveedor, pago SPEI de 16 dígitos, intento fallido y recogida.
- Caso 5: orden cancelada, pago rechazado, transacción `SIN_STOCK`, cupón reasignado,
  sin envío y sin `buyer`.
- Ambas conexiones (`AppWeb` y `AppMobile`) aparecen en `tb_p04_runs` y en `tb_logs`
  (170 registros de auditoría).
- La vista `db_test_doc.vw_casos` devuelve **5 filas**, una por caso, con el detalle
  consolidado de orden, pago, productos, cuotas, reclamo, reenvío, reembolso, cupón y envío.
- Los productos usados no tienen stock/reserva negativo; no hay pagos, transacciones, envíos,
  reclamos, reenvíos ni reembolsos huérfanos.

Conteos finales: **35 tablas base**, **27 vistas en `db_test_p04`**, **54 FK**, **7,509 usuarios**,
**7,000 productos**, **405 órdenes**, **245 pagos**, **250 transacciones**, **9 mensualidades**,
**5 métodos de pago**, **155 envíos**, **8 eventos logísticos**, **1 reclamo**, **1 reenvío**,
**1 reembolso**, **2 ajustes**, **1 canje de cupón** y **5 corridas P04**. La vista
`db_test_doc.vw_casos` queda disponible en la base principal para revisar los cinco casos.

> La base disponible contiene **7,508 usuarios** y **7,000 productos**, no 10,000. Se usaron
> los datos reales de `db_test_doc`; no se inventaron usuarios ni productos para “cuadrar” la
> cifra. El caso 1 agrega el usuario 7,509.

---

## 8. Evidencias

| Archivo | Contenido |
|---|---|
| `00_preparacion.txt` | Conteos de la copia `db_test_p04` preparada. |
| `01_caso_1_compra_exitosa.txt` | Usuario, carrito, pago, roles, envío y entrega. |
| `02_caso_2_reclamo_reenvio.txt` | 6 cuotas, rechazo `LIMITE`, reclamo y reenvío. |
| `03_caso_3_cancelacion_parcial.txt` | Cancelación, ajuste, reembolso y entrega restante. |
| `04_caso_4_punto_recoleccion.txt` | SPEI, intento fallido y recolección. |
| `05_caso_5_sin_inventario.txt` | Stock insuficiente, cancelación y cupón reasignado. |
| `06_verificacion_general.txt` | Resumen, 17 pruebas PASS/FAIL y detalles. |
| `07_conexiones_privilegios.txt` | Cuentas, grants, rol `app_ecommerce` y auditoría. |
| `08_consultas_negocio.txt` | 12 consultas de negocio y trazabilidad. |
| `09_vista_casos.txt` | Vista `db_test_doc.vw_casos` y detalle consolidado de los cinco casos. |

---

## 9. Notas de integridad

- Cada caso se ejecuta dentro de una transacción; si una regla falla, se revierte completo.
- La reserva de inventario se hace con `sp_p04_reservar_carrito`; la entrega descuenta con
  `sp_p04_descontar_inventario_orden`; la cancelación libera con `sp_p04_liberar_reserva`.
- Las direcciones distinguen hogar y destinos alternos; los casos 2, 4 y 5 no usan el hogar.
- Los números de tarjeta y cuenta SPEI son **simulados**, con exactamente 16 dígitos, y se
  guardan solo como datos de laboratorio.
- El repositorio se mantiene **privado**; no se creó un repositorio público.
