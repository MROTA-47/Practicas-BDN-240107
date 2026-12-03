# Entrega — Práctica 04

**Alumno:** Rene David Cabrera Gonzalez · **Matrícula:** 240107  
**Materia:** Bases de Datos en la Nube · **Motor:** MySQL 8.0.46 · **Instancia:** `127.0.0.1:40107`  
**Base de trabajo:** `db_test_p04` · **Repositorio:** privado (`MROTA-47/Practicas-BDN-240107`)

> **Diccionario de Datos y MERE renderizados:**  
> [Abrir la página interactiva del diccionario y el diagrama E-R](https://htmlpreview.github.io/?https://gist.githubusercontent.com/MROTA-47/0a2378bfd66095a730b67f9624a01151/raw/6b891eda8af79c2cb40d71b18de9d8fae8f0a31b/index.html)  
> Enlace corto: [https://is.gd/pBhRHS](https://is.gd/pBhRHS)

---

## 1. Checklist de entrega

| # | Requisito | Estado | Evidencia |
|---:|---|:---:|---|
| 1 | Cinco casos de compra implementados y ejecutados de inicio a fin | ✅ | Evidencias `01`–`05`; 5/5 corridas completadas |
| 2 | Caso 1: compra exitosa con tarjeta de débito | ✅ | Orden `401`, total `$177,631.07`, pago `241`, entrega |
| 3 | Caso 2: 10 productos, crédito a 6 MSI, 5 aprobados y 1 rechazado | ✅ | Orden `402`, 6 cuotas, rechazo `LIMITE`, reclamo y reenvío |
| 4 | Caso 3: 3 productos de la misma categoría, cancelación y reembolso | ✅ | Orden `403`, total final `$223,085.80`, reembolso `$23,115.51` |
| 5 | Caso 4: 3 productos del mismo proveedor, SPEI y recolección | ✅ | Orden `404`, total `$56,943.00`, intento fallido y recogida |
| 6 | Caso 5: falta de inventario, cancelación y cupón reasignado | ✅ | Orden `405`, pago rechazado, `SIN_STOCK`, cupón reversado |
| 7 | Usuarios nuevos inician como `user_not_registered`; pago aprobado activa `buyer` | ✅ | Caso 1 activa `buyer`; caso 5 no lo activa |
| 8 | Conexiones con `AppWeb` y `AppMobile` | ✅ | Evidencia `07`: ambas cuentas y 170 logs de auditoría |
| 9 | Métodos de pago simulados de 16 dígitos vinculados a su tabla dependiente | ✅ | `tb_payment_methods` y `tb_payments.payment_method_ID` |
| 10 | Direcciones de casa, destino alterno, “Casa Papas” y punto de recolección | ✅ | Direcciones `1876`–`1880`, etiquetas en `tb_addresses.label` |
| 11 | Extensión aditiva, sin alterar las tablas ni los datos publicados de P03 | ✅ | `scripts/00_extension_p04.sql`; gist regenerado solo con la vista `vw_casos` |
| 12 | Documentación, consultas, scripts reproducibles y evidencias reales | ✅ | `README.md`, `docs/MODELO_P04.md`, `queries/`, `tools/`, evidencias `00`–`09` |
| 13 | Vista consolidada de los cinco casos en una sola consulta | ✅ | `scripts/10_vista_casos.sql`; vista `db_test_doc.vw_casos`; evidencia `09` |

**Resultado de aceptación:** **17 / 17 PASS**, sin `FAIL` (evidencia `06`).

---

## 2. Corrida documentada

| Caso | `run_code` | Conexión | Orden | Pago | Total | Estado final |
|---:|---|---|---:|---:|---:|---|
| 1 | `P04-C1-202611181454174ac4` | `AppWeb@localhost` | 401 | 241 | $177,631.07 | Entregada |
| 2 | `P04-C2-202611181454174ac4` | `AppMobile@localhost` | 402 | 242 | $427,083.08 | Entregada |
| 3 | `P04-C3-202611181454174ac4` | `AppWeb@localhost` | 403 | 243 | $223,085.80 | Entregada |
| 4 | `P04-C4-202611181454174ac4` | `AppMobile@localhost` | 404 | 244 | $56,943.00 | Entregada |
| 5 | `P04-C5-202611181454174ac4` | `AppWeb@localhost` | 405 | 245 | $0.00 | Cancelada |

Detalle por caso:

- **Caso 1:** usuario nuevo `7509`; 5 productos, 9 piezas; dirección `Casa`; tarjeta de débito
  simulada; pago aprobado; `buyer` predeterminado y `user_not_registered` desactivado.
- **Caso 2:** usuario `9`; 10 productos, 30 piezas; dirección `Trabajo`; 6 mensualidades de
  `$71,180.51`, excepto la última de `$71,180.53`; las primeras 5 aprobadas y la sexta
  rechazada con código `LIMITE`; suma de cuotas = `$427,083.08`; reclamo resuelto y reenvío
  entregado.
- **Caso 3:** usuario `10`; 3 productos de la categoría `Hombre`, 16 piezas; dirección
  `Casa Papas`; pago original `$246,201.31`; se cancela el producto `1`; queda un total de
  `$223,085.80`; reembolso aprobado de `$23,115.51`; entrega de las 2 líneas restantes.
- **Caso 4:** usuario `11`; productos `1`, `21` y `41` del proveedor `1`, 6 piezas; dirección
  `Punto de recoleccion`; pago SPEI aprobado; intento de entrega fallido y evento `Recogido`.
- **Caso 5:** usuario `12`; producto `5061`, 5 unidades solicitadas y 1 disponible; dirección
  `Trabajo`; cupón de regalo por `$97,788.23`; orden cancelada, pago rechazado, transacción
  `SIN_STOCK`, sin envío, sin `buyer` y cupón reversado con `used_count = 0`.

---

## 3. Cifras verificadas

| Objeto | Valor |
|---|---:|
| Tablas base | **35** = 25 de P03 + 10 de apoyo P04 |
| Vistas en `db_test_p04` | **27** = 25 de P03 + `vw_p04_ultimas_corridas` + `vw_casos` |
| Vista consolidada en `db_test_doc` | **1** (`vw_casos`, 5 filas) |
| Llaves foráneas | **54** = 32 de P03 + 22 de P04 |
| Usuarios | **7,509** |
| Productos | **7,000** (6,450 activos) |
| Órdenes | **405** |
| Pagos | **245** |
| Transacciones | **250** |
| Métodos de pago | **5** |
| Mensualidades | **9** |
| Envíos | **155** |
| Eventos logísticos | **8** |
| Reclamos | **1** |
| Reenvíos | **1** |
| Reembolsos | **1** |
| Ajustes de orden | **2** |
| Canjes de cupón | **1** |
| Corridas P04 | **5** |
| Registros de auditoría | **51,289** |
| Logs de `AppWeb` / `AppMobile` | **170** (79 + 91) |

> La base real de P03 contiene **7,508 usuarios** y **7,000 productos**, no 10,000. Se respetaron
> los datos existentes; no se inventaron usuarios ni productos. El caso 1 agrega el usuario
> `7509` y las cinco corridas agregan 5 órdenes.

---

## 4. Evidencias

| Archivo | Qué demuestra |
|---|---|
| [`00_preparacion.txt`](docs/evidencias/00_preparacion.txt) | Copia `db_test_p04` y conteos iniciales. |
| [`01_caso_1_compra_exitosa.txt`](docs/evidencias/01_caso_1_compra_exitosa.txt) | Compra, pago, roles, envío y entrega. |
| [`02_caso_2_reclamo_reenvio.txt`](docs/evidencias/02_caso_2_reclamo_reenvio.txt) | 6 cuotas, rechazo `LIMITE`, reclamo y reenvío. |
| [`03_caso_3_cancelacion_parcial.txt`](docs/evidencias/03_caso_3_cancelacion_parcial.txt) | Cancelación, ajuste, reembolso y entrega restante. |
| [`04_caso_4_punto_recoleccion.txt`](docs/evidencias/04_caso_4_punto_recoleccion.txt) | SPEI, intento fallido y recolección. |
| [`05_caso_5_sin_inventario.txt`](docs/evidencias/05_caso_5_sin_inventario.txt) | Stock insuficiente, cancelación y cupón reasignado. |
| [`06_verificacion_general.txt`](docs/evidencias/06_verificacion_general.txt) | Resumen y **17 pruebas PASS/FAIL**. |
| [`07_conexiones_privilegios.txt`](docs/evidencias/07_conexiones_privilegios.txt) | Cuentas, grants, rol técnico y auditoría. |
| [`08_consultas_negocio.txt`](docs/evidencias/08_consultas_negocio.txt) | 12 consultas de negocio y trazabilidad. |
| [`09_vista_casos.txt`](docs/evidencias/09_vista_casos.txt) | Vista `db_test_doc.vw_casos` y detalle consolidado de los cinco casos. |

---

## 5. Reproducción

```powershell
$env:MYSQL_PWD = "<password-root>"
cd "ruta\a\Practicas-BDN-240107\Practica04"

# Preparación + cinco casos + verificación + evidencias
powershell -ExecutionPolicy Bypass -File .\tools\ejecutar_p04.ps1

# Si db_test_p04 ya está preparada
powershell -ExecutionPolicy Bypass -File .\tools\ejecutar_p04.ps1 -SkipPrepare
```

El runner crea `db_test_p04` desde `db_test_doc`, aplica `00_extension_p04.sql`,
`01_usuarios_app_p04.sql` y `02_procedimientos_p04.sql`, ejecuta los casos como `AppWeb` o
`AppMobile`, crea la vista consolidada `db_test_doc.vw_casos` y genera las evidencias. Los
scripts también pueden ejecutarse por separado en el orden numérico.

---

## 6. Decisiones y notas de revisión

1. **Aislamiento:** P04 trabaja en `db_test_p04`; las tablas y los datos de `db_test_doc` no se
   modifican. Solo se añade la vista de consulta `db_test_doc.vw_casos`, de solo lectura, que
   lee los cinco casos desde `db_test_p04`.
2. **Extensión aditiva:** se conservaron las 25 tablas base. Las 10 tablas de apoyo cubren
   mensualidades, reclamos, reenvíos, eventos, ajustes, reembolsos, canjes, métodos de pago y
   bitácora; no se inventaron tablas del núcleo de negocio.
3. **Roles:** `AppWeb` y `AppMobile` son cuentas MySQL con el rol técnico `app_ecommerce`.
   `buyer` y `user_not_registered` son roles de negocio en `tbd_users_roles`.
4. **Datos reales:** se usaron 7,508 usuarios y 7,000 productos existentes; la diferencia con
   la redacción “~10,000” quedó documentada, sin fabricar datos.
5. **Seguridad:** las tarjetas, cuentas SPEI y contraseñas de aplicación son simuladas de
   laboratorio. Deben rotarse si la instancia se expone fuera de la red local.
6. **Repositorio privado:** no se creó ni se publicó un repositorio público.
