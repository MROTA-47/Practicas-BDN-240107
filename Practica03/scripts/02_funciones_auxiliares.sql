-- ============================================================================
-- PRACTICA 03 - FUNCIONES AUXILIARES REUTILIZABLES
-- Alumno: Rene David Cabrera Gonzalez | Matricula: 240107
-- Base: db_test | MySQL 8.0.36
-- ============================================================================
-- Estas funciones alimentan el procedimiento general de simulacion masiva
-- (sp_simular_usuarios) y las rutinas de productos y operaciones comerciales.
-- Se declaran NOT DETERMINISTIC porque utilizan RAND(); MySQL lo exige para
-- que el optimizador no las evalue una sola vez por consulta.
-- ============================================================================

USE db_test;

DROP FUNCTION IF EXISTS fn_edad;
DROP FUNCTION IF EXISTS fn_aleatorio_entre;
DROP FUNCTION IF EXISTS fn_probabilidad;
DROP FUNCTION IF EXISTS fn_genero_aleatorio;
DROP FUNCTION IF EXISTS fn_pais_aleatorio;
DROP FUNCTION IF EXISTS fn_nombre_aleatorio;
DROP FUNCTION IF EXISTS fn_apellido_aleatorio;
DROP FUNCTION IF EXISTS fn_fecha_nacimiento;
DROP FUNCTION IF EXISTS fn_telefono_aleatorio;
DROP FUNCTION IF EXISTS fn_documento_aleatorio;
DROP FUNCTION IF EXISTS fn_ciudad_aleatoria;
DROP FUNCTION IF EXISTS fn_estado_geografico;
DROP FUNCTION IF EXISTS fn_precio_aleatorio;
DROP FUNCTION IF EXISTS fn_sku;
DROP FUNCTION IF EXISTS fn_nombre_producto;
DROP FUNCTION IF EXISTS fn_categoria_total;
DROP FUNCTION IF EXISTS fn_valor_inventario;
DROP FUNCTION IF EXISTS fn_promedio_rating;

DELIMITER ;;

-- ----------------------------------------------------------------------------
-- Edad exacta a partir de la fecha de nacimiento
-- ----------------------------------------------------------------------------
CREATE FUNCTION fn_edad(p_fecha DATE)
RETURNS INT
DETERMINISTIC
RETURN TIMESTAMPDIFF(YEAR, p_fecha, CURDATE());;

-- ----------------------------------------------------------------------------
-- Entero aleatorio dentro de un intervalo cerrado
-- ----------------------------------------------------------------------------
CREATE FUNCTION fn_aleatorio_entre(p_min INT, p_max INT)
RETURNS INT
NOT DETERMINISTIC
NO SQL
BEGIN
  IF p_min IS NULL OR p_max IS NULL OR p_max < p_min THEN
    RETURN p_min;
  END IF;
  RETURN p_min + FLOOR(RAND() * (p_max - p_min + 1));
END;;

-- ----------------------------------------------------------------------------
-- Devuelve 1 con la probabilidad indicada (0-100) y 0 en caso contrario
-- ----------------------------------------------------------------------------
CREATE FUNCTION fn_probabilidad(p_porcentaje DECIMAL(5,2))
RETURNS TINYINT
NOT DETERMINISTIC
NO SQL
BEGIN
  IF p_porcentaje IS NULL THEN
    SET p_porcentaje = 50;
  END IF;
  IF p_porcentaje <= 0 THEN RETURN 0; END IF;
  IF p_porcentaje >= 100 THEN RETURN 1; END IF;
  RETURN IF(RAND() * 100 < p_porcentaje, 1, 0);
END;;

-- ----------------------------------------------------------------------------
-- Genero aleatorio con distribucion equilibrada
-- ----------------------------------------------------------------------------
CREATE FUNCTION fn_genero_aleatorio()
RETURNS VARCHAR(10)
NOT DETERMINISTIC
NO SQL
RETURN ELT(fn_aleatorio_entre(1, 10),
           'M','M','M','M','F','F','F','F','Otro','Otro');;

