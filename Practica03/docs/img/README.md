# Imágenes de evidencia

Solo se versionan las capturas finales generadas con Chrome/Chromium sobre el visor local.

| Archivo | Qué muestra | Cómo regenerarla |
|---|---|---|
| `mere_archify_dark.png` | MERE completo en modo presentación (2360 × 2094, tema oscuro) | `chrome --headless=new --window-size=2360,2094 --screenshot=docs/img/mere_archify_dark.png "http://127.0.0.1:8765/archify_nativo.html?present=1"` |
| `mere_archify_panel.png` | Interfaz del visor con métricas, buscador, zoom y diagrama (1600 × 1000) | `chrome --headless=new --window-size=1600,1000 --screenshot=docs/img/mere_archify_panel.png "http://127.0.0.1:8765/archify_nativo.html"` |

Para servir los archivos localmente:

```powershell
cd Practica03\docs\archify
python -m http.server 8765 --bind 127.0.0.1
```

El resto de la evidencia es textual y vive en `docs/evidencias/`:

| Archivo | Contenido |
|---|---|
| `01_consultas_verificacion.txt` | Salida completa de `queries/consultas_verificacion.sql` |
| `02_conexion_seller1.txt` | Conexión remota de seller1 y población de productos |
| `03_conexion_buyer.txt` | Restricciones del rol buyer |
| `04_conexion_superadmin.txt` | Simulación de 7,500 usuarios con superadmin |
| `05_conexion_invitado.txt` | Restricciones del rol user_not_registered |
| `06_auditoria_crud.txt` | Create/Update/Delete auditados en `tb_coupons` |
| `07_verificacion_respaldos.txt` | Restauración y SHA-256 de los seis respaldos progresivos |
