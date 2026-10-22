# -*- coding: utf-8 -*-
"""
Servidor local EN VIVO para el diccionario de datos de db_test.

Que hace:
  - Levanta una pagina web en http://127.0.0.1:8901
  - Cada pocos segundos vuelve a leer MySQL y refresca los conteos y los
    datos en pantalla SIN recargar el navegador (usa Server-Sent Events).
  - Sirve el mismo visor HTML del diccionario, mas un panel de latido
    que muestra la ultima lectura y cuantas filas hay ahora mismo.

Requisitos: solo Python 3 (sin instalar nada) y el cliente mysql.exe.
Las credenciales NO se escriben en el codigo: se leen de un archivo
--defaults-extra-file fuera del repositorio.

Uso:
  python servidor_vivo.py
  Luego abrir:  http://127.0.0.1:8901
"""
import io
import json
import os
import re
import subprocess
import sys
import threading
import time
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

# ------------------------------------------------------------------ Rutas
HERE = os.path.dirname(os.path.abspath(__file__))
VISOR = os.path.join(HERE, 'diccionario_datos_db_test_240107.html')
JSON_DD = os.path.join(HERE, 'diccionario.json')

NBSP = os.environ.get('LOCALAPPDATA', '')
MYSQL_BIN = os.path.join(NBSP, 'Programs', 'MySQL', 'mysql-8.0.46-winx64', 'bin', 'mysql.exe')
DEFAULTS = os.path.join(NBSP, 'MySQL', 'conexion.cnf')

BASE = 'db_test'
PUERTO = int(os.environ.get('PUERTO_DICCIONARIO', '8901'))
INTERVALO = float(os.environ.get('SEGUNDOS_REFresco', '4'))


# ------------------------------------------------------------------ MySQL
def leer_mysql(sql):
    """Ejecuta una consulta y devuelve las filas (lista de listas de texto)."""
    cmd = [MYSQL_BIN, '--defaults-extra-file=' + DEFAULTS,
           '--default-character-set=utf8mb4', '-B', '-N', '-e', sql]
    out = subprocess.run(cmd, capture_output=True, text=True,
                         encoding='utf-8', errors='replace', timeout=30)
    if out.returncode != 0:
        raise RuntimeError((out.stderr or '').strip()[:400])
    filas = []
    for linea in out.stdout.splitlines():
        if linea.strip() == '':
            continue
        filas.append(linea.split('\t'))
    return filas


def tabla_mas_reciente():
    """Ultima tabla documentada que recibio un cambio en la bitacora."""
    r = leer_mysql(
        "USE {b}; SELECT IFNULL(MAX(operation_date),'') FROM tb_logs;".format(b=BASE))
    return r[0][0] if r else ''


def instantanea():
    """Todo lo que el navegador necesita para pintar el estado actual."""
    est = {}
    try:
        with io.open(JSON_DD, encoding='utf-8') as f:
            est = json.load(f).get('estad', {})
    except Exception:
        est = {}

    # Conteo REAL y directo de cada tabla documentada (no depende de que
    # alguien haya refrescado dd_conteo_registros).
    nombres = leer_mysql(
        "SELECT table_name FROM {b}.dd_tablas_descripcion ORDER BY table_name;".format(b=BASE))
    tablas = []
    for fila in nombres:
        tn = fila[0]
        if not re.fullmatch(r'[A-Za-z0-9_]+', tn):
            continue  # seguridad: nunca interpolar un nombre raro
        n = leer_mysql("SELECT COUNT(*) FROM {b}.`{t}`;".format(b=BASE, t=tn))
        tablas.append({'tabla': tn, 'filas': int(n[0][0]) if n else 0})
    tablas.sort(key=lambda t: -t['filas'])

    logs = 0
    for t in tablas:
        if t['tabla'] == 'tb_logs':
            logs = t['filas']
            break

    # Ultimo movimiento registrado en la bitacora (si existe)
    cambio = ''
    if any(t['tabla'] == 'tb_logs' for t in tablas):
        try:
            r = leer_mysql("USE {b}; SELECT IFNULL(MAX(operation_date),'') FROM tb_logs;".format(b=BASE))
            cambio = r[0][0] if r else ''
        except Exception:
            cambio = ''

    return {
        'hora': time.strftime('%H:%M:%S'),
        'sello': int(time.time() * 1000),
        'tablas': tablas,
        'n_tablas': len(tablas),
        'n_registros': sum(t['filas'] for t in tablas),
        'n_logs': logs,
        'ultimo_cambio': cambio,
        'estad': est,
    }


