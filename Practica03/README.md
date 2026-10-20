# Práctica 03 — Manipulación, Relaciones, Procedimientos, Funciones y Eventos

**Alumno:** Rene David Cabrera · **Matrícula:** 240107
**Rama:** `Practica03` · **Base:** `db_test` · **Local:** puerto `40107` · **VPS:** puerto `40710`
**Estado:** Completada (scripts verificados; imágenes de evidencia en `docs/img/`)

Referencia del profesor: https://github.com/MTI-MarcoRH/Praticas_BDN_MATRICULA/tree/Practica03
(se adaptaron `remote_users_privileges_creation_7A.sql` y `queries/consultas_verificacion.sql`
a `db_test` + matrícula 240107; NO se copiaron los `backups/*.sql` de 5–14 MB ni el `EER_respaldo_1410/`
de Archify para no meter basura al repo — ver `Practica03/.gitignore`).

---

## 1. Rama (la que se ve en PuTTY / `git branch -a`)

Ya estás en la rama correcta, no crees otra:

```bash
cd "ruta\a\Practicas-BDN-240107"
git checkout Practica03
git branch -a
# * Practica03
#   remotes/origin/Practica03
```

## 2. Estructura limpia (sin respaldos)

```text
Practica03/
  scripts/01_tbd_products_categories.sql      # puente N:M + 3 triggers + carga
  scripts/02_procedimientos.sql               # sp_soft_delete_user, sp_insert_product, sp_update_stock, sp_assign_product_category
  scripts/03_funciones.sql                    # fn_categoria_total, fn_valor_inventario
  scripts/04_eventos.sql                      # ev_desactiva_sin_stock, ev_limpieza_logs
  scripts/05_vistas.sql                       # vw_total_products_by_category
  scripts/06_remote_users_privileges_240107.sql
  queries/consultas_verificacion.sql          # los 4 puntos del profesor + extras
  seeds/README.md                             # no duplica CSV grandes
  docs/img/README.md                          # guía de las 5 imágenes que faltan
  docker/docker-compose.yml + .env.example    # simulación local/VPS
  .gitignore                                  # bloquea *.sql de respaldo y EER/Archify
```

## 3. Ejecución local (puerto 40107)

Requisitos:

- Cliente `mysql` disponible en el `PATH` (o usa la ruta completa de tu instalación).
- La contraseña **no se escribe en este archivo**: el cliente la pide al usar `-p` sin valor.

```powershell
cd "ruta\a\Practicas-BDN-240107\Practica03"

# El cliente pregunta la contraseña de root en cada invocación
mysql -u root -P 40107 db_test -e "source scripts/01_tbd_products_categories.sql"
mysql -u root -P 40107 db_test -e "source scripts/02_procedimientos.sql"
mysql -u root -P 40107 db_test -e "source scripts/03_funciones.sql"
mysql -u root -P 40107 db_test -e "source scripts/04_eventos.sql"
mysql -u root -P 40107 db_test -e "source scripts/05_vistas.sql"
mysql -u root -P 40107        -e "source scripts/06_remote_users_privileges_240107.sql"
mysql -u root -P 40107 db_test -e "source queries/consultas_verificacion.sql"
```

> En PowerShell el operador `<` **no** redirige archivos; por eso se usa `-e "source …"`.
> Si tu instalación no está en el `PATH`, sustituye `mysql` por la ruta completa, por ejemplo
> `"$env:LOCALAPPDATA\Programs\MySQL\mysql-8.0.46-winx64\bin\mysql.exe"`.

Resultado esperado: 12 triggers (9 P02 + 3 nuevos), 4 procedimientos, 2 funciones,
2 eventos, vista con conteo por categoría.

## 4. Simulación en VPS por PuTTY (srv2014995, `mysql_db` en 40710)

```bash
git clone https://github.com/MROTA-47/Practicas-BDN-240107.git
cd Practicas-BDN-240107
git checkout Practica03
git pull origin Practica03
docker ps   # debe verse mysql_db Up ... 0.0.0.0:40710->40710/tcp (healthy)
docker exec -i mysql_db mysql -u root -p db_test < Practica03/scripts/01_tbd_products_categories.sql
docker exec -i mysql_db mysql -u root -p db_test < Practica03/scripts/02_procedimientos.sql
docker exec -i mysql_db mysql -u root -p db_test < Practica03/scripts/03_funciones.sql
docker exec -i mysql_db mysql -u root -p db_test < Practica03/scripts/04_eventos.sql
docker exec -i mysql_db mysql -u root -p db_test < Practica03/scripts/05_vistas.sql
docker exec -i mysql_db mysql -u root -p < Practica03/scripts/06_remote_users_privileges_240107.sql
docker exec -i mysql_db mysql -u root -p db_test < Practica03/queries/consultas_verificacion.sql
# Respaldo FUERA del repo (no se commitea):
docker exec mysql_db mysqldump -u root -p db_test > /tmp/respaldo_p03_240107.sql
ls -lh /tmp/respaldo_p03_240107.sql
```

## 5. Imágenes de evidencia

En `docs/img/` ya están:

- `eer_db_test.png` — diagrama EER generado desde `information_schema`.
- `triggers_12.png` — `SHOW TRIGGERS FROM db_test;` (12 filas, salida real).
- `vista_categorias.png` — `SELECT * FROM vw_total_products_by_category;` (salida real).

Faltan `docker_ps_vps.png` y `verificacion_vps.png`, que solo se pueden tomar en la VPS por PuTTY.

## 6. Subir sin basura

```bash
git status --short          # no debe listar ningun .sql grande
git add Practica03
git commit -m "Practica03: relacion N:M, procedimientos, funciones, eventos y vista (240107)"
git push origin Practica03
```

---

## 7. Seguridad

Este repositorio es **público**: nunca debe contener contraseñas, tokens ni respaldos con datos reales.

- El 20/10/2026 se **retiraron del control de versiones** los respaldos `Backups/*.sql` y se
  reemplazaron las contraseñas en claro de los scripts y README por el marcador `<CAMBIAR>`.
- Las contraseñas de los usuarios de la instancia **local** se **rotaron** ese mismo día; los
  valores antiguos ya no son válidos ahí. Las credenciales de la **VPS** deben rotarse desde el
  servidor (pendiente: no había acceso SSH al elaborar este documento).
- Antes de ejecutar los scripts, define tus propias contraseñas en un archivo local que **no** se
  versione (`.env`), o escríbelas cuando el cliente las solicite.
