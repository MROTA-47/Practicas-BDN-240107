# -*- coding: utf-8 -*-
"""
Genera el Diccionario de Datos Extendido e Interactivo de db_test (matricula 240107).
Lee la metadata REAL extraida de information_schema y la combina con descripciones
de negocio inferidas (sin inventar datos: los conteos y tipos salen de MySQL).
"""
import json, os, io

DD = os.path.dirname(os.path.abspath(__file__))

def rows(name):
    p = os.path.join(DD, name)
    out = []
    with io.open(p, encoding='utf-8') as f:
        for line in f:
            line = line.rstrip('\n').rstrip('\r')
            if line == '':
                continue
            out.append(line.split('\t'))
    return out

# ---------- 1. Metadata cruda de MySQL ----------
columns = {}
for r in rows('columns.tsv'):
    if len(r) < 12:
        continue
    tname, pos, cname, ctype, nullable, key, default, extra, comment, dtype, clen, nprec, nscale = r[:13]
    columns.setdefault(tname, []).append({
        'name': cname, 'type': ctype, 'nullable': nullable == 'YES',
        'key': key, 'default': default, 'extra': extra, 'comment': comment,
        'dtype': dtype, 'len': clen, 'prec': nprec, 'scale': nscale,
    })

fks = []
for r in rows('fks.tsv'):
    if len(r) < 5:
        continue
    fks.append({'table': r[0], 'column': r[1], 'ref_table': r[2], 'ref_column': r[3], 'constraint': r[4]})

indexes = {}
for r in rows('indexes.tsv'):
    if len(r) < 6:
        continue
    tname, iname, nonuniq, seq, col, itype = r[:6]
    indexes.setdefault(tname, {}).setdefault(iname, {
        'unique': nonuniq == '0', 'type': itype, 'cols': []
    })['cols'].append(col)

tables_meta = {}
for r in rows('tables.tsv'):
    if len(r) < 3:
        continue
    tables_meta[r[0]] = {'engine': r[1], 'collation': r[2]}

counts = {}
for r in rows('counts.tsv'):
    if len(r) >= 2:
        counts[r[0]] = int(r[1])

