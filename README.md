# Prácticas de Bases de Datos en la Nube

**Alumno:** Rene David Cabrera Gonzalez · **Matrícula:** 240107
**Materia:** Bases de Datos en la Nube

---

## Prácticas

| No. | Práctica | Estatus | Carpeta |
|---:|---|---|:---:|
| 02 | Conexiones Remotas para Bases de Datos SQL | ✅ Concluida | `Practica02/` |
| 03 | Manipulación de Datos, Relaciones, Procedimientos, Funciones y Eventos en Conexiones Remotas | ✅ Concluida | `Practica03/` |
| 04 | Simulación de Procesos de Compra en la Base de E-Commerce | ✅ Concluida | `Practica04/` |

---

## Congreso NEXT 2026

La línea de tiempo del **2.º Congreso Internacional NEXT UTXJ 2026** está en
[`CongresoNEXT26/`](CongresoNEXT26/). Incluye el programa completo, las evidencias
fotográficas por día, las notas de cada actividad y el cierre personal
(conclusiones, puntos de interés y meta personal).

**▶ Ver la línea de tiempo (página):** https://mrota-47.github.io/Practicas-BDN-240107/CongresoNEXT26/

---

## Práctica 04 — resumen

Cinco casos completos de compra sobre una copia aislada de la base de P03 (`db_test_p04`),
con conexiones `AppWeb` y `AppMobile`, pago real simulado, inventario, envíos, reclamos y
reembolsos:

| Objeto / resultado | Valor |
|---|---:|
| Casos ejecutados | 5 / 5 |
| Pruebas de aceptación | 17 / 17 PASS |
| Tablas base | 35 (25 de P03 + 10 de apoyo P04) |
| Vistas en `db_test_p04` | 27 (25 de P03 + 2 de P04) |
| Llaves foráneas | 54 |
| Usuarios | 7,509 |
| Productos | 7,000 |
| Órdenes | 405 |
| Registros de auditoría | 51,289 |

- **Caso 1:** compra exitosa con débito, `buyer` activado y entrega.
- **Caso 2:** crédito a 6 MSI, 5 cuotas aprobadas, la sexta rechazada por límite, reclamo y reenvío.
- **Caso 3:** tres productos, cancelación parcial y reembolso.
- **Caso 4:** tres productos del mismo proveedor, pago SPEI y recolección en punto.
- **Caso 5:** falta de inventario, orden cancelada y cupón reasignado.
- **Vista consolidada:** `db_test_doc.vw_casos` muestra en una sola consulta toda la información
  de los cinco casos (orden, pago, productos, cuotas, reclamo, reenvío, reembolso, cupón y envío).

La extensión P04 es aditiva: no modifica las tablas ni los datos de P03, y el diccionario
publicado ahora incluye la vista de solo lectura `vw_casos`. El detalle está en
[`Practica04/README.md`](Practica04/README.md), [`Practica04/ENTREGA.md`](Practica04/ENTREGA.md)
y [`Practica04/docs/MODELO_P04.md`](Practica04/docs/MODELO_P04.md).

---

## Práctica 03 — resumen

Base de datos de E-Commerce en MySQL 8.0.46 (`db_test`) con:

| Objeto | Cantidad |
|---|---:|
| Tablas | 25 |
| Llaves foráneas | 32 |
| Triggers de auditoría | 72 |
| Vistas | 25 (24 de trazabilidad + productos por categoría) |
| Procedimientos | 7 |
| Funciones | 18 |
| Eventos | 2 |
| Roles | 7 |
| Usuarios | 7,508 (7,500 simulados + 8 cuentas base) |
| Productos | 7,000 (seller1 5,000 · seller2 2,000) |
| Registros de auditoría | 51,107 |
| Respaldos progresivos | 6 |

- Simulación de usuarios en los tres escenarios: 500 hombres de EUA, 2,000 mixtos de 19–35 años
  y 5,000 con probabilidad 80/20 de cuentas activas.
- 538 productos descontinuados (`status = b'0'`) y 100 categorías/subcategorías con al menos
  5 productos cada una.
- Roles: `superadmin`, `admin`, `support`, `seller`, `buyer`, `common_user`, `user_not_registered`,
  con cuentas remotas, privilegios y rol predeterminado.
- Documentación técnica generada desde `information_schema`:
  [`Practica03/docs/DICCIONARIO_DATOS.md`](Practica03/docs/DICCIONARIO_DATOS.md) y
  [`Practica03/docs/archify/archify_nativo.html`](Practica03/docs/archify/archify_nativo.html)
  (diccionario interactivo con buscador, filtros y diagrama E-R).

**Guía completa:** [`Practica03/README.md`](Practica03/README.md)
**Checklist de entrega:** [`Practica03/ENTREGA.md`](Practica03/ENTREGA.md)

---

## Estructura del repositorio