-- ----------------------------------------------------------------------------
-- ID de un pais activo elegido al azar
-- ----------------------------------------------------------------------------
CREATE FUNCTION fn_pais_aleatorio()
RETURNS INT
NOT DETERMINISTIC
READS SQL DATA
BEGIN
  DECLARE v_id INT;
  SELECT ID INTO v_id
  FROM tb_countries
  WHERE status = b'1'
  ORDER BY RAND()
  LIMIT 1;
  RETURN IFNULL(v_id, 1);
END;;

-- ----------------------------------------------------------------------------
-- Nombre de pila coherente con el genero y el pais
-- ----------------------------------------------------------------------------
CREATE FUNCTION fn_nombre_aleatorio(p_genero VARCHAR(10), p_pais VARCHAR(80))
RETURNS VARCHAR(60)
NOT DETERMINISTIC
NO SQL
BEGIN
  IF p_pais = 'Estados Unidos' THEN
    RETURN CASE
      WHEN p_genero = 'M' THEN ELT(fn_aleatorio_entre(1, 24),
        'James','Michael','Robert','John','David','William','Richard','Joseph',
        'Thomas','Charles','Christopher','Daniel','Matthew','Anthony','Mark',
        'Donald','Steven','Paul','Andrew','Joshua','Kenneth','Kevin','Brian','Jason')
      WHEN p_genero = 'F' THEN ELT(fn_aleatorio_entre(1, 24),
        'Mary','Patricia','Jennifer','Linda','Elizabeth','Barbara','Susan','Jessica',
        'Sarah','Karen','Nancy','Lisa','Betty','Margaret','Sandra','Ashley',
        'Kimberly','Emily','Donna','Michelle','Carol','Amanda','Dorothy','Melissa')
      ELSE ELT(fn_aleatorio_entre(1, 8),
        'Alex','Jordan','Taylor','Casey','Morgan','Riley','Jamie','Avery')
    END;
  END IF;

  RETURN CASE
    WHEN p_genero = 'M' THEN ELT(fn_aleatorio_entre(1, 30),
      'Jose','Luis','Carlos','Juan','Miguel','Jorge','Francisco','Jesus','Alejandro',
      'Pedro','Manuel','Ricardo','Daniel','Fernando','Roberto','Eduardo','Javier',
      'Andres','Sergio','Raul','Arturo','Enrique','Oscar','Hector','Ivan','Diego',
      'Pablo','Rafael','Alberto','Gerardo')
    WHEN p_genero = 'F' THEN ELT(fn_aleatorio_entre(1, 30),
      'Maria','Guadalupe','Ana','Sofia','Laura','Carmen','Elena','Patricia','Claudia',
      'Fernanda','Gabriela','Daniela','Valeria','Monica','Rosa','Adriana','Lucia',
      'Mariana','Alejandra','Diana','Veronica','Silvia','Paola','Karla','Andrea',
      'Isabel','Natalia','Camila','Renata','Ximena')
    ELSE ELT(fn_aleatorio_entre(1, 10),
      'Alex','Jordan','Taylor','Casey','Morgan','Riley','Jamie','Avery','Dani','Sam')
  END;
END;;

-- ----------------------------------------------------------------------------
-- Apellido aleatorio
-- ----------------------------------------------------------------------------
CREATE FUNCTION fn_apellido_aleatorio()
RETURNS VARCHAR(60)
NOT DETERMINISTIC
NO SQL
RETURN ELT(fn_aleatorio_entre(1, 32),
  'Garcia','Rodriguez','Martinez','Hernandez','Lopez','Gonzalez','Perez','Sanchez',
  'Ramirez','Torres','Flores','Rivera','Gomez','Diaz','Cruz','Morales','Ortiz',
  'Gutierrez','Chavez','Ramos','Ruiz','Alvarez','Mendoza','Vasquez','Castillo',
  'Jimenez','Moreno','Romero','Herrera','Medina','Aguilar','Vargas');;