# ------------------------------------------------------------------ HTML en vivo
def construir_pagina():
    """Toma el visor ya generado y le inyecta el panel EN VIVO."""
    with io.open(VISOR, encoding='utf-8') as f:
        html = f.read()

    inyeccion_css = """
<style id="css-vivo">
.vivo{position:fixed;right:16px;bottom:16px;z-index:9000;width:288px;
  background:rgba(8,12,26,.94);border:1px solid #2a3a6e;border-radius:14px;
  box-shadow:0 20px 60px -25px rgba(34,211,238,.9);backdrop-filter:blur(10px);
  font-family:"Cascadia Mono",Consolas,monospace;color:#e8ecff;overflow:hidden}
.vivo h5{margin:0;padding:10px 14px;font-size:.78rem;letter-spacing:.08em;text-transform:uppercase;
  color:#22d3ee;border-bottom:1px solid #24314f;display:flex;align-items:center;gap:8px}
.vivo .led{width:9px;height:9px;border-radius:50%;background:#34d399;box-shadow:0 0 10px #34d399;
  animation:latido 1.6s ease-in-out infinite}
@keyframes latido{0%,100%{opacity:1;transform:scale(1)}50%{opacity:.35;transform:scale(.8)}}
.vivo .cuerpo{padding:10px 14px 12px;font-size:.78rem;line-height:1.7}
.vivo .fila{display:flex;justify-content:space-between;gap:10px}
.vivo .fila b{color:#fff;font-weight:600}
.vivo .ok{color:#34d399}.vivo .dim{color:#9aa6d4}
.vivo .barra{height:4px;background:#1b2549;border-radius:99px;overflow:hidden;margin-top:9px}
.vivo .barra i{display:block;height:100%;width:40%;border-radius:99px;
  background:linear-gradient(90deg,#22d3ee,#5b8cff);animation:correr 1.4s linear infinite}
@keyframes correr{from{transform:translateX(-100%)}to{transform:translateX(300%)}}
.vivo .mini{margin-top:8px;max-height:150px;overflow:auto}
.vivo .mini div{display:flex;justify-content:space-between;gap:8px;padding:1px 0}
.vivo .flash{animation:flash .8s ease-out}
@keyframes flash{from{background:rgba(52,211,153,.35)}to{background:transparent}}
@media print{.vivo{display:none}}
</style>
"""
    panel = """
<div class="vivo" id="vivo">
  <h5><span class="led"></span> En vivo &middot; MySQL db_test</h5>
  <div class="cuerpo">
    <div class="fila"><span class="dim">Ultima lectura</span><b id="v-hora">--:--:--</b></div>
    <div class="fila"><span class="dim">Tablas</span><b id="v-tablas">0</b></div>
    <div class="fila"><span class="dim">Registros</span><b class="ok" id="v-registros">0</b></div>
    <div class="fila"><span class="dim">Eventos en bitacora</span><b id="v-logs">0</b></div>
    <div class="fila"><span class="dim">Ultimo cambio</span><b id="v-cambio">-</b></div>
    <div class="barra"><i></i></div>
    <div class="mini" id="v-mini"></div>
  </div>
</div>
<script>
(function(){
  const f = n => Number(n).toLocaleString('es-MX');
  const $ = id => document.getElementById(id);
  let previos = null;
  function pintar(d){
    $('v-hora').textContent = d.hora;
    $('v-tablas').textContent = d.n_tablas;
    $('v-registros').textContent = f(d.n_registros);
    $('v-logs').textContent = f(d.n_logs);
    $('v-cambio').textContent = d.ultimo_cambio || '-';
    $('v-mini').innerHTML = d.tablas.slice(0,8).map(t=>{
      const cambio = previos && previos[t.tabla] !== t.filas;
      return '<div class="'+(cambio?'flash':'')+'"><span class="dim">'+t.tabla+
             '</span><b>'+f(t.filas)+'</b></div>';
    }).join('');
    previos = {};
    d.tablas.forEach(t=>previos[t.tabla]=t.filas);
    document.querySelectorAll('.kpi').forEach(k=>{
      if(/Registros/i.test(k.textContent)) k.querySelector('.n').textContent = f(d.n_registros);
    });
  }
  const src = new EventSource('/eventos');
  src.onmessage = e => { try{ pintar(JSON.parse(e.data)); }catch(_){} };
  src.onerror   = () => { $('v-hora').textContent = 'reconectando...'; };
})();
</script>
"""
    html = html.replace('</head>', inyeccion_css + '</head>')
    html = html.replace('</body>', panel + '</body>')
    return html


