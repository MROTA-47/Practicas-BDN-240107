-- ============================================================================
-- PRACTICA 03 - DATOS BASE DEL MODELO DE E-COMMERCE
-- Alumno: Rene David Cabrera Gonzalez | Matricula: 240107
-- Base: db_test | MySQL 8.0.36
-- ============================================================================
-- Carga los catalogos indispensables antes de la simulacion masiva:
--   30 paises, 7 roles, 8 cuentas base, 20 proveedores, 5 almacenes,
--   5 paqueterias, 8 cupones y las 100 categorias/subcategorias.
-- Las contrasenas de tb_users se guardan con SHA-256, no en texto plano.
-- ============================================================================

USE db_test;

-- ----------------------------------------------------------------------------
-- 1. Paises
-- ----------------------------------------------------------------------------
INSERT INTO tb_countries (ID, iso_code, name, region, status) VALUES
  (1, 'USA', 'Estados Unidos', 'America del Norte', b'1'),
  (2, 'MEX', 'Mexico', 'America del Norte', b'1'),
  (3, 'CAN', 'Canada', 'America del Norte', b'1'),
  (4, 'ESP', 'Espana', 'Europa', b'1'),
  (5, 'COL', 'Colombia', 'America del Sur', b'1'),
  (6, 'ARG', 'Argentina', 'America del Sur', b'1'),
  (7, 'BRA', 'Brasil', 'America del Sur', b'1'),
  (8, 'CHL', 'Chile', 'America del Sur', b'1'),
  (9, 'PER', 'Peru', 'America del Sur', b'1'),
  (10, 'ECU', 'Ecuador', 'America del Sur', b'1'),
  (11, 'GTM', 'Guatemala', 'America Central', b'1'),
  (12, 'HND', 'Honduras', 'America Central', b'1'),
  (13, 'SLV', 'El Salvador', 'America Central', b'1'),
  (14, 'CRI', 'Costa Rica', 'America Central', b'1'),
  (15, 'PAN', 'Panama', 'America Central', b'1'),
  (16, 'NIC', 'Nicaragua', 'America Central', b'1'),
  (17, 'DOM', 'Republica Dominicana', 'El Caribe', b'1'),
  (18, 'BOL', 'Bolivia', 'America del Sur', b'1'),
  (19, 'PRY', 'Paraguay', 'America del Sur', b'1'),
  (20, 'URY', 'Uruguay', 'America del Sur', b'1'),
  (21, 'VEN', 'Venezuela', 'America del Sur', b'1'),
  (22, 'PRT', 'Portugal', 'Europa', b'1'),
  (23, 'FRA', 'Francia', 'Europa', b'1'),
  (24, 'DEU', 'Alemania', 'Europa', b'1'),
  (25, 'ITA', 'Italia', 'Europa', b'1'),
  (26, 'GBR', 'Reino Unido', 'Europa', b'1'),
  (27, 'JPN', 'Japon', 'Asia', b'1'),
  (28, 'CHN', 'China', 'Asia', b'1'),
  (29, 'IND', 'India', 'Asia', b'1'),
  (30, 'AUS', 'Australia', 'Oceania', b'1');

-- ----------------------------------------------------------------------------
-- 2. Roles del sistema
-- ----------------------------------------------------------------------------
INSERT INTO tb_roles (ID, name, description, status) VALUES
  (1, 'superadmin', 'Control total del sistema, usuarios, privilegios y respaldos.', b'1'),
  (2, 'admin', 'Administracion general de la base y de los catalogos.', b'1'),
  (3, 'support', 'Atencion a clientes, consulta de ordenes y actualizacion de envios.', b'1'),
  (4, 'seller', 'Alta y mantenimiento de productos, inventario y categorias.', b'1'),
  (5, 'buyer', 'Compra de productos, carrito, ordenes, pagos y resenas.', b'1'),
  (6, 'common_user', 'Usuario registrado con carrito y lista de deseos.', b'1'),
  (7, 'user_not_registered', 'Visitante sin cuenta: solo consulta el catalogo publico.', b'1');