-- ----------------------------------------------------------------------------
-- Fecha de nacimiento para un intervalo de edad
-- ----------------------------------------------------------------------------
CREATE FUNCTION fn_fecha_nacimiento(p_edad_min INT, p_edad_max INT)
RETURNS DATE
NOT DETERMINISTIC
NO SQL
BEGIN
  DECLARE v_edad INT;
  IF p_edad_min IS NULL THEN SET p_edad_min = 18; END IF;
  IF p_edad_max IS NULL OR p_edad_max < p_edad_min THEN SET p_edad_max = p_edad_min; END IF;
  SET v_edad = fn_aleatorio_entre(p_edad_min, p_edad_max);
  -- Se restan anos completos y despues dias sueltos para que la edad calculada
  -- con fn_edad() nunca quede por debajo del minimo solicitado (efecto de los
  -- anos bisiestos cuando se restan solo multiplos de 365 dias).
  RETURN DATE_SUB(DATE_SUB(CURDATE(), INTERVAL v_edad YEAR),
                  INTERVAL fn_aleatorio_entre(0, 364) DAY);
END;;

-- ----------------------------------------------------------------------------
-- Telefono y documento sinteticos con formato mexicano
-- ----------------------------------------------------------------------------
CREATE FUNCTION fn_telefono_aleatorio()
RETURNS VARCHAR(25)
NOT DETERMINISTIC
NO SQL
RETURN CONCAT('+52 ', fn_aleatorio_entre(200, 999), ' ',
              fn_aleatorio_entre(100, 999), ' ',
              LPAD(fn_aleatorio_entre(0, 9999), 4, '0'));;

CREATE FUNCTION fn_documento_aleatorio()
RETURNS VARCHAR(30)
NOT DETERMINISTIC
NO SQL
RETURN CONCAT('DOC-', LPAD(fn_aleatorio_entre(1, 999999), 6, '0'));;

-- ----------------------------------------------------------------------------
-- Ciudad y estado coherentes con el pais (para direcciones)
-- ----------------------------------------------------------------------------
CREATE FUNCTION fn_ciudad_aleatoria(p_pais_ID INT)
RETURNS VARCHAR(80)
NOT DETERMINISTIC
NO SQL
BEGIN
  DECLARE v_pais VARCHAR(80);
  SELECT name INTO v_pais FROM tb_countries WHERE ID = p_pais_ID;
  RETURN CASE v_pais
    WHEN 'Estados Unidos' THEN ELT(fn_aleatorio_entre(1, 10),
      'Nueva York','Los Angeles','Chicago','Houston','Phoenix','Filadelfia',
      'San Antonio','San Diego','Dallas','Miami')
    WHEN 'Mexico' THEN ELT(fn_aleatorio_entre(1, 10),
      'Ciudad de Mexico','Guadalajara','Monterrey','Puebla','Queretaro',
      'Merida','Tijuana','Leon','Toluca','Cancun')
    WHEN 'Canada' THEN ELT(fn_aleatorio_entre(1, 6),
      'Toronto','Montreal','Vancouver','Calgary','Ottawa','Edmonton')
    WHEN 'Espana' THEN ELT(fn_aleatorio_entre(1, 6),
      'Madrid','Barcelona','Valencia','Sevilla','Bilbao','Malaga')
    WHEN 'Colombia' THEN ELT(fn_aleatorio_entre(1, 6),
      'Bogota','Medellin','Cali','Barranquilla','Cartagena','Bucaramanga')
    WHEN 'Argentina' THEN ELT(fn_aleatorio_entre(1, 6),
      'Buenos Aires','Cordoba','Rosario','Mendoza','La Plata','Salta')
    WHEN 'Brasil' THEN ELT(fn_aleatorio_entre(1, 6),
      'Sao Paulo','Rio de Janeiro','Brasilia','Salvador','Curitiba','Recife')
    WHEN 'Chile' THEN ELT(fn_aleatorio_entre(1, 5),
      'Santiago','Valparaiso','Concepcion','La Serena','Antofagasta')
    WHEN 'Peru' THEN ELT(fn_aleatorio_entre(1, 5),
      'Lima','Arequipa','Cusco','Trujillo','Piura')
    ELSE 'Ciudad de Mexico'
  END;
END;;

