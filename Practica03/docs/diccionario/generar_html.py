# -*- coding: utf-8 -*-
"""Empaqueta diccionario.json en un visor HTML interactivo autocontenido."""
import io, os, json

HERE = os.path.dirname(os.path.abspath(__file__))
with io.open(os.path.join(HERE, 'diccionario.json'), encoding='utf-8') as f:
    DATA = json.load(f)

EXPLICACION_REL = {
    ('tb_products', 'category', 'tb_categorias', 'nombre'):
        'Cada producto pertenece a una categoria. El campo <code>category</code> guarda el '
        '<b>nombre</b> de la categoria escrita en <code>tb_categorias</code> (no un numero), '
        'por eso ambos campos son de tipo texto.',
    ('tbc_categories', 'sup_id_category', 'tbc_categories', 'ID'):
        'Una categoria puede depender de otra. El campo <code>sup_id_category</code> apunta a otra fila '
        'de la <b>misma tabla</b>: asi se forma el arbol de categoria y subcategoria. Si esta vacio, '
        'la categoria es principal.',
    ('tbd_products_categories', 'product_id', 'tb_products', 'ID'):
        'Cada renglon del puente indica <b>un producto</b> que participa en la relacion. '
        'El campo <code>product_id</code> apunta a <code>tb_products.ID</code>.',
    ('tbd_products_categories', 'category_id', 'tbc_categories', 'ID'):
        'Cada renglon del puente indica <b>una categoria</b> asignada a ese producto. '
        'El campo <code>category_id</code> apunta a <code>tbc_categories.ID</code>.',
    ('tb_carts', 'user_ID', 'tb_users', 'ID'):
        'Cada carrito pertenece a <b>una persona</b>. El campo <code>user_ID</code> apunta a '
        '<code>tb_users.ID</code> y es unico: un usuario no puede tener dos carritos a la vez.',
    ('tbd_products_users_providers', 'user_ID', 'tb_users', 'ID'):
        'Quien ofrece el producto tiene que ser un <b>usuario real</b> del sistema. '
        'El campo <code>user_ID</code> apunta a <code>tb_users.ID</code>.',
    ('tbd_products_users_providers', 'product_ID', 'tb_products', 'ID'):
        'Lo que se ofrece tiene que ser un <b>producto que exista</b> en el catalogo. '
        'El campo <code>product_ID</code> apunta a <code>tb_products.ID</code>.',
    ('tbd_users_wishlist_products', 'user_ID', 'tb_users', 'ID'):
        'La lista de deseos pertenece a <b>una persona real</b>. El campo <code>user_ID</code> '
        'apunta a <code>tb_users.ID</code>.',
    ('tbd_users_wishlist_products', 'product_ID', 'tb_products', 'ID'):
        'Solo se pueden guardar en la lista <b>productos que existan</b> en el catalogo. '
        'El campo <code>product_ID</code> apunta a <code>tb_products.ID</code>.',
}
TITULO_VISTA = {
    'vw_total_products_by_category': ('Conteo de productos por categoria',
        'Responde a una sola pregunta: cuantos productos tiene cada categoria y cuanto vale ese inventario. '
        'Tambien muestra las categorias que estan en cero.'),
    'vw_trazabilidad_productos': ('Rastreo de productos (quien y cuando)',
        'Cruza el catalogo de productos con la bitacora para mostrar quien dio de alta o cambio cada producto, y cuando.'),
    'vw_trazabilidad_usuarios': ('Rastreo de usuarios (quien y cuando)',
        'Igual que la anterior pero sobre las cuentas: muestra quien creo o modifico cada usuario, y cuando.'),
}

def preparar(d):
    d = dict(d)
    est, tablas, rels, vistas = d['estad'], d['tablas'], d['relaciones'], d['vistas']

    for r in rels:
        k = (r['desde_tabla'], r['desde_campo'], r['hacia_tabla'], r['hacia_campo'])
        r['texto'] = EXPLICACION_REL.get(k, r['explicacion'])

    for t in tablas:
        t['fks'] = [r for r in rels if r['desde_tabla'] == t['nombre']]
        for c in t['columnas']:
            c['buscar'] = ' '.join([c['nombre'], c['tipo'], c['significado'], c['detalle'],
                                    c['etiqueta'], t['nombre'], t['titulo']]).lower()

    for v in vistas:
        tit, res = TITULO_VISTA.get(v['nombre'], (v['nombre'], 'Consulta guardada que se ejecuta al momento.'))
        v['titulo'] = tit
        v['resumen'] = res

    d['version_tipos'] = [t for t in d['tipos']]
    return d

PAYLOAD = json.dumps(preparar(DATA), ensure_ascii=False, separators=(',', ':'))