-- ----------------------------------------------------------------------------
-- 3. Cuentas base (la simulacion crea despues las 7,500 cuentas sinteticas)
-- ----------------------------------------------------------------------------
INSERT INTO tb_users (ID, email, nick, password, status, creation_date, last_login) VALUES
  (1, 'rene.cabrera@correo.itc.mx', 'rene.cabrera', SHA2('240107', 256), b'1', '2026-10-01 09:00:00', '2026-11-11 21:40:00'),
  (2, 'marco.ramirez@utxicotepec.edu.mx', 'marco.ramirez', SHA2('qwerty123', 256), b'1', '2026-10-01 09:00:00', '2026-11-10 09:15:00'),
  (3, 'aaron@correo.itc.mx', 'aaron', SHA2('240045', 256), b'1', '2026-10-01 09:00:00', '2026-11-09 16:20:00'),
  (4, 'seller1@correo.itc.mx', 'seller1', SHA2('240108', 256), b'1', '2026-10-01 09:00:00', '2026-11-12 08:05:00'),
  (5, 'seller2@correo.itc.mx', 'seller2', SHA2('240109', 256), b'1', '2026-10-01 09:00:00', '2026-11-12 08:10:00'),
  (6, 'karina.lopez@correo.itc.mx', 'karina.lopez', SHA2('240333', 256), b'1', '2026-10-01 09:00:00', '2026-11-08 13:45:00'),
  (7, 'paola.serrano@correo.itc.mx', 'paola.serrano', SHA2('240552', 256), b'1', '2026-10-01 09:00:00', '2026-11-07 18:30:00'),
  (8, 'invitado@correo.itc.mx', 'invitado', SHA2('240000', 256), b'1', '2026-10-01 09:00:00', NULL);

-- ----------------------------------------------------------------------------
-- 4. Datos personales de las cuentas base
-- ----------------------------------------------------------------------------
INSERT INTO tb_people (ID, user_ID, first_name, last_name, birth_date, gender, country_ID, phone, document_number) VALUES
  (1, 1, 'Rene David', 'Cabrera Gonzalez', '2003-05-14', 'M', 2, '+52 771 245 8710', 'DOC-240107'),
  (2, 2, 'Marco Antonio', 'Ramirez Hernandez', '1981-02-11', 'M', 2, '+52 771 118 4402', 'DOC-000815'),
  (3, 3, 'Aaron', 'Lopez Martinez', '2002-09-23', 'M', 2, '+52 771 330 5561', 'DOC-240045'),
  (4, 4, 'Diego', 'Ex Mendoza', '2003-01-19', 'M', 2, '+52 771 448 9021', 'DOC-240709'),
  (5, 5, 'Oliver', 'Sanchez Torres', '2002-11-02', 'M', 2, '+52 771 209 7743', 'DOC-240615'),
  (6, 6, 'Karina', 'Lopez Serrano', '2001-06-30', 'F', 2, '+52 771 550 1188', 'DOC-240333'),
  (7, 7, 'Paola', 'Serrano Reyes', '2004-03-08', 'F', 2, '+52 771 661 2204', 'DOC-240552'),
  (8, 8, 'Invitado', 'Sin Registro', '2000-01-01', 'Otro', 2, NULL, NULL);

-- ----------------------------------------------------------------------------
-- 5. Asignacion de roles y rol predeterminado
-- ----------------------------------------------------------------------------
INSERT INTO tbd_users_roles (user_ID, role_ID, is_default, status) VALUES
  (1, 1, b'1', b'1'),
  (2, 2, b'1', b'1'),
  (3, 3, b'1', b'1'),
  (4, 4, b'1', b'1'),
  (5, 4, b'1', b'1'),
  (6, 5, b'1', b'1'),
  (7, 6, b'1', b'1'),
  (8, 7, b'1', b'1');