# ---------- 2. Diccionario de negocio (inferido del nombre, tipo y datos reales) ----------
# Estructura: tabla -> (titulo amable, parrafo explicativo, [(col, emoji, significado, ejemplo)])
BIZ = {
 'tb_users': {
   'titulo': 'Registro de usuarios con acceso al sistema',
   'resumen': 'Guarda a cada persona que puede entrar a la plataforma: alumnos, docentes y administradores. '
              'El correo y el apodo funcionan como identificadores visibles.',
   'columnas': {
     'ID':        ('Identificador del usuario', 'Numero entero que MySQL asigna solo y nunca se repite. Nadie lo escribe a mano.'),
     'email':     ('Correo electronico de la cuenta', 'Es unico: no pueden existir dos usuarios con el mismo correo.'),
     'nick':      ('Nombre visible o apodo', 'Como se muestra el usuario en el sistema. Solo la matricula del alumno (ej. 240107).'),
     'password':  ('Contrasena cifrada', 'Se guarda como hash MD5, nunca en texto plano. Por eso se ve como un codigo de 32 letras.'),
     'creation_date': ('Fecha y hora de alta', 'Se llena automaticamente al crear la cuenta.'),
     'last_update':   ('Fecha y hora del ultimo cambio', 'Se actualiza sola cada vez que se modifica la fila. Queda vacia si nunca se toco.'),
     'last_login':    ('Fecha y hora del ultimo acceso', 'Se llena cuando el usuario inicia sesion. Vacia en cuentas que jamas entraron.'),
     'status':    ('Cuenta activa o desactivada', '1 = activa, 0 = dada de baja. Se usa el borrado logico en lugar de borrar la fila.'),
   }
 },
 'tb_products': {
   'titulo': 'Catalogo de productos en venta',
   'resumen': 'Lista todos los articulos del inventario con su precio, existencias y la categoria a la que pertenecen. '
              'Es la tabla mas consultada por el sistema.',
   'columnas': {
     'ID':        ('Identificador del producto', 'Numero unico generado por MySQL.'),
     'sku':       ('Codigo de inventario (SKU)', 'Clave comercial unica del articulo. Ejemplo real: PROD-001.'),
     'name':      ('Nombre comercial del producto', 'Lo que ve el comprador. Ejemplo real: Boligrafo azul Pilot.'),
     'description': ('Descripcion corta del articulo', 'Detalle breve, por ejemplo el color o la medida.'),
     'category':  ('Categoria del producto', 'Texto con el nombre de la categoria. Se conecta con tb_categorias.nombre.'),
     'price':     ('Precio unitario', 'Monto en pesos con dos decimales. No acepta negativos (regla de la practica).'),
     'stock':     ('Existencia en almacen', 'Cuantas piezas hay disponibles. Si llega a 0, el evento lo desactiva solo.'),
     'status':    ('Producto activo o dado de baja', '1 = en venta, 0 = retirado del catalogo.'),
     'creation_date': ('Fecha de alta del producto', 'Automatica al insertar.'),
     'last_update':   ('Ultima modificacion', 'Automatica en cada cambio. Ejemplo: cuando se ajusta el stock.'),
   }
 },
 'tb_categorias': {
   'titulo': 'Catalogo simple de categorias',
   'resumen': 'Tabla basica de categorias usada por los productos. Su campo nombre es la llave con la que '
              'tb_products.category se conecta. Es la version sencilla del catalogo de categorias.',
   'columnas': {
     'id':          ('Identificador de la categoria', 'Numero unico generado por MySQL.'),
     'nombre':      ('Nombre de la categoria', 'Es unico y sirve de enlace con tb_products.category. Ejemplos reales: Oficina y Papeleria, Alimentos y Bebidas.'),
     'descripcion': ('Explicacion de la categoria', 'Texto libre que aclara que productos entran aqui.'),
     'activo':      ('Categoria habilitada', '1 = visible y usable, 0 = oculta.'),
     'creation_date': ('Fecha de creacion', 'Automatica al insertar.'),
     'last_update':   ('Ultima actualizacion', 'Automatica en cada cambio.'),
   }
 },
 'tbc_categories': {
   'titulo': 'Categorias jerarquicas (categoria y subcategoria)',
   'resumen': 'Catalogo avanzado de categorias que se puede organizar en arbol: una categoria puede depender de otra. '
              'Por ejemplo, Audifonos depende de Electronica. Se relaciona con los productos mediante la tabla puente.',
   'columnas': {
     'ID':              ('Identificador de la categoria', 'Numero unico. Ejemplo real: 1 = Electronica.'),
     'name':            ('Nombre de la categoria', 'Unico en todo el catalogo. Ejemplos reales: Oficina, Zapatos, Cables y Carga.'),
     'description':     ('Descripcion de la categoria', 'Texto amplio que detalla el contenido.'),
     'sup_id_category': ('Categoria superior (padre)', 'Apunta a la categoria de la que depende. Vacio = es categoria principal. Ejemplo: ID 6 (Audifonos) depende del ID 1 (Electronica).'),
     'status':          ('Categoria activa', '1 = activa, 0 = deshabilitada.'),
     'creation_date':   ('Fecha de creacion', 'Automatica al insertar.'),
     'last_update':     ('Ultima actualizacion', 'Automatica en cada cambio.'),
   }
 },
 'tbd_products_categories': {
   'titulo': 'Puente producto - categoria (relacion muchos a muchos)',
   'resumen': 'Es la tabla que resuelve la relacion N:M: un producto puede estar en varias categorias y una categoria puede tener varios '
              'productos. No describe nada por si sola, solo conecta las dos tablas. Es la tabla central de la Practica 03.',
   'columnas': {
     'product_id':  ('Producto relacionado', 'Apunta a tb_products.ID.'),
     'category_id': ('Categoria relacionada', 'Apunta a tbc_categories.ID.'),
     'assigned_at': ('Fecha en que se hizo la asignacion', 'Registra cuando se vinculo el producto con la categoria.'),
   }
 },
 'tb_logs': {
   'titulo': 'Bitacora de auditoria del sistema',
   'resumen': 'Registra automaticamente cada movimiento de las tablas principales: creaciones, cambios y borrados. '
              'Es la tabla con mas informacion del sistema y la que usan las vistas de trazabilidad.',
   'columnas': {
     'id':                   ('Identificador del evento', 'Numero unico del registro de bitacora.'),
     'table_name':           ('Tabla afectada', 'Nombre de la tabla donde ocurrio el movimiento. Valores reales: tb_products, tbd_products_categories, tb_users.'),
     'table_operation':      ('Tipo de movimiento', 'Create = se agrego, Update = se modifico, Delete = se borro. Son los 3 valores reales.'),
     'db_user':              ('Usuario que hizo el movimiento', 'Cuenta de MySQL que ejecuto la accion. Ejemplos reales: root@localhost, rene.cabrera@localhost.'),
     'entity_id':            ('ID del registro afectado', 'Numero del renglon que se modifico en la tabla origen. Permite rastrear cual fue.'),
     'operation_description':('Descripcion del cambio', 'Texto que explica que paso. Ejemplo real: "Usuario creado. ID=1, email=240107@..., nick=Rene David Cabrera".'),
     'operation_date':       ('Fecha y hora exacta', 'Momento en que se hizo el movimiento.'),
     'operation_status':     ('Resultado del movimiento', '1 = exitoso, 0 = con error.'),
   }
 },
}

