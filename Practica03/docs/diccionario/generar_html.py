# -*- coding: utf-8 -*-
"""Empaqueta diccionario.json dentro de un HTML interactivo autocontenido."""
import io, os, json

DD = os.path.dirname(os.path.abspath(__file__))
with io.open(os.path.join(DD, 'diccionario.json'), encoding='utf-8') as f:
    data = f.read()

HTML = r'''<!DOCTYPE html>
<html lang="es">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Diccionario de Datos - db_test - 240107</title>
<style>
:root{
  --bg:#0b1020; --bg2:#111834; --card:#151d3b; --card2:#1b2549;
  --line:#26305c; --txt:#e8ecff; --dim:#9aa6d4; --accent:#5b8cff;
  --accent2:#22d3ee; --ok:#34d399; --warn:#fbbf24; --pk:#f472b6;
  --mono:"Cascadia Mono","Consolas","SF Mono",monospace;
  --sans:"Segoe UI",system-ui,-apple-system,sans-serif;
}
*{box-sizing:border-box}
html,body{margin:0;padding:0}
body{background:radial-gradient(1200px 600px at 15% -10%,#1b2a5c 0%,transparent 60%),var(--bg);
  color:var(--txt);font-family:var(--sans);line-height:1.55;min-height:100vh}
a{color:var(--accent2)}
.wrap{max-width:1180px;margin:0 auto;padding:28px 20px 90px}

/* ---------- Encabezado ---------- */
header.hero{background:linear-gradient(135deg,#1b2550,#0f1730 70%);border:1px solid var(--line);
  border-radius:18px;padding:30px 32px;position:relative;overflow:hidden;
  animation:fadeUp .7s cubic-bezier(.2,.8,.2,1) both}
header.hero::after{content:"";position:absolute;inset:0;
  background:radial-gradient(600px 200px at 90% 0%,rgba(34,211,238,.18),transparent 70%);pointer-events:none}
h1{margin:0 0 6px;font-size:1.95rem;letter-spacing:-.02em}
.sub{color:var(--dim);font-size:.98rem;max-width:760px}
.meta{display:flex;flex-wrap:wrap;gap:10px;margin-top:18px}
.chip{background:var(--card2);border:1px solid var(--line);border-radius:999px;
  padding:6px 14px;font-size:.82rem;color:var(--dim)}
.chip b{color:var(--txt);font-weight:600}
.chip.hl{border-color:rgba(91,140,255,.55);background:rgba(91,140,255,.14);color:#cfdcff}

/* ---------- KPIs ---------- */
.kpis{display:grid;grid-template-columns:repeat(auto-fit,minmax(158px,1fr));gap:14px;margin:22px 0 26px}
.kpi{background:var(--card);border:1px solid var(--line);border-radius:14px;padding:16px 18px;
  animation:fadeUp .6s cubic-bezier(.2,.8,.2,1) both;transition:transform .22s,border-color .22s,box-shadow .22s}
.kpi:hover{transform:translateY(-3px);border-color:rgba(91,140,255,.6);box-shadow:0 12px 30px -14px rgba(91,140,255,.7)}
.kpi .n{font-size:1.65rem;font-weight:700;font-family:var(--mono);letter-spacing:-.02em}
.kpi .l{color:var(--dim);font-size:.8rem;text-transform:uppercase;letter-spacing:.07em;margin-top:2px}
.kpi.b .n{color:var(--accent2)} .kpi.g .n{color:var(--ok)} .kpi.y .n{color:var(--warn)} .kpi.p .n{color:var(--pk)}

/* ---------- Buscador ---------- */
.tools{position:sticky;top:0;z-index:30;background:rgba(11,16,32,.86);backdrop-filter:blur(12px);
  border-bottom:1px solid var(--line);margin:0 -20px 20px;padding:14px 20px}
.searchbox{display:flex;align-items:center;gap:10px;background:var(--card);border:1px solid var(--line);
  border-radius:12px;padding:10px 14px;transition:border-color .2s,box-shadow .2s}
.searchbox:focus-within{border-color:var(--accent);box-shadow:0 0 0 4px rgba(91,140,255,.16)}
.searchbox input{flex:1;background:none;border:0;outline:0;color:var(--txt);font-size:1rem;font-family:var(--sans)}
.searchbox input::placeholder{color:#6b78ad}
.legend{display:flex;flex-wrap:wrap;gap:8px;margin-top:12px;font-size:.82rem;color:var(--dim);align-items:center}
.tag{background:var(--card);border:1px solid var(--line);border-radius:8px;padding:3px 9px;white-space:nowrap}

/* ---------- Tarjetas de tabla ---------- */
.tablecard{background:var(--card);border:1px solid var(--line);border-radius:16px;margin-bottom:16px;
  overflow:hidden;animation:fadeUp .55s cubic-bezier(.2,.8,.2,1) both;transition:border-color .25s,box-shadow .25s}
.tablecard:hover{border-color:rgba(91,140,255,.4)}
.tablecard.open{border-color:rgba(91,140,255,.65);box-shadow:0 20px 50px -30px rgba(91,140,255,.9)}
.thead{display:flex;align-items:flex-start;gap:16px;padding:18px 20px;cursor:pointer;user-select:none;
  transition:background .2s}
.thead:hover{background:var(--card2)}
.thead .caret{color:var(--dim);font-size:.85rem;margin-top:6px;transition:transform .3s cubic-bezier(.2,.8,.2,1);flex:0 0 auto}
.tablecard.open .caret{transform:rotate(90deg);color:var(--accent)}
.tmain{flex:1;min-width:0}
.tname{font-family:var(--mono);font-size:1.12rem;color:#fff;font-weight:600;word-break:break-all}
.tname .paren{color:var(--accent2);font-family:var(--sans);font-size:.95rem;font-weight:400}
.tdesc{color:var(--dim);font-size:.9rem;margin-top:4px;max-width:820px}
.counts{display:flex;gap:8px;flex-wrap:wrap;margin-top:10px}
.pill{font-size:.76rem;border-radius:999px;padding:3px 11px;border:1px solid var(--line);
  background:var(--bg2);color:var(--dim);font-family:var(--mono)}
.pill.rows{border-color:rgba(52,211,153,.45);background:rgba(52,211,153,.12);color:#8ff0cd}
.pill.cols{border-color:rgba(91,140,255,.45);background:rgba(91,140,255,.12);color:#c3d3ff}
.pill.eng{border-color:rgba(251,191,36,.4);background:rgba(251,191,36,.1);color:#ffe1a1}

/* ---------- Cuerpo ---------- */
.tbody{max-height:0;overflow:hidden;transition:max-height .48s cubic-bezier(.2,.8,.2,1)}
.tablecard.open .tbody{max-height:6200px}
.tbody-inner{padding:4px 20px 22px;border-top:1px solid var(--line)}
.sect{margin-top:18px}
.sect h4{margin:0 0 10px;font-size:.78rem;text-transform:uppercase;letter-spacing:.1em;color:var(--dim);
  display:flex;align-items:center;gap:8px}
.sect h4::after{content:"";flex:1;height:1px;background:var(--line)}

.col{border:1px solid var(--line);border-radius:12px;padding:12px 14px;margin-bottom:9px;background:var(--bg2);
  transition:transform .2s,border-color .2s,background .2s}
.col:hover{transform:translateX(4px);border-color:rgba(91,140,255,.6);background:var(--card2)}
.col-top{display:flex;flex-wrap:wrap;align-items:center;gap:9px;margin-bottom:6px}
.cname{font-family:var(--mono);font-size:1rem;color:#fff;font-weight:600}
.ctype{font-family:var(--mono);font-size:.78rem;color:var(--accent2);background:rgba(34,211,238,.1);
  border:1px solid rgba(34,211,238,.28);border-radius:6px;padding:1px 8px}
.badge{font-size:.74rem;border-radius:6px;padding:1px 8px;border:1px solid var(--line);background:var(--card);color:var(--dim)}
.badge.pk{border-color:rgba(251,191,36,.55);background:rgba(251,191,36,.14);color:#ffe1a1;font-weight:600}
.badge.req{border-color:rgba(244,114,182,.5);background:rgba(244,114,182,.12);color:#ffc2e2}
.badge.opt{border-color:var(--line);color:var(--dim)}
.badge.fk{border-color:rgba(91,140,255,.6);background:rgba(91,140,255,.15);color:#c9d8ff;font-family:var(--mono)}
.badge.ai{border-color:rgba(52,211,153,.5);background:rgba(52,211,153,.12);color:#9df3d6}
.meaning{font-size:.94rem;color:#eef2ff}
.meaning b{color:#fff}
.detail{font-size:.86rem;color:var(--dim);margin-top:3px}
.ex{margin-top:7px;font-size:.82rem;color:var(--dim)}
.ex code{font-family:var(--mono);background:var(--bg);border:1px solid var(--line);border-radius:6px;
  padding:2px 7px;color:#bfe9ff}

/* ---------- Relaciones ---------- */
.rel{background:var(--bg2);border:1px solid var(--line);border-left:3px solid var(--accent);
  border-radius:10px;padding:12px 14px;margin-bottom:10px;transition:transform .2s,border-color .2s}
.rel:hover{transform:translateX(4px);border-left-color:var(--accent2)}
.rel code{font-family:var(--mono);color:#ffe1a1;background:var(--bg);border-radius:5px;padding:1px 6px;border:1px solid var(--line)}
.rel .arrow{color:var(--accent2);font-weight:700;padding:0 6px}
.relexp{color:var(--dim);font-size:.88rem;margin-top:5px}
.relexp b{color:#dfe6ff}

/* ---------- Diagrama ---------- */
.diagram{display:grid;grid-template-columns:repeat(auto-fit,minmax(210px,1fr));gap:14px;margin-top:6px}
.node{background:var(--bg2);border:1px solid var(--line);border-radius:12px;padding:14px;
  cursor:pointer;transition:transform .22s,border-color .22s,box-shadow .22s;position:relative}
.node:hover{transform:translateY(-4px);border-color:var(--accent);box-shadow:0 14px 34px -18px rgba(91,140,255,.9)}
.node .nn{font-family:var(--mono);color:#fff;font-weight:600;font-size:.95rem}
.node .nd{color:var(--dim);font-size:.8rem;margin-top:4px}
.node .nr{font-family:var(--mono);font-size:.74rem;color:var(--ok);margin-top:8px}
.node.hub{border-color:rgba(34,211,238,.6);background:linear-gradient(160deg,rgba(34,211,238,.12),var(--bg2))}

/* ---------- Pie ---------- */
footer{margin-top:34px;padding-top:18px;border-top:1px solid var(--line);color:var(--dim);font-size:.83rem}
.back{position:fixed;right:22px;bottom:22px;background:var(--accent);color:#06122e;border:0;border-radius:12px;
  padding:11px 16px;font-weight:700;cursor:pointer;opacity:0;pointer-events:none;
  transition:opacity .3s,transform .3s;box-shadow:0 14px 34px -14px rgba(91,140,255,.95);font-family:var(--sans)}
.back.show{opacity:1;pointer-events:auto}
.back:hover{transform:translateY(-3px)}
.empty{text-align:center;color:var(--dim);padding:40px 0;display:none}
.empty.show{display:block}

@keyframes fadeUp{from{opacity:0;transform:translateY(14px)}to{opacity:1;transform:none}}
@media (prefers-reduced-motion:reduce){*{animation:none!important;transition:none!important}}
@media print{body{background:#fff;color:#000}.tools,.back{display:none}
  .tbody{max-height:none!important}.tablecard{border-color:#999;break-inside:avoid}
  .kpi,.chip,.col,.rel,.node{border-color:#bbb;background:#fafafa;color:#000}
  .cname,.tname,.kpi .n{color:#000}}
@media (max-width:620px){h1{font-size:1.5rem}.wrap{padding:18px 14px 80px}.thead{gap:10px;padding:14px}}
</style>
</head>
<body>
<div class="wrap">

  <header class="hero">
    <h1>Diccionario de Datos Extendido</h1>
    <div class="sub">Explicacion de cada tabla y columna de la base <b>db_test</b> en lenguaje sencillo,
      conservando los nombres y tipos tecnicos exactos. Pensado para personal de negocio y administracion.</div>
    <div class="meta" id="meta"></div>
  </header>

  <div class="kpis" id="kpis"></div>

  <div class="tools">
    <div class="searchbox">
      <span>&#128269;</span>
      <input id="q" type="search" placeholder="Buscar tabla o columna... (ej. precio, usuario, stock, tb_logs)" autocomplete="off">
      <span class="pill" id="hits"></span>
    </div>
    <div class="legend">
      <span>Etiquetas:</span>
      <span class="tag">&#128221; Texto</span>
      <span class="tag">&#128290; Numero</span>
      <span class="tag">&#128176; Dinero</span>
      <span class="tag">&#128197; Fecha</span>
      <span class="tag">&#9989; Si/No</span>
      <span class="tag">&#127991;&#65039; Lista</span>
      <span class="tag" style="border-color:rgba(251,191,36,.55)">&#128273; Llave primaria</span>
      <span class="tag" style="border-color:rgba(244,114,182,.5)">Obligatorio</span>
      <span class="tag">Opcional</span>
      <span class="tag" style="border-color:rgba(91,140,255,.6)">&#128279; Llave foranea</span>
    </div>
  </div>

  <div id="tablas"></div>
  <div class="empty" id="empty">No se encontro nada con esa busqueda.</div>

  <div class="sect" style="margin-top:34px">
    <h4>Mapa de relaciones</h4>
    <p class="sub" style="margin-top:0">Cada cuadro es una tabla. Haz clic para ir a su ficha.
       Las lineas punteadas indican como se conectan mediante sus llaves.</p>
    <div class="diagram" id="diagram"></div>
  </div>

  <div class="sect" style="margin-top:30px">
    <h4>Relaciones explicadas en lenguaje sencillo</h4>
    <div id="rels"></div>
  </div>

  <div class="sect" style="margin-top:30px">
    <h4>Vistas (consultas guardadas)</h4>
    <p class="sub" style="margin-top:0">Una vista no guarda datos: es una consulta con nombre que se ejecuta al momento.
       Aqui se explica que devuelve cada una.</p>
    <div id="vistas"></div>
  </div>

  <footer>
    Generado a partir de la metadata real de MySQL (<span id="fmeta"></span>).
    Los conteos de registros, tipos y llaves provienen de <b>information_schema</b> y de la propia base,
    no son estimaciones escritas a mano.
  </footer>
</div>
<button class="back" id="back">&#8593; Volver arriba</button>

<script>
const DATA = __DATA__;

/* ---------- Encabezado ---------- */
(function(){
  const totalFilas = DATA.tablas.reduce((a,t)=>a+t.filas,0);
  const totalCols  = DATA.tablas.reduce((a,t)=>a+t.columnas.length,0);
  document.getElementById('meta').innerHTML = [
    ['Base de datos', DATA.base, 1],
    ['Alumno', DATA.alumno, 0],
    ['Matricula', DATA.matricula, 1],
    ['Servidor', DATA.servidor, 0],
  ].map(([k,v,hl])=>`<span class="chip ${hl?'hl':''}">${k}: <b>${v}</b></span>`).join('');

  const kpis = [
    ['b', DATA.tablas.length, 'Tablas'],
    ['g', totalFilas.toLocaleString('es-MX'), 'Registros totales'],
    ['', totalCols, 'Columnas documentadas'],
    ['y', DATA.relaciones.length, 'Relaciones'],
    ['p', DATA.vistas.length, 'Vistas'],
  ];
  document.getElementById('kpis').innerHTML = kpis.map(([c,n,l],i)=>
    `<div class="kpi ${c}" style="animation-delay:${i*70}ms"><div class="n">${n}</div><div class="l">${l}</div></div>`).join('');
  document.getElementById('fmeta').textContent = DATA.servidor;
})();

/* ---------- Relaciones por tabla ---------- */
function relDe(t){
  return DATA.relaciones.filter(r=>r.desde_tabla===t).map(r=>({
    campo:r.desde_campo, hacia:r.hacia_tabla, haciaCampo:r.hacia_campo,
    texto: textoRel(r)
  }));
}
function textoRel(r){
  const a=r.desde_tabla, b=r.hacia_tabla, c=r.desde_campo;
  const M={
    'tb_products.category|tb_categorias.nombre':
      `Cada producto pertenece a una categoria. El campo <code>${c}</code> guarda el <b>nombre</b> de la categoria escrita en <code>${b}</code>, en lugar de un numero.`,
    'tbc_categories.sup_id_category|tbc_categories.ID':
      `Una categoria puede depender de otra. <code>${c}</code> apunta a otra fila de la <b>misma tabla</b>: asi se forma el arbol de categoria y subcategoria. Si esta vacio, la categoria es principal.`,
    'tbd_products_categories.product_id|tb_products.ID':
      `Cada renglon del puente indica <b>un producto</b> que participa en la relacion. <code>${c}</code> apunta a <code>${b}</code>.`,
    'tbd_products_categories.category_id|tbc_categories.ID':
      `Cada renglon del puente indica <b>una categoria</b> asignada a ese producto. <code>${c}</code> apunta a <code>${b}</code>.`
  };
  return M[`${a}.${c}|${b}.${r.hacia_campo}`] ||
    `El campo <code>${c}</code> de <code>${a}</code> apunta a <code>${b}.${r.hacia_campo}</code>.`;
}

/* ---------- Render de tablas ---------- */
(function(){
  const host = document.getElementById('tablas');
  DATA.tablas.forEach((t,i)=>{
    const card = document.createElement('div');
    card.className='tablecard';
    card.dataset.tabla=t.nombre;
    card.style.animationDelay=(i*60)+'ms';

    const fks = relDe(t.nombre);
    const cols = t.columnas.map(c=>{
      const llave = /PRI/.test(c.llave) ? '<span class="badge pk">&#128273; Llave primaria</span>' : '';
      const req = c.nulo ? '<span class="badge opt">Opcional</span>' : '<span class="badge req">Obligatorio</span>';
      const fk  = c.fk ? `<span class="badge fk">&#128279; ${c.fk}</span>` : '';
      const ai  = /auto_increment/i.test(c.extra||'') ? '<span class="badge ai">Se genera solo</span>' : '';
      const ex  = c.ejemplo ? `<div class="ex">Ejemplo real: <code>${esc(c.ejemplo)}</code></div>` : '';
      return `<div class="col" data-buscar="${esc((c.nombre+' '+c.tipo+' '+c.significado+' '+c.detalle).toLowerCase())}">
        <div class="col-top">
          <span class="cname">${esc(c.nombre)}</span>
          <span class="ctype">${esc(c.tipo)}</span>
          <span class="badge">${c.emoji} ${c.etiqueta}</span>
          ${llave}${req}${fk}${ai}
        </div>
        <div class="meaning"><b>${esc(c.significado)}</b></div>
        <div class="detail">${esc(c.detalle)}</div>
        ${ex}
      </div>`;
    }).join('');

    const idx = t.indices && t.indices.length ? `<div class="sect"><h4>Indices y llaves</h4>${
      t.indices.map(ix=>`<div class="rel" style="border-left-color:${ix.unico?'var(--warn)':'var(--accent)'}">
        <code>${esc(ix.nombre)}</code> <span class="arrow">&rarr;</span>
        <span style="font-family:var(--mono);color:#dfe6ff">${ix.columnas.map(esc).join(', ')}</span>
        <span class="badge" style="margin-left:6px">${ix.unico?'Unico (no admite repetidos)':'Indice normal'}</span>
      </div>`).join('')}</div>` : '';

    const rels = fks.length ? `<div class="sect"><h4>Conexiones de esta tabla</h4>${
      fks.map(r=>`<div class="rel"><code>${esc(t.nombre)}.${esc(r.campo)}</code>
        <span class="arrow">&rarr;</span> <code>${esc(r.hacia)}.${esc(r.haciaCampo)}</code>
        <div class="relexp">${r.texto}</div></div>`).join('')}</div>` : '';

    card.innerHTML = `
      <div class="thead">
        <div class="caret">&#9654;</div>
        <div class="tmain">
          <div class="tname">${esc(t.nombre)} <span class="paren">(${esc(t.titulo)})</span></div>
          <div class="tdesc">${esc(t.resumen)}</div>
          <div class="counts">
            <span class="pill rows">&#128202; ${t.filas.toLocaleString('es-MX')} registros actuales</span>
            <span class="pill cols">&#128203; ${t.columnas.length} columnas</span>
            <span class="pill eng">&#9881;&#65039; ${esc(t.motor)}</span>
          </div>
        </div>
      </div>
      <div class="tbody"><div class="tbody-inner">
        <div class="sect"><h4>Columnas</h4>${cols}</div>
        ${idx}${rels}
      </div></div>`;

    card.querySelector('.thead').addEventListener('click',()=>card.classList.toggle('open'));
    host.appendChild(card);
  });
})();

/* ---------- Vistas ---------- */
(function(){
  const host=document.getElementById('vistas');
  DATA.vistas.forEach((v,i)=>{
    const card=document.createElement('div');
    card.className='tablecard';
    card.style.animationDelay=(i*60)+'ms';
    card.innerHTML=`
      <div class="thead"><div class="caret">&#9654;</div>
        <div class="tmain">
          <div class="tname">${esc(v.nombre)} <span class="paren">(${esc(v.titulo)})</span></div>
          <div class="tdesc">${esc(v.resumen)}</div>
          <div class="counts"><span class="pill cols">&#128065; Vista (no almacena datos)</span>
            <span class="pill">${v.columnas.length} columnas devueltas</span></div>
        </div></div>
      <div class="tbody"><div class="tbody-inner"><div class="sect"><h4>Que devuelve</h4>
        ${v.columnas.map(c=>`<div class="col"><div class="col-top">
          <span class="cname">${esc(c.nombre)}</span><span class="ctype">${esc(c.tipo)}</span>
          <span class="badge">${c.emoji} ${c.etiqueta}</span></div>
          <div class="meaning"><b>${esc(c.significado)}</b></div>
          <div class="detail">${esc(c.detalle)}</div></div>`).join('')}
      </div></div></div>`;
    card.querySelector('.thead').addEventListener('click',()=>card.classList.toggle('open'));
    host.appendChild(card);
  });
})();

/* ---------- Diagrama ---------- */
(function(){
  const host=document.getElementById('diagram');
  DATA.tablas.forEach(t=>{
    const n=document.createElement('div');
    n.className='node'+(t.nombre==='tbd_products_categories'?' hub':'');
    n.innerHTML=`<div class="nn">${esc(t.nombre)}</div><div class="nd">${esc(t.titulo)}</div>
      <div class="nr">${t.filas.toLocaleString('es-MX')} registros</div>`;
    n.addEventListener('click',()=>{
      const card=document.querySelector(`[data-tabla="${t.nombre}"]`);
      document.querySelectorAll('.tablecard.open').forEach(c=>{if(c!==card)c.classList.remove('open')});
      card.classList.add('open');
      card.scrollIntoView({behavior:'smooth',block:'center'});
    });
    host.appendChild(n);
  });
})();

/* ---------- Relaciones ---------- */
(function(){
  const host=document.getElementById('rels');
  host.innerHTML = DATA.relaciones.map(r=>`<div class="rel">
    <code>${esc(r.desde_tabla)}.${esc(r.desde_campo)}</code>
    <span class="arrow">&rarr;</span>
    <code>${esc(r.hacia_tabla)}.${esc(r.hacia_campo)}</code>
    <div class="relexp">${textoRel(r)} <br><span style="font-size:.8rem">Restriccion en la base: <code>${esc(r.constraint)}</code></span></div>
  </div>`).join('') || '<div class="empty show">Sin llaves foraneas declaradas.</div>';
})();

/* ---------- Buscador ---------- */
(function(){
  const q=document.getElementById('q'), hits=document.getElementById('hits'),
        empty=document.getElementById('empty');
  function run(){
    const s=q.value.trim().toLowerCase();
    const cards=document.querySelectorAll('#tablas .tablecard, #vistas .tablecard');
    if(!s){
      cards.forEach(c=>{c.style.display='';c.classList.remove('open');
        c.querySelectorAll('.col').forEach(x=>x.style.display='')});
      hits.textContent=''; empty.classList.remove('show'); return;
    }
    let n=0;
    cards.forEach(c=>{
      const name=(c.dataset.tabla||'');
      const head=c.querySelector('.thead').textContent.toLowerCase();
      const enTabla = name.toLowerCase().includes(s) || head.includes(s);
      let visibles=0;
      c.querySelectorAll('.col').forEach(col=>{
        const m=(col.dataset.buscar||'').includes(s);
        col.style.display=m?'':'none';
        if(m)visibles++;
      });
      const show = enTabla || visibles>0;
      c.style.display=show?'':'none';
      if(show){c.classList.add('open');n++;}
      if(enTabla) c.querySelectorAll('.col').forEach(x=>x.style.display='');
    });
    hits.textContent=n+' coincidencia'+(n===1?'':'s');
    empty.classList.toggle('show',n===0);
  }
  q.addEventListener('input',run);
  document.addEventListener('keydown',e=>{
    if(e.key==='/'&&document.activeElement!==q){e.preventDefault();q.focus();}
    if(e.key==='Escape'){q.value='';run();q.blur();}
  });
})();

/* ---------- Volver arriba ---------- */
(function(){
  const b=document.getElementById('back');
  addEventListener('scroll',()=>b.classList.toggle('show',scrollY>500));
  b.addEventListener('click',()=>scrollTo({top:0,behavior:'smooth'}));
})();

function esc(s){return String(s==null?'':s).replace(/[&<>"']/g,c=>({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c]));}
</script>
</body>
</html>
'''

out = HTML.replace('__DATA__', data)
dest_dir = os.path.join(os.environ['USERPROFILE'], 'OneDrive', 'Documentos', 'wazabi', 'Practicas-BDN-240107', 'Practica03', 'docs', 'diccionario')
os.makedirs(dest_dir, exist_ok=True)
dest = os.path.join(dest_dir, 'diccionario_datos_db_test_240107.html')
with io.open(dest, 'w', encoding='utf-8') as f:
    f.write(out)
print('OK ->', dest)
print('tamano: %.1f KB' % (os.path.getsize(dest) / 1024.0))
