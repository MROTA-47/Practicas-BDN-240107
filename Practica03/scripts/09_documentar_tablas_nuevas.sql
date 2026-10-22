-- ============================================================
-- PRACTICA 03 - 09 DOCUMENTAR LAS 3 TABLAS NUEVAS EN EL DICCIONARIO
-- Alumno: Rene David Cabrera | Matricula: 240107
-- Base: db_test | Local: puerto 40107
-- ============================================================
-- El diccionario (script 07) se construye a partir de las tablas
-- dd_*. Como tb_carts, tbd_products_users_providers y
-- tbd_users_wishlist_products se agregaron despues (script 08),
-- aqui se registra su explicacion en lenguaje cotidiano para que
-- el visor HTML y las vistas del diccionario las muestren.
--
-- Este script es idempotente: se puede ejecutar varias veces.
-- ============================================================

USE db_test;

-- ------------------------------------------------------------
-- 1. Descripcion de cada tabla nueva
-- ------------------------------------------------------------
INSERT INTO dd_tablas_descripcion (table_name, nombre_amigable, descripcion) VALUES
('tb_carts',
 'Carrito de compra del usuario',
 'Guarda el carrito de compras de cada persona. Un usuario tiene un solo carrito activo. El campo status dice si el carrito sigue en uso.'),

('tbd_products_users_providers',
 'Quien ofrece cada producto',
 'Une a los vendedores con los productos. Dice que tipo de relacion tiene cada persona con el producto: dueno directo (Owner), revendedor (Reseller) o distribuidor (Distributor).'),

('tbd_users_wishlist_products',
 'Lista de deseos del usuario',
 'Guarda los productos que cada persona aparto para despues. Es la tipica lista de deseos: todavia no se compran, solo se guardan.')
ON DUPLICATE KEY UPDATE
  nombre_amigable = VALUES(nombre_amigable),
  descripcion     = VALUES(descripcion);

-- ------------------------------------------------------------
-- 2. Significado de cada columna de las tablas nuevas
-- ------------------------------------------------------------
INSERT INTO dd_columnas_significado (table_name, column_name, significado, detalle) VALUES
-- tb_carts
('tb_carts','ID','Numero unico del carrito','Identificador que distingue cada carrito de los demas. Lo pone el sistema solo y nunca se repite.'),
('tb_carts','user_ID','A quien le pertenece el carrito','Apunta al usuario dueno del carrito. Es unico: una persona no puede tener dos carritos a la vez.'),
('tb_carts','status','Esta activo o no','Guardado como si/no. Vale si cuando el carrito sigue vigente y no cuando ya se cerro o se abandono.'),
('tb_carts','creation_date','Cuando se creo','Fecha y hora exactas en que se abrio el carrito. El sistema la pone automaticamente.'),
('tb_carts','last_update','Ultimo cambio','Fecha y hora del ultimo ajuste que recibio el carrito. Se actualiza sola cada vez que algo cambia.'),

-- tbd_products_users_providers
('tbd_products_users_providers','user_ID','Quien ofrece el producto','Apunta a la persona o empresa que proporciona el producto. Forma parte de la llave junto con product_ID.'),
('tbd_products_users_providers','product_ID','Que producto ofrece','Apunta al producto que se esta ofreciendo. Forma parte de la llave junto con user_ID.'),
('tbd_products_users_providers','type_ownership','Tipo de relacion con el producto','Solo admite tres valores: Owner (es el dueno directo), Reseller (lo revende) o Distributor (lo distribuye en nombre de otro).'),
('tbd_products_users_providers','status','Esta activo o no','Guardado como si/no. Indica si esa relacion de venta sigue vigente.'),
('tbd_products_users_providers','avalaible_date','Desde cuando esta disponible','Fecha y hora a partir de la cual el producto queda ofrecido al publico.'),
('tbd_products_users_providers','creation_date','Cuando se registro','Fecha y hora en que se creo la relacion entre la persona y el producto.'),
('tbd_products_users_providers','last_update','Ultimo cambio','Fecha y hora del ultimo ajuste a esa relacion. Se refresca automaticamente.'),

-- tbd_users_wishlist_products
('tbd_users_wishlist_products','user_ID','Quien guardo el producto','Apunta a la persona duena de la lista de deseos. Forma parte de la llave junto con product_ID.'),
('tbd_users_wishlist_products','product_ID','Que producto guardo','Apunta al producto que la persona aparto para despues. Forma parte de la llave junto con user_ID.'),
('tbd_users_wishlist_products','status','Sigue en la lista o no','Guardado como si/no. Dice si el producto todavia esta guardado en la lista de deseos.'),
('tbd_users_wishlist_products','creation_date','Cuando lo guardo','Fecha y hora en que la persona agrego el producto a su lista de deseos.'),
('tbd_users_wishlist_products','last_update','Ultimo cambio','Fecha y hora del ultimo ajuste a esa entrada de la lista. Se actualiza sola.')
ON DUPLICATE KEY UPDATE
  significado = VALUES(significado),
  detalle     = VALUES(detalle);

