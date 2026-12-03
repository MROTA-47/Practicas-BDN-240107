# Scripts pivot_db (reestructuración 26-11-2026)

Esta carpeta contiene el SQL de reestructuración de `pivot_db` separado por tabla/módulo, para identificar **qué contiene cada script y dónde se usa**.

## Archivos

| Orden | Script | Tabla | Dónde se usa |
|---:|---|---|---|
| 05 | `05_amenidades.sql` | `amenidades` | Catálogo de amenidades/servicios disponibles (WiFi, Alberca, etc.). Se usa en formularios de negocio y se relaciona con `negocios` mediante `negocio_amenidades`. |
| 14 | `14_auditoria_logs.sql` | `auditoria_logs` | Registra acciones (INSERT/UPDATE/DELETE u otras) sobre registros del sistema, incluyendo usuario, tabla, id afectado y datos anteriores/nuevos en JSON. Se usa para trazabilidad y auditoría administrativa. |
| 04 | `04_categorias.sql` | `categorias` | Catálogo de tipos de negocio (Hotel, Restaurante, Sitio Turístico). Se usa al crear/listar negocios y para filtrar por categoría en la app. |
| 12 | `12_favoritos.sql` | `favoritos` | Tabla puente N:M entre `usuarios` y `negocios` para marcar favoritos. Se usa en la funcionalidad de guardar/quitar favoritos y listar favoritos del usuario. |
| 11 | `11_galeria_negocio.sql` | `galeria_negocio` | Almacena las fotos asociadas a un negocio y cuál es portada. Se usa en la galería/detalle del negocio y en la carga de imágenes. |
| 07 | `07_hoteles.sql` | `hoteles` | Extiende `negocios` para la categoría Hotel. Guarda precio por noche, check-in/check-out, estrellas y si opera 24 horas. Se usa en la vista/detalle y captura de hoteles. |
| 10 | `10_negocio_amenidades.sql` | `negocio_amenidades` | Tabla puente N:M entre `negocios` y `amenidades`. Se usa al registrar/editar amenidades de un negocio y al mostrarlas en el detalle. |
| 06 | `06_negocios.sql` | `negocios` | Entidad principal del sistema. Guarda la información general de cada negocio/lugar, su dueño (`usuarios`), categoría (`categorias`), estado de aprobación y ubicación. Es referenciada por `hoteles`, `restaurantes`, `sitios_turisticos`, `negocio_amenidades`, `galeria_negocio`, `favoritos` y `resenas`. |
| 13 | `13_resenas.sql` | `resenas` | Guarda calificaciones (1-5) y comentarios de usuarios sobre negocios. Se usa en el módulo de reseñas, promedio de calificación y comentarios del detalle del negocio. |
| 08 | `08_restaurantes.sql` | `restaurantes` | Extiende `negocios` para la categoría Restaurante. Guarda tipo de comida, horarios, servicio a domicilio y 24 horas. Se usa en la vista/detalle y captura de restaurantes. |
| 01 | `01_roles.sql` | `roles` | Define los roles del sistema (admin, turista, proveedor). Se usa en el control de acceso/autorización y es referenciado por `usuario_roles` para asignar permisos a cada usuario. |
| 09 | `09_sitios_turisticos.sql` | `sitios_turisticos` | Extiende `negocios` para la categoría Sitio Turístico. Guarda costo de acceso, dificultad, recomendaciones y 24 horas. Se usa en la vista/detalle y captura de sitios turísticos. |
| 03 | `03_usuario_roles.sql` | `usuario_roles` | Tabla puente N:M entre `usuarios` y `roles`. Se usa al registrar/asignar roles y al validar permisos de cada usuario en la aplicación. |
| 02 | `02_usuarios.sql` | `usuarios` | Almacena las cuentas de usuario (datos de perfil, correo, hash de contraseña). Es la base de autenticación y se relaciona con `usuario_roles`, `negocios` (propietario/aprobador), `favoritos`, `resenas` y `auditoria_logs`. |

## Archivo original

- `pivot_db_reestructuracion_26-11-2026.sql`: dump completo original (tal cual se recibió).

## Orden recomendado de ejecución

Ejecutar en orden numérico (`01` a `14`) porque hay dependencias de llaves foráneas:

1. `01_roles.sql`
2. `02_usuarios.sql`
3. `03_usuario_roles.sql`
4. `04_categorias.sql`
5. `05_amenidades.sql`
6. `06_negocios.sql`
7. `07_hoteles.sql`
8. `08_restaurantes.sql`
9. `09_sitios_turisticos.sql`
10. `10_negocio_amenidades.sql`
11. `11_galeria_negocio.sql`
12. `12_favoritos.sql`
13. `13_resenas.sql`
14. `14_auditoria_logs.sql`

> También puedes ejecutar el dump completo original si quieres recrear todo de una sola vez.
