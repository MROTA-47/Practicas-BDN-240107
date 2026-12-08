# PrÃ¡cticas de Bases de Datos en la Nube

**Alumno:** Rene David Cabrera Gonzalez Â· **MatrÃ­cula:** 240107
**Materia:** Bases de Datos en la Nube

---

## PrÃ¡cticas

| No. | PrÃ¡ctica | Estatus | Carpeta |
|---:|---|---|:---:|
| 02 | Conexiones Remotas para Bases de Datos SQL | âœ… Concluida | `Practica02/` |
| 03 | ManipulaciÃ³n de Datos, Relaciones, Procedimientos, Funciones y Eventos en Conexiones Remotas | âœ… Concluida | `Practica03/` |
| 04 | SimulaciÃ³n de Procesos de Compra en la Base de E-Commerce | âœ… Concluida | `Practica04/` |

---

## Congreso NEXT 2026

La lÃ­nea de tiempo del **2.Âº Congreso Internacional NEXT UTXJ 2026** estÃ¡ en
[`CongresoNEXT26/`](CongresoNEXT26/). Incluye el programa completo, las evidencias
fotogrÃ¡ficas por dÃ­a, las notas de cada actividad y el cierre personal
(conclusiones, puntos de interÃ©s y meta personal).

**â–¶ Ver la lÃ­nea de tiempo (pÃ¡gina):** https://mrota-47.github.io/Practicas-BDN-240107/CongresoNEXT26/

---

## PrÃ¡ctica 04 â€” resumen

Cinco casos completos de compra sobre una copia aislada de la base de P03 (`db_test_p04`),
con conexiones `AppWeb` y `AppMobile`, pago real simulado, inventario, envÃ­os, reclamos y
reembolsos:

| Objeto / resultado | Valor |
|---|---:|
| Casos ejecutados | 5 / 5 |
| Pruebas de aceptaciÃ³n | 17 / 17 PASS |
| Tablas base | 35 (25 de P03 + 10 de apoyo P04) |
| Vistas en `db_test_p04` | 27 (25 de P03 + 2 de P04) |
| Llaves forÃ¡neas | 54 |
| Usuarios | 7,509 |
| Productos | 7,000 |
| Ã“rdenes | 405 |
| Registros de auditorÃ­a | 51,289 |

- **Caso 1:** compra exitosa con dÃ©bito, `buyer` activado y entrega.
- **Caso 2:** crÃ©dito a 6 MSI, 5 cuotas aprobadas, la sexta rechazada por lÃ­mite, reclamo y reenvÃ­o.
- **Caso 3:** tres productos, cancelaciÃ³n parcial y reembolso.
- **Caso 4:** tres productos del mismo proveedor, pago SPEI y recolecciÃ³n en punto.
- **Caso 5:** falta de inventario, orden cancelada y cupÃ³n reasignado.
- **Vista consolidada:** `db_test_doc.vw_casos` muestra en una sola consulta toda la informaciÃ³n
  de los cinco casos (orden, pago, productos, cuotas, reclamo, reenvÃ­o, reembolso, cupÃ³n y envÃ­o).

La extensiÃ³n P04 es aditiva: no modifica las tablas ni los datos de P03, y el diccionario
publicado ahora incluye la vista de solo lectura `vw_casos`. El detalle estÃ¡ en
[`Practica04/README.md`](Practica04/README.md), [`Practica04/ENTREGA.md`](Practica04/ENTREGA.md)
y [`Practica04/docs/MODELO_P04.md`](Practica04/docs/MODELO_P04.md).

---

## PrÃ¡ctica 03 â€” resumen

Base de datos de E-Commerce en MySQL 8.0.46 (`db_test`) con:

| Objeto | Cantidad |
|---|---:|
| Tablas | 25 |
| Llaves forÃ¡neas | 32 |
| Triggers de auditorÃ­a | 72 |
| Vistas | 25 (24 de trazabilidad + productos por categorÃ­a) |
| Procedimientos | 7 |
| Funciones | 18 |
| Eventos | 2 |
| Roles | 7 |
| Usuarios | 7,508 (7,500 simulados + 8 cuentas base) |
| Productos | 7,000 (seller1 5,000 Â· seller2 2,000) |
| Registros de auditorÃ­a | 51,107 |
| Respaldos progresivos | 6 |

- SimulaciÃ³n de usuarios en los tres escenarios: 500 hombres de EUA, 2,000 mixtos de 19â€“35 aÃ±os
  y 5,000 con probabilidad 80/20 de cuentas activas.
- 538 productos descontinuados (`status = b'0'`) y 100 categorÃ­as/subcategorÃ­as con al menos
  5 productos cada una.
- Roles: `superadmin`, `admin`, `support`, `seller`, `buyer`, `common_user`, `user_not_registered`,
  con cuentas remotas, privilegios y rol predeterminado.
- DocumentaciÃ³n tÃ©cnica generada desde `information_schema`:
  [`Practica03/docs/DICCIONARIO_DATOS.md`](Practica03/docs/DICCIONARIO_DATOS.md) y
  [`Practica03/docs/archify/archify_nativo.html`](Practica03/docs/archify/archify_nativo.html)
  (diccionario interactivo con buscador, filtros y diagrama E-R).

**GuÃ­a completa:** [`Practica03/README.md`](Practica03/README.md)
**Checklist de entrega:** [`Practica03/ENTREGA.md`](Practica03/ENTREGA.md)