CREATE FUNCTION fn_estado_geografico(p_pais_ID INT)
RETURNS VARCHAR(80)
NOT DETERMINISTIC
NO SQL
BEGIN
  DECLARE v_pais VARCHAR(80);
  SELECT name INTO v_pais FROM tb_countries WHERE ID = p_pais_ID;
  RETURN CASE v_pais
    WHEN 'Estados Unidos' THEN ELT(fn_aleatorio_entre(1, 8),
      'Nueva York','California','Illinois','Texas','Arizona','Pennsylvania',
      'Florida','Washington')
    WHEN 'Mexico' THEN ELT(fn_aleatorio_entre(1, 8),
      'CDMX','Jalisco','Nuevo Leon','Puebla','Queretaro','Yucatan',
      'Baja California','Guanajuato')
    WHEN 'Canada' THEN ELT(fn_aleatorio_entre(1, 5),
      'Ontario','Quebec','Columbia Britanica','Alberta','Ontario')
    WHEN 'Espana' THEN ELT(fn_aleatorio_entre(1, 5),
      'Madrid','Cataluna','Valencia','Andalucia','Pais Vasco')
    ELSE 'Region Metropolitana'
  END;
END;;

-- ----------------------------------------------------------------------------
-- Precio comercial y SKU unico por secuencia
-- ----------------------------------------------------------------------------
CREATE FUNCTION fn_precio_aleatorio()
RETURNS DECIMAL(10,2)
NOT DETERMINISTIC
NO SQL
RETURN ROUND(49 + RAND() * 19950, 2);;

CREATE FUNCTION fn_sku(p_prefijo VARCHAR(10), p_seq INT)
RETURNS VARCHAR(30)
DETERMINISTIC
RETURN CONCAT(UPPER(p_prefijo), '-2026-', LPAD(p_seq, 6, '0'));;

CREATE FUNCTION fn_nombre_producto(p_categoria VARCHAR(120), p_seq INT)
RETURNS VARCHAR(150)
NOT DETERMINISTIC
NO SQL
RETURN CONCAT(
  p_categoria, ' ',
  ELT(fn_aleatorio_entre(1, 8), 'Premium', 'Clasico', 'Pro', 'Eco',
      'Max', 'Plus', 'Essential', 'Signature'),
  ' ', LPAD(p_seq, 4, '0'));;

-- ----------------------------------------------------------------------------
-- Metricas reutilizables del catalogo
-- ----------------------------------------------------------------------------
CREATE FUNCTION fn_categoria_total(p_category_ID INT UNSIGNED)
RETURNS INT
READS SQL DATA
BEGIN
  DECLARE v_total INT;
  SELECT COUNT(DISTINCT product_ID) INTO v_total
  FROM tbd_products_categories
  WHERE category_ID = p_category_ID;
  RETURN IFNULL(v_total, 0);
END;;

CREATE FUNCTION fn_valor_inventario(p_product_ID INT)
RETURNS DECIMAL(14,2)
READS SQL DATA
BEGIN
  DECLARE v_valor DECIMAL(14,2);
  SELECT IFNULL(SUM(i.stock * p.price), 0) INTO v_valor
  FROM tb_products p
  LEFT JOIN tb_inventory i ON i.product_ID = p.ID
  WHERE p.ID = p_product_ID;
  RETURN IFNULL(v_valor, 0);
END;;

CREATE FUNCTION fn_promedio_rating(p_product_ID INT)
RETURNS DECIMAL(3,2)
READS SQL DATA
BEGIN
  DECLARE v_promedio DECIMAL(3,2);
  SELECT ROUND(AVG(rating), 2) INTO v_promedio
  FROM tb_reviews
  WHERE product_ID = p_product_ID AND status = b'1';
  RETURN IFNULL(v_promedio, 0);
END;;

DELIMITER ;

SELECT 'FUNCIONES_AUXILIARES_OK' AS resultado;
SELECT COUNT(*) AS total_funciones
FROM information_schema.ROUTINES
WHERE ROUTINE_SCHEMA = 'db_test' AND ROUTINE_TYPE = 'FUNCTION';
