-- ============================================================
-- DICCIONARIO DE DATOS EN EL PROPIO MySQL (db_test)
-- Alumno: Rene David Cabrera | Matricula: 240107
-- Puerto local: 40107
-- Genera tablas y vistas que EXPLICAN la base en lenguaje sencillo,
-- conservando nombres y tipos tecnicos reales.
-- Ejecutar:  mysql -u root -P 40107 -e "source 07_diccionario_datos.sql"
-- ============================================================

USE db_test;

-- ------------------------------------------------------------
-- 1. Significado de cada columna (lo que no adivina el motor)
-- ------------------------------------------------------------
DROP TABLE IF EXISTS dd_columnas_significado;
CREATE TABLE dd_columnas_significado (
  table_name   VARCHAR(64)  NOT NULL,
  column_name  VARCHAR(64)  NOT NULL,
  significado  VARCHAR(180) NOT NULL,
  detalle      VARCHAR(400) NOT NULL,
  PRIMARY KEY (table_name, column_name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

INSERT INTO dd_columnas_significado (table_name, column_name, significado, detalle) VALUES
-- tb_users
('tb_users','ID','Identificador del usuario','Numero entero que MySQL asigna solo y nunca se repite.'),
('tb_users','email','Correo electronico de la cuenta','Es unico: no pueden existir dos usuarios con el mismo correo.'),
('tb_users','nick','Nombre visible o apodo','Como se muestra el usuario. Suele ser la matricula del alumno.'),
('tb_users','password','Contrasena cifrada','Se guarda como hash MD5, nunca en texto plano.'),
('tb_users','creation_date','Fecha y hora de alta','Automatica al crear la cuenta.'),
('tb_users','last_update','Fecha y hora del ultimo cambio','Automatica al modificar la fila.'),
('tb_users','last_login','Fecha y hora del ultimo acceso','Se llena cuando el usuario inicia sesion.'),
('tb_users','status','Cuenta activa o desactivada','1 = activa, 0 = dada de baja (borrado logico).'),
-- tb_products
('tb_products','ID','Identificador del producto','Numero unico generado por MySQL.'),
('tb_products','sku','Codigo de inventario (SKU)','Clave comercial unica del articulo. Ejemplo: PROD-001.'),
('tb_products','name','Nombre comercial del producto','Lo que ve el comprador.'),
('tb_products','description','Descripcion corta del articulo','Detalle breve: color, medida, presentacion.'),
('tb_products','category','Categoria del producto','Enlaza con tb_categorias.nombre.'),
('tb_products','price','Precio unitario','Monto con dos decimales. No acepta negativos.'),
('tb_products','stock','Existencia en almacen','Piezas disponibles. Si llega a 0 el evento lo desactiva.'),
('tb_products','status','Producto activo o dado de baja','1 = en venta, 0 = retirado del catalogo.'),
('tb_products','creation_date','Fecha de alta del producto','Automatica al insertar.'),
('tb_products','last_update','Ultima modificacion','Automatica en cada cambio.'),
-- tb_categorias
('tb_categorias','id','Identificador de la categoria','Numero unico generado por MySQL.'),
('tb_categorias','nombre','Nombre de la categoria','Unico. Es la llave con la que enlaza tb_products.category.'),
('tb_categorias','descripcion','Explicacion de la categoria','Texto libre que aclara que productos entran.'),
('tb_categorias','activo','Categoria habilitada','1 = visible y usable, 0 = oculta.'),
('tb_categorias','creation_date','Fecha de creacion','Automatica al insertar.'),
('tb_categorias','last_update','Ultima actualizacion','Automatica en cada cambio.'),
-- tbc_categories
('tbc_categories','ID','Identificador de la categoria','Numero unico. Ejemplo: 1 = Electronica.'),
('tbc_categories','name','Nombre de la categoria','Unico en todo el catalogo.'),
('tbc_categories','description','Descripcion de la categoria','Texto amplio que detalla el contenido.'),
('tbc_categories','sup_id_category','Categoria superior (padre)','Apunta a otra categoria. Vacio = categoria principal.'),
('tbc_categories','status','Categoria activa','1 = activa, 0 = deshabilitada.'),
('tbc_categories','creation_date','Fecha de creacion','Automatica al insertar.'),
('tbc_categories','last_update','Ultima actualizacion','Automatica en cada cambio.'),
-- tbd_products_categories
('tbd_products_categories','product_id','Producto relacionado','Apunta a tb_products.ID.'),
('tbd_products_categories','category_id','Categoria relacionada','Apunta a tbc_categories.ID.'),
('tbd_products_categories','assigned_at','Fecha de la asignacion','Cuando se vinculo el producto con la categoria.'),
-- tb_logs
('tb_logs','id','Identificador del evento','Numero unico del registro de bitacora.'),
('tb_logs','table_name','Tabla afectada','Donde ocurrio el movimiento.'),
('tb_logs','table_operation','Tipo de movimiento','Create = alta, Update = cambio, Delete = borrado.'),
('tb_logs','db_user','Usuario que hizo el movimiento','Cuenta de MySQL que ejecuto la accion.'),
('tb_logs','entity_id','ID del registro afectado','Numero del renglon modificado en la tabla origen.'),
('tb_logs','operation_description','Descripcion del cambio','Texto que explica que paso.'),
('tb_logs','operation_date','Fecha y hora exacta','Momento en que se hizo el movimiento.'),
('tb_logs','operation_status','Resultado del movimiento','1 = exitoso, 0 = con error.');

-- ------------------------------------------------------------
-- 2. Descripcion de negocio de cada tabla
-- ------------------------------------------------------------
DROP TABLE IF EXISTS dd_tablas_descripcion;
CREATE TABLE dd_tablas_descripcion (
  table_name      VARCHAR(64)  NOT NULL,
  nombre_amigable VARCHAR(120) NOT NULL,
  descripcion     VARCHAR(600) NOT NULL,
  PRIMARY KEY (table_name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

INSERT INTO dd_tablas_descripcion (table_name, nombre_amigable, descripcion) VALUES
('tb_users','Registro de usuarios con acceso al sistema','Guarda a cada persona que puede entrar a la plataforma: alumnos, docentes y administradores. El correo y el apodo son los identificadores visibles.'),
('tb_products','Catalogo de productos en venta','Lista todos los articulos del inventario con su precio, existencias y categoria. Es la tabla mas consultada.'),
('tb_categorias','Catalogo simple de categorias','Categorias basicas usadas por los productos. Su campo nombre es la llave con la que tb_products.category se conecta.'),
('tbc_categories','Categorias jerarquicas (categoria y subcategoria)','Catalogo que se organiza en arbol: una categoria puede depender de otra. Se relaciona con los productos mediante la tabla puente.'),
('tbd_products_categories','Puente producto - categoria (relacion muchos a muchos)','Resuelve la relacion N:M: un producto puede estar en varias categorias y una categoria tener varios productos. Es la tabla central de la Practica 03.'),
('tb_logs','Bitacora de auditoria del sistema','Registra automaticamente cada alta, cambio y borrado de las tablas principales. Alimenta las vistas de trazabilidad.');

-- ------------------------------------------------------------
-- 3. Traduccion de tipos SQL a palabras normales
-- ------------------------------------------------------------
DROP TABLE IF EXISTS dd_tipos_sql;
CREATE TABLE dd_tipos_sql (
  tipo_sql    VARCHAR(30)  NOT NULL,
  emoji       VARCHAR(8)   NOT NULL,
  etiqueta    VARCHAR(30)  NOT NULL,
  explicacion VARCHAR(300) NOT NULL,
  PRIMARY KEY (tipo_sql)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

INSERT INTO dd_tipos_sql (tipo_sql, emoji, etiqueta, explicacion) VALUES
('INT','🔢','Numero','Numero entero, sin decimales.'),
('INT UNSIGNED','🔢','Numero','Numero entero que no admite valores negativos.'),
('BIGINT UNSIGNED','🔢','Numero','Numero entero muy grande, sin negativos.'),
('DECIMAL','💰','Dinero','Cantidad exacta con decimales. Se usa para precios.'),
('VARCHAR','📝','Texto','Texto corto de largo limitado.'),
('CHAR','📝','Texto','Texto de largo fijo.'),
('TEXT','📝','Texto','Texto largo sin limite practico.'),
('DATETIME','📅','Fecha','Fecha y hora exacta.'),
('BIT','✅','Si/No','Interruptor: 1 = si/activo, 0 = no/inactivo.'),
('ENUM','🏷️','Lista','Solo admite uno de los valores de una lista cerrada.');

-- ------------------------------------------------------------
-- 4. Relaciones explicadas (con nombres tecnicos + texto claro)
-- ------------------------------------------------------------
DROP VIEW IF EXISTS dd_relaciones;
CREATE VIEW dd_relaciones AS
SELECT
  k.CONSTRAINT_NAME                AS restriccion,
  k.TABLE_NAME                     AS tabla_origen,
  k.COLUMN_NAME                    AS campo_origen,
  k.REFERENCED_TABLE_NAME          AS tabla_destino,
  k.REFERENCED_COLUMN_NAME         AS campo_destino,
  CONCAT('El campo ', k.COLUMN_NAME, ' de ', k.TABLE_NAME,
         ' se conecta con ', k.REFERENCED_TABLE_NAME, '.', k.REFERENCED_COLUMN_NAME, '.') AS explicacion
FROM information_schema.KEY_COLUMN_USAGE k
WHERE k.TABLE_SCHEMA = 'db_test' AND k.REFERENCED_TABLE_NAME IS NOT NULL;

-- ------------------------------------------------------------
-- 5. Vista detallada: una fila por columna, con TODO junto
-- ------------------------------------------------------------
DROP VIEW IF EXISTS vw_diccionario_columnas;
CREATE VIEW vw_diccionario_columnas AS
SELECT
  c.TABLE_NAME                                  AS tabla,
  t.nombre_amigable                             AS tabla_descripcion,
  c.ORDINAL_POSITION                            AS posicion,
  c.COLUMN_NAME                                 AS columna,
  c.COLUMN_TYPE                                 AS tipo_sql,
  ts.emoji                                      AS tipo_emoji,
  ts.etiqueta                                   AS tipo_etiqueta,
  CASE WHEN c.IS_NULLABLE = 'NO' THEN 'Obligatorio' ELSE 'Opcional' END AS obligatoriedad,
  CASE WHEN c.COLUMN_KEY = 'PRI' THEN 'SI' ELSE 'NO' END                 AS es_llave_primaria,
  CASE WHEN c.COLUMN_KEY = 'UNI' THEN 'SI' ELSE 'NO' END                 AS es_unico,
  IFNULL(c.COLUMN_DEFAULT,'(vacio)')            AS valor_por_defecto,
  CASE WHEN c.EXTRA LIKE '%auto_increment%' THEN 'SI' ELSE 'NO' END      AS se_genera_solo,
  IFNULL(dd.significado,'(por documentar)')     AS significado,
  IFNULL(dd.detalle,'')                         AS detalle,
  IFNULL(k.REFERENCED_TABLE_NAME,'')            AS conecta_con_tabla,
  IFNULL(k.REFERENCED_COLUMN_NAME,'')           AS conecta_con_campo
FROM information_schema.COLUMNS c
LEFT JOIN dd_tablas_descripcion t ON t.table_name = c.TABLE_NAME
LEFT JOIN dd_columnas_significado dd ON dd.table_name = c.TABLE_NAME AND dd.column_name = c.COLUMN_NAME
LEFT JOIN information_schema.KEY_COLUMN_USAGE k
       ON k.TABLE_SCHEMA = c.TABLE_SCHEMA AND k.TABLE_NAME = c.TABLE_NAME
      AND k.COLUMN_NAME = c.COLUMN_NAME AND k.REFERENCED_TABLE_NAME IS NOT NULL
LEFT JOIN dd_tipos_sql ts
       ON ts.tipo_sql = CASE
            WHEN c.DATA_TYPE IN ('int','bigint','tinyint','smallint','mediumint')
                 THEN CONCAT(UPPER(c.DATA_TYPE), IF(c.COLUMN_TYPE LIKE '%unsigned%',' UNSIGNED',''))
            WHEN c.DATA_TYPE IN ('decimal','numeric') THEN 'DECIMAL'
            WHEN c.DATA_TYPE IN ('varchar','char')    THEN UPPER(c.DATA_TYPE)
            WHEN c.DATA_TYPE IN ('text','longtext','mediumtext','tinytext') THEN 'TEXT'
            WHEN c.DATA_TYPE IN ('datetime','timestamp') THEN 'DATETIME'
            WHEN c.DATA_TYPE = 'bit'  THEN 'BIT'
            WHEN c.DATA_TYPE = 'enum' THEN 'ENUM'
            ELSE UPPER(c.DATA_TYPE)
          END
WHERE c.TABLE_SCHEMA = 'db_test'
  AND c.TABLE_NAME IN ('tb_users','tb_products','tb_categorias','tbc_categories','tbd_products_categories','tb_logs')
ORDER BY c.TABLE_NAME, c.ORDINAL_POSITION;

-- ------------------------------------------------------------
-- 6. Vista resumen: una fila por tabla con su conteo real
-- ------------------------------------------------------------
DROP VIEW IF EXISTS vw_diccionario_tablas;
CREATE VIEW vw_diccionario_tablas AS
SELECT
  t.TABLE_NAME                             AS tabla,
  d.nombre_amigable                        AS nombre_amigable,
  d.descripcion                            AS descripcion,
  t.ENGINE                                 AS motor,
  (SELECT COUNT(*) FROM information_schema.COLUMNS c
     WHERE c.TABLE_SCHEMA='db_test' AND c.TABLE_NAME=t.TABLE_NAME) AS total_columnas,
  (SELECT COUNT(*) FROM information_schema.STATISTICS s
     WHERE s.TABLE_SCHEMA='db_test' AND s.TABLE_NAME=t.TABLE_NAME) AS total_indices,
  (SELECT COUNT(*) FROM information_schema.KEY_COLUMN_USAGE k
     WHERE k.TABLE_SCHEMA='db_test' AND k.TABLE_NAME=t.TABLE_NAME
       AND k.REFERENCED_TABLE_NAME IS NOT NULL)                    AS total_relaciones
FROM information_schema.TABLES t
JOIN dd_tablas_descripcion d ON d.table_name = t.TABLE_NAME
WHERE t.TABLE_SCHEMA='db_test' AND t.TABLE_TYPE='BASE TABLE'
ORDER BY t.TABLE_NAME;

-- ------------------------------------------------------------
-- 7. Conteo real de registros (las vistas no pueden leer el
--    conteo exacto, asi que se calcula con un procedimiento)
-- ------------------------------------------------------------
DROP TABLE IF EXISTS dd_conteo_registros;
CREATE TABLE dd_conteo_registros (
  table_name      VARCHAR(64) NOT NULL,
  total_registros BIGINT      NOT NULL,
  fecha_calculo   DATETIME    NOT NULL,
  PRIMARY KEY (table_name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

DROP PROCEDURE IF EXISTS sp_dd_actualizar_conteos;
DELIMITER //
CREATE PROCEDURE sp_dd_actualizar_conteos()
BEGIN
  DECLARE done INT DEFAULT 0;
  DECLARE tname VARCHAR(64);
  DECLARE cur CURSOR FOR
    SELECT TABLE_NAME FROM information_schema.TABLES
     WHERE TABLE_SCHEMA='db_test' AND TABLE_TYPE='BASE TABLE'
       AND TABLE_NAME IN ('tb_users','tb_products','tb_categorias','tbc_categories','tbd_products_categories','tb_logs');
  DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = 1;
  OPEN cur;
  read_loop: LOOP
    FETCH cur INTO tname;
    IF done = 1 THEN LEAVE read_loop; END IF;
    SET @sql = CONCAT('REPLACE INTO dd_conteo_registros (table_name,total_registros,fecha_calculo) SELECT ''',
                      tname, ''', COUNT(*), NOW() FROM `db_test`.`', tname, '`');
    PREPARE st FROM @sql; EXECUTE st; DEALLOCATE PREPARE st;
  END LOOP;
  CLOSE cur;
END //
DELIMITER ;

CALL sp_dd_actualizar_conteos();

SELECT 'DICCIONARIO_EN_MYSQL_CREADO' AS resultado;
SELECT * FROM vw_diccionario_tablas;