---

## Estructura del repositorio

```text
Practicas-BDN-240107/
â”œâ”€â”€ Practica02/                  # PrÃ¡ctica 02: conexiones remotas y privilegios
â”œâ”€â”€ Practica03/
â”‚   â”œâ”€â”€ scripts/                 # 12 scripts SQL reproducibles (01 â†’ 12)
â”‚   â”œâ”€â”€ queries/                 # consultas de verificaciÃ³n
â”‚   â”œâ”€â”€ tools/                   # documentaciÃ³n y respaldos
â”‚   â”œâ”€â”€ docs/
â”‚   â”‚   â”œâ”€â”€ DICCIONARIO_DATOS.md
â”‚   â”‚   â”œâ”€â”€ archify/             # MERE JSON + visor HTML + README
â”‚   â”‚   â”œâ”€â”€ evidencias/          # salidas reales de las pruebas
â”‚   â”‚   â”œâ”€â”€ respaldos/           # 6 respaldos progresivos (.zip)
â”‚   â”‚   â””â”€â”€ img/                 # capturas del MERE
â”‚   â”œâ”€â”€ docker/                  # despliegue opcional con MySQL 8.0
â”‚   â”œâ”€â”€ README.md
â”‚   â””â”€â”€ ENTREGA.md
â”œâ”€â”€ Practica04/
â”‚   â”œâ”€â”€ scripts/                 # extensiÃ³n, usuarios, procedimientos y 5 casos
â”‚   â”œâ”€â”€ queries/                 # consultas de negocio y trazabilidad
â”‚   â”œâ”€â”€ tools/                   # preparaciÃ³n y ejecuciÃ³n de evidencias
â”‚   â”œâ”€â”€ docs/                    # modelo P04, vista consolidada y evidencias 00â€“09
â”‚   â”œâ”€â”€ README.md
â”‚   â””â”€â”€ ENTREGA.md
â””â”€â”€ README.md
```

---

## ConexiÃ³n local (PrÃ¡ctica 03)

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

> Las contraseÃ±as son de prÃ¡ctica y deben rotarse antes de exponer la instancia.
> No se versionan archivos `.env` ni credenciales de infraestructura.

### PrÃ¡ctica 04

| Dato | Valor |
|---|---|
| Base | `db_test_p04` (copia aislada de `db_test_doc`) |
| Cuentas de aplicaciÃ³n | `AppWeb`, `AppMobile` (rol tÃ©cnico `app_ecommerce`) |
| Rol de negocio | `buyer` se activa solo con pago autorizado |
| Evidencias | `Practica04/docs/evidencias/00`â€“`08` |

---

## Consultas rÃ¡pidas

```sql
USE db_test;

-- DistribuciÃ³n de productos por vendedor y estado
SELECT u.nick AS vendedor,
       COUNT(*) AS productos,
       SUM(p.status = b'1') AS activos,
       SUM(p.status = b'0') AS descontinuados
FROM tbd_products_users_providers pup
JOIN tb_users u ON u.ID = pup.user_ID
JOIN tb_products p ON p.ID = pup.product_ID
GROUP BY u.nick;

-- CategorÃ­as con al menos cinco productos
SELECT categoria, categoria_padre, total_productos,
       productos_disponibles, productos_descontinuados
FROM vw_productos_por_categoria
ORDER BY total_productos DESC;

-- QuiÃ©n insertÃ³ cada producto (trazabilidad real)
SELECT db_user, COUNT(*) AS productos
FROM vw_trazabilidad_tb_products
GROUP BY db_user
ORDER BY productos DESC;
```

---

## Evidencias destacadas

- [`01_consultas_verificacion.txt`](Practica03/docs/evidencias/01_consultas_verificacion.txt) â€” 9 bloques de validaciÃ³n.
- [`02_conexion_seller1.txt`](Practica03/docs/evidencias/02_conexion_seller1.txt) â€” carga remota del vendedor.
- [`06_auditoria_crud.txt`](Practica03/docs/evidencias/06_auditoria_crud.txt) â€” Create/Update/Delete auditados.
- [`07_verificacion_respaldos.txt`](Practica03/docs/evidencias/07_verificacion_respaldos.txt) â€” restauraciÃ³n y SHA-256.
- [`mere_archify_dark.png`](Practica03/docs/img/mere_archify_dark.png) â€” MERE final.
- [`06_verificacion_general.txt`](Practica04/docs/evidencias/06_verificacion_general.txt) â€” 17/17 PASS de los cinco casos P04.
- [`07_conexiones_privilegios.txt`](Practica04/docs/evidencias/07_conexiones_privilegios.txt) â€” `AppWeb`, `AppMobile` y privilegios.
- [`08_consultas_negocio.txt`](Practica04/docs/evidencias/08_consultas_negocio.txt) â€” trazabilidad de los casos P04.

---

## Seguridad

Este repositorio es de uso acadÃ©mico. Antes de publicar o reutilizar la base:

1. Rotar las contraseÃ±as de las cuentas del script `08`.
2. Mantener `conexion.cnf`, `.env` y credenciales fuera del control de versiones.
3. No reutilizar los respaldos en entornos productivos sin revisar los datos sintÃ©ticos.

Referencia del profesor:
<https://github.com/MTI-MarcoRH/Praticas_BDN_MATRICULA>