VIEWS = {
 'vw_total_products_by_category': {
   'titulo': 'Conteo de productos por categoria',
   'resumen': 'Responde a una sola pregunta: cuantos productos tiene cada categoria y cuanto vale ese inventario. '
              'Muestra tambien las categorias que estan en cero.',
   'columnas': {
     'category_id':    ('Identificador de la categoria', 'Llave de la categoria consultada.'),
     'category_name':  ('Nombre de la categoria', 'Nombre legible de la categoria.'),
     'total_products': ('Cuantos productos tiene', 'Conteo de productos asignados a esa categoria.'),
     'stock_total':    ('Piezas en existencia', 'Suma de las existencias de todos los productos de la categoria.'),
     'precio_promedio':('Precio promedio', 'Promedio de los precios de esa categoria, redondeado a 2 decimales.'),
   }
 },
 'vw_trazabilidad_productos': {
   'titulo': 'Rastreo de productos (quien y cuando)',
   'resumen': 'Cruza el catalogo de productos con la bitacora para mostrar quien dio de alta o cambio cada producto y cuando.',
   'columnas': {
     'id': ('Identificador del producto', 'Sale de tb_products.ID.'),
     'sku': ('Codigo del producto', 'Clave unica del articulo.'),
     'name': ('Nombre del producto', 'Nombre comercial.'),
     'categoria': ('Categoria', 'Categoria del producto.'),
     'precio': ('Precio', 'Precio unitario.'),
     'stock': ('Existencias', 'Piezas disponibles.'),
     'inserted_by': ('Usuario que hizo el movimiento', 'Cuenta de MySQL responsable.'),
     'roles': ('Rol asociado', 'Perfil del usuario que ejecuto la accion.'),
     'descripcion': ('Detalle del movimiento', 'Texto de la bitacora con lo que ocurrio.'),
     'fecha': ('Fecha del movimiento', 'Momento del cambio.'),
   }
 },
 'vw_trazabilidad_usuarios': {
   'titulo': 'Rastreo de usuarios (quien y cuando)',
   'resumen': 'Igual que la anterior pero sobre las cuentas: muestra quien creo o modifico cada usuario y cuando.',
   'columnas': {
     'id': ('Identificador del usuario', 'Sale de tb_users.ID.'),
     'nick': ('Apodo del usuario', 'Nombre visible.'),
     'email': ('Correo del usuario', 'Correo de la cuenta.'),
     'inserted_by': ('Usuario que hizo el movimiento', 'Cuenta de MySQL responsable.'),
     'roles': ('Rol asociado', 'Perfil del usuario que ejecuto la accion.'),
     'descripcion': ('Detalle del movimiento', 'Texto de la bitacora.'),
     'fecha': ('Fecha del movimiento', 'Momento del cambio.'),
   }
 },
}

# Emoji + etiqueta por familia de tipo SQL
TYPE_BADGE = {
 'int': ('🔢', 'Numero'), 'bigint': ('🔢', 'Numero'), 'decimal': ('💰', 'Dinero'),
 'bit': ('✅', 'Si/No'), 'datetime': ('📅', 'Fecha'), 'date': ('📅', 'Fecha'),
 'varchar': ('📝', 'Texto'), 'char': ('📝', 'Texto'), 'text': ('📝', 'Texto'),
 'enum': ('🏷️', 'Lista'), 'tinyint': ('🔢', 'Numero'), 'float': ('🔢', 'Numero'),
 'double': ('🔢', 'Numero'), 'time': ('📅', 'Fecha'),
}