-- ----------------------------------------------------------------------------
-- 6. Proveedores
-- ----------------------------------------------------------------------------
INSERT INTO tb_suppliers (ID, name, tax_id, email, phone, country_ID, status) VALUES
  (1, 'TechNova SA de CV', 'TNO260115AB1', 'ventas@technova.mx', '+52 55 4821 7600', 2, b'1'),
  (2, 'Distribuidora Aurora', 'DAU180422CD3', 'contacto@aurora.mx', '+52 33 3812 4400', 2, b'1'),
  (3, 'Global Retail Partners', 'GRP170908EF5', 'sales@globalretail.com', '+1 212 555 0184', 1, b'1'),
  (4, 'Casa del Hogar Integral', 'CHI150611GH7', 'proveedores@casahogar.mx', '+52 81 8340 2255', 2, b'1'),
  (5, 'Deportes y Aventura MX', 'DAM190227IJ9', 'compras@deportesaventura.mx', '+52 442 218 9030', 2, b'1'),
  (6, 'Papelera Nacional', 'PNA160314KL2', 'ventas@papeleranacional.mx', '+52 55 5510 8877', 2, b'1'),
  (7, 'Electro Mundo Distribucion', 'EMD200105MN4', 'contacto@electromundo.mx', '+52 33 1590 3344', 2, b'1'),
  (8, 'Moda Global Import', 'MGI180720OP6', 'info@modaglobal.com', '+1 305 555 0147', 1, b'1'),
  (9, 'Sabores del Sur', 'SDS140902QR8', 'pedidos@saboresdelsur.mx', '+52 999 912 4410', 2, b'1'),
  (10, 'Limpieza Total Profesional', 'LTP191128ST1', 'ventas@limpiezatotal.mx', '+52 55 6732 1190', 2, b'1'),
  (11, 'Andes Trading Company', 'ATC160517UV3', 'sales@andestrading.cl', '+56 2 2345 6710', 8, b'1'),
  (12, 'Iberia Supply Solutions', 'ISS170223WX5', 'compras@iberiasupply.es', '+34 91 445 2200', 4, b'1'),
  (13, 'Maple Commerce Group', 'MCG150809YZ7', 'orders@maplecommerce.ca', '+1 416 555 0132', 3, b'1'),
  (14, 'Pacific Rim Imports', 'PRI190430AB2', 'ventas@pacificrim.mx', '+52 664 220 7788', 2, b'1'),
  (15, 'Brasil Distribuidora Sul', 'BDS180611CD4', 'contato@dsul.com.br', '+55 11 3344 7788', 7, b'1'),
  (16, 'Alianza Comercial Andina', 'ACA170315EF6', 'ventas@alianzaandina.co', '+57 1 745 2210', 5, b'1'),
  (17, 'Nordic Home Supply', 'NHS160922GH8', 'sales@nordichome.eu', '+49 30 555 0198', 24, b'1'),
  (18, 'Sunrise Electronics', 'SEL200714IJ1', 'contact@sunriseelec.jp', '+81 3 5555 0121', 27, b'1'),
  (19, 'Mercado Central Mayorista', 'MCM150201KL3', 'pedidos@mercadocentral.mx', '+52 55 5789 4411', 2, b'1'),
  (20, 'Importadora del Caribe', 'IDC180826MN5', 'ventas@importadoracaribe.do', '+1 809 555 0166', 17, b'1');

-- ----------------------------------------------------------------------------
-- 7. Almacenes
-- ----------------------------------------------------------------------------
INSERT INTO tb_warehouses (ID, name, location, capacity, status) VALUES
  (1, 'Almacen Central CDMX', 'Av. Central 1450, Ciudad de Mexico', 120000, b'1'),
  (2, 'Almacen Guadalajara', 'Av. Lopez Mateos 3200, Guadalajara, Jalisco', 85000, b'1'),
  (3, 'Almacen Monterrey', 'Carretera Miguel Aleman 410, Monterrey, Nuevo Leon', 76000, b'1'),
  (4, 'Almacen Queretaro', 'Parque Industrial Benito Juarez, Queretaro', 64000, b'1'),
  (5, 'Almacen Puebla', 'Blvd. Forjadores 2100, Puebla', 52000, b'1');

-- ----------------------------------------------------------------------------
-- 8. Paqueterias
-- ----------------------------------------------------------------------------
INSERT INTO tb_carriers (ID, name, tracking_url, phone, status) VALUES
  (1, 'DHL Express', 'https://www.dhl.com/mx-es/home/rastreo.html', '+52 55 5345 7000', b'1'),
  (2, 'FedEx Mexico', 'https://www.fedex.com/es-mx/tracking.html', '+52 55 5228 9900', b'1'),
  (3, 'Estafeta', 'https://www.estafeta.com/rastreo', '+52 55 5550 2200', b'1'),
  (4, 'UPS Mexico', 'https://www.ups.com/mx/es/tracking', '+52 55 9171 0800', b'1'),
  (5, 'Paquetexpress', 'https://www.paquetexpress.com.mx/rastreo', '+52 81 8133 0000', b'1');

