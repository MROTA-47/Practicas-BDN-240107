# Diccionario de Datos Extendido y MERE interactivo

Documentación generada desde la estructura **real** de `db_test_doc` (MySQL 8.0.46,
instancia `127.0.0.1:40107`) y desde el respaldo
`docs/respaldos/db_test_20261112_06_final_completo.zip`. La portada también documenta
`db_test_doc.vw_casos`, la vista consolidada de la Práctica 04 publicada sobre esa copia.

**Ver en línea:** [Diccionario de Datos y diagrama E-R renderizados](https://htmlpreview.github.io/?https://gist.githubusercontent.com/MROTA-47/a4b4b5c37fab55b014785c938757bc1e/raw/cc3fc88d4c523e9ba2352ea4bc1899b14c4e5563/index.html)

| Archivo | Contenido |
|---|---|
| `archify_nativo.html` | Aplicación autocontenida: resumen, tablas, fichas por columna, vistas, relaciones, diagrama E-R interactivo y glosario. No requiere internet ni servidor. |
| `diccionario_datos.json` | Diccionario en formato máquina: tablas, vistas, columnas, tipos exactos, nulabilidad, valores por omisión, llaves, reglas, triggers, muestras y conteos reales. |
| `archify_modelo.json` | Modelo Entidad-Relación Extendido en el esquema nativo de Archify (`schema_version: 1`): 25 entidades y 32 relaciones. |
| `../DICCIONARIO_DATOS.md` | La misma información en Markdown para revisión rápida en GitHub. |
| `../img/mere_archify_dark.png` | Captura del diagrama E-R interactivo. |
| `../img/mere_archify_panel.png` | Captura de la interfaz del diccionario. |

## Cómo abrirlo

```powershell
# Doble clic sobre el archivo o:
Start-Process "docs\archify\archify_nativo.html"
```

Es un solo archivo HTML: el CSS, el JavaScript y los datos van incrustados. Se puede
copiar a otra computadora y abrir sin conexión.

## Qué incluye la interfaz

- **Resumen general** con métricas reales: 25 tablas, 101,730 registros, 187 columnas,
  32 relaciones, 25 llaves primarias, 72 triggers, 26 vistas, 7 procedimientos,
  18 funciones y 2 eventos.
- **Dominios de información** (identidad, catálogo, comercio, pagos y auditoría) con
  volumen de registros y columnas. Al hacer clic se filtran las tablas del dominio.
- **Tablas y columnas**: buscador por tabla, columna, tipo, descripción o relación;
  filtros por tablas con/sin relaciones, con PK, con FK, con campos obligatorios u
  opcionales y por tipo de dato (texto, número, importe, fecha, si/no, identificador).
- **Vistas y consultas**: 26 tarjetas con definición SQL, columnas, tablas base y
  conteo real. `vw_casos` muestra una vista previa de sus cinco filas con caso, orden,
  usuario, total, pago, reclamo, reenvío, reembolso y resultado operativo. En su ficha,
  la pestaña de relaciones explica que una vista no guarda llaves propias.
- **Ficha por tabla**: descripción de negocio, conteo exacto (`COUNT(*)`), propósito,
  llave primaria, llaves foráneas, índices, triggers y vista de trazabilidad.
- **Ficha por columna**: nombre técnico, tipo exacto con longitud/precisión, `NULL`,
  `DEFAULT`, `AUTO_INCREMENT`, `ON UPDATE`, PK/FK/UK, valores `ENUM`, restricciones,
  valores de ejemplo y explicación en español.
- **Relaciones**: 32 tarjetas con tabla hija, tabla padre, columna que conecta,
  cardinalidad 1:1 o 1:N, obligatoriedad y reglas `ON UPDATE` / `ON DELETE`.
- **Diagrama E-R interactivo**: 25 entidades agrupadas por dominio; arrastrar tablas,
  mover el lienzo, zoom con rueda o botones, ajustar a pantalla, restablecer posiciones
  y seleccionar una relación para leer su explicación.
- **Buscador global** con `Ctrl + K` (o `Cmd + K`): tablas, vistas, columnas, relaciones
  y conceptos del glosario; navegación con flechas y `Enter` para abrir. `vw_casos`
  aparece primero como acceso rápido.
- **Glosario** para personas sin conocimientos de SQL, con la posibilidad de copiar
  el término técnico con un clic.
- Tema oscuro/claro, impresión o guardado como PDF, atajos de teclado y diseño adaptable.

## Estructura verificada vs. interpretación

- **Verificado**: nombres, tipos, longitudes, precisión, nulabilidad, valores por
  omisión, llaves primarias/foráneas/únicas, índices, reglas referenciales, triggers,
  vistas, rutinas, eventos y conteos. Todo se lee de `information_schema` y de
  `COUNT(*)` sobre la base restaurada.
- **Interpretación**: las descripciones de negocio se deducen de nombres, tipos,
  restricciones, relaciones y valores de ejemplo. La interfaz las marca con la etiqueta
  `Interpretacion` cuando no provienen de un comentario explícito de la base.

## Cómo se regenera

```powershell
cd Practica03

# Base original (si está disponible en la instancia)
python tools\generar_diccionario_interactivo.py --database db_test

# Copia restaurada del respaldo, sin tocar la base original
$env:MYSQL_PWD = "********"
python tools\generar_diccionario_interactivo.py --database db_test_doc
```

El generador crea los tres archivos de `docs/archify/` a partir de:

- `tools/diccionario/plantilla.html` — estructura y textos de la interfaz.
- `tools/diccionario/app.css` — sistema de diseño, tema claro/oscuro y responsive.
- `tools/diccionario/app.js` — vistas, buscador, fichas y diagrama interactivo.
- `tools/generar_documentacion.py` — descripciones curadas reutilizadas.

Requiere `PyMySQL` (`python -m pip install pymysql`). La contraseña se puede pasar con
`--password` o con la variable de entorno `MYSQL_PWD`.

## Correspondencia con la base

| Objeto | Cantidad | Verificación |
|---|---:|---|
| Tablas base | 25 | `information_schema.TABLES` (`BASE TABLE`) |
| Registros | 101,730 | `COUNT(*)` por tabla |
| Columnas | 187 | `information_schema.COLUMNS` |
| Llaves foráneas | 32 | `information_schema.KEY_COLUMN_USAGE` |
| Relaciones 1:1 | 4 | FK con índice único de una columna |
| Relación jerárquica | 1 | `tbc_categories.sup_id_category` |
| Tablas puente N:M | 6 | PK compuesta y dos o más FK |
| Triggers | 72 | `information_schema.TRIGGERS` |
| Vistas | 26 | 24 `vw_trazabilidad_*` + `vw_productos_por_categoria` + `vw_casos` (P04) |
| Procedimientos | 7 | `information_schema.ROUTINES` |
| Funciones | 18 | `information_schema.ROUTINES` |
| Eventos | 2 | `information_schema.EVENTS` |

## Compatibilidad del modelo

`archify_modelo.json` conserva el contrato del esquema Archify v1
(`schema_version`, `diagram_type: erd`, `meta`, `layout`, `entities`,
`relationships` y `cards`). El visor `archify_nativo.html` es una exportación
autocontenida que usa el mismo modelo y añade la capa de diccionario interactivo.
Las vistas no se dibujan como entidades del MERE porque no almacenan filas propias;
se publican en `diccionario_datos.json` y en la sección **Vistas y consultas** del HTML.