EJEMPLOS = {}  # se cargan de los samples
for t in ['tb_categorias', 'tbc_categories', 'tb_users', 'tb_products', 'tbd_products_categories', 'tb_logs']:
    fn = os.path.join(DD, 'sample_%s.tsv' % t)
    if not os.path.exists(fn):
        continue
    with io.open(fn, encoding='utf-8') as f:
        lines = [l.rstrip('\n').rstrip('\r') for l in f if l.strip()]
    if len(lines) < 2:
        continue
    head = lines[0].split('\t')
    data = [l.split('\t') for l in lines[1:]]
    EJEMPLOS[t] = {}
    for i, c in enumerate(head):
        vals = [d[i] for d in data if i < len(d) and d[i] not in ('', 'NULL')]
        # el sample trae BIT como caracter de control: se marca como binario
        if c in ('status', 'activo', 'operation_status'):
            EJEMPLOS[t][c] = '1 / 0'
        elif vals:
            EJEMPLOS[t][c] = ' | '.join(v[:38] for v in vals[:3])
        else:
            EJEMPLOS[t][c] = '(vacio)'

# ---------- 3. Armado del modelo final ----------
model = {'base': 'db_test', 'alumno': 'Rene David Cabrera', 'matricula': '240107',
         'servidor': 'MySQL 8.0.46 local, puerto 40107', 'tablas': [], 'vistas': [], 'relaciones': []}

for tname, cols in columns.items():
    if tname not in BIZ:
        continue
    biz = BIZ[tname]
    fk_by_col = {f['column']: f for f in fks if f['table'] == tname}
    out_cols = []
    for c in cols:
        dt = c['dtype'].lower()
        emoji, etiqueta = TYPE_BADGE.get(dt, ('🔧', 'Otro'))
        fk = fk_by_col.get(c['name'])
        significado, detalle = biz['columnas'].get(c['name'], ('(por documentar)', ''))
        if fk:
            detalle = detalle + ' Se conecta con %s.%s.' % (fk['ref_table'], fk['ref_column'])
        out_cols.append({
            'nombre': c['name'], 'tipo': c['type'], 'emoji': emoji, 'etiqueta': etiqueta,
            'nulo': c['nullable'], 'llave': c['key'], 'default': c['default'],
            'extra': c['extra'], 'significado': significado, 'detalle': detalle,
            'ejemplo': EJEMPLOS.get(tname, {}).get(c['name'], ''),
            'fk': fk['ref_table'] + '.' + fk['ref_column'] if fk else None,
        })
    ik = indexes.get(tname, {})
    out_idx = [{'nombre': k, 'unico': v['unique'], 'tipo': v['type'], 'columnas': v['cols']} for k, v in ik.items()]
    model['tablas'].append({
        'nombre': tname, 'titulo': biz['titulo'], 'resumen': biz['resumen'],
        'filas': counts.get(tname, 0), 'columnas': out_cols, 'indices': out_idx,
        'motor': tables_meta.get(tname, {}).get('engine', ''), 'fks': [f for f in fks if f['table'] == tname],
    })

for vname, cols in columns.items():
    if vname not in VIEWS:
        continue
    v = VIEWS[vname]
    out_cols = []
    for c in cols:
        dt = c['dtype'].lower()
        emoji, etiqueta = TYPE_BADGE.get(dt, ('🔧', 'Otro'))
        sig, det = v['columnas'].get(c['name'], ('(por documentar)', ''))
        out_cols.append({'nombre': c['name'], 'tipo': c['type'], 'emoji': emoji, 'etiqueta': etiqueta,
                         'nulo': c['nullable'], 'llave': '', 'significado': sig, 'detalle': det, 'ejemplo': ''})
    model['vistas'].append({'nombre': vname, 'titulo': v['titulo'], 'resumen': v['resumen'], 'columnas': out_cols})

# Relaciones explicadas sin jerga
for f in fks:
    model['relaciones'].append({
        'desde_tabla': f['table'], 'desde_campo': f['column'],
        'hacia_tabla': f['ref_table'], 'hacia_campo': f['ref_column'], 'constraint': f['constraint'],
    })

with io.open(os.path.join(DD, 'diccionario.json'), 'w', encoding='utf-8') as f:
    json.dump(model, f, ensure_ascii=False, indent=1)

print('tablas:', len(model['tablas']))
print('vistas:', len(model['vistas']))
for t in model['tablas']:
    print('  %-26s %6d filas  %2d columnas' % (t['nombre'], t['filas'], len(t['columnas'])))
print('relaciones:', len(model['relaciones']))