-- ----------------------------------------------------------------------------
-- 9. Cupones
-- ----------------------------------------------------------------------------
INSERT INTO tb_coupons (ID, code, description, discount_type, discount_value, valid_from, valid_to, usage_limit, used_count, status) VALUES
  (1, 'BIENVENIDO10', '10% de descuento en la primera compra', 'Porcentaje', 10.00, '2026-01-01', '2026-12-31', 500, 0, b'1'),
  (2, 'VERANO15', '15% de descuento de temporada', 'Porcentaje', 15.00, '2026-06-01', '2026-08-31', 300, 0, b'1'),
  (3, 'BUENFIN20', '20% de descuento en El Buen Fin', 'Porcentaje', 20.00, '2026-11-10', '2026-11-20', 1000, 0, b'1'),
  (4, 'ENVIOGRATIS', 'Descuento equivalente al envio', 'Monto', 99.00, '2026-01-01', '2026-12-31', 800, 0, b'1'),
  (5, 'TECH500', '500 pesos de descuento en electronica', 'Monto', 500.00, '2026-03-01', '2026-12-31', 200, 0, b'1'),
  (6, 'HOGAR250', '250 pesos de descuento en hogar', 'Monto', 250.00, '2026-02-01', '2026-12-31', 200, 0, b'1'),
  (7, 'BLACKFRIDAY', '25% de descuento en Black Friday', 'Porcentaje', 25.00, '2026-11-27', '2026-11-30', 1500, 0, b'1'),
  (8, 'CYBER30', '30% de descuento en Cyber Monday', 'Porcentaje', 30.00, '2026-11-30', '2026-12-01', 1500, 0, b'1');

