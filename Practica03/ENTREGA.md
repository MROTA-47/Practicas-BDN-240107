# Entrega — Práctica 03

**Alumno:** Rene David Cabrera Gonzalez · **Matrícula:** 240107
**Rama:** `Practica03` → fusionada a `main` · **Base:** `db_test` · **MySQL:** 8.0.46 · **Puerto:** 40107

---

## 1. Checklist de los 12 entregables

| # | Entregable | Estado | Archivo / evidencia |
|---:|---|:---:|---|
| 1 | Base de E-Commerce con 25 tablas relacionadas | ✅ | `scripts/01_esquema_25_tablas.sql` · 25 tablas y 32 FK |
| 2 | 72 triggers implementados y funcionales | ✅ | `scripts/04_triggers_auditoria_72.sql` · `docs/evidencias/06_auditoria_crud.txt` |
| 3 | 25 vistas (24 trazabilidad + productos por categoría) | ✅ | `scripts/05_vistas_trazabilidad_25.sql` · `01_consultas_verificacion.txt` |
| 4 | Script de usuarios remotos, 7 roles, privilegios y default roles | ✅ | `scripts/08_usuarios_roles_privilegios.sql` · evidencias 02–05 |
| 5 | Respaldos progresivos | ✅ | `docs/respaldos/01…06.zip` · `07_verificacion_respaldos.txt` |
| 6 | Simulación de 7,500 usuarios (3 escenarios) | ✅ | `scripts/09_simulacion_usuarios_7500.sql` · evidencia 04 |
| 7 | Procedimiento general parametrizable + funciones | ✅ | `sp_simular_usuarios` + 18 funciones en `02` y `03` |
| 8 | Procedimientos, funciones y eventos | ✅ | 7 procedimientos, 18 funciones, 2 eventos |
| 9 | 7,000 productos entre seller1/seller2 y categorías | ✅ | `scripts/10`, `11`, `12` · evidencia 01 |
| 10 | Consultas de verificación e integridad | ✅ | `queries/consultas_verificacion.sql` · evidencia 01 |
| 11 | Diccionario de Datos y MERE (Archify) | ✅ | `docs/DICCIONARIO_DATOS.md` · `docs/archify/` |
| 12 | Rama `Practica03` fusionada a `main` | ✅ | Historial de Git |

---

## 2. Cifras verificadas

| Objeto | Esperado | Obtenido | Fuente |
|---|---:|---:|---|
| Tablas | 25 | **25** | `information_schema.TABLES` |
| Triggers | 72 | **72** | `information_schema.TRIGGERS` |
| Vistas | 25 | **25** | `information_schema.VIEWS` |
| Procedimientos | 7 | **7** | `information_schema.ROUTINES` |
| Funciones | 18 | **18** | `information_schema.ROUTINES` |
| Eventos | 2 | **2** | `information_schema.EVENTS` |
| Llaves foráneas | 32 | **32** | `information_schema.KEY_COLUMN_USAGE` |
| Usuarios simulados | 7,500 | **7,500** | `tb_users` (`nick LIKE 'sim%'`) |
| Usuarios totales | — | **7,508** | 7,500 + 8 cuentas base |
| Productos | ≥ 7,000 | **7,000** | seller1 5,000 · seller2 2,000 |
| Descontinuados | > 0 | **538** (7.69 %) | `tb_products.status = b'0'` |
| Categorías con ≥ 5 productos | 100 | **100** | `vw_productos_por_categoria` |
| Registros de auditoría | — | **51,107** | `tb_logs` |
| Huérfanos | 0 | **0** | Bloque 7 de la verificación |

---

## 3. Escenarios de simulación

| Test | Solicitado | Resultado |
|---|---|---|
| 1 | 500 usuarios masculinos de Estados Unidos | 500 hombres, 500 de EUA, 1 país |
| 2 | 2,000 usuarios de países mixtos, 19–35 años | 2,000 usuarios, 30 países, edad mín. 19 / máx. 35 |
| 3 | 5,000 usuarios con 80 % activos / 20 % inactivos | 3,999 activos (79.98 %) / 1,001 inactivos (20.02 %) |

- `tb_users` ↔ `tb_people`: **7,508 pares, 0 huérfanos**.
- Inserción ejecutada con la cuenta remota `rene.cabrera` (rol `superadmin`).
- Trazabilidad: `vw_trazabilidad_tb_users` muestra `rene.cabrera@localhost` en las altas.

---

## 4. Productos y vendedores

| Vendedor | Productos | Activos | Descontinuados | Precio promedio | Existencias |
|---|---:|---:|---:|---:|---:|
| seller1 | 5,000 | 4,616 | 384 | 10,069.78 | 1,500,294 |
| seller2 | 2,000 | 1,846 | 154 | 9,917.19 | 593,607 |
| **Total** | **7,000** | **6,462** | **538** | — | **2,093,901** |

