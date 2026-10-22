-- ============================================================
-- CONSULTAS PARA LEER EL DICCIONARIO DE DATOS
-- Alumno: Rene David Cabrera | Matricula: 240107
-- Base: db_test | Puerto local: 40107
-- ============================================================
-- Este archivo NO modifica nada: solo consulta.
-- Ejecutar el script 07_diccionario_datos.sql primero (una sola vez).
-- ============================================================

USE db_test;

-- ------------------------------------------------------------
-- 1. Resumen: todas las tablas con su descripcion y conteos
-- ------------------------------------------------------------
SELECT * FROM vw_diccionario_tablas;

-- ------------------------------------------------------------
-- 2. Registros reales de cada tabla (calculado con el procedimiento)
-- ------------------------------------------------------------
SELECT
  c.table_name        AS tabla,
  d.nombre_amigable   AS 'que es',
  c.total_registros   AS registros,
  c.fecha_calculo     AS calculado_el
FROM dd_conteo_registros c
JOIN dd_tablas_descripcion d ON d.table_name = c.table_name
ORDER BY c.total_registros DESC;

-- Para refrescar los conteos cuando la base cambie:
-- CALL sp_dd_actualizar_conteos();

-- ------------------------------------------------------------
-- 3. Diccionario completo: una fila por columna
-- ------------------------------------------------------------
SELECT
  tabla, posicion, columna, tipo_sql, tipo_etiqueta,
  obligatoriedad, es_llave_primaria, significado
FROM vw_diccionario_columnas;

-- ------------------------------------------------------------
-- 4. Solo una tabla (cambia el nombre)
-- ------------------------------------------------------------
SELECT
  posicion, columna, tipo_sql, tipo_emoji, tipo_etiqueta,
  obligatoriedad, es_llave_primaria, es_unico,
  valor_por_defecto, se_genera_solo,
  significado, detalle, conecta_con_tabla, conecta_con_campo
FROM vw_diccionario_columnas
WHERE tabla = 'tb_products'
ORDER BY posicion;

-- ------------------------------------------------------------
-- 5. Solo los campos que son llave primaria
-- ------------------------------------------------------------
SELECT tabla, columna, tipo_sql, significado
FROM vw_diccionario_columnas
WHERE es_llave_primaria = 'SI';

-- ------------------------------------------------------------
-- 6. Solo los campos que permiten quedar vacios
-- ------------------------------------------------------------
SELECT tabla, columna, tipo_sql, significado
FROM vw_diccionario_columnas
WHERE obligatoriedad = 'Opcional';

-- ------------------------------------------------------------
-- 7. Relaciones entre tablas, explicadas
-- ------------------------------------------------------------
SELECT restriccion, tabla_origen, campo_origen, tabla_destino, campo_destino, explicacion
FROM dd_relaciones;

-- ------------------------------------------------------------
-- 8. Que significa cada tipo SQL
-- ------------------------------------------------------------
SELECT tipo_sql, emoji, etiqueta, explicacion
FROM dd_tipos_sql
ORDER BY etiqueta, tipo_sql;

-- ------------------------------------------------------------
-- 9. El puente N:M visto con nombres entendibles
-- ------------------------------------------------------------
SELECT
  p.ID            AS producto_id,
  p.name          AS producto,
  p.price         AS precio,
  c.name          AS categoria,
  t.assigned_at   AS asignado_el
FROM tbd_products_categories t
JOIN tb_products    p ON p.ID = t.product_id
JOIN tbc_categories c ON c.ID = t.category_id
ORDER BY p.ID
LIMIT 20;

-- ------------------------------------------------------------
-- 10. Categorias en arbol (categoria -> subcategorias)
-- ------------------------------------------------------------
SELECT
  p.ID          AS categoria_id,
  p.name        AS categoria_principal,
  h.ID          AS subcategoria_id,
  h.name        AS subcategoria
FROM tbc_categories p
LEFT JOIN tbc_categories h ON h.sup_id_category = p.ID
ORDER BY p.ID, h.ID;
