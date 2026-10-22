# Diccionario de Datos Extendido e Interactivo — `db_test`

**Alumno:** Rene David Cabrera · **Matrícula:** 240107
**Base documentada:** `db_test` · **Local:** puerto `40107`
**Fuente de la verdad:** la propia base (`information_schema`) — no hay datos escritos a mano.

---

## Qué es esto

Un diccionario de datos pensado para **personas ajenas a la tecnología** (negocio, administración,
operaciones), que combina la precisión técnica con explicaciones en lenguaje cotidiano.

Conserva siempre **los nombres exactos** de tablas y columnas y **los tipos SQL exactos**
(`VARCHAR(255)`, `INT`, `DATETIME`, `BIT(1)`…), y añade al lado qué significan.

## Contenido

| Archivo | Qué es |
|---|---|
| `diccionario_datos_db_test_240107.html` | **Visor interactivo.** Autocontenido: se abre con doble clic, funciona sin internet. |
| `../../scripts/07_diccionario_datos.sql` | Crea el diccionario **dentro de MySQL** (tablas y vistas `dd_*` / `vw_diccionario_*`). |
| `../../queries/consultas_diccionario.sql` | 10 consultas de lectura para explorar el diccionario desde MySQL. |
| `diccionario.json` | Los mismos datos en formato máquina, por si se quiere reutilizar. |

## Cómo verlo

### Opción A — navegador (recomendada para presentar)

Abre `diccionario_datos_db_test_240107.html` con doble clic.

- Buscador con `/` (o el cuadro de arriba): filtra por tabla o columna en vivo.
- Cada tarjeta se despliega con animación; los KPIs cuentan tablas, registros y relaciones.
- Clic en cualquier cuadro del **Mapa de relaciones** para saltar a su ficha.
- Todo es imprimible: `Ctrl`+`P` sale limpio en blanco y negro.

### Opción B — desde MySQL

```sql
-- 1. Crear el diccionario (una sola vez)
mysql -u root -P 40107 -e "source scripts/07_diccionario_datos.sql"

-- 2. Consultarlo
USE db_test;
SELECT * FROM vw_diccionario_tablas;       -- resumen por tabla
SELECT * FROM vw_diccionario_columnas;     -- una fila por columna
SELECT * FROM dd_relaciones;               -- relaciones explicadas
SELECT * FROM dd_conteo_registros;         -- registros reales de cada tabla
```

## Qué se documentó (datos reales)

| Tabla | Registros actuales | Columnas | Qué es |
|---|---:|---:|---|
| `tb_logs` | 18 415 | 8 | Bitácora de auditoría |
| `tb_products` | 5 050 | 10 | Catálogo de productos |
| `tbd_products_categories` | 5 050 | 3 | Puente N:M producto ↔ categoría |
| `tbc_categories` | 16 | 7 | Categorías jerárquicas |
| `tb_categorias` | 11 | 6 | Categorías simples |
| `tb_users` | 6 | 8 | Usuarios del sistema |
| **Total** | **28 548** | **42** | |

Además: **4 relaciones** (llaves foráneas) y **3 vistas** (`vw_total_products_by_category`,
`vw_trazabilidad_productos`, `vw_trazabilidad_usuarios`).

## Convenciones visuales

| Insignia | Significado |
|---|---|
| 📝 Texto | `VARCHAR`, `CHAR`, `TEXT` |
| 🔢 Número | `INT`, `BIGINT`, `TINYINT` |
| 💰 Dinero | `DECIMAL(12,2)` y similares |
| 📅 Fecha | `DATETIME`, `DATE`, `TIMESTAMP` |
| ✅ Sí/No | `BIT(1)` — 1 = activo, 0 = inactivo |
| 🏷️ Lista | `ENUM` con valores cerrados |
| 🔑 Llave primaria | Identifica la fila de forma única |
| 🔗 Llave foránea | Conecta con otra tabla |
| Obligatorio / Opcional | Si el campo puede quedar vacío (`NULL`) |
| Se genera solo | `AUTO_INCREMENT` o `DEFAULT CURRENT_TIMESTAMP` |

## Cómo se generó

La metadata (tipos, nulos, llaves, índices, relaciones y conteos) se extrajo con consultas a
`information_schema` y con `COUNT(*)` real sobre cada tabla. Las descripciones de negocio se
**infirieron** del nombre, del tipo de dato y de los registros reales de ejemplo — no había
comentarios en la base.

Para refrescar los conteos cuando la base cambie:

```sql
CALL sp_dd_actualizar_conteos();
```

---

**Nota sobre seguridad:** `tb_users.password` guarda hashes, nunca contraseñas en claro.
El diccionario no expone credenciales: en los ejemplos el dominio del correo se muestra
completo solo cuando es institucional y no se incluye ninguna contraseña.
