# Diccionario de Datos Extendido e Interactivo — `db_test`

**Alumno:** Rene David Cabrera · **Matrícula:** 240107
**Base documentada:** `db_test` · **Local:** puerto `40107` · **VPS:** puerto `40710`
**Fuente de la verdad:** la propia base (`information_schema` + `COUNT(*)` real) — nada escrito a mano.

---

## Qué es

Un diccionario de datos para **personas ajenas a la tecnología** (negocio, administración,
operaciones) que combina precisión técnica con explicaciones en lenguaje cotidiano.

Conserva siempre los **nombres exactos** de tablas y columnas y los **tipos SQL exactos**
(`varchar(50)`, `int unsigned`, `decimal(10,2)`, `bit(1)`…), y añade al lado qué significan.

## Contenido

| Archivo | Qué es |
|---|---|
| `diccionario_datos_db_test_240107.html` | **Visor interactivo.** Autocontenido: doble clic, funciona sin internet. |
| `servidor_vivo.py` | **Visor en vivo.** Relee MySQL cada pocos segundos y refresca la página sin recargar. |
| `generar_diccionario.py` | Lee la base y produce `diccionario.json`. Sin datos escritos a mano. |
| `generar_html.py` | Empaqueta el JSON en el visor HTML autocontenido. |
| `diccionario.json` | El modelo completo en formato máquina. |
| `../../scripts/07_diccionario_datos.sql` | Crea el diccionario **dentro de MySQL** (`dd_*`, `vw_diccionario_*`, `dd_relaciones`). |
| `../../scripts/08_tablas_faltantes.sql` | Agrega las 3 tablas que completan el modelo de e-commerce y sus bitácoras. |
| `../../scripts/09_documentar_tablas_nuevas.sql` | Documenta esas 3 tablas y hace dinámicas las vistas y el procedimiento de conteos. |
| `../../queries/consultas_diccionario.sql` | 10 consultas de lectura para explorarlo desde MySQL. |

---

## Cómo verlo

### Opción A — navegador (recomendada para presentar)

Abre `diccionario_datos_db_test_240107.html` con doble clic.

| Acción | Cómo |
|---|---|
| Buscar tabla o columna | Escribe en el cuadro o pulsa `/` (filtra en vivo) |
| Limpiar la búsqueda | `Esc` |
| Desplegar una tabla | Clic en su encabezado |
| Desplegar todo | Botón **Desplegar todo** |
| Ver conexiones de una tabla | Pasa el mouse sobre un nodo del **mapa neón** |
| Saltar a una tabla | Clic en un nodo del **mapa neón** |
| Imprimir / PDF | `Ctrl`+`P` (sale limpio, en blanco y negro) |

Atajos: `/` enfoca el buscador · `Esc` limpia.

### Opción B — visor en vivo (se actualiza solo)

```powershell
# Requiere el visor ya generado (Opción C)
python servidor_vivo.py
# Abre en el navegador:  http://127.0.0.1:8901
```

Cada 4 segundos vuelve a leer MySQL y refresca los conteos en pantalla **sin recargar la página**
(usa Server-Sent Events). Abajo a la derecha aparece un panel con la última lectura, el total de
registros y el conteo por tabla; las filas que cambian parpadean en verde.

> Las credenciales **no** están en el código: se leen de `%LOCALAPPDATA%\MySQL\conexion.cnf`,
> un archivo fuera del repositorio. Para detenerlo, `Ctrl`+`C`.

### Opción C — desde MySQL

```sql
-- 1. Crear el diccionario y completar el modelo (una sola vez; es idempotente)
mysql -u root -P 40107 -e "source scripts/07_diccionario_datos.sql"
mysql -u root -P 40107 -e "source scripts/08_tablas_faltantes.sql"
mysql -u root -P 40107 -e "source scripts/09_documentar_tablas_nuevas.sql"

-- 2. Consultarlo
USE db_test;
SELECT * FROM vw_diccionario_tablas;     -- resumen por tabla
SELECT * FROM vw_diccionario_columnas;   -- una fila por columna (59)
SELECT * FROM dd_relaciones_texto;       -- relaciones explicadas sin jerga
SELECT * FROM dd_conteo_registros;       -- registros reales de cada tabla
SELECT * FROM dd_tipos_sql;              -- qué significa cada tipo SQL
CALL sp_dd_actualizar_conteos();         -- refresca los conteos
```

### Opción D — regenerar

```powershell
# La conexión se lee de un archivo .cnf fuera del repositorio (nunca del código)
$env:MYSQL_DD_CNF = "$env:LOCALAPPDATA\MySQL\conexion.cnf"
python generar_diccionario.py   # lee MySQL -> diccionario.json
python generar_html.py          # diccionario.json -> visor HTML
```

---

## Qué se documentó (datos reales)

