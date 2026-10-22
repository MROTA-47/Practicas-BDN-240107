# -*- coding: utf-8 -*-
"""
Genera el Diccionario de Datos Extendido e Interactivo de db_test (matricula 240107).

Lee TODO desde MySQL (information_schema + las tablas dd_* del script 07) y produce:
  - diccionario.json
  - diccionario_datos_db_test_240107.html

No hay datos escritos a mano: los conteos, tipos y estadisticas salen de la base.
"""
import io, json, os, subprocess, sys

HERE = os.path.dirname(os.path.abspath(__file__))
BASE = 'db_test'
PORT = '40107'

def find_mysql():
    cands = []
    la = os.environ.get('LOCALAPPDATA', '')
    for v in ('mysql-8.0.46-winx64', 'mysql-8.0', 'mysql'):
        cands.append(os.path.join(la, 'Programs', 'MySQL', v, 'bin', 'mysql.exe'))
    for p in os.environ.get('PATH', '').split(os.pathsep):
        cands.append(os.path.join(p, 'mysql.exe'))
    for c in cands:
        if c and os.path.isfile(c):
            return c
    raise SystemExit('No se encontro mysql.exe')

MYSQL = find_mysql()

def find_cnf():
    """Busca las credenciales en un archivo .cnf (nunca en el codigo)."""
    la = os.environ.get('LOCALAPPDATA', '')
    cands = [
        os.environ.get('MYSQL_DD_CNF', ''),
        os.path.join(HERE, 'conexion.cnf'),
        os.path.join(la, 'MySQL', 'conexion.cnf'),
        os.path.join(la, 'MySQL', 'credenciales_locales_2026-10-20.txt'),
    ]
    for c in cands:
        if c and os.path.isfile(c):
            return c
    return None

CNF = find_cnf()

def q(sql):
    """Ejecuta SQL y devuelve lista de filas (listas)."""
    args = [MYSQL]
    if CNF and CNF.endswith('.cnf'):
        args.append('--defaults-extra-file=' + CNF)
    else:
        args += ['-u', os.environ.get('MYSQL_DD_USER', 'root')]
    args += ['--protocol=tcp', '-h', '127.0.0.1', '-P', PORT,
             '--default-character-set=utf8mb4', '-B', '-N', BASE]
    r = subprocess.run(args + ['-e', sql], capture_output=True)
    if r.returncode != 0:
        err = r.stderr.decode('utf-8', 'replace')
        raise SystemExit('ERROR SQL:\n' + err)
    out = []
    for line in r.stdout.decode('utf-8', 'replace').splitlines():
        if line.strip() == '':
            continue
        out.append(line.split('\t'))
    return out

def esc(s):
    return (str('' if s is None else s)
            .replace('&', '&amp;').replace('<', '&lt;').replace('>', '&gt;')
            .replace('"', '&quot;').replace("'", '&#39;'))

# ---------------------------------------------------------------- 1. Cabecera
ver = q("SELECT VERSION(), @@character_set_server, @@collation_server;")[0]

# ---------------------------------------------------------------- 2. Tablas
tablas = []
for r in q("""
  SELECT d.table_name, d.nombre_amigable, d.descripcion, t.ENGINE,
         (SELECT COUNT(*) FROM information_schema.COLUMNS c
           WHERE c.TABLE_SCHEMA='db_test' AND c.TABLE_NAME=d.table_name),
         IFNULL(cr.total_registros, 0), IFNULL(DATE_FORMAT(cr.fecha_calculo,'%Y-%m-%d %H:%i'),''),
         (SELECT COUNT(*) FROM information_schema.STATISTICS s
           WHERE s.TABLE_SCHEMA='db_test' AND s.TABLE_NAME=d.table_name),
         (SELECT COUNT(*) FROM information_schema.KEY_COLUMN_USAGE k
           WHERE k.TABLE_SCHEMA='db_test' AND k.TABLE_NAME=d.table_name
             AND k.REFERENCED_TABLE_NAME IS NOT NULL)
  FROM dd_tablas_descripcion d
  JOIN information_schema.TABLES t
    ON t.TABLE_SCHEMA='db_test' AND t.TABLE_NAME=d.table_name
  LEFT JOIN dd_conteo_registros cr ON cr.table_name=d.table_name
  ORDER BY IFNULL(cr.total_registros,0) DESC
"""):
    nombre, amigable, desc, motor, ncols, nfilas, fcalc, nidx, nrel = r[:9]
    cols = []
    for c in q("""
      SELECT posicion, columna AS col, tipo_sql, tipo_emoji, tipo_etiqueta,
             obligatoriedad, es_llave_primaria, es_unico, valor_por_defecto,
             se_genera_solo, significado, detalle, conecta_con_tabla, conecta_con_campo
      FROM vw_diccionario_columnas WHERE tabla='%s' ORDER BY posicion
    """ % nombre):
        cols.append({
            'pos': int(c[0]), 'nombre': c[1], 'tipo': c[2],
            'emoji': c[3], 'etiqueta': c[4],
            'obligatorio': c[5] == 'Obligatorio',
            'pk': c[6] == 'SI', 'unico': c[7] == 'SI',
            'default': c[8], 'auto': c[9] == 'SI',
            'significado': c[10], 'detalle': c[11],
            'fk_tabla': c[12], 'fk_campo': c[13],
        })
    idx = []
    for i in q("""
      SELECT INDEX_NAME, NON_UNIQUE, INDEX_TYPE, GROUP_CONCAT(COLUMN_NAME ORDER BY SEQ_IN_INDEX)
      FROM information_schema.STATISTICS
      WHERE TABLE_SCHEMA='db_test' AND TABLE_NAME='%s'
      GROUP BY INDEX_NAME, NON_UNIQUE, INDEX_TYPE ORDER BY NON_UNIQUE, INDEX_NAME
    """ % nombre):
        idx.append({'nombre': i[0], 'unico': i[1] == '0', 'tipo': i[2], 'columnas': i[3].split(',')})
    tablas.append({'nombre': nombre, 'titulo': amigable, 'resumen': desc,
                   'motor': motor, 'filas': int(nfilas), 'fecha_calculo': fcalc,
                   'columnas': cols, 'indices': idx,
                   'n_indices': int(nidx), 'n_relaciones': int(nrel)})

