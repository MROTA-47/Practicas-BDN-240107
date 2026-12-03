# Práctica 03 — Manipulación de Datos, Relaciones, Procedimientos, Funciones y Eventos en Conexiones Remotas

**Alumno:** Rene David Cabrera Gonzalez · **Matrícula:** 240107
**Rama:** `Practica03` · **Base:** `db_test` · **Motor:** MySQL 8.0.46 · **Instancia local:** `127.0.0.1:40107`

> **Diccionario de Datos y MERE renderizados:**  
> [Abrir la página interactiva del diccionario y el diagrama E-R](https://htmlpreview.github.io/?https://gist.githubusercontent.com/MROTA-47/a4b4b5c37fab55b014785c938757bc1e/raw/da99a92bb3860e1dae9f77e14fc2ec38a39429e3/index.html)
> La página actual incluye también `db_test_doc.vw_casos`, la vista consolidada de la
> Práctica 04. Las 25 vistas y los 25 objetos de esta práctica permanecen intactos.

Base de datos de E-Commerce con **25 tablas**, **72 triggers**, **25 vistas**, **7 procedimientos**,
**18 funciones**, **2 eventos**, **7 roles**, **7,508 usuarios**, **7,000 productos** y
**51,107 registros de auditoría**. Todo el contenido de `docs/` se genera desde la base real.

---

## 1. Entregables

| # | Entregable de la práctica | Dónde está |
|---:|---|---|
| 1 | Base de E-Commerce con 25 tablas relacionadas | `scripts/01_esquema_25_tablas.sql` |
| 2 | 72 triggers funcionales (3 × 24 tablas operativas) | `scripts/04_triggers_auditoria_72.sql` |
| 3 | 25 vistas: 24 de trazabilidad + productos por categoría | `scripts/05_vistas_trazabilidad_25.sql` |
| 4 | Usuarios remotos, 7 roles, privilegios, asignaciones y rol predeterminado | `scripts/08_usuarios_roles_privilegios.sql` |
| 5 | Respaldos progresivos con SHA-256 y restauración verificada | `docs/respaldos/*.zip`, `docs/evidencias/07_verificacion_respaldos.txt` |
| 6 | Simulación de 7,500 usuarios en los tres escenarios | `scripts/09_simulacion_usuarios_7500.sql` |
| 7 | Procedimiento general parametrizable + funciones auxiliares | `scripts/02_*.sql`, `scripts/03_*.sql` |
| 8 | Procedimientos, funciones y eventos | `scripts/02_*.sql` a `06_*.sql` |
| 9 | 7,000 productos repartidos entre seller1 y seller2 | `scripts/10_*.sql`, `scripts/11_*.sql`, `scripts/12_*.sql` |
| 10 | Consultas de verificación e integridad | `queries/consultas_verificacion.sql` |
| 11 | Diccionario de Datos y MERE actualizados (Archify) | `docs/DICCIONARIO_DATOS.md`, `docs/archify/` |
| 12 | Rama `Practica03` fusionada a `main` | Historial de Git |

Checklist detallado: [`ENTREGA.md`](ENTREGA.md).

---

## 2. Modelo implementado

Las 25 tablas se agrupan en cinco dominios:

| Dominio | Tablas |
|---|---|
| Identidad y acceso | `tb_users`, `tb_people`, `tb_roles`, `tbd_users_roles`, `tb_countries`, `tb_addresses` |
| Catálogo y productos | `tbc_categories`, `tb_products`, `tbd_products_categories`, `tb_suppliers`, `tbd_products_users_providers`, `tb_inventory`, `tb_warehouses` |
| Comercio y clientes | `tb_carts`, `tbd_carts_products`, `tb_orders`, `tbd_orders_products`, `tb_coupons`, `tb_reviews`, `tbd_users_wishlist_products` |
| Pagos y logística | `tb_payments`, `tb_transactions`, `tb_shipments`, `tb_carriers` |
| Auditoría | `tb_logs` |

- **32 llaves foráneas** con reglas `ON UPDATE` / `ON DELETE` explícitas.
- `tbc_categories` es jerárquica: `sup_id_category` apunta a `tbc_categories.ID` (100 categorías/subcategorías).
- `tbd_products_users_providers` registra al vendedor de cada producto y su tipo de propiedad.
- `tb_logs` centraliza la auditoría y **no** se audita a sí misma.
- Relaciones 1:1 reales (`tb_people`, `tb_carts`, `tb_payments`, `tb_shipments`) protegidas con índice único.

Diagrama y diccionario interactivo: [`docs/archify/archify_nativo.html`](docs/archify/archify_nativo.html) · [ver versión renderizada en línea](https://htmlpreview.github.io/?https://gist.githubusercontent.com/MROTA-47/a4b4b5c37fab55b014785c938757bc1e/raw/da99a92bb3860e1dae9f77e14fc2ec38a39429e3/index.html).

---

## 3. Estructura del repositorio

```text
Practica03/
├── scripts/
│   ├── 01_esquema_25_tablas.sql              # DDL: 25 tablas, 32 FK, índices y restricciones
│   ├── 02_funciones_auxiliares.sql           # 18 funciones (edad, país, nombre, SKU, probabilidad…)
│   ├── 03_procedimientos_almacenados.sql     # 7 procedimientos, incluido sp_simular_usuarios
│   ├── 04_triggers_auditoria_72.sql          # 72 triggers AFTER INSERT/UPDATE/DELETE
│   ├── 05_vistas_trazabilidad_25.sql         # 24 vistas de trazabilidad + productos por categoría
│   ├── 06_eventos_programados.sql            # 2 eventos (stock y limpieza de bitácora)
│   ├── 07_datos_base.sql                     # catálogos, 100 categorías y 8 cuentas base
│   ├── 08_usuarios_roles_privilegios.sql     # roles, cuentas remotas, grants y default roles
│   ├── 09_simulacion_usuarios_7500.sql       # Test 1, Test 2 y Test 3
│   ├── 10_poblacion_productos_seller1.sql    # 5,000 productos de seller1
│   ├── 11_poblacion_productos_seller2.sql    # 2,000 productos de seller2
│   └── 12_operaciones_comerciales.sql        # direcciones, carritos, órdenes, pagos y envíos
├── queries/
│   └── consultas_verificacion.sql            # 9 bloques de validación
├── tools/
│   ├── generar_documentacion.py              # diccionario base desde information_schema
│   ├── generar_diccionario_interactivo.py    # diccionario extendido + MERE interactivo
│   ├── diccionario/                          # plantilla HTML, CSS y JavaScript del visor
│   ├── generar_respaldos.ps1                 # 6 respaldos progresivos en .zip
│   └── verificar_respaldos.ps1               # restaura y compara SHA-256
├── docs/
│   ├── DICCIONARIO_DATOS.md                  # diccionario legible
│   ├── archify/                              # modelo JSON, visor HTML y README
│   ├── evidencias/                           # salidas reales de las pruebas
│   ├── respaldos/                            # 6 respaldos progresivos (.zip)
│   └── img/                                  # capturas del MERE
├── docker/                                   # despliegue opcional (MySQL 8.0)
├── seeds/README.md                           # procedencia de catálogos
├── .gitignore
└── ENTREGA.md
```

---

## 4. Requisitos

- MySQL Community Server 8.0.x con el planificador de eventos activo.
- Cliente `mysql` (o ruta completa a `mysql.exe`).
- Python 3.10+ con `pymysql` (solo para regenerar documentación).
- PowerShell 5.1+ para los scripts de respaldo.

La instancia usada se levantó en el puerto **40107**:

```powershell
$env:MYSQL_PWD = "<password-root>"
mysql -h 127.0.0.1 -P 40107 -u root -e "SELECT VERSION();"
```

> Las cuentas de laboratorio del script `08` usan contraseñas de práctica. **Rótalas antes de
> exponer la instancia fuera de la red local**; no son credenciales de producción.

---

## 5. Ejecución reproducible (PowerShell)

Ejecuta los scripts **en orden** sobre una base limpia. `mysql` no interpreta `<` en PowerShell,
por eso se usa `-e "source ..."`.

```powershell
cd "ruta\a\Practicas-BDN-240107\Practica03"
$env:MYSQL_PWD = "<password-root>"

$scripts = @(
  "01_esquema_25_tablas.sql",
  "02_funciones_auxiliares.sql",
  "03_procedimientos_almacenados.sql",
  "04_triggers_auditoria_72.sql",
  "05_vistas_trazabilidad_25.sql",
  "06_eventos_programados.sql",
  "07_datos_base.sql",
  "08_usuarios_roles_privilegios.sql",
  "09_simulacion_usuarios_7500.sql"
)
foreach ($s in $scripts) {
  mysql -h 127.0.0.1 -P 40107 -u root --default-character-set=utf8mb4 db_test -e "source scripts/$s"
  if ($LASTEXITCODE -ne 0) { throw "Fallo en $s" }
}

# Los productos se cargan con las cuentas remotas de cada vendedor:
mysql -h 127.0.0.1 -P 40107 -u seller1 -p --default-character-set=utf8mb4 db_test -e "source scripts/10_poblacion_productos_seller1.sql"
mysql -h 127.0.0.1 -P 40107 -u seller2 -p --default-character-set=utf8mb4 db_test -e "source scripts/11_poblacion_productos_seller2.sql"

# Operaciones comerciales y verificación final:
mysql -h 127.0.0.1 -P 40107 -u root --default-character-set=utf8mb4 db_test -e "source scripts/12_operaciones_comerciales.sql"
mysql -h 127.0.0.1 -P 40107 -u root --default-character-set=utf8mb4 db_test -e "source queries/consultas_verificacion.sql"
```

Resultado esperado del resumen ejecutivo:

```text
tablas_25 | triggers_72 | vistas_25 | procedimientos_7 | funciones_18 | eventos_2 | usuarios_7500 | productos_7000 | categorias_bajo_minimo
       25 |          72 |        25 |                7 |           18 |         2 |          7500 |           7000 |                      0
```

### Conexión remota

```powershell
# Cuenta superadmin
mysql -h 127.0.0.1 -P 40107 -u rene.cabrera -p db_test

# Vendedor
mysql -h 127.0.0.1 -P 40107 -u seller1 -p db_test
```

La auditoría registra el usuario real de conexión (`USER()`), por lo que
`vw_trazabilidad_tb_products` permite distinguir los productos de `seller1` y `seller2`.

---

## 6. Resultados de la simulación

| Escenario | Total | Criterio | Resultado |
|---|---:|---|---|
| Test 1 | 500 | Masculino, Estados Unidos | 500 hombres, 500 de EUA |
| Test 2 | 2,000 | Países mixtos, 19–35 años | 30 países, edades 19–35 |
| Test 3 | 5,000 | 80 % activos / 20 % inactivos | 3,999 activos (79.98 %) / 1,001 inactivos (20.02 %) |
| **Acumulado** | **7,500** | Tres escenarios | 7,500 usuarios, 7,508 con cuentas base |

- `tb_users` ↔ `tb_people`: 7,508 pares, **0 huérfanos**.
- Productos: **7,000** (seller1 = 5,000, seller2 = 2,000), **538 descontinuados** (`status = b'0'`).
- Categorías: **100/100** con al menos 5 productos (mínimo 70, máximo 140).
- Operaciones: 400 carritos, 400 órdenes, 240 pagos, 240 transacciones, 151 envíos, 134 reseñas.

Detalle completo en `docs/evidencias/01_consultas_verificacion.txt`.

---

## 7. Roles y privilegios

| Rol | Cuenta de práctica | Alcance |
|---|---|---|
| `superadmin` | `rene.cabrera` | Administración total y `WITH GRANT OPTION` |
| `admin` | `marco.ramirez` | Todos los privilegios sobre `db_test` |
| `support` | `aaron` | Lectura general; INSERT/UPDATE en usuarios, órdenes, pagos y envíos (sin DELETE) |
| `seller` | `seller1`, `seller2` | Catálogo, inventario, categorías, reseñas y lectura limitada de `tb_users` |
| `buyer` | `karina.lopez` | Compra completa: carrito, orden, pago, envío y reseñas |
| `common_user` | `paola.serrano` | Carrito, órdenes y lista de deseos; sin módulo de pagos |
| `user_not_registered` | `invitado` | Solo catálogo público y vistas |

Cada cuenta tiene su rol asignado y activado por omisión (`SET DEFAULT ROLE`).
Las pruebas de acceso y las restricciones observadas están en `docs/evidencias/02`–`05`.

---

## 8. Respaldos progresivos

| # | Archivo | Contenido |
|---:|---|---|
| 01 | `db_test_20261112_01_esquema_completo.zip` | Estructura, triggers, vistas y rutinas |
| 02 | `db_test_20261112_02_datos_base.zip` | Catálogos, 100 categorías y 8 cuentas |
| 03 | `db_test_20261112_03_usuarios_7500.zip` | 7,500 usuarios simulados |
| 04 | `db_test_20261112_04_productos_7000.zip` | 7,000 productos y relaciones |
| 05 | `db_test_20261112_05_operaciones_400.zip` | Carritos, órdenes, pagos y envíos |
| 06 | `db_test_20261112_06_final_completo.zip` | Estado final completo |

Cada `.zip` contiene un `.sql` restaurable. `tools/verificar_respaldos.ps1` restaura los
respaldos 02 y 06 en bases temporales y compara los conteos; los SHA-256 están en
`docs/evidencias/07_verificacion_respaldos.txt`.

```powershell
powershell -File tools/generar_respaldos.ps1
powershell -File tools/verificar_respaldos.ps1
```

---

## 9. Documentación técnica

```powershell
# Diccionario base en Markdown (solo escribe el .md)
python tools\generar_documentacion.py --database db_test_doc --display-name db_test

# Diccionario extendido, modelo Archify y aplicacion interactiva
$env:MYSQL_PWD = "********"
python tools\generar_diccionario_interactivo.py --database db_test

# Si se trabaja sobre la copia restaurada del respaldo
python tools\generar_diccionario_interactivo.py --database db_test_doc

# Verifica MERE/diccionario contra la misma base y actualiza la evidencia
python tools\verificar_documentacion.py --database db_test_doc --output docs\evidencias\08_verificacion_documentacion.txt
```

Genera, desde `information_schema` y `COUNT(*)` reales:

- `docs/DICCIONARIO_DATOS.md` — diccionario legible por tabla.
- `docs/archify/diccionario_datos.json` — diccionario en formato máquina, con muestras y metadatos.
- `docs/archify/archify_modelo.json` — MERE en esquema Archify v1 (25 entidades, 32 relaciones).
- `docs/archify/archify_nativo.html` — aplicación autocontenida con resumen, tablas, fichas
  por columna, relaciones, diagrama E-R interactivo, buscador global y glosario.

Abre `docs/archify/archify_nativo.html` con doble clic (no requiere internet). La interfaz
incluye tema claro/oscuro, filtros por tipo de dato, búsqueda con `Ctrl + K`, impresión a PDF
y distinción visual entre estructura verificada e interpretación de negocio.

---

## 10. Evidencias

| Archivo | Prueba |
|---|---|
| `docs/evidencias/01_consultas_verificacion.txt` | Salida completa de las consultas de validación |
| `docs/evidencias/02_conexion_seller1.txt` | Conexión remota y carga de productos de seller1 |
| `docs/evidencias/03_conexion_buyer.txt` | Permisos y restricciones de buyer |
| `docs/evidencias/04_conexion_superadmin.txt` | Simulación de 7,500 usuarios con superadmin |
| `docs/evidencias/05_conexion_invitado.txt` | Restricciones del usuario no registrado |
| `docs/evidencias/06_auditoria_crud.txt` | Create, Update y Delete auditados |
| `docs/evidencias/07_verificacion_respaldos.txt` | Restauración y SHA-256 de respaldos |
| `docs/evidencias/08_verificacion_documentacion.txt` | Correspondencia MERE/diccionario ↔ MySQL (14/14) |
| `docs/img/mere_archify_dark.png` | MERE final exportado desde Chrome |
| `docs/img/mere_archify_panel.png` | Interfaz del visor Archify |

---

## 11. Git

```powershell
git checkout Practica03
git add Practica03
git commit -m "Practica03: 25 tablas, 72 triggers, 25 vistas, roles, simulacion y documentacion (240107)"
git push origin Practica03

git checkout main
git merge --no-ff Practica03 -m "Fusion de Practica03 a main (240107)"
git push origin main
```

El `.gitignore` excluye respaldos crudos, credenciales y archivos intermedios, pero conserva
los seis `.zip` progresivos, las evidencias y la documentación final.

---

## 12. Seguridad

- `tb_users.password` almacena hashes, nunca contraseñas en claro.
- Las cuentas del script `08` son de laboratorio y deben rotarse antes de publicar la instancia.
- No se versionan archivos `.cnf`, `.env` ni credenciales de infraestructura.
- Las conexiones de prueba se ejecutaron desde cuentas remotas reales, no desde `root`.

Referencia del profesor:
<https://github.com/MTI-MarcoRH/Praticas_BDN_MATRICULA/tree/Practica03>