| Tabla | Registros | Columnas | Qué es |
|---|---:|---:|---|
| `tb_logs` | 18 473 | 8 | Bitácora de auditoría |
| `tb_products` | 5 050 | 10 | Catálogo de productos |
| `tbd_products_categories` | 5 050 | 3 | Puente N:M producto ↔ categoría |
| `tbd_products_users_providers` | 30 | 7 | Quién (proveedor) ofrece cada producto |
| `tbd_users_wishlist_products` | 18 | 5 | Lista de deseos del usuario |
| `tbc_categories` | 16 | 7 | Categorías jerárquicas |
| `tb_categorias` | 11 | 6 | Categorías simples |
| `tb_carts` | 6 | 5 | Carrito de compra del usuario |
| `tb_users` | 6 | 8 | Usuarios del sistema |
| **Total** | **28 660** | **59** | |

**Resumen:** 9 tablas · 59 columnas · 28 660 registros · 9 relaciones · 4 vistas ·
12 llaves primarias · 9 llaves foráneas · 43 campos obligatorios · 16 opcionales ·
12 tipos de dato distintos.

### Relaciones (todas explicadas en el visor)

| Origen | Campo | Destino | Lectura |
|---|---|---|---|
| `tb_products` | `category` | `tb_categorias.nombre` | Cada producto pertenece a una categoría (por nombre, no por número) |
| `tbc_categories` | `sup_id_category` | `tbc_categories.ID` | Una categoría puede depender de otra (árbol categoría / subcategoría) |
| `tbd_products_categories` | `product_id` | `tb_products.ID` | Qué producto participa en la relación |
| `tbd_products_categories` | `category_id` | `tbc_categories.ID` | Qué categoría se le asignó |
| `tb_carts` | `user_ID` | `tb_users.ID` | El carrito pertenece a una persona (un carrito por usuario) |
| `tbd_products_users_providers` | `user_ID` | `tb_users.ID` | Quien ofrece el producto debe ser un usuario real |
| `tbd_products_users_providers` | `product_ID` | `tb_products.ID` | Lo que se ofrece debe existir en el catálogo |
| `tbd_users_wishlist_products` | `user_ID` | `tb_users.ID` | La lista de deseos pertenece a una persona real |
| `tbd_users_wishlist_products` | `product_ID` | `tb_products.ID` | Solo se guardan productos que existan |

### Vistas

- `vw_total_products_by_category` — cuántos productos tiene cada categoría y cuánto vale el inventario
- `vw_trazabilidad_productos` — quién y cuándo movió cada producto
- `vw_trazabilidad_usuarios` — quién y cuándo movió cada usuario

---

## Convenciones visuales del visor

| Insignia | Significado |
|---|---|
| 📝 Texto | `varchar`, `char`, `text` |
| 🔢 Número | `int`, `bigint`, `tinyint` |
| 💰 Dinero | `decimal` con decimales (precios) |
| 📅 Fecha | `datetime`, `date`, `timestamp` |
| ✅ Sí/No | `bit(1)` — 1 = activo, 0 = inactivo |
| 🏷️ Lista | `enum` con valores cerrados |
| 🔑 Llave primaria | Identifica la fila de forma única |
| ✨ Valor único | No admite repetidos |
| 🔗 Llave foránea | Conecta con otra tabla |
| Obligatorio / Opcional | Si el campo puede quedar vacío (`NULL`) |
| Se genera solo | `AUTO_INCREMENT` o `DEFAULT CURRENT_TIMESTAMP` |

---

## Cómo se generó

1. `scripts/07_diccionario_datos.sql` crea dentro de `db_test` cuatro tablas de apoyo
   (`dd_tablas_descripcion`, `dd_columnas_significado`, `dd_tipos_sql`, `dd_conteo_registros`),
   una vista de relaciones (`dd_relaciones`), dos vistas principales
   (`vw_diccionario_tablas`, `vw_diccionario_columnas`) y el procedimiento
   `sp_dd_actualizar_conteos` que recalcula los conteos con `COUNT(*)` real.

2. `generar_diccionario.py` lee únicamente MySQL y produce `diccionario.json`.
   Tipos, nulos, llaves, índices, relaciones y conteos **no se escriben en el código**.

3. Las descripciones de negocio se **infirieron** del nombre de la columna, su tipo de dato
   y los registros reales — la base no traía comentarios.

> Los conteos son exactos: se calculan con `COUNT(*)` sobre cada tabla, no con la estimación
> de `information_schema.TABLE_ROWS`. Para refrescarlos: `CALL sp_dd_actualizar_conteos();`

---

**Seguridad:** `tb_users.password` guarda hashes, nunca contraseñas en claro.
El diccionario no incluye credenciales y las conexiones se leen de un archivo `.cnf`
ubicado fuera del repositorio (`%LOCALAPPDATA%\MySQL\conexion.cnf`), que está en `.gitignore`.