-- ------------------------------------------------------------
-- 3. Relaciones explicadas sin jerga
--    (esta tabla la lee el visor para dibujar el diagrama)
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS dd_relaciones_texto (
  restriccion    VARCHAR(64) NOT NULL,
  tabla_origen   VARCHAR(64) NOT NULL,
  campo_origen   VARCHAR(64) NOT NULL,
  tabla_destino  VARCHAR(64) NOT NULL,
  campo_destino  VARCHAR(64) NOT NULL,
  explicacion    VARCHAR(300) NOT NULL,
  PRIMARY KEY (restriccion)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

INSERT INTO dd_relaciones_texto
  (restriccion, tabla_origen, campo_origen, tabla_destino, campo_destino, explicacion) VALUES
('tb_carts_ibfk_1','tb_carts','user_ID','tb_users','ID',
 'El carrito pertenece a una persona. Si el usuario no existe, MySQL no deja crear el carrito.'),
('fk_user1','tbd_products_users_providers','user_ID','tb_users','ID',
 'Quien ofrece el producto tiene que ser un usuario real del sistema.'),
('fk_products2','tbd_products_users_providers','product_ID','tb_products','ID',
 'Lo que se ofrece tiene que ser un producto que exista en el catalogo.'),
('fk_user2','tbd_users_wishlist_products','user_ID','tb_users','ID',
 'La lista de deseos pertenece a una persona real del sistema.'),
('fk_products3','tbd_users_wishlist_products','product_ID','tb_products','ID',
 'Solo se pueden guardar en la lista productos que existan en el catalogo.')
ON DUPLICATE KEY UPDATE
  explicacion = VALUES(explicacion);

-- ------------------------------------------------------------
-- 4. Que la vista de columnas y el procedimiento de conteos
--    incluyan TODAS las tablas documentadas, sin listas fijas.
--    (Antes tenian las 6 tablas escritas a mano; al agregar
--     tablas nuevas quedaban fuera del diccionario.)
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
JOIN dd_tablas_descripcion t ON t.table_name = c.TABLE_NAME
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
ORDER BY c.TABLE_NAME, c.ORDINAL_POSITION;

DROP PROCEDURE IF EXISTS sp_dd_actualizar_conteos;
DELIMITER //
CREATE PROCEDURE sp_dd_actualizar_conteos()
BEGIN
  DECLARE listo INT DEFAULT 0;
  DECLARE tname VARCHAR(64);
  DECLARE cur CURSOR FOR
    SELECT table_name FROM dd_tablas_descripcion ORDER BY table_name;
  DECLARE CONTINUE HANDLER FOR NOT FOUND SET listo = 1;

  DROP TEMPORARY TABLE IF EXISTS tmp_conteos;
  CREATE TEMPORARY TABLE tmp_conteos (
    table_name      VARCHAR(64) PRIMARY KEY,
    total_registros BIGINT,
    fecha_calculo   DATETIME
  ) ENGINE=InnoDB;

  OPEN cur;
  leer: LOOP
    FETCH cur INTO tname;
    IF listo = 1 THEN LEAVE leer; END IF;
    SET @sql = CONCAT('INSERT INTO tmp_conteos SELECT ''', tname,
                      ''', COUNT(*), NOW() FROM `', tname, '`');
    PREPARE st FROM @sql; EXECUTE st; DEALLOCATE PREPARE st;
  END LOOP;
  CLOSE cur;

  DELETE FROM dd_conteo_registros
   WHERE table_name IN (SELECT table_name FROM tmp_conteos);
  INSERT INTO dd_conteo_registros (table_name, total_registros, fecha_calculo)
  SELECT table_name, total_registros, fecha_calculo FROM tmp_conteos;

  DROP TEMPORARY TABLE IF EXISTS tmp_conteos;
END //
DELIMITER ;

CALL sp_dd_actualizar_conteos();

-- ------------------------------------------------------------
-- 5. Comprobar
-- ------------------------------------------------------------
SELECT 'TABLAS DOCUMENTADAS' AS seccion, COUNT(*) AS total FROM dd_tablas_descripcion
UNION ALL
SELECT 'COLUMNAS DOCUMENTADAS', COUNT(*) FROM dd_columnas_significado
UNION ALL
SELECT 'RELACIONES EXPLICADAS', COUNT(*) FROM dd_relaciones_texto
UNION ALL
SELECT 'TABLAS CON CONTEO', COUNT(*) FROM dd_conteo_registros;

SELECT cr.table_name, cr.total_registros, d.nombre_amigable
  FROM dd_conteo_registros cr
  JOIN dd_tablas_descripcion d ON d.table_name = cr.table_name
 ORDER BY cr.total_registros DESC;