HTML = r'''<!DOCTYPE html>
<html lang="es">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Diccionario de Datos - db_test - 240107</title>
<style>
:root{
  --bg:#0b1020;--bg2:#111834;--card:#151d3b;--card2:#1b2549;--line:#26305c;
  --txt:#e8ecff;--dim:#9aa6d4;--accent:#5b8cff;--accent2:#22d3ee;
  --ok:#34d399;--warn:#fbbf24;--pk:#f472b6;
  --mono:"Cascadia Mono","Consolas","SF Mono",monospace;
  --sans:"Segoe UI",system-ui,-apple-system,sans-serif;
}
*{box-sizing:border-box}
html,body{margin:0;padding:0}
body{background:radial-gradient(1200px 600px at 15% -10%,#1b2a5c 0,transparent 60%),var(--bg);
  color:var(--txt);font-family:var(--sans);line-height:1.55;min-height:100vh;-webkit-font-smoothing:antialiased}
.wrap{max-width:1180px;margin:0 auto;padding:28px 20px 90px}

header.hero{background:linear-gradient(135deg,#1b2550,#0f1730 70%);border:1px solid var(--line);
  border-radius:18px;padding:30px 32px;position:relative;overflow:hidden;animation:fadeUp .7s cubic-bezier(.2,.8,.2,1) both}
header.hero::after{content:"";position:absolute;inset:0;pointer-events:none;
  background:radial-gradient(600px 200px at 90% 0,rgba(34,211,238,.18),transparent 70%)}
h1{margin:0 0 6px;font-size:1.95rem;letter-spacing:-.02em}
.sub{color:var(--dim);font-size:.98rem;max-width:780px}
.meta{display:flex;flex-wrap:wrap;gap:10px;margin-top:18px}
.chip{background:var(--card2);border:1px solid var(--line);border-radius:999px;padding:6px 14px;font-size:.82rem;color:var(--dim)}
.chip b{color:var(--txt);font-weight:600}
.chip.hl{border-color:rgba(91,140,255,.55);background:rgba(91,140,255,.14);color:#cfdcff}

.kpis{display:grid;grid-template-columns:repeat(auto-fit,minmax(150px,1fr));gap:14px;margin:22px 0 26px}
.kpi{background:var(--card);border:1px solid var(--line);border-radius:14px;padding:16px 18px;
  animation:fadeUp .6s cubic-bezier(.2,.8,.2,1) both;transition:transform .22s,border-color .22s,box-shadow .22s}
.kpi:hover{transform:translateY(-3px);border-color:rgba(91,140,255,.6);box-shadow:0 12px 30px -14px rgba(91,140,255,.7)}
.kpi .n{font-size:1.6rem;font-weight:700;font-family:var(--mono);letter-spacing:-.02em}
.kpi .l{color:var(--dim);font-size:.78rem;text-transform:uppercase;letter-spacing:.07em;margin-top:2px}
.kpi.b .n{color:var(--accent2)}.kpi.g .n{color:var(--ok)}.kpi.y .n{color:var(--warn)}.kpi.p .n{color:var(--pk)}

.tools{position:sticky;top:0;z-index:30;background:rgba(11,16,32,.88);backdrop-filter:blur(12px);
  border-bottom:1px solid var(--line);margin:0 -20px 20px;padding:14px 20px}
.searchbox{display:flex;align-items:center;gap:10px;background:var(--card);border:1px solid var(--line);
  border-radius:12px;padding:10px 14px;transition:border-color .2s,box-shadow .2s}
.searchbox:focus-within{border-color:var(--accent);box-shadow:0 0 0 4px rgba(91,140,255,.16)}
.searchbox input{flex:1;background:none;border:0;outline:0;color:var(--txt);font-size:1rem;font-family:var(--sans)}
.searchbox input::placeholder{color:#6b78ad}
.legend{display:flex;flex-wrap:wrap;gap:8px;margin-top:12px;font-size:.82rem;color:var(--dim);align-items:center}
.tag{background:var(--card);border:1px solid var(--line);border-radius:8px;padding:3px 9px;white-space:nowrap}
.btns{display:flex;gap:8px;margin-left:auto}
.btn{background:var(--card);border:1px solid var(--line);color:var(--dim);border-radius:8px;padding:3px 11px;
  font-size:.82rem;cursor:pointer;font-family:var(--sans);transition:border-color .2s,color .2s}
.btn:hover{border-color:var(--accent);color:var(--txt)}

.tablecard{background:var(--card);border:1px solid var(--line);border-radius:16px;margin-bottom:16px;overflow:hidden;
  animation:fadeUp .55s cubic-bezier(.2,.8,.2,1) both;transition:border-color .25s,box-shadow .25s}
.tablecard:hover{border-color:rgba(91,140,255,.4)}
.tablecard.open{border-color:rgba(91,140,255,.65);box-shadow:0 20px 50px -30px rgba(91,140,255,.9)}
.thead{display:flex;align-items:flex-start;gap:16px;padding:18px 20px;cursor:pointer;user-select:none;transition:background .2s}
.thead:hover{background:var(--card2)}
.caret{color:var(--dim);font-size:.85rem;margin-top:6px;transition:transform .3s cubic-bezier(.2,.8,.2,1);flex:0 0 auto}
.tablecard.open .caret{transform:rotate(90deg);color:var(--accent)}
.tmain{flex:1;min-width:0}
.tname{font-family:var(--mono);font-size:1.12rem;color:#fff;font-weight:600;word-break:break-all}
.tname .paren{color:var(--accent2);font-family:var(--sans);font-size:.95rem;font-weight:400}
.tdesc{color:var(--dim);font-size:.9rem;margin-top:4px;max-width:840px}
.counts{display:flex;gap:8px;flex-wrap:wrap;margin-top:10px}
.pill{font-size:.76rem;border-radius:999px;padding:3px 11px;border:1px solid var(--line);background:var(--bg2);
  color:var(--dim);font-family:var(--mono)}
.pill.rows{border-color:rgba(52,211,153,.45);background:rgba(52,211,153,.12);color:#8ff0cd}
.pill.cols{border-color:rgba(91,140,255,.45);background:rgba(91,140,255,.12);color:#c3d3ff}
.pill.eng{border-color:rgba(251,191,36,.4);background:rgba(251,191,36,.1);color:#ffe1a1}
.pill.rel{border-color:rgba(244,114,182,.45);background:rgba(244,114,182,.12);color:#ffc2e2}

.tbody{max-height:0;overflow:hidden;transition:max-height .5s cubic-bezier(.2,.8,.2,1)}
.tablecard.open .tbody{max-height:8000px}
.tbody-inner{padding:4px 20px 22px;border-top:1px solid var(--line)}
.sect{margin-top:18px}
.sect h4{margin:0 0 10px;font-size:.78rem;text-transform:uppercase;letter-spacing:.1em;color:var(--dim);
  display:flex;align-items:center;gap:8px}
.sect h4::after{content:"";flex:1;height:1px;background:var(--line)}

.col{border:1px solid var(--line);border-radius:12px;padding:12px 14px;margin-bottom:9px;background:var(--bg2);
  transition:transform .2s,border-color .2s,background .2s,opacity .25s}
.col:hover{transform:translateX(4px);border-color:rgba(91,140,255,.6);background:var(--card2)}
.col-top{display:flex;flex-wrap:wrap;align-items:center;gap:9px;margin-bottom:6px}
.cname{font-family:var(--mono);font-size:1rem;color:#fff;font-weight:600}
.ctype{font-family:var(--mono);font-size:.78rem;color:var(--accent2);background:rgba(34,211,238,.1);
  border:1px solid rgba(34,211,238,.28);border-radius:6px;padding:1px 8px}
.badge{font-size:.74rem;border-radius:6px;padding:1px 8px;border:1px solid var(--line);background:var(--card);color:var(--dim)}
.badge.pk{border-color:rgba(251,191,36,.55);background:rgba(251,191,36,.14);color:#ffe1a1;font-weight:600}
.badge.req{border-color:rgba(244,114,182,.5);background:rgba(244,114,182,.12);color:#ffc2e2}
.badge.fk{border-color:rgba(91,140,255,.6);background:rgba(91,140,255,.15);color:#c9d8ff;font-family:var(--mono)}
.badge.ai{border-color:rgba(52,211,153,.5);background:rgba(52,211,153,.12);color:#9df3d6}
.badge.uni{border-color:rgba(34,211,238,.5);background:rgba(34,211,238,.1);color:#a9ecff}
.meaning{font-size:.94rem;color:#eef2ff}
.meaning b{color:#fff}
.detail{font-size:.86rem;color:var(--dim);margin-top:3px}
.ex{margin-top:7px;font-size:.8rem;color:#7d89bb}
.ex code{font-family:var(--mono);background:var(--bg);border:1px solid var(--line);border-radius:6px;
  padding:2px 7px;color:#bfe9ff}

.rel{background:var(--bg2);border:1px solid var(--line);border-left:3px solid var(--accent);border-radius:10px;
  padding:12px 14px;margin-bottom:10px;transition:transform .2s,border-color .2s}
.rel:hover{transform:translateX(4px);border-left-color:var(--accent2)}
.rel code{font-family:var(--mono);color:#ffe1a1;background:var(--bg);border-radius:5px;padding:1px 6px;border:1px solid var(--line)}
.rel .arrow{color:var(--accent2);font-weight:700;padding:0 6px}
.relexp{color:var(--dim);font-size:.88rem;margin-top:5px}
.relexp b{color:#dfe6ff}
.relexp code{color:#bfe9ff}

/* ---------- Diagrama neon (grafo SVG) ---------- */
.diagramwrap{position:relative;margin-top:6px;border:1px solid #1d2a52;border-radius:16px;overflow:hidden;
  background:
    radial-gradient(900px 420px at 20% 0,rgba(91,140,255,.10),transparent 65%),
    radial-gradient(700px 380px at 85% 100%,rgba(34,211,238,.10),transparent 65%),
    linear-gradient(#05070f,#080d1c);
  box-shadow:inset 0 0 60px -20px rgba(91,140,255,.35)}
.diagramwrap::before{content:"";position:absolute;inset:0;pointer-events:none;opacity:.5;
  background-image:linear-gradient(rgba(91,140,255,.06) 1px,transparent 1px),
                   linear-gradient(90deg,rgba(91,140,255,.06) 1px,transparent 1px);
  background-size:38px 38px}
#diagram{display:block;width:100%;height:auto;position:relative;z-index:1}
.neon-node{cursor:pointer}
.neon-node rect{fill:rgba(9,14,30,.92);stroke-width:1.6;
  transition:filter .25s,stroke-width .25s}
.neon-node text{font-family:var(--mono);fill:#eaf0ff;pointer-events:none}
.neon-node .nn{font-size:13px;font-weight:600}
.neon-node .nd{font-size:10px;fill:#9aa6d4}
.neon-node .nr{font-size:10px;font-weight:600}
.neon-node:hover rect{stroke-width:2.6}
.neon-node.dim{opacity:.22;filter:grayscale(.7)}
.neon-edge{fill:none;stroke-width:2;transition:stroke-width .25s,opacity .25s}
.neon-edge.dim{opacity:.12}
.neon-edge.hot{stroke-width:3.4}
.edge-pulse{fill:#fff;filter:drop-shadow(0 0 6px #fff)}
.dgl{stroke-dasharray:5 5;fill:none;stroke-width:1.4;opacity:.6}
.dgt{font-family:var(--mono);font-size:10px;font-weight:700}
.diagram-tools{display:flex;flex-wrap:wrap;gap:8px;align-items:center;margin:10px 0 0;font-size:.82rem;color:var(--dim)}
.diagram-tools .sw{display:inline-flex;align-items:center;gap:6px;background:var(--card);
  border:1px solid var(--line);border-radius:999px;padding:4px 11px}
.diagram-tools .dot{width:9px;height:9px;border-radius:50%;box-shadow:0 0 8px currentColor}
.node{background:var(--bg2);border:1px solid var(--line);border-radius:12px;padding:14px;cursor:pointer;
  transition:transform .22s,border-color .22s,box-shadow .22s}
.node:hover{transform:translateY(-4px);border-color:var(--accent);box-shadow:0 14px 34px -18px rgba(91,140,255,.9)}
.node .nn{font-family:var(--mono);color:#fff;font-weight:600;font-size:.95rem;word-break:break-all}
.node .nd{color:var(--dim);font-size:.8rem;margin-top:4px}
.node .nr{font-family:var(--mono);font-size:.74rem;color:var(--ok);margin-top:8px}
.node.hub{border-color:rgba(34,211,238,.6);background:linear-gradient(160deg,rgba(34,211,238,.12),var(--bg2))}

.tipos{display:grid;grid-template-columns:repeat(auto-fit,minmax(250px,1fr));gap:10px}
.tipo{background:var(--bg2);border:1px solid var(--line);border-radius:10px;padding:10px 13px;display:flex;gap:11px;
  transition:transform .2s,border-color .2s}
.tipo:hover{transform:translateY(-2px);border-color:rgba(91,140,255,.5)}
.tipo .em{font-size:1.25rem;line-height:1}
.tipo .tt{font-family:var(--mono);color:#fff;font-size:.88rem}
.tipo .te{color:var(--dim);font-size:.8rem;margin-top:2px}

footer{margin-top:34px;padding-top:18px;border-top:1px solid var(--line);color:var(--dim);font-size:.83rem}
.back{position:fixed;right:22px;bottom:22px;background:var(--accent);color:#06122e;border:0;border-radius:12px;
  padding:11px 16px;font-weight:700;cursor:pointer;opacity:0;pointer-events:none;transition:opacity .3s,transform .3s;
  box-shadow:0 14px 34px -14px rgba(91,140,255,.95);font-family:var(--sans)}
.back.show{opacity:1;pointer-events:auto}
.back:hover{transform:translateY(-3px)}
.empty{text-align:center;color:var(--dim);padding:40px 0;display:none}
.empty.show{display:block}

@keyframes fadeUp{from{opacity:0;transform:translateY(14px)}to{opacity:1;transform:none}}
@media (prefers-reduced-motion:reduce){*{animation:none!important;transition:none!important}}
@media print{
  body{background:#fff;color:#000}
  .tools,.back{display:none}
  .tbody{max-height:none!important}
  .tablecard{break-inside:avoid;border-color:#999}
  .diagramwrap{background:#fff;border-color:#999;box-shadow:none}
  .diagramwrap::before{display:none}
  .neon-node rect{fill:#fff;stroke:#333!important;filter:none!important}
  .neon-node text{fill:#000!important}
  .neon-node .nd{fill:#333!important}
  .neon-edge{stroke:#333!important;opacity:1!important;filter:none!important}
  .edge-pulse,.dgt{display:none}
  .kpi,.chip,.col,.rel,.node,.tipo,.tag,.pill{background:#fafafa;border-color:#bbb;color:#000}
  .cname,.tname,.kpi .n,.tipo .tt,.node .nn{color:#000}
  .ctype{color:#055;border-color:#7aa}
  .meaning b,.relexp b{color:#000}
  .wrap{max-width:none}
  header.hero,header.hero::after{background:#fff}
  h1,.sub{color:#000}
}
@media (max-width:620px){h1{font-size:1.5rem}.wrap{padding:18px 14px 80px}.thead{gap:10px;padding:14px}}
</style>
</head>
<body>
<div class="wrap">
  <header class="hero">
    <h1>Diccionario de Datos Extendido</h1>
    <div class="sub">Explicacion de cada tabla y columna de la base <b>db_test</b> en lenguaje sencillo,
      conservando los nombres y tipos tecnicos exactos. Pensado para personal de negocio, administracion y operaciones.</div>
    <div class="meta" id="meta"></div>
  </header>

  <div class="kpis" id="kpis"></div>

  <div class="tools">
    <div class="searchbox">
      <span>&#128269;</span>
      <input id="q" type="search" autocomplete="off"
             placeholder="Buscar tabla o columna... (ej. precio, usuario, stock, tb_logs, dinero)">
      <span class="pill" id="hits"></span>
    </div>
    <div class="legend">
      <span>Como leer:</span>
      <span class="tag">&#128221; Texto</span><span class="tag">&#128290; Numero</span>
      <span class="tag">&#128176; Dinero</span><span class="tag">&#128197; Fecha</span>
      <span class="tag">&#9989; Si/No</span><span class="tag">&#127991;&#65039; Lista</span>
      <span class="tag" style="border-color:rgba(251,191,36,.55)">&#128273; Llave primaria</span>
      <span class="tag" style="border-color:rgba(244,114,182,.5)">Obligatorio</span>
      <span class="tag">Opcional</span>
      <span class="tag" style="border-color:rgba(91,140,255,.6)">&#128279; Llave foranea</span>
      <span class="btns">
        <button class="btn" id="expand">Desplegar todo</button>
        <button class="btn" id="collapse">Colapsar todo</button>
      </span>
    </div>
  </div>

  <div id="tablas"></div>
  <div class="empty" id="empty">No se encontro nada con esa busqueda.</div>

  <div class="sect" style="margin-top:34px">
    <h4>Mapa de tablas entrelazadas <span style="font-size:.7em;color:var(--accent2)">&#9889; modo neon</span></h4>
    <div class="sub" style="margin-bottom:12px">Cada cuadro es una tabla y cada linea luminosa es una relacion real
      entre ellas. Pasa el mouse sobre una tabla para resaltar con quien se conecta; haz clic para viajar a su ficha completa.</div>
    <div class="diagramwrap"><svg id="diagram" viewBox="0 0 1000 620" preserveAspectRatio="xMidYMid meet"
      role="img" aria-label="Diagrama de relaciones entre las tablas de db_test"></svg></div>
    <div class="diagram-tools" id="dlegend"></div>
  </div>

  <div class="sect" style="margin-top:30px">
    <h4>Relaciones explicadas en lenguaje sencillo</h4>
    <div id="rels"></div>
  </div>

  <div class="sect" style="margin-top:30px">
    <h4>Vistas (consultas guardadas)</h4>
    <div class="sub" style="margin-bottom:12px">Una vista no guarda datos: es una consulta con nombre que se ejecuta
      al momento. Aqui se explica que devuelve cada una.</div>
    <div id="vistas"></div>
  </div>

  <div class="sect" style="margin-top:30px">
    <h4>Tipos de dato usados en esta base</h4>
    <div class="tipos" id="tipos"></div>
  </div>

  <footer>
    Generado el <span id="fgen"></span> a partir de la metadata real de <span id="fsrv"></span>
    (<code>information_schema</code> y conteos <code>COUNT(*)</code> sobre cada tabla).
    No son estimaciones escritas a mano.
  </footer>
</div>
<button class="back" id="back">&#8593; Volver arriba</button>

<script>
const D = __DATA__;
const esc = s => String(s==null?'':s).replace(/[&<>"']/g,c=>({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c]));
const nf  = n => Number(n).toLocaleString('es-MX');

/* ---------- Encabezado y KPIs ---------- */
(function(){
  const e = D.estad;
  document.getElementById('meta').innerHTML = [
    ['Base de datos', D.base, 1],
    ['Alumno', D.alumno, 0],
    ['Matricula', D.matricula, 1],
    ['Servidor', D.srv, 0],
    ['Juego de caracteres', D.charset, 0],
  ].map(([k,v,hl])=>`<span class="chip ${hl?'hl':''}">${esc(k)}: <b>${esc(v)}</b></span>`).join('');

  const kpis = [
    ['b', e.n_tablas, 'Tablas'],
    ['g', nf(e.n_registros), 'Registros totales'],
    ['', e.n_columnas, 'Columnas documentadas'],
    ['y', e.n_relaciones, 'Relaciones'],
    ['p', e.n_vistas, 'Vistas'],
    ['b', e.n_pk, 'Llaves primarias'],
    ['', e.n_fk, 'Llaves foraneas'],
    ['g', e.n_obligatorios, 'Campos obligatorios'],
    ['y', e.n_opcionales, 'Campos opcionales'],
    ['p', e.tipos_usados, 'Tipos de dato distintos'],
  ];
  document.getElementById('kpis').innerHTML = kpis.map(([c,n,l],i)=>
    `<div class="kpi ${c}" style="animation-delay:${i*45}ms"><div class="n">${n}</div><div class="l">${l}</div></div>`).join('');
  document.getElementById('fgen').textContent = D.generado;
  document.getElementById('fsrv').textContent = D.srv;
})();

/* ---------- Bloques reutilizables ---------- */
function bloqueColumnas(cols){
  return `<div class="sect"><h4>Columnas</h4>` + cols.map(c=>{
    const pk  = c.pk  ? '<span class="badge pk">&#128273; Llave primaria</span>' : '';
    const uni = (!c.pk && c.unico) ? '<span class="badge uni">&#10024; Valor unico</span>' : '';
    const req = c.obligatorio ? '<span class="badge req">Obligatorio</span>' : '<span class="badge">Opcional</span>';
    const fk  = c.fk_tabla ? `<span class="badge fk">&#128279; ${esc(c.fk_tabla)}.${esc(c.fk_campo)}</span>` : '';
    const ai  = c.auto ? '<span class="badge ai">Se genera solo</span>' : '';
    const ex  = c.default && c.default !== '(vacio)'
              ? `<div class="ex">Valor por defecto: <code>${esc(c.default)}</code></div>` : '';
    return `<div class="col" data-buscar="${esc(c.buscar)}">
      <div class="col-top">
        <span class="cname">${esc(c.nombre)}</span>
        <span class="ctype">${esc(c.tipo)}</span>
        <span class="badge">${c.emoji} ${esc(c.etiqueta)}</span>
        ${pk}${uni}${req}${fk}${ai}
      </div>
      <div class="meaning"><b>${esc(c.significado)}</b></div>
      <div class="detail">${esc(c.detalle)}</div>
      ${ex}
    </div>`;
  }).join('') + `</div>`;
}

function bloqueIndices(t){
  if(!t.indices.length) return '';
  return `<div class="sect"><h4>Indices y llaves de la tabla</h4>` + t.indices.map(ix=>
    `<div class="rel" style="border-left-color:${ix.unico?'var(--warn)':'var(--accent)'}">
      <code>${esc(ix.nombre)}</code> <span class="arrow">&rarr;</span>
      <span style="font-family:var(--mono);color:#dfe6ff">${ix.columnas.map(esc).join(', ')}</span>
      <span class="badge" style="margin-left:6px">${ix.unico?'Unico (no admite repetidos)':'Indice normal'}</span>
      <div class="relexp">Tipo: <code>${esc(ix.tipo)}</code>. ${
        ix.unico ? 'Impide que dos filas repitan esta combinacion de valores.'
                 : 'Acelera las busquedas por estas columnas.'}</div>
    </div>`).join('') + `</div>`;
}

function bloqueRelaciones(t){
  if(!t.fks.length) return '';
  return `<div class="sect"><h4>Conexiones de esta tabla</h4>` + t.fks.map(r=>
    `<div class="rel">
      <code>${esc(r.desde_tabla)}.${esc(r.desde_campo)}</code>
      <span class="arrow">&rarr;</span>
      <code>${esc(r.hacia_tabla)}.${esc(r.hacia_campo)}</code>
      <div class="relexp">${r.texto}<br>
        <span style="font-size:.8rem">Restriccion en la base: <code>${esc(r.constraint)}</code></span></div>
    </div>`).join('') + `</div>`;
}

/* ---------- Tarjetas de tabla ---------- */
(function(){
  const host = document.getElementById('tablas');
  D.tablas.forEach((t,i)=>{
    const card = document.createElement('div');
    card.className = 'tablecard';
    card.dataset.tabla = t.nombre;
    card.style.animationDelay = (i*60)+'ms';
    card.innerHTML = `
      <div class="thead">
        <div class="caret">&#9654;</div>
        <div class="tmain">
          <div class="tname">${esc(t.nombre)} <span class="paren">(${esc(t.titulo)})</span></div>
          <div class="tdesc">${esc(t.resumen)}</div>
          <div class="counts">
            <span class="pill rows">&#128202; ${nf(t.filas)} registros actuales</span>
            <span class="pill cols">&#128203; ${t.columnas.length} columnas</span>
            <span class="pill eng">&#9881;&#65039; ${esc(t.motor)}</span>
            <span class="pill">&#128209; ${t.indices.length} indices</span>
            ${t.fks.length?`<span class="pill rel">&#128279; ${t.fks.length} relaciones</span>`:''}
          </div>
        </div>
      </div>
      <div class="tbody"><div class="tbody-inner">
        ${bloqueColumnas(t.columnas)}${bloqueIndices(t)}${bloqueRelaciones(t)}
      </div></div>`;
    card.querySelector('.thead').addEventListener('click',()=>card.classList.toggle('open'));
    host.appendChild(card);
  });
})();

/* ---------- Vistas ---------- */
(function(){
  const host = document.getElementById('vistas');
  D.vistas.forEach((v,i)=>{
    const card = document.createElement('div');
    card.className = 'tablecard';
    card.dataset.tabla = v.nombre;
    card.style.animationDelay = (i*60)+'ms';
    card.innerHTML = `
      <div class="thead">
        <div class="caret">&#9654;</div>
        <div class="tmain">
          <div class="tname">${esc(v.nombre)} <span class="paren">(${esc(v.titulo)})</span></div>
          <div class="tdesc">${esc(v.resumen)}</div>
          <div class="counts">
            <span class="pill">&#128065; Vista (no almacena datos)</span>
            <span class="pill cols">${v.columnas.length} columnas devueltas</span>
          </div>
        </div>
      </div>
      <div class="tbody"><div class="tbody-inner">
        <div class="sect"><h4>Que devuelve</h4>${v.columnas.map(c=>
          `<div class="col" data-buscar="${esc((c.nombre+' '+c.tipo+' '+c.significado).toLowerCase())}">
            <div class="col-top"><span class="cname">${esc(c.nombre)}</span>
              <span class="ctype">${esc(c.tipo)}</span></div>
            <div class="meaning"><b>${esc(c.significado||'(columna calculada)')}</b></div>
            <div class="detail">${esc(c.detalle||'Se calcula al ejecutar la vista.')}</div></div>`).join('')}
        </div>
      </div></div>`;
    card.querySelector('.thead').addEventListener('click',()=>card.classList.toggle('open'));
    host.appendChild(card);
  });
})();

/* ---------- Diagrama neon (grafo SVG con pulsos animados) ---------- */
(function(){
  const svg = document.getElementById('diagram');
  const NS  = 'http://www.w3.org/2000/svg';
  const W = 1000, H = 620;
  const tablas = D.tablas;
  const rels   = D.relaciones;

  /* Paleta neon: un color por familia de tabla */
  const COLORES = {
    tb_users:'#22d3ee', tb_carts:'#22d3ee',
    tb_products:'#5b8cff', tbd_products_categories:'#5b8cff',
    tbd_products_users_providers:'#5b8cff', tbd_users_wishlist_products:'#5b8cff',
    tbc_categories:'#a78bfa', tb_categorias:'#a78bfa',
    tb_logs:'#fbbf24'
  };
  const color = n => COLORES[n] || '#7dd3fc';

  /* Posiciones base: capas de izquierda (personas) a derecha (auditoria) */
  const POS = {
    tb_users:                    {x:150, y:150},
    tb_carts:                    {x:150, y:430},
    tbd_users_wishlist_products: {x:150, y:300},
    tbd_products_users_providers:{x:395, y:130},
    tbd_products_categories:     {x:395, y:330},
    tb_products:                 {x:620, y:230},
    tb_categorias:               {x:865, y:150},
    tbc_categories:              {x:865, y:360},
    tb_logs:                     {x:520, y:530}
  };
  const NW = 176, NH = 66;                 /* tamano de cada nodo */
  const pos = n => {
    const p = POS[n] || {x:500, y:300};
    return {x:p.x - NW/2, y:p.y - NH/2, cx:p.x, cy:p.y};
  };

  const defs = document.createElementNS(NS,'defs');
  defs.innerHTML =
    '<filter id="glow" x="-60%" y="-60%" width="220%" height="220%">' +
      '<feGaussianBlur stdDeviation="4" result="b"/>' +
      '<feMerge><feMergeNode in="b"/><feMergeNode in="SourceGraphic"/></feMerge></filter>' +
    '<filter id="softglow" x="-80%" y="-80%" width="260%" height="260%">' +
      '<feGaussianBlur stdDeviation="7"/></filter>';
  svg.appendChild(defs);

  const gEdges = document.createElementNS(NS,'g'); svg.appendChild(gEdges);
  const gNodes = document.createElementNS(NS,'g'); svg.appendChild(gNodes);

  /* --- Aristas con glow + pulso viajero --- */
  const edgeEls = [];
  rels.forEach((r,i)=>{
    const a = pos(r.desde_tabla), b = pos(r.hacia_tabla);
    const col = color(r.desde_tabla);
    /* recorta la linea para que no entre debajo de los cuadros */
    const dx=b.cx-a.cx, dy=b.cy-a.cy, len=Math.hypot(dx,dy)||1;
    const ux=dx/len, uy=dy/len;
    const x1=a.cx+ux*(NW/2-8), y1=a.cy+uy*(NH/2+6);
    const x2=b.cx-ux*(NW/2+6), y2=b.cy-uy*(NH/2+6);
    const curv = (i%2? 1:-1) * (0.08*len);
    const mx=(x1+x2)/2 - uy*curv, my=(y1+y2)/2 + ux*curv;
    const path = document.createElementNS(NS,'path');
    path.setAttribute('d', `M${x1},${y1} Q${mx},${my} ${x2},${y2}`);
    path.setAttribute('class','neon-edge');
    path.setAttribute('stroke', col);
    path.setAttribute('filter','url(#glow)');
    gEdges.appendChild(path);

    const pulse = document.createElementNS(NS,'circle');
    pulse.setAttribute('r','3.4'); pulse.setAttribute('fill', col);
    pulse.setAttribute('class','edge-pulse');
    gEdges.appendChild(pulse);

    /* duracion distinta por arista para que no vayan sincronizadas */
    const dur = 2600 + (i%5)*520;
    pulse.innerHTML = '<animateMotion dur="'+dur+'ms" repeatCount="indefinite" ' +
      'path="M'+x1+','+y1+' Q'+mx+','+my+' '+x2+','+y2+'" rotate="auto"/>' +
      '<animate attributeName="opacity" values="0;1;1;0" dur="'+dur+'ms" repeatCount="indefinite"/>';

    edgeEls.push({path, pulse, r});
  });

  /* --- Nodos --- */
  const nodeEls = {};
  tablas.forEach(t=>{
    const p = pos(t.nombre);
    const col = color(t.nombre);
    const g = document.createElementNS(NS,'g');
    g.setAttribute('class','neon-node');
    g.setAttribute('transform', `translate(${p.x},${p.y})`);
    g.setAttribute('tabindex','0');
    g.dataset.tabla = t.nombre;

    const halo = document.createElementNS(NS,'rect');
    halo.setAttribute('x',-4); halo.setAttribute('y',-4);
    halo.setAttribute('width',NW+8); halo.setAttribute('height',NH+8);
    halo.setAttribute('rx',14); halo.setAttribute('fill',col);
    halo.setAttribute('opacity','0.14'); halo.setAttribute('filter','url(#softglow)');
    g.appendChild(halo);

    const rect = document.createElementNS(NS,'rect');
    rect.setAttribute('width',NW); rect.setAttribute('height',NH);
    rect.setAttribute('rx',11); rect.setAttribute('stroke',col);
    g.appendChild(rect);

    const n1 = document.createElementNS(NS,'text');
    n1.setAttribute('class','nn'); n1.setAttribute('x',14); n1.setAttribute('y',25);
    n1.textContent = t.nombre;
    const n2 = document.createElementNS(NS,'text');
    n2.setAttribute('class','nd'); n2.setAttribute('x',14); n2.setAttribute('y',42);
    n2.textContent = (t.titulo||'').slice(0,26);
    const n3 = document.createElementNS(NS,'text');
    n3.setAttribute('class','nr'); n3.setAttribute('x',14); n3.setAttribute('y',58);
    n3.setAttribute('fill',col);
    n3.textContent = nf(t.filas) + ' registros';
    g.appendChild(n1); g.appendChild(n2); g.appendChild(n3);

    /* enfocar: resalta sus conexiones */
    g.addEventListener('mouseenter', ()=>resaltar(t.nombre));
    g.addEventListener('mouseleave', ()=>resaltar(null));
    g.addEventListener('focus',      ()=>resaltar(t.nombre));
    g.addEventListener('blur',       ()=>resaltar(null));
    const ir = ()=>{
      const card = document.querySelector('#tablas [data-tabla="'+t.nombre+'"]');
      if(!card) return;
      document.querySelectorAll('.tablecard.open').forEach(c=>{if(c!==card)c.classList.remove('open')});
      card.classList.add('open');
      setTimeout(()=>card.scrollIntoView({behavior:'smooth',block:'center'}),60);
    };
    g.addEventListener('click', ir);
    g.addEventListener('keydown', e=>{ if(e.key==='Enter'||e.key===' '){e.preventDefault();ir();} });

    gNodes.appendChild(g);
    nodeEls[t.nombre] = g;
  });

  /* Guias punteadas para tablas sin llave foranea (catalogo suelto) */
  [['tb_categorias','tb_products'],['tb_logs','tb_products']].forEach(([a,b])=>{
    const pa=pos(a), pb=pos(b);
    const ln = document.createElementNS(NS,'line');
    ln.setAttribute('x1',pa.cx); ln.setAttribute('y1',pa.cy);
    ln.setAttribute('x2',pb.cx); ln.setAttribute('y2',pb.cy);
    ln.setAttribute('class','dgl'); ln.setAttribute('stroke','#4b5b8f');
    gEdges.insertBefore(ln, gEdges.firstChild);
  });

  function resaltar(nombre){
    Object.entries(nodeEls).forEach(([n,el])=>{
      el.classList.toggle('dim', nombre!==null && n!==nombre && !conecta(nombre,n));
    });
    edgeEls.forEach(e=>{
      const toca = nombre===null || e.r.desde_tabla===nombre || e.r.hacia_tabla===nombre;
      e.path.classList.toggle('dim', !toca);
      e.path.classList.toggle('hot', nombre!==null && toca);
      e.pulse.style.display = toca ? '' : 'none';
    });
  }
  function conecta(a,b){
    return rels.some(r=>(r.desde_tabla===a&&r.hacia_tabla===b)||(r.desde_tabla===b&&r.hacia_tabla===a));
  }

  /* Leyenda de colores */
  const fam = [
    ['#22d3ee','Personas y sus carritos'],
    ['#5b8cff','Productos y sus relaciones'],
    ['#a78bfa','Categorias'],
    ['#fbbf24','Bitacora (auditoria)']
  ];
  document.getElementById('dlegend').innerHTML = fam.map(([c,l])=>
    `<span class="sw"><span class="dot" style="background:${c};color:${c}"></span>${esc(l)}</span>`).join('');
})();

/* ---------- Relaciones ---------- */
(function(){
  const host = document.getElementById('rels');
  host.innerHTML = D.relaciones.length ? D.relaciones.map(r=>`<div class="rel">
      <code>${esc(r.desde_tabla)}.${esc(r.desde_campo)}</code>
      <span class="arrow">&rarr;</span>
      <code>${esc(r.hacia_tabla)}.${esc(r.hacia_campo)}</code>
      <div class="relexp">${r.texto}<br>
        <span style="font-size:.8rem">Restriccion en la base: <code>${esc(r.constraint)}</code></span></div>
    </div>`).join('') : '<div class="empty show">Sin llaves foraneas declaradas.</div>';
})();

/* ---------- Tipos ---------- */
(function(){
  const host = document.getElementById('tipos');
  host.innerHTML = D.tipos.map(t=>`<div class="tipo">
    <div class="em">${t.emoji}</div>
    <div><div class="tt">${esc(t.tipo)}</div>
      <div class="te">${esc(t.etiqueta)} &middot; ${esc(t.explicacion)}</div></div>
  </div>`).join('');
})();

/* ---------- Buscador ---------- */
(function(){
  const q = document.getElementById('q'), hits = document.getElementById('hits'), empty = document.getElementById('empty');
  const cards = ()=>document.querySelectorAll('#tablas .tablecard, #vistas .tablecard');
  function run(){
    const s = q.value.trim().toLowerCase();
    const todas = cards();
    if(!s){
      todas.forEach(c=>{c.style.display='';c.classList.remove('open');
        c.querySelectorAll('.col').forEach(x=>x.style.display='')});
      hits.textContent=''; empty.classList.remove('show'); return;
    }
    let n = 0;
    todas.forEach(c=>{
      const name = (c.dataset.tabla||'').toLowerCase();
      const head = c.querySelector('.thead').textContent.toLowerCase();
      const enCabecera = name.includes(s) || head.includes(s);
      let visibles = 0;
      c.querySelectorAll('.col').forEach(col=>{
        const m = (col.dataset.buscar||'').includes(s);
        col.style.display = m ? '' : 'none';
        if(m) visibles++;
      });
      const show = enCabecera || visibles > 0;
      c.style.display = show ? '' : 'none';
      if(show){ c.classList.add('open'); n++; }
      if(enCabecera) c.querySelectorAll('.col').forEach(x=>x.style.display='');
    });
    hits.textContent = n + ' coincidencia' + (n===1?'':'s');
    empty.classList.toggle('show', n===0);
  }
  q.addEventListener('input', run);
  document.addEventListener('keydown', e=>{
    if(e.key==='/' && document.activeElement!==q){ e.preventDefault(); q.focus(); }
    if(e.key==='Escape'){ q.value=''; run(); q.blur(); }
  });
})();

/* ---------- Desplegar / colapsar ---------- */
document.getElementById('expand').addEventListener('click',()=>
  document.querySelectorAll('.tablecard').forEach(c=>c.classList.add('open')));
document.getElementById('collapse').addEventListener('click',()=>
  document.querySelectorAll('.tablecard').forEach(c=>c.classList.remove('open')));

/* ---------- Volver arriba ---------- */
(function(){
  const b = document.getElementById('back');
  addEventListener('scroll',()=>b.classList.toggle('show',scrollY>500),{passive:true});
  b.addEventListener('click',()=>scrollTo({top:0,behavior:'smooth'}));
})();
</script>
</body>
</html>
'''

out = HTML.replace('__DATA__', PAYLOAD)
dest = os.path.join(HERE, 'diccionario_datos_db_test_240107.html')
with io.open(dest, 'w', encoding='utf-8') as f:
    f.write(out)
print('OK ->', dest)
print('tamano: %.1f KB' % (os.path.getsize(dest)/1024.0))
print('tablas en el visor:', len(DATA['tablas']))
print('payload: %.1f KB' % (len(PAYLOAD)/1024.0))
