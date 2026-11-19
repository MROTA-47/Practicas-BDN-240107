/* ==========================================================================
   Diccionario de Datos Extendido e Interactivo - db_test
   Logica de la aplicacion: vistas, buscador, fichas, relaciones y diagrama.
   ========================================================================== */
(function () {
  "use strict";

  var DATA = JSON.parse(document.getElementById("dd-data").textContent);
  var META = DATA.meta;
  var STATS = DATA.stats;
  var TABLES = DATA.tables.slice();
  var VIEWS = (DATA.views || []).slice();
  var RELS = DATA.relationships.slice();
  var BY_NAME = {};
  var VIEW_BY_NAME = {};
  TABLES.forEach(function (t) { BY_NAME[t.name] = t; });
  VIEWS.forEach(function (v) { VIEW_BY_NAME[v.name] = v; });

  var TYPE_COLORS = {
    text: "#5b9dff",
    number: "#e6b450",
    currency: "#48d17a",
    date: "#b58cff",
    bool: "#ff9f43",
    id: "#35d6e8",
    other: "#8aa0bb"
  };
  var CARD = { w: 340, head: 52, row: 22, pad: 14 };

  var state = {
    view: "overview",
    tableQuery: "",
    tfilter: "all",
    tableType: "all",
    domainFilter: null,
    relQuery: "",
    relKind: "all",
    relTable: "all",
    drawerTable: null,
    drawerColumn: null,
    colQuery: "",
    colFilter: "all",
    openColumns: {},
    diagramQuery: "",
    selected: null,
    selectedRel: null,
    positions: {},
    transform: { x: 0, y: 0, k: 1 },
    paletteIndex: 0,
    paletteItems: []
  };

  /* ------------------------------------------------------------- utilidades */
  function $(sel, root) { return (root || document).querySelector(sel); }
  function $$(sel, root) { return Array.prototype.slice.call((root || document).querySelectorAll(sel)); }
  function esc(value) {
    return String(value === null || value === undefined ? "" : value)
      .replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;")
      .replace(/"/g, "&quot;").replace(/'/g, "&#39;");
  }
  function fmt(n) { return Number(n || 0).toLocaleString("es-MX"); }
  function norm(value) {
    return String(value === null || value === undefined ? "" : value)
      .toLowerCase()
      .normalize("NFD").replace(/[\u0300-\u036f]/g, "");
  }
  function debounce(fn, wait) {
    var timer = null;
    return function () {
      var args = arguments, ctx = this;
      clearTimeout(timer);
      timer = setTimeout(function () { fn.apply(ctx, args); }, wait || 140);
    };
  }
  function badge(text, cls, emoji) {
    return '<span class="badge ' + (cls || "") + '">' +
      (emoji ? '<span class="e">' + emoji + "</span>" : "") + esc(text) + "</span>";
  }
  function sourceTag(source) {
    if (source === "curated") return '<span class="source-tag curated" title="Descripcion revisada manualmente">✔ Revisado</span>';
    return '<span class="source-tag inferred" title="Deducido de nombres, tipos, llaves y ejemplos">~ Interpretacion</span>';
  }
  function domainColor(name) {
    if (String(name || "").indexOf("Vistas") === 0) return "#e6b450";
    var d = DATA.domains.find(function (x) { return x.name === name; });
    return d ? d.color : "#5b9dff";
  }
  function typeInfo(key) {
    return DATA.types.find(function (t) { return t.key === key; }) || DATA.types[DATA.types.length - 1];
  }
  function typeBadge(col) {
    var ti = typeInfo(col.category);
    return '<span class="badge type ' + ("type-" + col.category) + '" title="' + esc(ti.description) + '">' +
      ti.emoji + " " + esc(ti.label) + "</span>";
  }
  function colFlags(col) {
    var out = "";
    if (col.is_pk) out += badge("PK", "pk", "🔑");
    if (col.is_fk) out += badge("FK", "fk", "🔗");
    if (col.is_unique) out += badge("Unica", "uk", "🔎");
    out += col.nullable ? badge("Opcional", "opt", "○") : badge("Obligatorio", "req", "●");
    return out;
  }
  function toast(message) {
    var el = $("#toast");
    el.textContent = message;
    el.classList.add("show");
    clearTimeout(toast._t);
    toast._t = setTimeout(function () { el.classList.remove("show"); }, 2300);
  }
  function copyText(text) {
    var done = function () { toast("Copiado: " + text); };
    if (navigator.clipboard && navigator.clipboard.writeText) {
      navigator.clipboard.writeText(text).then(done, function () { fallbackCopy(text, done); });
    } else {
      fallbackCopy(text, done);
    }
  }
  function fallbackCopy(text, done) {
    var ta = document.createElement("textarea");
    ta.value = text;
    ta.style.position = "fixed";
    ta.style.opacity = "0";
    document.body.appendChild(ta);
    ta.select();
    try { document.execCommand("copy"); done(); } catch (e) { toast("No se pudo copiar"); }
    document.body.removeChild(ta);
  }
  function setText(sel, text) {
    var node = $(sel);
    if (node) node.textContent = text;
  }
  function trapTab(e, container) {
    var nodes = $$('button, [href], input, select, textarea, [tabindex]:not([tabindex="-1"])', container)
      .filter(function (el) { return !el.disabled && el.offsetParent !== null; });
    if (!nodes.length) return;
    var first = nodes[0], last = nodes[nodes.length - 1];
    if (e.shiftKey && document.activeElement === first) {
      e.preventDefault(); last.focus();
    } else if (!e.shiftKey && document.activeElement === last) {
      e.preventDefault(); first.focus();
    }
  }

  /* ------------------------------------------------------------------ rutas */
  function showView(name, opts) {
    if (!name || !$("#view-" + name)) name = "overview";
    state.view = name;
    $$(".view").forEach(function (v) { v.classList.toggle("active", v.id === "view-" + name); });
    $$(".nav-btn").forEach(function (b) { b.classList.toggle("active", b.dataset.view === name); });
    if (history.replaceState) {
      try { history.replaceState(null, "", "#" + name); } catch (e) { /* file:// sin historial */ }
    }
    closeSidebar();
    var main = $("#main");
    if (main) main.scrollTop = 0;
    window.scrollTo({ top: 0, behavior: "instant" in window ? "instant" : "auto" });
    if (name === "diagram" && !(opts && opts.keepView)) {
      requestAnimationFrame(function () { fitDiagram(false); });
    }
    if (opts && opts.focus) {
      var target = $(opts.focus);
      if (target) target.focus();
    }
  }

  /* --------------------------------------------------------------- resumen */
  function renderMeta() {
    document.title = "Diccionario de Datos · " + META.database;
    setText("#brandSub", META.database + " · " + META.engine + " " + META.server_version);
    setText("#sidebarSource", "Origen: " + META.source);
    setText("#sidebarDate", "Generado: " + META.generated_at.replace("T", " "));
    setText("#topbarBadgeText", STATS.tables + " tablas · " + fmt(STATS.records) + " registros");
    setText("#navTables", STATS.tables);
    setText("#navViews", STATS.views);
    setText("#navRelations", STATS.relationships);

    var lead = $("#heroLead");
    if (lead) {
      lead.innerHTML = "Explora la estructura de <b>" + esc(META.database) + "</b> en lenguaje claro. " +
        "Se conservan los nombres tecnicos originales y se agrega una explicacion para cada tabla y columna.";
    }

    var pills = [
      ["Base de datos", META.database],
      ["Motor", META.engine + " " + META.server_version],
      ["Juego de caracteres", META.charset],
      ["Cotejamiento", META.collation],
      ["Alumno", META.student + " · " + META.student_id],
      ["Generado", META.generated_at.replace("T", " ")]
    ];
    $("#heroMeta").innerHTML = pills.map(function (p) {
      return '<span class="meta-pill"><span class="swatch"></span>' + esc(p[0]) + ": <b>" + esc(p[1]) + "</b></span>";
    }).join("");

    setText("#methodNote", META.quality_note);
  }

  function kpiCard(icon, value, label, hint) {
    return '<div class="kpi"><div class="kpi-icon" aria-hidden="true">' + icon + "</div>" +
      '<div class="kpi-value">' + value + "</div>" +
      '<div class="kpi-label">' + esc(label) + "</div>" +
      (hint ? '<div class="kpi-hint">' + esc(hint) + "</div>" : "") + "</div>";
  }

  function renderKpis() {
    var cards = [
      ["🗂️", fmt(STATS.tables), "Tablas base", "Estructura verificada"],
      ["📄", fmt(STATS.records), "Registros totales", "COUNT(*) real del respaldo"],
      ["🔗", fmt(STATS.relationships), "Relaciones FK", fmt(STATS.one_to_one) + " son 1:1"],
      ["📋", fmt(STATS.columns), "Columnas", fmt(STATS.required_columns) + " obligatorias"],
      ["🔑", fmt(STATS.primary_keys), "Llaves primarias", fmt(STATS.unique_keys) + " llaves unicas"],
      ["🆔", fmt(STATS.primary_key_columns), "Columnas PK", "Identifican cada fila"],
      ["👁️", fmt(STATS.views), "Vistas", fmt(STATS.view_columns || 0) + " columnas calculadas"],
      ["⚡", fmt(STATS.triggers), "Triggers", fmt(STATS.views) + " vistas · " + fmt(STATS.events) + " eventos"],
      ["🧩", fmt(STATS.junction_tables), "Tablas puente", "Resuelven relaciones N:M"]
    ];
    $("#overviewKpis").innerHTML = cards.map(function (c) { return kpiCard(c[0], c[1], c[2], c[3]); }).join("");
  }

  function renderLegend() {
    var cards = [
      ['<span class="badge req">✔ Verificado</span>', "Estructura real",
        "Nombres, tipos, longitudes, nulabilidad, llaves, indices, reglas referenciales, triggers y conteos leidos de la base."],
      ['<span class="badge" style="color:var(--gold);border-color:rgba(230,180,80,.4)">~ Interpretacion</span>', "Explicacion de negocio",
        "Las descripciones se deducen de los nombres, tipos, restricciones y valores de ejemplo. No son comentarios oficiales de la base."],
      ['<span class="badge pk">🔑 PK</span> <span class="badge fk">🔗 FK</span> <span class="badge uk">🔎 UK</span>', "Llaves",
        "PK identifica cada fila; FK conecta con otra tabla; UK impide repetir un valor. Cada insignia conserva su nombre tecnico."],
      ['<span class="badge type type-text">📝 Texto</span> <span class="badge type type-number">🔢 Numero</span> <span class="badge type type-date">📅 Fecha</span>', "Tipos de dato",
        "Los badges agrupan las columnas por el tipo de informacion que guardan: texto, numero, importe, fecha, si/no o identificador."]
    ];
    $("#legendCards").innerHTML = cards.map(function (c) {
      return '<div class="panel panel-pad"><div style="display:flex;flex-wrap:wrap;gap:5px;margin-bottom:9px">' + c[0] +
        '</div><h3 style="margin:0 0 5px;font-size:13px">' + esc(c[1]) + "</h3>" +
        '<p class="small muted" style="margin:0">' + esc(c[2]) + "</p></div>";
    }).join("");
  }

  function renderDomains() {
    var maxRows = Math.max.apply(null, DATA.domains.map(function (d) { return d.records; }).concat([1]));
    $("#domainGrid").innerHTML = DATA.domains.map(function (d) {
      var pct = Math.max(3, Math.round((d.records / maxRows) * 100));
      return '<button class="domain-card" type="button" data-domain="' + esc(d.name) + '" style="--dc:' + esc(d.color) + '">' +
        '<div class="dc-top"><span class="dc-icon" aria-hidden="true">' + esc(d.icon) + "</span>" +
        "<h4>" + esc(d.name) + '</h4><span class="dc-count">' + d.table_count + " tablas</span></div>" +
        "<p>" + esc(d.description) + "</p>" +
        '<div class="dc-bar"><i style="width:' + pct + "%;background:" + esc(d.color) + '"></i></div>' +
        '<div class="dc-foot"><span>' + fmt(d.columns) + " columnas</span><span>" + fmt(d.records) + " registros</span></div></button>";
    }).join("");
    $$("#domainGrid .domain-card").forEach(function (card) {
      card.addEventListener("click", function () {
        state.domainFilter = card.dataset.domain;
        state.tableQuery = "";
        state.tfilter = "all";
        state.tableType = "all";
        var input = $("#tableSearch");
        if (input) input.value = "";
        setTableFilterVisual("all");
        $("#typeFilter").value = "all";
        renderTables();
        showView("tables");
        toast("Mostrando el dominio: " + card.dataset.domain);
      });
    });
  }

  function renderTopTables() {
    var max = Math.max.apply(null, DATA.top_tables.map(function (t) { return t.rows; }).concat([1]));
    $("#topTables").innerHTML = DATA.top_tables.map(function (t) {
      var pct = Math.max(1, Math.round((t.rows / max) * 100));
      return '<div class="bar-row"><span class="bar-name" title="' + esc(t.friendly) + '"><code>' + esc(t.name) + "</code></span>" +
        '<div class="bar-track"><div class="bar-fill" data-w="' + pct + '"></div></div>' +
        '<span class="bar-value">' + fmt(t.rows) + "</span></div>";
    }).join("");
    requestAnimationFrame(function () {
      $$("#topTables .bar-fill").forEach(function (bar) { bar.style.width = bar.dataset.w + "%"; });
    });
  }

  function renderTypes() {
    var active = DATA.types.filter(function (t) { return t.count > 0; });
    var total = active.reduce(function (sum, t) { return sum + t.count; }, 0) || 1;
    var acc = 0;
    var stops = active.map(function (t) {
      var start = (acc / total) * 100;
      acc += t.count;
      var end = (acc / total) * 100;
      return TYPE_COLORS[t.key] + " " + start.toFixed(2) + "% " + end.toFixed(2) + "%";
    });
    $("#typeDonut").style.background = "conic-gradient(" + stops.join(",") + ")";
    $("#typeDonut").setAttribute("aria-label", active.map(function (t) {
      return t.label + ": " + t.count;
    }).join(", "));
    $("#typeLegend").innerHTML = active.map(function (t) {
      return '<div class="donut-item"><i style="background:' + TYPE_COLORS[t.key] + '"></i>' +
        esc(t.emoji + " " + t.label) + "<b>" + fmt(t.count) + "</b></div>";
    }).join("");
  }

  function renderObservations() {
    $("#observations").innerHTML = DATA.observations.map(function (o) {
      var color = { red: "var(--red)", blue: "var(--accent)", green: "var(--green)", gold: "var(--gold)", purple: "var(--purple)" }[o.color] || "var(--accent)";
      var chips = o.tables.map(function (t) {
        return '<button class="filter-chip" type="button" data-open-table="' + esc(t) + '">' + esc(t) + "</button>";
      }).join("");
      if (o.view) {
        chips += '<button class="filter-chip" type="button" data-open-view-object="' + esc(o.view) + '">Abrir ' + esc(o.view) + "</button>";
      }
      return '<div class="panel panel-pad" style="border-left:3px solid ' + color + '">' +
        '<div style="display:flex;gap:10px;align-items:flex-start"><span style="font-size:18px" aria-hidden="true">' + esc(o.icon) + "</span>" +
        '<div><h3 style="margin:0 0 5px;font-size:13.5px">' + esc(o.title) + "</h3>" +
        '<p class="small muted" style="margin:0 0 10px">' + esc(o.text) + "</p>" +
        '<div class="flex wrap gap-6">' + chips + "</div></div></div></div>";
    }).join("");
    $$("#observations [data-open-table]").forEach(function (b) {
      b.addEventListener("click", function () { openDrawer(b.dataset.openTable); });
    });
    $$("#observations [data-open-view-object]").forEach(function (b) {
      b.addEventListener("click", function () { openDrawer(b.dataset.openViewObject); });
    });
  }

  function renderSummary() {
    var items = [
      ["Motor", META.engine + " " + META.server_version],
      ["Instancia", META.instance],
      ["Base de datos", META.database]
    ];
    if (META.restored_as && META.restored_as !== META.database) {
      items.push(["Restaurada como", META.restored_as]);
    }
    items = items.concat([
      ["Juego de caracteres", META.charset],
      ["Cotejamiento", META.collation],
      ["Generado el", META.generated_at.replace("T", " ")],
      ["Alumno", META.student],
      ["Matricula", META.student_id],
      ["Tablas base", fmt(STATS.tables)],
      ["Vistas", fmt(STATS.views)],
      ["Columnas de vistas", fmt(STATS.view_columns || 0)],
      ["Triggers", fmt(STATS.triggers)],
      ["Procedimientos", fmt(STATS.procedures)],
      ["Funciones", fmt(STATS.functions)],
      ["Eventos", fmt(STATS.events)],
      ["Registros", fmt(STATS.records)],
      ["Relaciones", fmt(STATS.relationships)]
    ]);
    $("#dbSummary").innerHTML = '<div class="grid grid-4">' + items.map(function (i) {
      return '<div class="detail-block"><h5>' + esc(i[0]) + "</h5><p>" + esc(i[1]) + "</p></div>";
    }).join("") + "</div>" +
      '<div class="drawer-note" style="margin:14px 0 0"><span class="ic">📦</span><div><b>Fuente:</b> ' +
      esc(META.source) + " · <b>Respaldo restaurado en:</b> " + esc(META.restored_as || META.database) + " · <b>Resumen:</b> " +
      fmt(STATS.tables) + " tablas, " + fmt(STATS.records) + " registros, " + fmt(STATS.relationships) +
      " relaciones, " + fmt(STATS.columns) + " columnas.</div></div>";
  }

  function renderOverview() {
    renderMeta();
    renderKpis();
    renderViewSpotlight();
    renderLegend();
    renderDomains();
    renderTopTables();
    renderTypes();
    renderObservations();
    renderSummary();
  }

  /* ----------------------------------------------------------------- vistas */
  function viewCard(v) {
    var base = (v.base_tables || []).slice(0, 3).map(function (b) { return "<code>" + esc(b) + "</code>"; }).join(" ");
    return '<article class="table-card view-card" role="button" tabindex="0" data-view-object="' + esc(v.name) + '" ' +
      'style="--domain-color:' + esc(domainColor(v.domain)) + '" aria-label="Abrir vista ' + esc(v.name) + '">' +
      '<div class="tc-top"><div style="min-width:0"><h3 class="tc-name">' + esc(v.name) + '</h3><p class="tc-friendly">' +
      esc(v.friendly) + '</p></div><span class="badge domain" title="Tipo de objeto">Vista</span></div>' +
      '<p class="tc-desc">' + esc(v.description || v.purpose) + "</p>" +
      '<div class="tc-badges">' + badge(v.is_updatable === "YES" ? "Actualizable" : "Solo lectura", "", "👁️") +
      badge(v.row_count + (v.row_count === 1 ? " fila" : " filas"), "", "📄") +
      badge(v.columns.length + " columnas", "", "📋") + "</div>" +
      (base ? '<p class="tiny muted" style="margin:7px 0 0">Lee de: ' + base + "</p>" : "") +
      '<div class="tc-foot"><span class="tc-rows">' + fmt(v.row_count) + ' <span>registros</span> · ' +
      v.columns.length + ' <span>columnas</span></span><span class="tc-open">Abrir vista →</span></div></article>';
  }

  function bindViewCards(root) {
    $$(root + " [data-view-object]").forEach(function (card) {
      var open = function () { openDrawer(card.dataset.viewObject); };
      card.addEventListener("click", open);
      card.addEventListener("keydown", function (e) {
        if (e.key === "Enter" || e.key === " ") { e.preventDefault(); open(); }
      });
    });
  }

  function renderViews() {
    var grid = $("#viewGrid");
    if (!grid) return;
    grid.innerHTML = VIEWS.map(viewCard).join("");
    bindViewCards("#viewGrid");
  }

  function renderViewSpotlight() {
    var host = $("#viewSpotlight");
    if (!host) return;
    var v = VIEW_BY_NAME["vw_casos"];
    if (!v) { host.innerHTML = ""; return; }
    host.innerHTML = '<div class="view-spotlight panel panel-pad">' +
      '<div class="vs-icon" aria-hidden="true">' + esc(v.icon || "👁️") + "</div>" +
      '<div class="vs-copy"><div class="flex wrap gap-6" style="margin-bottom:6px">' +
      badge("Vista P04", "domain", "") + badge(v.row_count + " filas", "", "📄") +
      badge(v.columns.length + " columnas", "", "📋") + "</div>" +
      "<h3>" + esc(v.name) + " · " + esc(v.friendly) + "</h3>" +
      "<p>" + esc(v.description) + "</p>" +
      '<div class="chip-list"><code>' + esc(v.query) + "</code></div></div>" +
      '<div class="vs-actions"><button class="filter-chip primary" type="button" data-open-view-object="' +
      esc(v.name) + '">Abrir ficha</button>' +
      '<button class="filter-chip" type="button" id="copyViewQuery">Copiar consulta</button></div></div>';
    bindViewCards("#viewSpotlight");
    var copy = $("#copyViewQuery");
    if (copy) copy.addEventListener("click", function () { copyText(v.query); });
  }

  /* ---------------------------------------------------------------- tablas */
  function tableHaystack(t) {
    if (t._hay) return t._hay;
    var parts = [t.name, t.friendly, t.purpose || "", t.description || "", t.domain];
    t.columns.forEach(function (c) {
      parts.push(c.name, c.type, c.description || "", c.category_label || "");
      if (c.samples) parts.push(c.samples.join(" "));
    });
    t.relationships_out.concat(t.relationships_in).forEach(function (r) {
      parts.push(r.from, r.to, r.from_column, r.to_column, r.kind_label || "");
    });
    t._hay = norm(parts.join(" "));
    return t._hay;
  }

  function setTableFilterVisual(value) {
    $$("[data-tfilter]").forEach(function (b) {
      b.classList.toggle("active", b.dataset.tfilter === value);
    });
    state.tfilter = value;
  }

  function filteredTables() {
    var terms = norm(state.tableQuery).split(/\s+/).filter(Boolean);
    return TABLES.filter(function (t) {
      if (state.domainFilter && t.domain !== state.domainFilter) return false;
      if (state.tableType !== "all" && !t.columns.some(function (c) { return c.category === state.tableType; })) return false;
      if (state.tfilter === "with-rel" && !(t.relationships_in.length + t.relationships_out.length)) return false;
      if (state.tfilter === "without-rel" && (t.relationships_in.length + t.relationships_out.length)) return false;
      if (state.tfilter === "with-pk" && !t.primary_key.length) return false;
      if (state.tfilter === "with-fk" && !t.fk_count) return false;
      if (state.tfilter === "has-required" && !t.required_count) return false;
      if (state.tfilter === "has-optional" && !t.optional_count) return false;
      var hay = tableHaystack(t);
      return terms.every(function (term) { return hay.indexOf(term) !== -1; });
    });
  }

  function renderTableFilters() {
    var withRel = TABLES.filter(function (t) { return t.relationships_in.length + t.relationships_out.length; }).length;
    setText("#nAll", TABLES.length);
    setText("#nWithRel", withRel);
    setText("#nWithoutRel", TABLES.length - withRel);
    var sel = $("#typeFilter");
    var used = DATA.types.filter(function (t) { return t.count > 0; });
    sel.innerHTML = '<option value="all">Cualquier tipo</option>' + used.map(function (t) {
      return '<option value="' + esc(t.key) + '">' + esc(t.emoji + " " + t.label) + " (" + t.count + ")</option>";
    }).join("");
    sel.value = state.tableType;
  }

  function tableCard(t) {
    var relCount = t.relationships_in.length + t.relationships_out.length;
    var badges = badge(t.primary_key.length ? "PK" : "Sin PK", t.primary_key.length ? "pk" : "opt", t.primary_key.length ? "🔑" : "");
    if (t.fk_count) badges += badge(t.fk_count + (t.fk_count === 1 ? " FK" : " FK"), "fk", "🔗");
    if (t.uk_count) badges += badge(t.uk_count + " unica" + (t.uk_count === 1 ? "" : "s"), "uk", "🔎");
    if (relCount) badges += badge(relCount + (relCount === 1 ? " relacion" : " relaciones"), "", "↔");
    return '<article class="table-card" role="button" tabindex="0" data-table="' + esc(t.name) + '" ' +
      'style="--domain-color:' + esc(domainColor(t.domain)) + '" aria-label="Abrir ficha de ' + esc(t.name) + '">' +
      '<div class="tc-top"><div style="min-width:0"><h3 class="tc-name">' + esc(t.name) + '</h3><p class="tc-friendly">' +
      esc(t.friendly) + '</p></div><span class="badge domain" title="Dominio">' + esc(t.domain) + "</span></div>" +
      '<p class="tc-desc">' + esc(t.description || t.purpose) + "</p>" +
      '<div class="tc-badges">' + badges + "</div>" +
      '<div class="tc-foot"><span class="tc-rows">' + fmt(t.row_count) + ' <span>registros</span> · ' +
      t.columns.length + ' <span>columnas</span></span><span class="tc-open">Abrir ficha →</span></div></article>';
  }

  function renderTables() {
    var list = filteredTables();
    var grid = $("#tableGrid");
    grid.innerHTML = list.map(tableCard).join("");
    $$("#tableGrid .table-card").forEach(function (card) {
      card.addEventListener("click", function () { openDrawer(card.dataset.table); });
      card.addEventListener("keydown", function (e) {
        if (e.key === "Enter" || e.key === " ") { e.preventDefault(); openDrawer(card.dataset.table); }
      });
    });
    $("#tableEmpty").classList.toggle("hidden", list.length > 0);
    var line = "Mostrando <b>" + list.length + "</b> de <b>" + TABLES.length + "</b> tablas";
    if (state.domainFilter) line += ' · dominio <b>' + esc(state.domainFilter) + "</b>";
    if (state.tableQuery) line += ' · busqueda "<b>' + esc(state.tableQuery) + '</b>"';
    $("#tableResultLine").innerHTML = line;
    $("#tableSearchClear").classList.toggle("hidden", !state.tableQuery);
  }

  /* ------------------------------------------------------------ ficha tabla */
  function openDrawer(name, focusColumn) {
    var t = BY_NAME[name] || VIEW_BY_NAME[name];
    if (!t) return;
    state.drawerTable = t;
    state.drawerColumn = focusColumn || null;
    state.colQuery = "";
    state.colFilter = "all";
    state.openColumns = {};
    var input = $("#columnSearch");
    if (input) input.value = "";
    $$("#pane-columns [data-cfilter]").forEach(function (b) {
      b.classList.toggle("active", b.dataset.cfilter === "all");
    });

    setText("#drawerTitle", t.name);
    setText("#drawerSub", t.friendly + " · " + t.domain);
    setText("#tabColCount", t.columns.length);
    setText("#tabRelCount", t.relationships_in.length + t.relationships_out.length);
    $("#drawerKicker").innerHTML = '<span class="badge domain" style="background:' + esc(domainColor(t.domain)) +
      '22;color:' + esc(domainColor(t.domain)) + '">' + esc(t.domain) + "</span>" + sourceTag(t.description_source);

    var stats = t.is_view ? [
      ["Registros", fmt(t.row_count)],
      ["Columnas", t.columns.length],
      ["Tipo", "Vista"],
      ["Actualizable", t.is_updatable === "YES" ? "Si" : "No"],
      ["Tablas base", (t.base_tables || []).length],
      ["Seguridad", t.security_type || "?"],
      ["Obligatorias", t.required_count],
      ["Opcionales", t.optional_count]
    ] : [
      ["Registros", fmt(t.row_count)],
      ["Columnas", t.columns.length],
      ["Obligatorias", t.required_count],
      ["Opcionales", t.optional_count],
      ["PK", t.primary_key.length ? t.primary_key.join(", ") : "Sin PK"],
      ["FK", t.fk_count],
      ["Relaciones", t.relationships_in.length + t.relationships_out.length],
      ["Indices", t.index_count]
    ];
    $("#drawerStats").innerHTML = stats.map(function (s) {
      return '<span class="dstat"><b>' + esc(s[1]) + "</b> " + esc(s[0]) + "</span>";
    }).join("");

    $("#drawerRelations").innerHTML = renderDrawerRelations(t);
    $("#drawerTechnical").innerHTML = renderTechnical(t);
    $("#drawerPreview").innerHTML = renderViewPreview(t);
    bindDrawerRelations();

    selectDrawerTab("columns");
    renderColumnList();
    var drawer = $("#tableDrawer");
    drawer.classList.add("open");
    drawer.setAttribute("aria-hidden", "false");
    $("#drawerBackdrop").classList.add("open");
    document.body.style.overflow = "hidden";
    setTimeout(function () { $("#drawerClose").focus(); }, 80);

    if (focusColumn) {
      requestAnimationFrame(function () {
        var row = $('#columnList [data-col="' + cssEscape(focusColumn) + '"]');
        if (row) { expandColumn(row); row.scrollIntoView({ block: "center", behavior: "smooth" }); }
      });
    }
  }

  function cssEscape(value) {
    if (window.CSS && CSS.escape) return CSS.escape(value);
    return String(value).replace(/["\\]/g, "\\$&");
  }

  function closeDrawer() {
    var drawer = $("#tableDrawer");
    if (!drawer.classList.contains("open")) return;
    drawer.classList.remove("open");
    drawer.setAttribute("aria-hidden", "true");
    $("#drawerBackdrop").classList.remove("open");
    document.body.style.overflow = "";
    state.drawerTable = null;
  }

  function selectDrawerTab(tab) {
    $$(".tab[data-dtab]").forEach(function (b) {
      var on = b.dataset.dtab === tab;
      b.classList.toggle("active", on);
      b.setAttribute("aria-selected", on ? "true" : "false");
    });
    $$(".drawer-pane").forEach(function (p) {
      p.classList.toggle("active", p.id === "pane-" + tab);
    });
  }

  function columnMatches(col) {
    var q = norm(state.colQuery);
    if (q && norm(col.name + " " + col.type + " " + (col.description || "") + " " + (col.category_label || "")).indexOf(q) === -1) return false;
    if (state.colFilter === "pk" && !col.is_pk) return false;
    if (state.colFilter === "fk" && !col.is_fk) return false;
    if (state.colFilter === "uk" && !col.is_unique) return false;
    if (state.colFilter === "optional" && !col.nullable) return false;
    return true;
  }

  function columnRow(col) {
    var open = !!state.openColumns[col.name];
    return '<div class="col-row' + (open ? " open" : "") + '" data-col="' + esc(col.name) + '">' +
      '<button class="col-main" type="button" aria-expanded="' + (open ? "true" : "false") + '">' +
      '<span class="col-ident"><span class="col-name">' + esc(col.name) + "</span>" +
      '<span class="col-friendly">' + esc(col.description || "") + "</span></span>" +
      '<span class="col-type"><code class="type-' + esc(col.category) + '">' + esc(col.type) + "</code>" +
      (col.size_label ? "<small>" + esc(col.size_label) + "</small>" : "") + "</span>" +
      '<span class="col-desc">' + esc(col.description || "") + "</span>" +
      '<span class="col-flags">' + colFlags(col) + '</span><span class="col-chevron" aria-hidden="true">▶</span></button>' +
      '<div class="col-detail">' + columnDetail(col) + "</div></div>";
  }

  function columnDetail(col) {
    var blocks = [];
    blocks.push('<div class="detail-block"><h5>Tipo y tamano</h5><div class="chip-list"><code>' + esc(col.type) + "</code>" +
      (col.size_label ? "<code>" + esc(col.size_label) + "</code>" : "") +
      (col.precision !== null && col.precision !== undefined && (col.data_type === "decimal" || col.data_type === "numeric")
        ? "<code>precision " + col.precision + " · escala " + col.scale + "</code>" : "") + "</div></div>");
    var rules = "";
    if (col.is_pk) rules += badge("PK", "pk", "🔑");
    if (col.is_fk) rules += badge("FK", "fk", "🔗");
    if (col.is_unique) rules += badge("Unica", "uk", "🔎");
    rules += col.nullable ? badge("Permite NULL", "opt", "○") : badge("NOT NULL", "req", "●");
    if (col.auto_increment) rules += badge("AUTO_INCREMENT", "auto", "🔼");
    if (col.on_update) rules += badge("ON UPDATE", "auto", "🕒");
    if (col.default !== null && col.default !== undefined) rules += badge("DEFAULT " + col.default, "", "⚙");
    blocks.push('<div class="detail-block"><h5>Restricciones</h5><div class="kv">' + rules + "</div></div>");
    if (col.is_fk && col.reference) {
      var fk = col.fk || {};
      blocks.push('<div class="detail-block"><h5>Llave foranea</h5><p><code>' + esc(col.reference) + "</code></p>" +
        '<div class="chip-list" style="margin-top:6px"><code>ON UPDATE ' + esc(fk.on_update || "?") + "</code>" +
        "<code>ON DELETE " + esc(fk.on_delete || "?") + "</code></div>" +
        '<p class="tiny faint" style="margin-top:6px">' + esc(fk.constraint || "") + "</p></div>");
    }
    if (col.enum_values && col.enum_values.length) {
      blocks.push('<div class="detail-block"><h5>Valores permitidos</h5><div class="chip-list">' +
        col.enum_values.map(function (v) { return "<code>" + esc(v) + "</code>"; }).join("") + "</div></div>");
    }
    blocks.push('<div class="detail-block"><h5>Descripcion</h5><div class="flex wrap gap-6" style="margin-bottom:6px">' +
      sourceTag(col.description_source) + "</div><p>" + esc(col.description || "") + "</p></div>");
    if (col.samples && col.samples.length) {
      blocks.push('<div class="detail-block"><h5>Valores de ejemplo</h5><div class="samples">' +
        col.samples.map(function (s) { return '<span class="sample" title="' + esc(s) + '">' + esc(s) + "</span>"; }).join("") +
        "</div></div>");
    }
    if (col.comment) {
      blocks.push('<div class="detail-block"><h5>Comentario original de la columna</h5><p>' + esc(col.comment) + "</p></div>");
    }
    return '<div class="col-detail-grid">' + blocks.join("") + "</div>";
  }

  function renderColumnList() {
    var t = state.drawerTable;
    if (!t) return;
    var list = t.columns.filter(columnMatches);
    $("#columnList").innerHTML = list.map(columnRow).join("");
    $("#columnEmpty").classList.toggle("hidden", list.length > 0);
    $$("#columnList .col-row").forEach(function (row) {
      var main = $(".col-main", row);
      main.addEventListener("click", function () { toggleColumn(row); });
    });
  }

  function toggleColumn(row) {
    var name = row.dataset.col;
    var open = !row.classList.contains("open");
    row.classList.toggle("open", open);
    $(".col-main", row).setAttribute("aria-expanded", open ? "true" : "false");
    state.openColumns[name] = open;
  }

  function expandColumn(row) {
    row.classList.add("open");
    var btn = $(".col-main", row);
    if (btn) btn.setAttribute("aria-expanded", "true");
    state.openColumns[row.dataset.col] = true;
  }

  function relationCard(r, compact) {
    var opt = r.optional ? badge("Opcional", "opt", "○") : badge("Obligatoria", "req", "●");
    return '<article class="rel-card" role="button" tabindex="0" data-rel="' + esc(r.id) + '" aria-label="Ver relacion en el diagrama">' +
      '<div class="rel-head"><span class="rel-kind">' + esc(r.kind_label) + "</span>" + opt + "</div>" +
      '<div class="rel-route"><span class="rel-chip child">' + esc(r.from) + '</span><span class="rel-arrow">→</span>' +
      '<span class="rel-chip parent">' + esc(r.to) + "</span></div>" +
      '<p class="rel-col-line">' + esc(r.from_column) + " → " + esc(r.to_column) + "</p>" +
      (compact ? "" : '<p class="rel-explain">' + esc(r.explanation) + "</p>") +
      '<div class="rel-rules"><span class="rule-tag">ON UPDATE ' + esc(r.on_update) + '</span><span class="rule-tag">ON DELETE ' +
      esc(r.on_delete) + '</span><span class="rule-tag">' + esc(r.name) + "</span></div></article>";
  }

  function renderDrawerRelations(t) {
    if (t.is_view) {
      var bases = (t.base_tables || []).map(function (b) { return "<code>" + esc(b) + "</code>"; }).join("") ||
        '<span class="small muted">La definicion no expone tablas base en Information Schema.</span>';
      return '<div class="view-note"><span class="big">👁️</span><div><b>Una vista no guarda filas ni llaves propias.</b>' +
        "<p>Su contenido se calcula al consultarla. Estas son las tablas o vistas que alimentan su definicion:</p>" +
        '<div class="chip-list">' + bases + "</div></div></div>";
    }
    var out = t.relationships_out.map(function (r) { return relationCard(r, false); }).join("");
    var inn = t.relationships_in.map(function (r) { return relationCard(r, false); }).join("");
    if (!out && !inn) return '<div class="empty"><span class="big">🔗</span><b>Esta tabla no tiene relaciones</b><br>No se encontraron llaves foraneas de entrada ni de salida.</div>';
    return (out ? '<h3 class="mt-0" style="font-size:13px">Relaciones que salen de ' + esc(t.name) + " (" + t.relationships_out.length + ")</h3>" +
      '<p class="small muted" style="margin:3px 0 10px">La tabla guarda la llave foranea y apunta a otra tabla.</p>' + out : "") +
      (inn ? '<h3 class="' + (out ? "mt-20" : "mt-0") + '" style="font-size:13px">Relaciones que llegan a ' + esc(t.name) + " (" + t.relationships_in.length + ")</h3>" +
        '<p class="small muted" style="margin:3px 0 10px">Otras tablas guardan el identificador de esta tabla.</p>' + inn : "");
  }

  function renderViewPreview(t) {
    if (!t.is_view || !t.preview || !t.preview.rows || !t.preview.rows.length) return "";
    var cols = t.preview.columns;
    return '<div class="view-preview-block"><div class="section-head" style="margin:0 0 10px"><div>' +
      '<h3 style="margin:0;font-size:13px">Vista previa real · ' + t.preview.rows.length + ' filas</h3>' +
      '<p class="small muted" style="margin:2px 0 0">Datos devueltos por <code>' + esc(t.name) +
      "</code> al generar este diccionario. La tabla completa tiene " + t.columns.length + " columnas.</p></div></div>" +
      '<div class="view-preview-wrap"><table class="view-preview"><thead><tr>' +
      cols.map(function (c) { return "<th>" + esc(c.label) + '<small>' + esc(c.name) + "</small></th>"; }).join("") +
      "</tr></thead><tbody>" + t.preview.rows.map(function (row) {
        return "<tr>" + row.map(function (value) {
          return "<td>" + (value === null || value === undefined ? '<span class="faint">—</span>' : esc(value)) + "</td>";
        }).join("") + "</tr>";
      }).join("") + "</tbody></table></div></div>";
  }

  function bindDrawerRelations() {
    $$("#drawerRelations .rel-card").forEach(function (card) {
      var open = function () {
        var rel = RELS.find(function (r) { return r.id === card.dataset.rel; });
        closeDrawer();
        showView("diagram");
        setTimeout(function () { selectRelation(rel); }, 120);
      };
      card.addEventListener("click", open);
      card.addEventListener("keydown", function (e) { if (e.key === "Enter" || e.key === " ") { e.preventDefault(); open(); } });
    });
  }

  function renderTechnical(t) {
    if (t.is_view) {
      var bases = (t.base_tables || []).map(function (b) { return "<code>" + esc(b) + "</code>"; }).join("") ||
        '<span class="small muted">No disponible.</span>';
      var check = t.check_option && t.check_option !== "NONE"
        ? '<div class="detail-block"><h5>Check option</h5><p>' + esc(t.check_option) + "</p></div>" : "";
      return '<div class="grid grid-2">' +
        '<div class="detail-block"><h5>Tipo de objeto</h5><p>Vista de consulta · solo lectura</p></div>' +
        '<div class="detail-block"><h5>Actualizable</h5><p>' + esc(t.is_updatable === "YES" ? "Si" : "No") + "</p></div>" +
        '<div class="detail-block"><h5>Seguridad</h5><p>' + esc(t.security_type || "?") + "</p></div>" +
        '<div class="detail-block"><h5>Definer</h5><p><code>' + esc(t.definer || "?") + "</code></p></div>" +
        '<div class="detail-block"><h5>Tablas o vistas base</h5><div class="chip-list">' + bases + "</div></div>" +
        '<div class="detail-block"><h5>Conteo real</h5><p>' + fmt(t.row_count) +
        " registros leidos con COUNT(*) al generar este diccionario.</p></div>" + check + "</div>" +
        '<div class="section-head" style="margin:22px 0 10px"><div><h3 style="margin:0;font-size:13px">Definicion SQL</h3>' +
        '<p class="small muted" style="margin:2px 0 0">Consulta que MySQL conserva para esta vista.</p></div></div>' +
        '<pre class="view-sql">' + esc(t.definition || "Sin definicion disponible.") + "</pre>" +
        '<div class="section-head" style="margin:22px 0 10px"><div><h3 style="margin:0;font-size:13px">Consulta de ejemplo</h3>' +
        '<p class="small muted" style="margin:2px 0 0">Forma recomendada de leer la vista desde db_test_doc.</p></div></div>' +
        '<pre class="view-sql">' + esc(t.query || "") + "</pre>";
    }
    var idx = t.indexes.map(function (i) {
      return '<div class="col-row" style="padding:10px 12px"><div class="flex between wrap gap-6">' +
        '<code>' + esc(i.name) + "</code>" + (i.unique ? badge("UNIQUE", "uk", "🔎") : badge("INDEX", "", "⚡")) + "</div>" +
        '<div class="chip-list" style="margin-top:6px">' + i.columns.map(function (c) { return "<code>" + esc(c) + "</code>"; }).join("") +
        "</div></div>";
    }).join("") || '<p class="small muted">Sin indices registrados.</p>';

    var fks = t.foreign_keys.map(function (fk) {
      return '<div class="col-row" style="padding:10px 12px"><code>' + esc(fk.column) + "</code> → <code>" +
        esc(fk.ref_table) + "." + esc(fk.ref_column) + '</code><div class="rel-rules" style="margin-top:6px">' +
        '<span class="rule-tag">' + esc(fk.constraint) + '</span><span class="rule-tag">ON UPDATE ' + esc(fk.on_update) +
        '</span><span class="rule-tag">ON DELETE ' + esc(fk.on_delete) + "</span></div></div>";
    }).join("") || '<p class="small muted">Sin llaves foraneas.</p>';

    var trg = t.triggers.map(function (x) {
      return '<span class="badge type" title="' + esc(x.timing + " " + x.event) + '">⚡ ' + esc(x.timing + " " + x.event) + " · " + esc(x.name) + "</span>";
    }).join(" ") || '<span class="small muted">Sin triggers propios.</span>';

    return '<div class="grid grid-2">' +
      '<div class="detail-block"><h5>Motor y cotejamiento</h5><p>' + esc(t.engine || "?") + " · " + esc(t.collation || "?") + "</p></div>" +
      '<div class="detail-block"><h5>Llave primaria</h5><p>' + (t.primary_key.length ? "<code>" + esc(t.primary_key.join(", ")) + "</code>" : "Sin llave primaria") + "</p></div>" +
      '<div class="detail-block"><h5>Vista de trazabilidad</h5><p>' + (t.trace_view ? "<code>" + esc(t.trace_view) + "</code>" : "No se encontro una vista asociada.") + "</p></div>" +
      '<div class="detail-block"><h5>Conteo real</h5><p>' + fmt(t.row_count) + " registros leidos con COUNT(*).</p></div></div>" +
      '<div class="section-head" style="margin:22px 0 10px"><div><h3 style="margin:0;font-size:13px">Indices (' + t.indexes.length + ")</h3>" +
      '<p class="small muted" style="margin:2px 0 0">Estructuras que aceleran las busquedas y garantizan unicidad.</p></div></div>' +
      '<div class="col-list">' + idx + "</div>" +
      '<div class="section-head" style="margin:22px 0 10px"><div><h3 style="margin:0;font-size:13px">Llaves foraneas (' + t.foreign_keys.length + ")</h3></div></div>" +
      '<div class="col-list">' + fks + "</div>" +
      '<div class="section-head" style="margin:22px 0 10px"><div><h3 style="margin:0;font-size:13px">Triggers (' + t.triggers.length + ")</h3></div></div>" +
      '<div class="flex wrap gap-6">' + trg + "</div>" +
      (t.comment ? '<div class="section-head" style="margin:22px 0 10px"><div><h3 style="margin:0;font-size:13px">Comentario de la tabla</h3></div></div><div class="detail-block"><p>' + esc(t.comment) + "</p></div>" : "");
  }

  /* ------------------------------------------------------------- relaciones */
  function renderRelFilters() {
    var sel = $("#relTableFilter");
    sel.innerHTML = '<option value="all">Todas las tablas</option>' + TABLES.map(function (t) {
      return '<option value="' + esc(t.name) + '">' + esc(t.name) + " · " + esc(t.friendly) + "</option>";
    }).join("");
    sel.value = state.relTable;
  }

  function renderRelations() {
    var q = norm(state.relQuery);
    var list = RELS.filter(function (r) {
      if (state.relKind !== "all" && r.kind !== state.relKind) return false;
      if (state.relTable !== "all" && r.from !== state.relTable && r.to !== state.relTable) return false;
      if (!q) return true;
      return norm([r.name, r.from, r.from_column, r.to, r.to_column, r.explanation, r.kind_label,
        r.from_label, r.to_label].join(" ")).indexOf(q) !== -1;
    });
    $("#relationGrid").innerHTML = list.map(function (r) { return relationCard(r, false); }).join("");
    $$("#relationGrid .rel-card").forEach(function (card) {
      var open = function () {
        var rel = RELS.find(function (r) { return r.id === card.dataset.rel; });
        showView("diagram");
        setTimeout(function () { selectRelation(rel); }, 120);
      };
      card.addEventListener("click", open);
      card.addEventListener("keydown", function (e) { if (e.key === "Enter" || e.key === " ") { e.preventDefault(); open(); } });
    });
    $("#relationEmpty").classList.toggle("hidden", list.length > 0);
    $("#relResultLine").innerHTML = "Mostrando <b>" + list.length + "</b> de <b>" + RELS.length + "</b> relaciones";
    $("#relSearchClear").classList.toggle("hidden", !state.relQuery);
  }

  /* --------------------------------------------------------------- diagrama */
  var SVG_NS = "http://www.w3.org/2000/svg";
  var svg, viewport, edgeLayer, entityLayer, laneLayer;
  var dragState = null;

  function svgEl(name, attrs) {
    var node = document.createElementNS(SVG_NS, name);
    if (attrs) Object.keys(attrs).forEach(function (k) { node.setAttribute(k, attrs[k]); });
    return node;
  }

  function resetPositions() {
    state.positions = {};
    Object.keys(DATA.layout.positions).forEach(function (name) {
      var p = DATA.layout.positions[name];
      state.positions[name] = { x: p.x, y: p.y, w: p.w, h: p.h, lane: p.lane, color: p.color };
    });
  }

  function initDiagram() {
    svg = $("#erd");
    if (!svg) return;
    svg.innerHTML = "";
    var defs = svgEl("defs");
    defs.innerHTML =
      '<filter id="glow" x="-30%" y="-30%" width="160%" height="160%">' +
      '<feGaussianBlur stdDeviation="3" result="b"/><feMerge><feMergeNode in="b"/><feMergeNode in="SourceGraphic"/></feMerge></filter>' +
      '<marker id="arrow" viewBox="0 0 10 10" refX="9" refY="5" markerWidth="7" markerHeight="7" orient="auto-start-reverse">' +
      '<path d="M0 0L10 5L0 10z" fill="currentColor"/></marker>';
    svg.appendChild(defs);

    laneLayer = svgEl("g", { "class": "lane-layer" });
    edgeLayer = svgEl("g", { "class": "edge-layer" });
    entityLayer = svgEl("g", { "class": "entity-layer" });
    viewport = svgEl("g", { "class": "viewport" });
    viewport.appendChild(laneLayer);
    viewport.appendChild(edgeLayer);
    viewport.appendChild(entityLayer);
    svg.appendChild(viewport);

    renderLanes();
    renderEdges();
    renderEntities();
    renderDiagramLegend();
    applyTransform();

    svg.addEventListener("wheel", onWheel, { passive: false });
    svg.addEventListener("pointerdown", onSvgPointerDown);
    svg.addEventListener("pointermove", onSvgPointerMove);
    svg.addEventListener("pointerup", onSvgPointerUp);
    svg.addEventListener("pointercancel", onSvgPointerUp);
    svg.addEventListener("click", function (e) {
      if (e.target === svg || e.target === viewport || e.target === laneLayer) clearSelection();
    });
  }

  function renderLanes() {
    laneLayer.innerHTML = "";
    DATA.domains.forEach(function (d) {
      var members = d.tables.map(function (name) { return state.positions[name]; }).filter(Boolean);
      if (!members.length) return;
      var x = Math.min.apply(null, members.map(function (p) { return p.x; })) - 18;
      var y = Math.min.apply(null, members.map(function (p) { return p.y; })) - 52;
      var right = Math.max.apply(null, members.map(function (p) { return p.x + p.w; })) + 18;
      var bottom = Math.max.apply(null, members.map(function (p) { return p.y + p.h; })) + 18;
      laneLayer.appendChild(svgEl("rect", {
        x: x, y: y, width: right - x, height: bottom - y, rx: 20,
        fill: d.color, "fill-opacity": 0.035, stroke: d.color, "stroke-opacity": 0.16, "stroke-dasharray": "4 8"
      }));
      var label = svgEl("text", { x: x + 14, y: y + 24, "class": "lane-label", fill: d.color, "fill-opacity": 0.85 });
      label.textContent = d.icon + "  " + d.name.toUpperCase();
      laneLayer.appendChild(label);
      laneLayer.appendChild(svgEl("line", {
        x1: x + 14, y1: y + 34, x2: right - 14, y2: y + 34,
        stroke: d.color, "stroke-opacity": 0.25, "stroke-dasharray": "3 7"
      }));
    });
  }

  function edgeGeometry(r) {
    var a = state.positions[r.from];
    var b = state.positions[r.to];
    if (!a || !b) return null;
    var ax, ay, bx, by, c1x, c1y, c2x, c2y;
    if (r.kind === "self") {
      ax = a.x + a.w; ay = a.y + a.h * 0.38;
      bx = a.x + a.w; by = a.y + a.h * 0.62;
      return { d: "M" + ax + " " + ay + " C" + (ax + 56) + " " + (ay - 6) + "," + (bx + 56) + " " + (by + 6) + "," + bx + " " + by, mx: ax + 44, my: (ay + by) / 2 };
    }
    if (a.x + a.w <= b.x) {
      ax = a.x + a.w; bx = b.x;
    } else if (b.x + b.w <= a.x) {
      ax = a.x; bx = b.x + b.w;
    } else {
      ax = a.x + a.w; bx = b.x + b.w;
      ay = a.y + a.h * 0.35; by = b.y + b.h * 0.35;
      return { d: "M" + ax + " " + ay + " C" + (ax + 50) + " " + ay + "," + (bx + 50) + " " + by + "," + bx + " " + by, mx: ax + 40, my: (ay + by) / 2 };
    }
    ay = a.y + a.h * 0.42;
    by = b.y + b.h * 0.42;
    var dx = Math.abs(bx - ax);
    var bend = Math.max(46, dx * 0.42);
    var dir = bx > ax ? 1 : -1;
    c1x = ax + bend * dir; c1y = ay;
    c2x = bx - bend * dir; c2y = by;
    return { d: "M" + ax + " " + ay + " C" + c1x + " " + c1y + "," + c2x + " " + c2y + "," + bx + " " + by, mx: (ax + bx) / 2, my: (ay + by) / 2 };
  }

  function renderEdges() {
    edgeLayer.innerHTML = "";
    RELS.forEach(function (r) {
      var g = edgeGeometry(r);
      if (!g) return;
      var path = svgEl("path", { d: g.d, "class": "edge", "data-rel": r.id });
      path.style.color = "var(--faint)";
      edgeLayer.appendChild(path);
      var hit = svgEl("path", {
        d: g.d, "class": "edge-hit", "data-rel": r.id,
        fill: "none", stroke: "transparent", "stroke-width": 14, "pointer-events": "stroke"
      });
      hit.style.cursor = "pointer";
      edgeLayer.appendChild(hit);
      var label = svgEl("text", { x: g.mx, y: g.my - 5, "class": "edge-label", "text-anchor": "middle" });
      label.textContent = r.from_column + " → " + r.to_column;
      edgeLayer.appendChild(label);
      [path, hit].forEach(function (node) {
        node.addEventListener("mouseenter", function () {
          path.classList.add("hot");
          label.classList.add("show");
        });
        node.addEventListener("mouseleave", function () {
          if (state.selectedRel !== r.id) path.classList.remove("hot");
          label.classList.remove("show");
        });
        node.addEventListener("click", function (e) {
          e.stopPropagation();
          selectRelation(r);
        });
      });
    });
  }

  function renderEntities() {
    entityLayer.innerHTML = "";
    TABLES.forEach(function (t) {
      var p = state.positions[t.name];
      if (!p) return;
      var g = svgEl("g", {
        "class": "entity", "data-table": t.name, "transform": "translate(" + p.x + "," + p.y + ")",
        "tabindex": "0", "role": "button", "aria-label": "Tabla " + t.name + ", " + t.friendly
      });
      g.style.setProperty("--entity-color", p.color || domainColor(t.domain));
      g.appendChild(svgEl("rect", { "class": "box", x: 0, y: 0, width: p.w, height: p.h, rx: 11 }));
      g.appendChild(svgEl("rect", { "class": "head", x: 0, y: 0, width: p.w, height: CARD.head, rx: 11 }));
      g.appendChild(svgEl("rect", { "class": "accent-bar", x: 0, y: 0, width: 4, height: p.h, rx: 2 }));
      var title = svgEl("text", { "class": "title", x: 13, y: 21 });
      title.textContent = t.name;
      g.appendChild(title);
      var sub = svgEl("text", { "class": "subtitle", x: 13, y: 36 });
      sub.textContent = fmt(t.row_count) + " registros · " + t.columns.length + " columnas · " + t.domain;
      g.appendChild(sub);
      g.appendChild(svgEl("line", { x1: 0, y1: CARD.head, x2: p.w, y2: CARD.head, stroke: "var(--border-strong)", "stroke-width": 1 }));

      t.columns.forEach(function (c, i) {
        var y = CARD.head + 4 + i * CARD.row;
        if (y + CARD.row > p.h) return;
        var name = svgEl("text", { "class": "attr-name", x: 13, y: y + 11 });
        name.textContent = c.name;
        g.appendChild(name);
        var key = c.is_pk ? "PK" : c.is_fk ? "FK" : c.is_unique ? "UK" : "";
        if (key) {
          var k = svgEl("text", { "class": "key-" + key.toLowerCase(), x: 13 + Math.min(176, c.name.length * 5.1 + 10), y: y + 11 });
          k.textContent = key;
          g.appendChild(k);
        }
        var type = svgEl("text", { "class": "attr-type", x: p.w - 13, y: y + 11, "text-anchor": "end" });
        type.textContent = c.type.length > 26 ? c.type.slice(0, 25) + "…" : c.type;
        g.appendChild(type);
      });

      g.addEventListener("pointerdown", onEntityPointerDown);
      g.addEventListener("click", function (e) {
        e.stopPropagation();
        selectEntity(t.name);
      });
      g.addEventListener("keydown", function (e) {
        if (e.key === "Enter" || e.key === " ") { e.preventDefault(); selectEntity(t.name); }
      });
      g.addEventListener("dblclick", function (e) { e.stopPropagation(); openDrawer(t.name); });
      entityLayer.appendChild(g);
    });
  }

  function renderDiagramLegend() {
    var items = DATA.domains.map(function (d) {
      return '<span class="lg"><i style="background:' + esc(d.color) + '"></i>' + esc(d.name) + "</span>";
    }).join("");
    items += '<span class="lg"><i style="background:var(--accent);height:2px;border-radius:0"></i>Relacion 1:N</span>' +
      '<span class="lg"><i style="background:var(--accent-2);height:2px;border-radius:0"></i>Relacion 1:1</span>' +
      '<span class="lg"><i style="background:var(--gold);height:2px;border-radius:0"></i>Jerarquia</span>';
    $("#diagramLegend").innerHTML = items;
  }

  function applyTransform() {
    if (!viewport) return;
    var t = state.transform;
    viewport.setAttribute("transform", "translate(" + t.x + " " + t.y + ") scale(" + t.k + ")");
  }

  function screenPoint(e) {
    var rect = svg.getBoundingClientRect();
    return { x: e.clientX - rect.left, y: e.clientY - rect.top };
  }

  function onWheel(e) {
    e.preventDefault();
    var pt = screenPoint(e);
    var t = state.transform;
    var worldX = (pt.x - t.x) / t.k;
    var worldY = (pt.y - t.y) / t.k;
    var factor = Math.exp(-e.deltaY * 0.0014);
    var next = Math.min(3, Math.max(0.16, t.k * factor));
    state.transform = {
      k: next,
      x: pt.x - worldX * next,
      y: pt.y - worldY * next
    };
    applyTransform();
  }

  function onSvgPointerDown(e) {
    if (e.button !== 0) return;
    if (e.target.closest(".entity") || e.target.closest(".edge") || e.target.closest(".edge-hit")) return;
    dragState = { mode: "pan", startX: e.clientX, startY: e.clientY, tx: state.transform.x, ty: state.transform.y };
    svg.classList.add("panning");
    svg.setPointerCapture(e.pointerId);
  }

  function onEntityPointerDown(e) {
    if (e.button !== 0) return;
    e.stopPropagation();
    var g = e.currentTarget;
    var name = g.dataset.table;
    var p = state.positions[name];
    if (!p) return;
    var t = state.transform;
    dragState = {
      mode: "entity", name: name, g: g, pointerId: e.pointerId,
      startX: e.clientX, startY: e.clientY,
      ox: p.x, oy: p.y,
      worldStartX: (screenPoint(e).x - t.x) / t.k,
      worldStartY: (screenPoint(e).y - t.y) / t.k
    };
    svg.setPointerCapture(e.pointerId);
    svg.classList.add("panning");
    e.preventDefault();
  }

  function onSvgPointerMove(e) {
    if (!dragState) return;
    if (dragState.mode === "pan") {
      state.transform.x = dragState.tx + (e.clientX - dragState.startX);
      state.transform.y = dragState.ty + (e.clientY - dragState.startY);
      applyTransform();
      return;
    }
    var t = state.transform;
    var pt = screenPoint(e);
    var wx = (pt.x - t.x) / t.k;
    var wy = (pt.y - t.y) / t.k;
    var p = state.positions[dragState.name];
    p.x = dragState.ox + (wx - dragState.worldStartX);
    p.y = dragState.oy + (wy - dragState.worldStartY);
    dragState.g.setAttribute("transform", "translate(" + p.x + "," + p.y + ")");
    renderEdges();
    if (state.selectedRel) {
      var edge = edgeLayer.querySelector('.edge[data-rel="' + state.selectedRel + '"]');
      if (edge) edge.classList.add("sel");
    }
    if (state.selected) applyEntityFocus(state.selected);
  }

  function onSvgPointerUp() {
    if (!dragState) return;
    var moved = dragState.mode === "entity";
    dragState = null;
    svg.classList.remove("panning");
    if (moved) {
      // Recalcular carriles y bordes tras mover una tabla.
      renderLanes();
      renderEdges();
      renderEntities();
      applySelectionClasses();
    }
  }

  function fitDiagram(animate) {
    if (!svg || !svg.clientWidth) return;
    var pad = 70;
    var bounds = { minX: Infinity, minY: Infinity, maxX: -Infinity, maxY: -Infinity };
    Object.keys(state.positions).forEach(function (name) {
      var p = state.positions[name];
      bounds.minX = Math.min(bounds.minX, p.x);
      bounds.minY = Math.min(bounds.minY, p.y);
      bounds.maxX = Math.max(bounds.maxX, p.x + p.w);
      bounds.maxY = Math.max(bounds.maxY, p.y + p.h);
    });
    if (!isFinite(bounds.minX)) return;
    bounds.minY -= 50;
    var w = bounds.maxX - bounds.minX + pad * 2;
    var h = bounds.maxY - bounds.minY + pad * 2;
    var k = Math.min((svg.clientWidth - 20) / w, (svg.clientHeight - 20) / h, 1.15);
    k = Math.max(0.16, k);
    state.transform = {
      k: k,
      x: (svg.clientWidth - (bounds.maxX - bounds.minX) * k) / 2 - bounds.minX * k,
      y: (svg.clientHeight - (bounds.maxY - bounds.minY) * k) / 2 - bounds.minY * k
    };
    applyTransform();
    if (animate) {
      viewport.style.transition = "transform 240ms cubic-bezier(.22,1,.36,1)";
      setTimeout(function () { viewport.style.transition = ""; }, 260);
    }
  }

  function zoomBy(factor) {
    if (!svg) return;
    var t = state.transform;
    var cx = svg.clientWidth / 2;
    var cy = svg.clientHeight / 2;
    var worldX = (cx - t.x) / t.k;
    var worldY = (cy - t.y) / t.k;
    var next = Math.min(3, Math.max(0.16, t.k * factor));
    state.transform = { k: next, x: cx - worldX * next, y: cy - worldY * next };
    applyTransform();
  }

  function clearSelection() {
    state.selected = null;
    state.selectedRel = null;
    $("#diagramSide").classList.remove("open");
    applySelectionClasses();
  }

  function applySelectionClasses() {
    $$("#erd .entity").forEach(function (g) {
      g.classList.remove("sel", "dim", "focus");
    });
    $$("#erd .edge").forEach(function (p) {
      p.classList.remove("sel", "dim", "hot");
    });
    if (state.selectedRel) {
      var rel = RELS.find(function (r) { return r.id === state.selectedRel; });
      var edge = edgeLayer.querySelector('.edge[data-rel="' + state.selectedRel + '"]');
      if (edge) edge.classList.add("sel");
      if (rel) {
        $$("#erd .entity").forEach(function (g) {
          var n = g.dataset.table;
          g.classList.toggle("focus", n === rel.from || n === rel.to);
          g.classList.toggle("dim", n !== rel.from && n !== rel.to);
        });
        $$("#erd .edge").forEach(function (p) {
          if (p.dataset.rel !== state.selectedRel) p.classList.add("dim");
        });
      }
      return;
    }
    if (state.selected) {
      var t = BY_NAME[state.selected];
      var related = {};
      t.relationships_in.concat(t.relationships_out).forEach(function (r) {
        related[r.from] = true;
        related[r.to] = true;
      });
      $$("#erd .entity").forEach(function (g) {
        var n = g.dataset.table;
        g.classList.toggle("sel", n === state.selected);
        g.classList.toggle("focus", n !== state.selected && related[n]);
        g.classList.toggle("dim", n !== state.selected && !related[n]);
      });
      $$("#erd .edge").forEach(function (p) {
        var r = RELS.find(function (x) { return x.id === p.dataset.rel; });
        var on = r && (r.from === state.selected || r.to === state.selected);
        p.classList.toggle("dim", !on);
        p.classList.toggle("hot", !!on);
      });
      return;
    }
    if (state.diagramQuery) applyDiagramSearch(state.diagramQuery);
  }

  function selectEntity(name) {
    var t = BY_NAME[name];
    if (!t) return;
    state.selected = name;
    state.selectedRel = null;
    applySelectionClasses();
    var rels = t.relationships_in.concat(t.relationships_out);
    var html = '<div class="diagram-side-head"><div><h4>' + esc(t.name) + "</h4><p>" + esc(t.friendly) +
      " · " + esc(t.domain) + '</p></div><button class="icon-btn diagram-close" type="button" id="diagramSideClose" aria-label="Cerrar panel">' +
      '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"><path d="M6 6l12 12M18 6L6 18"/></svg></button></div>' +
      '<div class="diagram-side-body"><p>' + esc(t.description || t.purpose) + "</p>" +
      '<div class="flex wrap gap-6" style="margin:10px 0">' + badge(fmt(t.row_count) + " registros", "", "📄") +
      badge(t.columns.length + " columnas", "", "📋") + badge(t.fk_count + " FK", "fk", "🔗") + "</div>" +
      '<h5>Llave primaria</h5><p><code>' + esc(t.primary_key.join(", ") || "Sin PK") + "</code></p>" +
      '<h5>Relaciones (' + rels.length + ")</h5>" +
      (rels.length ? rels.map(function (r) {
        return '<div class="rel-mini"><code>' + esc(r.from) + "." + esc(r.from_column) + "</code> → <code>" +
          esc(r.to) + "." + esc(r.to_column) + "</code><br>" + esc(r.kind_label) + "</div>";
      }).join("") : '<p class="small muted">Sin relaciones.</p>') +
      '<button class="filter-chip" type="button" id="diagramOpenDrawer" style="margin-top:8px">Abrir ficha completa →</button>' +
      "</div>";
    var side = $("#diagramSide");
    side.innerHTML = html;
    side.classList.add("open");
    $("#diagramSideClose").addEventListener("click", function () { side.classList.remove("open"); });
    $("#diagramOpenDrawer").addEventListener("click", function () { openDrawer(t.name); });
  }

  function selectRelation(rel) {
    if (!rel) return;
    state.selectedRel = rel.id;
    state.selected = null;
    applySelectionClasses();
    var col = BY_NAME[rel.from].columns.find(function (c) { return c.name === rel.from_column; }) || {};
    var html = '<div class="diagram-side-head"><div><h4>' + esc(rel.from) + " → " + esc(rel.to) + "</h4><p>" +
      esc(rel.kind_label) + " · " + (rel.optional ? "opcional" : "obligatoria") +
      '</p></div><button class="icon-btn diagram-close" type="button" id="diagramSideClose" aria-label="Cerrar panel">' +
      '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"><path d="M6 6l12 12M18 6L6 18"/></svg></button></div>' +
      '<div class="diagram-side-body"><p>' + esc(rel.explanation) + "</p>" +
      '<h5>Campo que conecta</h5><p><code>' + esc(rel.from) + "." + esc(rel.from_column) + "</code> → <code>" +
      esc(rel.to) + "." + esc(rel.to_column) + "</code></p>" +
      '<h5>Reglas referenciales</h5><div class="flex wrap gap-6">' +
      '<span class="rule-tag">ON UPDATE ' + esc(rel.on_update) + '</span><span class="rule-tag">ON DELETE ' + esc(rel.on_delete) +
      '</span><span class="rule-tag">' + esc(rel.name) + "</span></div>" +
      '<h5>Descripcion del campo</h5><p>' + esc(col.description || "Sin descripcion adicional.") + "</p>" +
      '<div class="flex wrap gap-6" style="margin-top:10px">' +
      '<button class="filter-chip" type="button" data-side-table="' + esc(rel.from) + '">' + esc(rel.from) + "</button>" +
      '<button class="filter-chip" type="button" data-side-table="' + esc(rel.to) + '">' + esc(rel.to) + "</button></div>" +
      "</div>";
    var side = $("#diagramSide");
    side.innerHTML = html;
    side.classList.add("open");
    $("#diagramSideClose").addEventListener("click", function () { side.classList.remove("open"); });
    $$("#diagramSide [data-side-table]").forEach(function (b) {
      b.addEventListener("click", function () { openDrawer(b.dataset.sideTable); });
    });
  }

  function applyDiagramSearch(query) {
    var q = norm(query);
    if (!q) {
      $$("#erd .entity").forEach(function (g) { g.classList.remove("dim", "focus"); });
      return;
    }
    var hits = 0;
    $$("#erd .entity").forEach(function (g) {
      var t = BY_NAME[g.dataset.table];
      var hay = tableHaystack(t);
      var on = hay.indexOf(q) !== -1;
      g.classList.toggle("focus", on);
      g.classList.toggle("dim", !on);
      if (on) hits++;
    });
    return hits;
  }

  /* ---------------------------------------------------------------- glosario */
  function renderGlossary() {
    $("#glossaryGrid").innerHTML = DATA.glossary.map(function (g) {
      return '<div class="gloss-card" role="button" tabindex="0" data-gloss="' + esc(g.technical) + '" title="Clic para copiar el termino tecnico">' +
        '<div class="gloss-top"><span class="gloss-icon" aria-hidden="true">' + esc(g.icon) + "</span>" +
        "<div><h4>" + esc(g.term) + '</h4><span class="gloss-tech">' + esc(g.technical) + "</span></div></div>" +
        "<p>" + esc(g.description) + "</p>" +
        '<div class="simple"><b>En palabras simples:</b> ' + esc(g.simple) + "</div></div>";
    }).join("");
    $$("#glossaryGrid .gloss-card").forEach(function (card) {
      var copy = function () { copyText(card.dataset.gloss); };
      card.addEventListener("click", copy);
      card.addEventListener("keydown", function (e) { if (e.key === "Enter" || e.key === " ") { e.preventDefault(); copy(); } });
    });
    renderObjects();
  }

  function renderObjects() {
    var o = DATA.objects;
    var group = function (title, icon, items) {
      var chips = items.map(function (x) { return '<span class="obj-chip">' + esc(x) + "</span>"; }).join("");
      return '<details class="obj-details"><summary><span>' + icon + " " + esc(title) + '</span><b>' + items.length +
        "</b></summary><div class=\"obj-chips\">" + (chips || '<span class="small muted">Sin elementos.</span>') + "</div></details>";
    };
    var triggers = o.triggers.map(function (t) { return t.name + " · " + t.timing + " " + t.event + " · " + t.table; });
    var routines = o.routines.map(function (r) { return r.name + " (" + r.type.toLowerCase() + ")"; });
    var events = o.events.map(function (e) { return e.name + (e.status ? " · " + e.status : "") + (e.interval ? " · " + e.interval : ""); });
    $("#objectsPanel").innerHTML =
      group("Vistas", "👁️", o.views) +
      group("Triggers", "⚡", triggers) +
      group("Procedimientos y funciones", "⚙️", routines) +
      group("Eventos", "🕒", events);
  }

  /* ---------------------------------------------------------------- paleta */
  var paletteIndex = null;
  function buildPaletteIndex() {
    if (paletteIndex) return paletteIndex;
    paletteIndex = [];
    TABLES.forEach(function (t) {
      paletteIndex.push({
        group: "Tablas", icon: "🗂️", title: t.name,
        sub: t.friendly + " · " + fmt(t.row_count) + " registros", badgeText: t.domain,
        hay: norm(t.name + " " + t.friendly + " " + t.domain + " " + (t.description || "")),
        action: function () { closePalette(); openDrawer(t.name); }
      });
      t.columns.forEach(function (c) {
        paletteIndex.push({
          group: "Columnas", icon: typeInfo(c.category).emoji, title: t.name + "." + c.name,
          sub: c.description || "", badgeText: c.type,
          hay: norm(t.name + " " + c.name + " " + c.type + " " + (c.description || "") + " " + (c.category_label || "")),
          action: function () { closePalette(); openDrawer(t.name, c.name); }
        });
      });
    });
    VIEWS.forEach(function (v) {
      paletteIndex.push({
        group: "Vistas", icon: v.icon || "👁️", title: v.name,
        sub: v.friendly + " · " + fmt(v.row_count) + " filas · " + v.columns.length + " columnas",
        badgeText: "Vista",
        hay: norm(v.name + " " + v.friendly + " " + v.description + " " + (v.base_tables || []).join(" ")),
        action: function () { closePalette(); openDrawer(v.name); }
      });
      v.columns.forEach(function (c) {
        paletteIndex.push({
          group: "Columnas", icon: typeInfo(c.category).emoji, title: v.name + "." + c.name,
          sub: c.description || "", badgeText: c.type,
          hay: norm(v.name + " " + c.name + " " + c.type + " " + (c.description || "") + " " + (c.category_label || "")),
          action: function () { closePalette(); openDrawer(v.name, c.name); }
        });
      });
    });
    RELS.forEach(function (r) {
      paletteIndex.push({
        group: "Relaciones", icon: "🔗", title: r.from + "." + r.from_column + " → " + r.to,
        sub: r.kind_label + " · " + r.explanation, badgeText: r.kind_label,
        hay: norm(r.from + " " + r.to + " " + r.from_column + " " + r.to_column + " " + r.explanation + " " + r.name),
        action: function () { closePalette(); showView("diagram"); setTimeout(function () { selectRelation(r); }, 120); }
      });
    });
    DATA.glossary.forEach(function (g) {
      paletteIndex.push({
        group: "Glosario", icon: g.icon, title: g.term,
        sub: g.technical + " · " + g.description, badgeText: "Concepto",
        hay: norm(g.term + " " + g.technical + " " + g.description + " " + g.simple),
        action: function () { closePalette(); copyText(g.technical); }
      });
    });
    return paletteIndex;
  }

  function openPalette() {
    buildPaletteIndex();
    $("#paletteBackdrop").classList.add("open");
    state.paletteIndex = 0;
    var input = $("#paletteInput");
    input.value = "";
    renderPalette("");
    setTimeout(function () { input.focus(); }, 60);
  }

  function closePalette() {
    $("#paletteBackdrop").classList.remove("open");
    $("#paletteInput").value = "";
  }

  function paletteMatches(query) {
    var q = norm(query);
    if (!q) {
      var featured = [];
      var casesView = paletteIndex.find(function (x) { return x.group === "Vistas" && x.title === "vw_casos"; });
      if (casesView) featured.push(casesView);
      TABLES.slice(0, 5).forEach(function (t) {
        featured.push(paletteIndex.find(function (x) { return x.group === "Tablas" && x.title === t.name; }));
      });
      return featured.filter(Boolean);
    }
    var terms = q.split(/\s+/).filter(Boolean);
    var order = { "Vistas": 0, "Tablas": 1, "Columnas": 2, "Relaciones": 3, "Glosario": 4 };
    return paletteIndex.filter(function (item) {
      return terms.every(function (term) { return item.hay.indexOf(term) !== -1; });
    }).sort(function (a, b) {
      return (order[a.group] || 0) - (order[b.group] || 0);
    }).slice(0, 60);
  }

  function renderPalette(query) {
    var items = paletteMatches(query);
    state.paletteItems = items;
    if (state.paletteIndex >= items.length) state.paletteIndex = 0;
    if (!items.length) {
      $("#paletteResults").innerHTML = '<div class="palette-empty">No se encontraron coincidencias.<br>Prueba con el nombre de una tabla, columna o tipo de dato.</div>';
      $("#paletteCount").textContent = "0 resultados";
      return;
    }
    var html = "", lastGroup = null;
    items.forEach(function (item, i) {
      if (item.group !== lastGroup) {
        html += '<div class="result-group-title">' + esc(item.group) + "</div>";
        lastGroup = item.group;
      }
      html += '<button class="result-item' + (i === state.paletteIndex ? " sel" : "") + '" type="button" data-index="' + i + '">' +
        '<span class="ri-icon" aria-hidden="true">' + esc(item.icon) + "</span>" +
        '<span class="ri-copy"><span class="ri-title">' + esc(item.title) + '</span><span class="ri-sub">' + esc(item.sub) + "</span></span>" +
        '<span class="ri-badge badge type">' + esc(item.badgeText) + "</span></button>";
    });
    $("#paletteResults").innerHTML = html;
    $("#paletteCount").textContent = items.length + (items.length === 1 ? " resultado" : " resultados");
    $$("#paletteResults .result-item").forEach(function (b) {
      b.addEventListener("mouseenter", function () {
        state.paletteIndex = Number(b.dataset.index);
        updatePaletteSelection();
      });
      b.addEventListener("click", function () {
        var item = state.paletteItems[Number(b.dataset.index)];
        if (item) item.action();
      });
    });
    updatePaletteSelection();
  }

  function updatePaletteSelection() {
    $$("#paletteResults .result-item").forEach(function (b) {
      b.classList.toggle("sel", Number(b.dataset.index) === state.paletteIndex);
    });
    var current = $('#paletteResults .result-item[data-index="' + state.paletteIndex + '"]');
    if (current) current.scrollIntoView({ block: "nearest" });
  }

  /* --------------------------------------------------------- tema / sidebar */
  function initTheme() {
    var saved = null;
    try { saved = localStorage.getItem("dd-theme"); } catch (e) { saved = null; }
    var theme = saved || "dark";
    document.documentElement.setAttribute("data-theme", theme);
    updateThemeIcon(theme);
    $("#themeToggle").addEventListener("click", function () {
      var next = document.documentElement.getAttribute("data-theme") === "dark" ? "light" : "dark";
      document.documentElement.setAttribute("data-theme", next);
      try { localStorage.setItem("dd-theme", next); } catch (e) { /* sin almacenamiento */ }
      updateThemeIcon(next);
      if (window.matchMedia && window.matchMedia("(prefers-color-scheme: light)").matches) { /* nada */ }
      toast(next === "dark" ? "Tema oscuro activado" : "Tema claro activado");
    });
  }

  function updateThemeIcon(theme) {
    var icon = $("#themeIcon");
    if (!icon) return;
    icon.innerHTML = theme === "dark"
      ? '<circle cx="12" cy="12" r="4.2"/><path d="M12 2.5v2M12 19.5v2M2.5 12h2M19.5 12h2M5.2 5.2l1.4 1.4M17.4 17.4l1.4 1.4M18.8 5.2l-1.4 1.4M6.6 17.4l-1.4 1.4"/>'
      : '<path d="M21 12.8A9 9 0 1 1 11.2 3 7 7 0 0 0 21 12.8z"/>';
    $("#themeToggle").setAttribute("title", theme === "dark" ? "Cambiar a tema claro" : "Cambiar a tema oscuro");
  }

  function closeSidebar() {
    $("#sidebar").classList.remove("open");
    $("#sidebarOverlay").classList.remove("open");
    $("#menuToggle").setAttribute("aria-expanded", "false");
  }

  function initSidebar() {
    $("#menuToggle").addEventListener("click", function () {
      var open = !$("#sidebar").classList.contains("open");
      $("#sidebar").classList.toggle("open", open);
      $("#sidebarOverlay").classList.toggle("open", open);
      $("#menuToggle").setAttribute("aria-expanded", open ? "true" : "false");
    });
    $("#sidebarOverlay").addEventListener("click", closeSidebar);
  }

  /* --------------------------------------------------------------- eventos */
  function initEvents() {
    $$(".nav-btn").forEach(function (btn) {
      btn.addEventListener("click", function () { showView(btn.dataset.view); });
    });
    $$("[data-open-view]").forEach(function (btn) {
      btn.addEventListener("click", function () { showView(btn.dataset.openView); });
    });
    $("#domainsToTables").addEventListener("click", function () { showView("tables"); });
    $("#viewsToCases").addEventListener("click", function () { openDrawer("vw_casos"); });
    $("#relationsToDiagram").addEventListener("click", function () { showView("diagram"); });
    $("#diagramToTables").addEventListener("click", function () { showView("tables"); });
    $("#printBtn").addEventListener("click", function () { window.print(); });

    var tableSearch = $("#tableSearch");
    tableSearch.addEventListener("input", debounce(function () {
      state.tableQuery = tableSearch.value.trim();
      renderTables();
    }, 110));
    $("#tableSearchClear").addEventListener("click", function () {
      tableSearch.value = "";
      state.tableQuery = "";
      renderTables();
      tableSearch.focus();
    });
    $$("[data-tfilter]").forEach(function (btn) {
      btn.addEventListener("click", function () {
        if (btn.dataset.tfilter === "all") state.domainFilter = null;
        setTableFilterVisual(btn.dataset.tfilter);
        renderTables();
      });
    });
    $("#typeFilter").addEventListener("change", function () {
      state.tableType = this.value;
      renderTables();
    });
    $("#clearTableFilters").addEventListener("click", function () {
      state.tableQuery = "";
      state.tfilter = "all";
      state.tableType = "all";
      state.domainFilter = null;
      tableSearch.value = "";
      $("#typeFilter").value = "all";
      setTableFilterVisual("all");
      renderTables();
      toast("Filtros restablecidos");
    });

    $("#relSearch").addEventListener("input", debounce(function () {
      state.relQuery = this.value.trim();
      renderRelations();
    }, 110));
    $("#relSearchClear").addEventListener("click", function () {
      $("#relSearch").value = "";
      state.relQuery = "";
      renderRelations();
    });
    $("#relTableFilter").addEventListener("change", function () {
      state.relTable = this.value;
      renderRelations();
    });
    $$("#relKindFilters [data-rfilter]").forEach(function (btn) {
      btn.addEventListener("click", function () {
        state.relKind = btn.dataset.rfilter;
        $$("#relKindFilters [data-rfilter]").forEach(function (b) { b.classList.toggle("active", b === btn); });
        renderRelations();
      });
    });

    $("#drawerClose").addEventListener("click", closeDrawer);
    $("#drawerBackdrop").addEventListener("click", closeDrawer);
    $$(".tab[data-dtab]").forEach(function (btn) {
      btn.addEventListener("click", function () { selectDrawerTab(btn.dataset.dtab); });
    });
    $("#columnSearch").addEventListener("input", debounce(function () {
      state.colQuery = this.value.trim();
      renderColumnList();
    }, 90));
    $$("#pane-columns [data-cfilter]").forEach(function (btn) {
      btn.addEventListener("click", function () {
        state.colFilter = btn.dataset.cfilter;
        $$("#pane-columns [data-cfilter]").forEach(function (b) { b.classList.toggle("active", b === btn); });
        renderColumnList();
      });
    });

    $("#searchTrigger").addEventListener("click", openPalette);
    $("#paletteBackdrop").addEventListener("click", function (e) {
      if (e.target === $("#paletteBackdrop")) closePalette();
    });
    $("#paletteInput").addEventListener("input", function () {
      state.paletteIndex = 0;
      renderPalette(this.value);
    });
    $("#paletteInput").addEventListener("keydown", function (e) {
      if (e.key === "ArrowDown") {
        e.preventDefault();
        state.paletteIndex = Math.min(state.paletteItems.length - 1, state.paletteIndex + 1);
        updatePaletteSelection();
      } else if (e.key === "ArrowUp") {
        e.preventDefault();
        state.paletteIndex = Math.max(0, state.paletteIndex - 1);
        updatePaletteSelection();
      } else if (e.key === "Enter") {
        e.preventDefault();
        var item = state.paletteItems[state.paletteIndex];
        if (item) item.action();
      } else if (e.key === "Escape") {
        closePalette();
      }
    });

    $("#diagramSearch").addEventListener("input", debounce(function () {
      state.diagramQuery = this.value.trim();
      applySelectionClasses();
      if (state.diagramQuery) {
        var hits = applyDiagramSearch(state.diagramQuery);
        if (hits === 0) toast("Sin coincidencias en el diagrama");
      }
    }, 130));

    $("#zoomIn").addEventListener("click", function () { zoomBy(1.22); });
    $("#zoomOut").addEventListener("click", function () { zoomBy(1 / 1.22); });
    $("#zoomFit").addEventListener("click", function () { fitDiagram(true); });
    $("#zoomReset").addEventListener("click", function () {
      resetPositions();
      renderLanes();
      renderEdges();
      renderEntities();
      applySelectionClasses();
      fitDiagram(true);
      state.selected = null;
      state.selectedRel = null;
      $("#diagramSide").classList.remove("open");
      toast("Posiciones restablecidas");
    });

    document.addEventListener("keydown", function (e) {
      var tag = (e.target.tagName || "").toLowerCase();
      var typing = tag === "input" || tag === "textarea" || tag === "select";
      if (e.key === "Tab") {
        if ($("#paletteBackdrop").classList.contains("open")) {
          trapTab(e, $(".palette"));
          return;
        }
        if ($("#tableDrawer").classList.contains("open")) {
          trapTab(e, $("#tableDrawer"));
          return;
        }
      }
      if ((e.ctrlKey || e.metaKey) && e.key.toLowerCase() === "k") {
        e.preventDefault();
        openPalette();
        return;
      }
      if (e.key === "Escape") {
        if ($("#paletteBackdrop").classList.contains("open")) { closePalette(); return; }
        if ($("#tableDrawer").classList.contains("open")) { closeDrawer(); return; }
        if ($("#diagramSide").classList.contains("open")) { $("#diagramSide").classList.remove("open"); return; }
        closeSidebar();
        return;
      }
      if (!typing && e.key === "/" && state.view === "tables") {
        e.preventDefault();
        $("#tableSearch").focus();
      }
    });

    window.addEventListener("resize", debounce(function () {
      if (state.view === "diagram") fitDiagram(false);
    }, 180));
    window.addEventListener("hashchange", function () {
      showView(location.hash.replace("#", "") || "overview");
    });
  }

  /* ------------------------------------------------------------------- init */
  function init() {
    resetPositions();
    renderOverview();
    renderTableFilters();
    renderTables();
    renderViews();
    renderRelFilters();
    renderRelations();
    renderGlossary();
    initDiagram();
    initTheme();
    initSidebar();
    initEvents();
    showView(location.hash.replace("#", "") || "overview");
    // Ajuste del diagrama cuando la vista ya tiene dimensiones reales.
    setTimeout(function () { if (state.view === "diagram") fitDiagram(false); }, 300);
  }

  if (document.readyState === "loading") {
    document.addEventListener("DOMContentLoaded", init);
  } else {
    init();
  }
})();