```text
Practicas-BDN-240107/
├── Practica02/                  # Práctica 02: conexiones remotas y privilegios
├── Practica03/
│   ├── scripts/                 # 12 scripts SQL reproducibles (01 → 12)
│   ├── queries/                 # consultas de verificación
│   ├── tools/                   # documentación y respaldos
│   ├── docs/
│   │   ├── DICCIONARIO_DATOS.md
│   │   ├── archify/             # MERE JSON + visor HTML + README
│   │   ├── evidencias/          # salidas reales de las pruebas
│   │   ├── respaldos/           # 6 respaldos progresivos (.zip)
│   │   └── img/                 # capturas del MERE
│   ├── docker/                  # despliegue opcional con MySQL 8.0
│   ├── README.md
│   └── ENTREGA.md
├── Practica04/
│   ├── scripts/                 # extensión, usuarios, procedimientos y 5 casos
│   ├── queries/                 # consultas de negocio y trazabilidad
│   ├── tools/                   # preparación y ejecución de evidencias
│   ├── docs/                    # modelo P04, vista consolidada y evidencias 00–09
│   ├── README.md
│   └── ENTREGA.md
└── README.md
```

---

## Conexión local (Práctica 03)

| Dato | Valor |
|---|---|
| Servidor | `127.0.0.1` |
| Puerto | `40107` |
| Base | `db_test` |
| Motor | MySQL 8.0.46 |
| Planificador de eventos | Activado |

```powershell
mysql -h 127.0.0.1 -P 40107 -u rene.cabrera -p db_test
```

Cuentas de laboratorio (roles): `rene.cabrera` (superadmin), `marco.ramirez` (admin),
`aaron` (support), `seller1` y `seller2` (seller), `karina.lopez` (buyer),
`paola.serrano` (common_user) e `invitado` (user_not_registered).

> Las contraseñas son de práctica y deben rotarse antes de exponer la instancia.
> No se versionan archivos `.env` ni credenciales de infraestructura.

### Práctica 04

| Dato | Valor |
|---|---|
| Base | `db_test_p04` (copia aislada de `db_test_doc`) |
| Cuentas de aplicación | `AppWeb`, `AppMobile` (rol técnico `app_ecommerce`) |
| Rol de negocio | `buyer` se activa solo con pago autorizado |
| Evidencias | `Practica04/docs/evidencias/00`–`08` |

---

## Consultas rápidas

```sql
USE db_test;

-- Distribución de productos por vendedor y estado
SELECT u.nick AS vendedor,
       COUNT(*) AS productos,
       SUM(p.status = b'1') AS activos,
       SUM(p.status = b'0') AS descontinuados
FROM tbd_products_users_providers pup
JOIN tb_users u ON u.ID = pup.user_ID
JOIN tb_products p ON p.ID = pup.product_ID
GROUP BY u.nick;

-- Categorías con al menos cinco productos
SELECT categoria, categoria_padre, total_productos,
       productos_disponibles, productos_descontinuados
FROM vw_productos_por_categoria
ORDER BY total_productos DESC;

-- Quién insertó cada producto (trazabilidad real)
SELECT db_user, COUNT(*) AS productos
FROM vw_trazabilidad_tb_products
GROUP BY db_user
ORDER BY productos DESC;
```

---

## Evidencias destacadas

- [`01_consultas_verificacion.txt`](Practica03/docs/evidencias/01_consultas_verificacion.txt) — 9 bloques de validación.
- [`02_conexion_seller1.txt`](Practica03/docs/evidencias/02_conexion_seller1.txt) — carga remota del vendedor.
- [`06_auditoria_crud.txt`](Practica03/docs/evidencias/06_auditoria_crud.txt) — Create/Update/Delete auditados.
- [`07_verificacion_respaldos.txt`](Practica03/docs/evidencias/07_verificacion_respaldos.txt) — restauración y SHA-256.
- [`mere_archify_dark.png`](Practica03/docs/img/mere_archify_dark.png) — MERE final.
- [`06_verificacion_general.txt`](Practica04/docs/evidencias/06_verificacion_general.txt) — 17/17 PASS de los cinco casos P04.
- [`07_conexiones_privilegios.txt`](Practica04/docs/evidencias/07_conexiones_privilegios.txt) — `AppWeb`, `AppMobile` y privilegios.
- [`08_consultas_negocio.txt`](Practica04/docs/evidencias/08_consultas_negocio.txt) — trazabilidad de los casos P04.

---

## Seguridad

Este repositorio es de uso académico. Antes de publicar o reutilizar la base:

1. Rotar las contraseñas de las cuentas del script `08`.
2. Mantener `conexion.cnf`, `.env` y credenciales fuera del control de versiones.
3. No reutilizar los respaldos en entornos productivos sin revisar los datos sintéticos.

Referencia del profesor:
<https://github.com/MTI-MarcoRH/Praticas_BDN_MATRICULA>