# ---------------------------------------------------------------- 3. Relaciones
# Se prefiere la explicacion escrita en lenguaje cotidiano (dd_relaciones_texto)
# y, si no existe, se usa la automatica generada desde information_schema.
friendly = {}
try:
    for r in q("SELECT restriccion, explicacion FROM dd_relaciones_texto"):
        friendly[r[0]] = r[1]
except Exception:
    pass

rels = []
for r in q("SELECT restriccion, tabla_origen, campo_origen, tabla_destino, campo_destino, explicacion FROM dd_relaciones"):
    rels.append({'constraint': r[0], 'desde_tabla': r[1], 'desde_campo': r[2],
                 'hacia_tabla': r[3], 'hacia_campo': r[4],
                 'explicacion': friendly.get(r[0], r[5])})

# ---------------------------------------------------------------- 4. Vistas
vistas = []
for r in q("""
  SELECT TABLE_NAME FROM information_schema.VIEWS
  WHERE TABLE_SCHEMA='db_test' AND TABLE_NAME NOT LIKE 'vw_diccionario%'
  ORDER BY TABLE_NAME
"""):
    vn = r[0]
    sig = {}
    for s in q("""
      SELECT column_name, significado, detalle FROM dd_columnas_significado
      WHERE table_name='%s'
    """ % vn):
        sig[s[0]] = (s[1], s[2])
    cols = []
    for c in q("""
      SELECT COLUMN_NAME, COLUMN_TYPE, DATA_TYPE FROM information_schema.COLUMNS
      WHERE TABLE_SCHEMA='db_test' AND TABLE_NAME='%s' ORDER BY ORDINAL_POSITION
    """ % vn):
        m, d = sig.get(c[0], ('', ''))
        cols.append({'nombre': c[0], 'tipo': c[1], 'dtype': c[2], 'significado': m, 'detalle': d})
    vistas.append({'nombre': vn, 'columnas': cols})

# ---------------------------------------------------------------- 5. Tipos
tipos = [{'tipo': r[0], 'emoji': r[1], 'etiqueta': r[2], 'explicacion': r[3]}
         for r in q("SELECT tipo_sql, emoji, etiqueta, explicacion FROM dd_tipos_sql ORDER BY etiqueta, tipo_sql")]

# ---------------------------------------------------------------- 6. Estadisticas reales
usados = set()
for t in tablas:
    for c in t['columnas']:
        usados.add(c['tipo'].lower())
estad = {
    'n_tablas': len(tablas),
    'n_columnas': sum(len(t['columnas']) for t in tablas),
    'n_registros': sum(t['filas'] for t in tablas),
    'n_relaciones': len(rels),
    'n_vistas': len(vistas),
    'n_pk': sum(1 for t in tablas for c in t['columnas'] if c['pk']),
    'n_fk': sum(1 for t in tablas for c in t['columnas'] if c['fk_tabla']),
    'n_obligatorios': sum(1 for t in tablas for c in t['columnas'] if c['obligatorio']),
    'n_opcionales': sum(1 for t in tablas for c in t['columnas'] if not c['obligatorio']),
    'n_auto': sum(1 for t in tablas for c in t['columnas'] if c['auto']),
    'n_unicos': sum(1 for t in tablas for c in t['columnas'] if c['unico']),
    'tipos_usados': len(usados),
}

model = {
    'base': BASE, 'alumno': 'Rene David Cabrera', 'matricula': '240107',
    'servidor': 'MySQL %s' % ver[0], 'srv': 'MySQL %s' % ver[0],
    'charset': ver[1], 'collation': ver[2],
    'generado': __import__('datetime').datetime.now().strftime('%Y-%m-%d %H:%M'),
    'tablas': tablas, 'relaciones': rels, 'vistas': vistas,
    'tipos': tipos, 'estad': estad,
}

with io.open(os.path.join(HERE, 'diccionario.json'), 'w', encoding='utf-8') as f:
    json.dump(model, f, ensure_ascii=False, indent=1)

print('MySQL      :', ver[0])
print('Tablas     :', estad['n_tablas'])
print('Columnas   :', estad['n_columnas'])
print('Registros  :', estad['n_registros'])
print('Relaciones :', estad['n_relaciones'])
print('Vistas     :', estad['n_vistas'])
for t in tablas:
    print('   %-26s %6d filas  %2d cols' % (t['nombre'], t['filas'], len(t['columnas'])))