- Cada producto tiene categoría, proveedor, inventario y vendedor.
- `vw_productos_por_categoria`: 100 categorías/subcategorías, mínimo 70 y máximo 140 productos.
- La auditoría identifica `seller1` y `seller2` como autores de las inserciones.

---

## 5. Evidencias

```text
docs/evidencias/
├── 01_consultas_verificacion.txt     # 9 bloques de validación ejecutados
├── 02_conexion_seller1.txt           # conexión y carga remota de seller1
├── 03_conexion_buyer.txt             # alcance y restricciones de buyer
├── 04_conexion_superadmin.txt        # simulación de usuarios con superadmin
├── 05_conexion_invitado.txt          # restricciones de user_not_registered
├── 06_auditoria_crud.txt             # Create / Update / Delete en tb_coupons
├── 07_verificacion_respaldos.txt     # restauración + SHA-256 de 6 respaldos
└── 08_verificacion_documentacion.txt # 14/14 verificaciones diccionario ↔ MySQL
```

Capturas del MERE:

- `docs/img/mere_archify_dark.png` (1126 × 918)
- `docs/img/mere_archify_panel.png` (1140 × 918)

---

## 6. Reproducción rápida

```powershell
cd Practica03
$env:MYSQL_PWD = "<password-root>"

# 1) Estructura y lógica
01..09 | ForEach-Object {
  $f = Get-ChildItem "scripts\$($_.ToString('00'))_*.sql"
  mysql -h 127.0.0.1 -P 40107 -u root db_test -e "source $($f.FullName)"
}

# 2) Productos con cuentas seller
mysql -h 127.0.0.1 -P 40107 -u seller1 -p db_test -e "source scripts/10_poblacion_productos_seller1.sql"
mysql -h 127.0.0.1 -P 40107 -u seller2 -p db_test -e "source scripts/11_poblacion_productos_seller2.sql"

# 3) Operaciones y verificación
mysql -h 127.0.0.1 -P 40107 -u root db_test -e "source scripts/12_operaciones_comerciales.sql"
mysql -h 127.0.0.1 -P 40107 -u root db_test -e "source queries/consultas_verificacion.sql" |
  Out-File docs/evidencias/01_consultas_verificacion.txt

# 4) Documentación y respaldos
python tools/generar_documentacion.py --database db_test_doc --display-name db_test
python tools/generar_diccionario_interactivo.py --database db_test_doc
python tools/verificar_documentacion.py --database db_test_doc --output docs/evidencias/08_verificacion_documentacion.txt
powershell -File tools/generar_respaldos.ps1
powershell -File tools/verificar_respaldos.ps1
```

> El bucle del paso 1 es ilustrativo: ejecuta los scripts en orden numérico estricto.
> Si algún archivo no terminara en salto de línea, usa `-e "source ..."` (ya validado).

---

## 7. Integridad y reglas de negocio

- Productos, inventario y líneas de orden no admiten precios, existencias ni cantidades negativas.
- Las calificaciones de reseñas están entre 1 y 5.
- Un pago rechazado devuelve la orden a `Pendiente` y no genera envío.
- `tb_people`, `tb_carts`, `tb_payments` y `tb_shipments` tienen relación 1:1 garantizada por índice único.
- Los eventos mantienen inventario y bitácora:
  - `ev_desactivar_productos_sin_stock` (cada día).
  - `ev_limpieza_bitacora` (cada mes).

---

## 8. Documentación Archify

| Archivo | Descripción |
|---|---|
| `docs/archify/archify_modelo.json` | MERE en esquema Archify v1: 25 entidades, 32 relaciones, 5 fichas |
| `docs/archify/archify_nativo.html` | Diccionario interactivo autocontenido: resumen, buscador, filtros, fichas por columna, relaciones, diagrama E-R y glosario |
| `docs/archify/diccionario_datos.json` | Diccionario completo en formato máquina |
| `docs/DICCIONARIO_DATOS.md` | Diccionario legible por tabla |
| `docs/archify/README.md` | Instrucciones de uso y regeneración |

Verificación de correspondencia:

```powershell
python -c "import json; m=json.load(open('docs/archify/archify_modelo.json',encoding='utf-8')); print(len(m['entities']), len(m['relationships']))"
# 25 32
```

---

## 9. Estado de Git

La rama `Practica03` contiene la práctica completa y se fusiona a `main` sin conflictos.
Estado actual: `main` y `Practica03` apuntan al mismo commit y el árbol de trabajo está limpio.
El repositorio conserva scripts, consultas, respaldos progresivos, evidencias y documentación;
el `.gitignore` bloquea únicamente archivos temporales y credenciales.

```powershell
git checkout Practica03
git status --short
git log --oneline -5
git checkout main
git merge --no-ff Practica03
git push origin main
```