-- ----------------------------------------------------------------------------
-- 10. Categorias y subcategorias (catalogo jerarquico de 100 registros)
-- ----------------------------------------------------------------------------
INSERT INTO tbc_categories (ID, name, description, sup_id_category, status) VALUES
  (1, 'Ropa', 'Prendas de vestir para todas las edades y estilos.', NULL, b'1'),
  (2, 'Hombre', 'Ropa para hombre.', 1, b'1'),
  (3, 'Mujer', 'Ropa para mujer.', 1, b'1'),
  (4, 'Unisex', 'Ropa y prendas sin distinción de género.', 1, b'1'),
  (5, 'Caballero', 'Prendas de línea formal y casual para caballero.', 2, b'1'),
  (6, 'Juvenil Hombre', 'Moda juvenil para hombre.', 2, b'1'),
  (7, 'Dama', 'Prendas de línea formal y casual para dama.', 3, b'1'),
  (8, 'Juvenil Mujer', 'Moda juvenil para mujer.', 3, b'1'),
  (9, 'Bebés', 'Ropa para bebés.', 4, b'1'),
  (10, 'Niños', 'Ropa para niños.', 4, b'1'),
  (11, 'Niñas', 'Ropa para niñas.', 4, b'1'),
  (12, 'Adolescentes', 'Ropa para adolescentes.', 4, b'1'),
  (13, 'Playeras', 'Playeras, camisetas y polos para hombre.', 2, b'1'),
  (14, 'Pantalones', 'Jeans, chinos y pantalones para hombre.', 2, b'1'),
  (15, 'Vestidos', 'Vestidos casuales, formales y de temporada.', 3, b'1'),
  (16, 'Blusas', 'Blusas y tops para mujer.', 3, b'1'),
  (17, 'Sudaderas', 'Sudaderas y hoodies unisex.', 4, b'1'),
  (18, 'Ropa Deportiva', 'Prendas deportivas y athleisure unisex.', 4, b'1'),
  (19, 'Calzado', 'Zapatos y calzado para distintas actividades.', NULL, b'1'),
  (20, 'Calzado Hombre', 'Calzado para hombre.', 19, b'1'),
  (21, 'Calzado Mujer', 'Calzado para mujer.', 19, b'1'),
  (22, 'Calzado Infantil', 'Calzado para bebés, niños y niñas.', 19, b'1'),
  (23, 'Tenis', 'Tenis casuales, urbanos y deportivos.', 20, b'1'),
  (24, 'Zapatos Formales', 'Zapatos formales y de vestir.', 20, b'1'),
  (25, 'Tacones', 'Tacones, plataformas y zapatillas.', 21, b'1'),
  (26, 'Botas', 'Botas y botines.', 21, b'1'),
  (27, 'Sandalias', 'Sandalias y calzado ligero infantil.', 22, b'1'),
  (28, 'Accesorios', 'Complementos de moda y uso personal.', NULL, b'1'),
  (29, 'Bolsas y Mochilas', 'Bolsas, mochilas, maletines y cangureras.', 28, b'1'),
  (30, 'Joyería', 'Joyería y bisutería.', 28, b'1'),
  (31, 'Relojes', 'Relojes analógicos, digitales y smartwatches.', 28, b'1'),
  (32, 'Lentes', 'Lentes de sol y accesorios ópticos.', 28, b'1'),
  (33, 'Gorras y Sombreros', 'Gorras, sombreros y viseras.', 28, b'1'),
  (34, 'Cinturones', 'Cinturones casuales y formales.', 28, b'1'),
  (35, 'Carteras', 'Carteras, tarjeteros y monederos.', 28, b'1'),
  (36, 'Electrónica', 'Dispositivos electrónicos y accesorios tecnológicos.', NULL, b'1'),
  (37, 'Computación', 'Equipos y accesorios de cómputo.', 36, b'1'),
  (38, 'Telefonía', 'Smartphones y accesorios móviles.', 36, b'1'),
  (39, 'Audio', 'Equipos de audio personal y para el hogar.', 36, b'1'),
  (40, 'Video y TV', 'Pantallas, proyectores y dispositivos de video.', 36, b'1'),
  (41, 'Laptops', 'Computadoras portátiles.', 37, b'1'),
  (42, 'Componentes de PC', 'Procesadores, memorias, tarjetas y almacenamiento.', 37, b'1'),
  (43, 'Periféricos', 'Teclados, ratones, webcams y periféricos.', 37, b'1'),
  (44, 'Smartphones', 'Teléfonos inteligentes.', 38, b'1'),
  (45, 'Fundas y Protectores', 'Fundas, micas y protectores para móviles.', 38, b'1'),
  (46, 'Audífonos', 'Audífonos alámbricos, inalámbricos y TWS.', 39, b'1'),
  (47, 'Bocinas', 'Bocinas Bluetooth y sistemas de sonido.', 39, b'1'),
  (48, 'Smart TV', 'Televisores inteligentes y accesorios.', 40, b'1'),
  (49, 'Hogar y Cocina', 'Productos para equipar, organizar y decorar el hogar.', NULL, b'1'),
  (50, 'Cocina', 'Utensilios, vajilla y accesorios de cocina.', 49, b'1'),
  (51, 'Electrodomésticos', 'Electrodomésticos grandes y pequeños.', 49, b'1'),
  (52, 'Muebles', 'Muebles para hogar y oficina.', 49, b'1'),
  (53, 'Decoración', 'Artículos decorativos y ambientación.', 49, b'1'),
  (54, 'Recámara', 'Productos para dormitorio y descanso.', 49, b'1'),
  (55, 'Licuadoras', 'Licuadoras, procesadores y mezcladores.', 51, b'1'),
  (56, 'Cafeteras', 'Cafeteras y accesorios para café.', 51, b'1'),
  (57, 'Sofás', 'Sofás, sillones y salas.', 52, b'1'),
  (58, 'Iluminación', 'Lámparas, focos y soluciones de iluminación.', 53, b'1'),
  (59, 'Blancos', 'Sábanas, cobijas, almohadas y textiles.', 54, b'1'),
  (60, 'Belleza y Cuidado Personal', 'Productos de belleza, higiene y cuidado personal.', NULL, b'1'),
  (61, 'Maquillaje', 'Cosméticos y maquillaje.', 60, b'1'),
  (62, 'Cuidado de la Piel', 'Productos de skincare y dermocosmética.', 60, b'1'),
  (63, 'Cuidado del Cabello', 'Shampoo, acondicionadores y tratamientos.', 60, b'1'),
  (64, 'Perfumes', 'Fragancias para dama, caballero y unisex.', 60, b'1'),
  (65, 'Labios', 'Labiales, gloss y delineadores.', 61, b'1'),
  (66, 'Rostro', 'Bases, correctores, polvos y rubores.', 61, b'1'),
  (67, 'Hidratantes', 'Cremas y geles hidratantes.', 62, b'1'),
  (68, 'Protección Solar', 'Protectores solares faciales y corporales.', 62, b'1'),
  (69, 'Deportes y Aire Libre', 'Artículos deportivos, fitness y actividades al aire libre.', NULL, b'1'),
  (70, 'Fitness', 'Equipo y accesorios para entrenamiento.', 69, b'1'),
  (71, 'Fútbol', 'Balones, uniformes y accesorios de fútbol.', 69, b'1'),
  (72, 'Running', 'Artículos para correr y entrenamiento cardiovascular.', 69, b'1'),
  (73, 'Ciclismo', 'Bicicletas, cascos y accesorios.', 69, b'1'),
  (74, 'Pesas y Mancuernas', 'Pesas libres y accesorios de fuerza.', 70, b'1'),
  (75, 'Yoga', 'Tapetes, bloques y accesorios de yoga.', 70, b'1'),
  (76, 'Camping', 'Tiendas, mochilas y equipo de campismo.', 69, b'1'),
  (77, 'Juguetes y Videojuegos', 'Juguetes, juegos de mesa y videojuegos.', NULL, b'1'),
  (78, 'Juguetes Educativos', 'Juguetes de aprendizaje y STEM.', 77, b'1'),
  (79, 'Figuras y Coleccionables', 'Figuras, modelos y artículos coleccionables.', 77, b'1'),
  (80, 'Videojuegos', 'Juegos físicos y digitales.', 77, b'1'),
  (81, 'Consolas', 'Consolas de videojuegos.', 80, b'1'),
  (82, 'Accesorios Gaming', 'Controles, headsets y accesorios gamer.', 80, b'1'),
  (83, 'Juegos de Mesa', 'Juegos de mesa, cartas y estrategia.', 77, b'1'),
  (84, 'Libros y Papelería', 'Libros, material escolar y artículos de oficina.', NULL, b'1'),
  (85, 'Libros', 'Libros impresos y colecciones.', 84, b'1'),
  (86, 'Papelería', 'Cuadernos, escritura y material escolar.', 84, b'1'),
  (87, 'Tecnología y Programación', 'Libros de tecnología, informática y programación.', 85, b'1'),
  (88, 'Oficina', 'Organización, archivo y consumibles de oficina.', 86, b'1'),
  (89, 'Automotriz', 'Accesorios, refacciones y cuidado automotriz.', NULL, b'1'),
  (90, 'Accesorios para Auto', 'Accesorios interiores y exteriores.', 89, b'1'),
  (91, 'Cuidado Automotriz', 'Limpieza, ceras y mantenimiento estético.', 89, b'1'),
  (92, 'Refacciones', 'Refacciones y componentes automotrices.', 89, b'1'),
  (93, 'Mascotas', 'Productos para el cuidado y bienestar de mascotas.', NULL, b'1'),
  (94, 'Perros', 'Alimento, accesorios y cuidado para perros.', 93, b'1'),
  (95, 'Gatos', 'Alimento, accesorios y cuidado para gatos.', 93, b'1'),
  (96, 'Campañas y Ofertas', 'Categoría comercial para agrupar campañas, promociones y temporalidades.', NULL, b'1'),
  (97, 'Hot Sale', 'Selección promocional de productos para la campaña Hot Sale.', 96, b'1'),
  (98, 'Black Friday', 'Selección promocional de productos para Black Friday.', 96, b'1'),
  (99, 'Buen Fin', 'Selección promocional de productos para El Buen Fin.', 96, b'1'),
  (100, 'Cyber Monday', 'Selección promocional de productos para Cyber Monday.', 96, b'1');

-- ----------------------------------------------------------------------------
-- Comprobacion de la carga base
-- ----------------------------------------------------------------------------
SELECT 'DATOS_BASE_OK' AS resultado;
SELECT
  (SELECT COUNT(*) FROM tb_countries) AS paises,
  (SELECT COUNT(*) FROM tb_roles) AS roles,
  (SELECT COUNT(*) FROM tb_users) AS usuarios_base,
  (SELECT COUNT(*) FROM tb_people) AS personas_base,
  (SELECT COUNT(*) FROM tb_suppliers) AS proveedores,
  (SELECT COUNT(*) FROM tb_warehouses) AS almacenes,
  (SELECT COUNT(*) FROM tb_carriers) AS paqueterias,
  (SELECT COUNT(*) FROM tb_coupons) AS cupones,
  (SELECT COUNT(*) FROM tbc_categories) AS categorias,
  (SELECT COUNT(*) FROM tbc_categories WHERE sup_id_category IS NULL) AS categorias_raiz,
  (SELECT COUNT(*) FROM tbc_categories WHERE sup_id_category IS NOT NULL) AS subcategorias;