# ------------------------------------------------------------------ Servidor
_cache = {}
_lock = threading.Lock()


def bucle_lectura():
    n = 0
    while True:
        n += 1
        try:
            datos = instantanea()
            with _lock:
                _cache.clear()
                _cache.update(datos)
                _cache['error'] = ''
            print('[%s] ciclo %d: %d tablas, %d registros'
                  % (time.strftime('%H:%M:%S'), n, datos['n_tablas'], datos['n_registros']),
                  flush=True)
        except Exception as e:
            with _lock:
                _cache['error'] = str(e)
            print('[%s] ciclo %d FALLO: %s' % (time.strftime('%H:%M:%S'), n, e), flush=True)
        time.sleep(INTERVALO)


class Handler(BaseHTTPRequestHandler):
    def log_message(self, *a):
        pass

    def _html(self, cuerpo, codigo=200):
        b = cuerpo.encode('utf-8')
        self.send_response(codigo)
        self.send_header('Content-Type', 'text/html; charset=utf-8')
        self.send_header('Content-Length', str(len(b)))
        self.end_headers()
        self.wfile.write(b)

    def do_GET(self):
        from urllib.parse import urlparse
        ruta = urlparse(self.path).path
        if ruta in ('/', '/index.html', '/visor'):
            try:
                self._html(construir_pagina())
            except Exception as e:
                self._html('<h1>No se pudo cargar el visor</h1><pre>%s</pre>' % e, 500)
            return
        if ruta == '/eventos':
            self.send_response(200)
            self.send_header('Content-Type', 'text/event-stream; charset=utf-8')
            self.send_header('Cache-Control', 'no-cache')
            self.send_header('Connection', 'keep-alive')
            self.end_headers()
            try:
                while True:
                    with _lock:
                        datos = dict(_cache)
                    self.wfile.write(('data: ' + json.dumps(datos, ensure_ascii=False) + '\n\n').encode('utf-8'))
                    self.wfile.flush()
                    time.sleep(INTERVALO)
            except Exception:
                return
            return
        if ruta == '/datos':
            with _lock:
                datos = dict(_cache)
            b = json.dumps(datos, ensure_ascii=False).encode('utf-8')
            self.send_response(200)
            self.send_header('Content-Type', 'application/json; charset=utf-8')
            self.send_header('Content-Length', str(len(b)))
            self.end_headers()
            self.wfile.write(b)
            return
        self._html('<h1>404</h1><p>Prueba <a href="/">/</a></p>', 404)


def main():
    if not os.path.exists(MYSQL_BIN):
        print('No encontre mysql.exe en: ' + MYSQL_BIN)
        print('Ajusta la ruta MYSQL_BIN al inicio del archivo.')
        sys.exit(1)
    if not os.path.exists(VISOR):
        print('No encontre el visor: ' + VISOR)
        print('Ejecuta primero:  python generar_html.py')
        sys.exit(1)

    print('Leyendo MySQL por primera vez...')
    try:
        primero = instantanea()
        with _lock:
            _cache.update(primero)
        print('  OK: %d tablas, %s registros' % (primero['n_tablas'], '{:,}'.format(primero['n_registros']).replace(',', '.')))
    except Exception as e:
        print('  AVISO: no pude leer MySQL todavia: %s' % e)

    h = threading.Thread(target=bucle_lectura, daemon=True)
    h.start()

    srv = ThreadingHTTPServer(('127.0.0.1', PUERTO), Handler)
    print()
    print('=' * 58)
    print('  VISOR EN VIVO LISTO')
    print('  Abre en tu navegador:  http://127.0.0.1:%d' % PUERTO)
    print('  Se refresca solo cada %.0f segundos. Ctrl+C para detener.' % INTERVALO)
    print('=' * 58)
    try:
        srv.serve_forever()
    except KeyboardInterrupt:
        print('\nDetenido.')
    finally:
        srv.server_close()


if __name__ == '__main__':
    main()
