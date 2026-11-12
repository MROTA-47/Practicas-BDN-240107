# MERE y Diccionario de Datos — Archify

Documentación técnica generada desde la estructura **real** de `db_test`
(MySQL 8.0.36, instancia `127.0.0.1:40107`).

| Archivo | Contenido |
|---|---|
| `archify_modelo.json` | Modelo Entidad-Relación Extendido en el esquema nativo de Archify (`schema_version: 1`). 25 entidades, 32 relaciones y 3 fichas de observaciones. |
| `archify_nativo.html` | Visor autocontenido del MERE + diccionario completo. No requiere internet ni servidor. |
| `diccionario_datos.json` | Diccionario en formato máquina: columnas, tipos, nulabilidad, defaults, llaves, referencias, triggers y conteos reales. |
| `../DICCIONARIO_DATOS.md` | Misma información en Markdown para revisión rápida en GitHub. |
| `../img/mere_archify_dark.png` | Exportación del diagrama en modo presentación (2360 × 2094 px). |
| `../img/mere_archify_panel.png` | Captura de la interfaz completa con encabezado, métricas y diagrama. |

## Cómo abrirlo

```powershell
# Doble clic sobre el HTML o:
Start-Process "docs\archify\archify_nativo.html"

# Modo presentación (solo el diagrama, sin encabezado ni diccionario):
Start-Process "docs\archify\archify_nativo.html?present=1"
```

En el visor:

- **Buscar** una tabla por nombre (se resaltan las coincidencias y se atenúa el resto).
- **Pasar el mouse** sobre una entidad para resaltar sus relaciones.
- **Arrastrar** para desplazar, **rueda del mouse** para acercar/alejar y **Esc** para restablecer.
- El diccionario completo está debajo del diagrama; cada tabla se despliega con sus columnas,
  llaves, restricciones, triggers y vista de trazabilidad.

## Cómo se regenera

```powershell
cd Practica03
python tools\generar_documentacion.py
```

El script lee `information_schema` y `COUNT(*)` reales; no hay conteos escritos a mano.
Por cada tabla produce: descripción de negocio, columnas con tipo exacto, nulabilidad,
valor por omisión, PK/UK/FK, reglas `ON UPDATE`/`ON DELETE`, triggers y vista de trazabilidad.

## Correspondencia con lo implementado

| Objeto | Cantidad | Verificación |
|---|---:|---|
| Tablas | 25 | `information_schema.TABLES` (`BASE TABLE`) |
| Llaves foráneas | 32 | `information_schema.KEY_COLUMN_USAGE` |
| Triggers | 72 | `information_schema.TRIGGERS` |
| Vistas | 25 | 24 `vw_trazabilidad_*` + `vw_productos_por_categoria` |
| Procedimientos | 7 | `information_schema.ROUTINES` |
| Funciones | 18 | `information_schema.ROUTINES` |
| Eventos | 2 | `information_schema.EVENTS` |

## Nota de compatibilidad

`archify_modelo.json` respeta el contrato del esquema Archify v1
(`schema_version`, `diagram_type: erd`, `meta`, `layout`, `entities`, `relationships`, `cards`).
El visor `archify_nativo.html` es una exportación autocontenida con el mismo contrato visual
(tema oscuro, entidades por dominio, insignias PK/FK/UK y cardinalidades). Se generó con
`tools/generar_documentacion.py` para poder reproducir el diagrama sin depender de una
instalación local de la aplicación.
