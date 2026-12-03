CREATE DATABASE  IF NOT EXISTS `pivot_db` /*!40100 DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci */ /*!80016 DEFAULT ENCRYPTION='N' */;
USE `pivot_db`;
-- MySQL dump 10.13  Distrib 8.0.45, for Win64 (x86_64)
--
-- Host: localhost    Database: pivot_db
-- ------------------------------------------------------
-- Server version	8.0.46

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Table structure for table `amenidades`
--

DROP TABLE IF EXISTS `amenidades`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `amenidades` (
  `id_amenidad` int NOT NULL AUTO_INCREMENT,
  `nombre` varchar(50) NOT NULL,
  `icono` varchar(50) DEFAULT NULL,
  PRIMARY KEY (`id_amenidad`),
  UNIQUE KEY `nombre` (`nombre`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `amenidades`
--

LOCK TABLES `amenidades` WRITE;
/*!40000 ALTER TABLE `amenidades` DISABLE KEYS */;
INSERT INTO `amenidades` VALUES (1,'WiFi','wifi'),(2,'Alberca','waves'),(3,'Pet Friendly','paw'),(4,'Estacionamiento','car');
/*!40000 ALTER TABLE `amenidades` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `auditoria_logs`
--

DROP TABLE IF EXISTS `auditoria_logs`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `auditoria_logs` (
  `id_log` bigint NOT NULL AUTO_INCREMENT,
  `id_usuario` int DEFAULT NULL,
  `usuario_nombre` varchar(100) DEFAULT NULL,
  `accion` varchar(20) NOT NULL,
  `nombre_tabla` varchar(50) NOT NULL,
  `record_id` int NOT NULL,
  `datos_anteriores` json DEFAULT NULL,
  `datos_nuevos` json DEFAULT NULL,
  `fecha_accion` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id_log`),
  KEY `id_usuario` (`id_usuario`),
  CONSTRAINT `auditoria_logs_ibfk_1` FOREIGN KEY (`id_usuario`) REFERENCES `usuarios` (`id_usuario`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `auditoria_logs`
--

LOCK TABLES `auditoria_logs` WRITE;
/*!40000 ALTER TABLE `auditoria_logs` DISABLE KEYS */;
/*!40000 ALTER TABLE `auditoria_logs` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `categorias`
--

DROP TABLE IF EXISTS `categorias`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `categorias` (
  `id_categoria` int NOT NULL AUTO_INCREMENT,
  `nombre` varchar(50) NOT NULL,
  `icono` varchar(50) DEFAULT NULL,
  PRIMARY KEY (`id_categoria`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `categorias`
--

LOCK TABLES `categorias` WRITE;
/*!40000 ALTER TABLE `categorias` DISABLE KEYS */;
INSERT INTO `categorias` VALUES (1,'Hotel','bed'),(2,'Restaurante','utensils'),(3,'Sitio Turístico','mountain');
/*!40000 ALTER TABLE `categorias` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `favoritos`
--

DROP TABLE IF EXISTS `favoritos`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `favoritos` (
  `id_usuario` int NOT NULL,
  `id_negocio` int NOT NULL,
  `fecha_agregado` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id_usuario`,`id_negocio`),
  KEY `id_negocio` (`id_negocio`),
  CONSTRAINT `favoritos_ibfk_1` FOREIGN KEY (`id_usuario`) REFERENCES `usuarios` (`id_usuario`) ON DELETE CASCADE,
  CONSTRAINT `favoritos_ibfk_2` FOREIGN KEY (`id_negocio`) REFERENCES `negocios` (`id_negocio`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `favoritos`
--

LOCK TABLES `favoritos` WRITE;
/*!40000 ALTER TABLE `favoritos` DISABLE KEYS */;
INSERT INTO `favoritos` VALUES (1,1,'2026-11-27 00:01:33'),(1,5,'2026-11-27 00:01:38'),(1,9,'2026-11-27 00:46:53'),(2,9,'2026-11-27 00:59:14');
/*!40000 ALTER TABLE `favoritos` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `galeria_negocio`
--

DROP TABLE IF EXISTS `galeria_negocio`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `galeria_negocio` (
  `id_foto` int NOT NULL AUTO_INCREMENT,
  `id_negocio` int NOT NULL,
  `ruta_foto` varchar(255) NOT NULL,
  `es_portada` tinyint(1) DEFAULT '0',
  PRIMARY KEY (`id_foto`),
  KEY `id_negocio` (`id_negocio`),
  CONSTRAINT `galeria_negocio_ibfk_1` FOREIGN KEY (`id_negocio`) REFERENCES `negocios` (`id_negocio`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=10 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `galeria_negocio`
--

LOCK TABLES `galeria_negocio` WRITE;
/*!40000 ALTER TABLE `galeria_negocio` DISABLE KEYS */;
INSERT INTO `galeria_negocio` VALUES (1,1,'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRRI14rgb8VX55Cd981E5UHHJfJVa4JrFTgqjkvGmM9XPMqzq87XUSn7AY&s=10',1),(2,4,'https://i.pinimg.com/736x/35/c8/b8/35c8b83f207b3f131f5837720b8fe937.jpg',1),(3,5,'https://i.redd.it/js6lg9sbuyxe1.jpeg',1),(4,7,'https://images.unsplash.com/photo-1566073771259-6a8506099945?w=1200',1),(5,8,'https://images.unsplash.com/photo-1551504734-5ee1c4a1479b?w=1200',1),(6,9,'https://i.pinimg.com/originals/78/55/cb/7855cba5247789a1056006a956c24ed4.gif',1),(7,11,'https://images.unsplash.com/photo-1500530855697-b586d89ba3ee?w=1200',1),(9,12,'https://images.unsplash.com/photo-1566073771259-6a8506099945?w=1200',1);
/*!40000 ALTER TABLE `galeria_negocio` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `hoteles`
--

DROP TABLE IF EXISTS `hoteles`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `hoteles` (
  `id_negocio` int NOT NULL,
  `precio_por_noche` decimal(10,2) DEFAULT NULL,
  `hora_check_in` time DEFAULT NULL,
  `hora_check_out` time DEFAULT NULL,
  `estrellas` tinyint(1) DEFAULT NULL,
  `abierto_24_horas` tinyint(1) NOT NULL DEFAULT '0',
  PRIMARY KEY (`id_negocio`),
  CONSTRAINT `hoteles_ibfk_1` FOREIGN KEY (`id_negocio`) REFERENCES `negocios` (`id_negocio`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `hoteles`
--

LOCK TABLES `hoteles` WRITE;
/*!40000 ALTER TABLE `hoteles` DISABLE KEYS */;
INSERT INTO `hoteles` VALUES (1,1450.00,'15:00:00','12:00:00',4,0),(3,800.00,'15:00:00','12:00:00',4,0),(7,900.00,'06:00:00','22:00:00',4,0),(9,600.00,NULL,NULL,5,1),(12,600.00,NULL,NULL,3,1);
/*!40000 ALTER TABLE `hoteles` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `negocio_amenidades`
--

DROP TABLE IF EXISTS `negocio_amenidades`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `negocio_amenidades` (
  `id_negocio` int NOT NULL,
  `id_amenidad` int NOT NULL,
  PRIMARY KEY (`id_negocio`,`id_amenidad`),
  KEY `id_amenidad` (`id_amenidad`),
  CONSTRAINT `negocio_amenidades_ibfk_1` FOREIGN KEY (`id_negocio`) REFERENCES `negocios` (`id_negocio`) ON DELETE CASCADE,
  CONSTRAINT `negocio_amenidades_ibfk_2` FOREIGN KEY (`id_amenidad`) REFERENCES `amenidades` (`id_amenidad`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `negocio_amenidades`
--

LOCK TABLES `negocio_amenidades` WRITE;
/*!40000 ALTER TABLE `negocio_amenidades` DISABLE KEYS */;
INSERT INTO `negocio_amenidades` VALUES (1,1),(4,1),(7,1),(9,1),(1,2),(7,2),(9,2),(9,3),(4,4),(9,4);
/*!40000 ALTER TABLE `negocio_amenidades` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `negocios`
--

DROP TABLE IF EXISTS `negocios`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `negocios` (
  `id_negocio` int NOT NULL AUTO_INCREMENT,
  `slug` varchar(100) NOT NULL,
  `id_usuario` int NOT NULL,
  `id_categoria` int NOT NULL,
  `nombre_negocio` varchar(100) NOT NULL,
  `descripcion` text,
  `direccion` varchar(255) DEFAULT NULL,
  `ubicacion_lat` decimal(10,8) DEFAULT NULL,
  `ubicacion_lon` decimal(11,8) DEFAULT NULL,
  `estado` enum('pendiente','aprobado','rechazado') DEFAULT 'pendiente',
  `razon_rechazo` text,
  `aprobado_por` int DEFAULT NULL,
  `fecha_aprobacion` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted_at` timestamp NULL DEFAULT NULL,
  `otras_amenidades` varchar(500) DEFAULT NULL,
  PRIMARY KEY (`id_negocio`),
  UNIQUE KEY `slug` (`slug`),
  KEY `id_usuario` (`id_usuario`),
  KEY `id_categoria` (`id_categoria`),
  KEY `aprobado_por` (`aprobado_por`),
  CONSTRAINT `negocios_ibfk_1` FOREIGN KEY (`id_usuario`) REFERENCES `usuarios` (`id_usuario`),
  CONSTRAINT `negocios_ibfk_2` FOREIGN KEY (`id_categoria`) REFERENCES `categorias` (`id_categoria`),
  CONSTRAINT `negocios_ibfk_3` FOREIGN KEY (`aprobado_por`) REFERENCES `usuarios` (`id_usuario`) ON DELETE SET NULL
) ENGINE=InnoDB AUTO_INCREMENT=13 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `negocios`
--

LOCK TABLES `negocios` WRITE;
/*!40000 ALTER TABLE `negocios` DISABLE KEYS */;
INSERT INTO `negocios` VALUES (1,'hotel-casa-blanca',2,1,'Hotel Casa Blanca','Hotel céntrico con vista al mar','Av. Costera 123',NULL,NULL,'aprobado',NULL,1,'2026-11-26 23:47:21','2026-11-26 23:23:18','2026-11-26 23:47:21',NULL,NULL),(3,'hotel-prueba-api-85b40eff',2,1,'Hotel Prueba API','Negocio temporal creado para validar el esquema nuevo',NULL,0.00000000,0.00000000,'aprobado',NULL,1,'2026-11-26 23:48:55','2026-11-26 23:45:12','2026-11-26 23:48:55',NULL,NULL),(4,'restaurante-miku-lito',2,2,'Restaurante Miku-Lito','El restaurante de la Miku BROOOOOOO.','Av. Vocaloid 16',NULL,NULL,'aprobado',NULL,1,'2026-11-27 00:46:41','2026-11-26 23:55:20','2026-11-27 00:46:41',NULL,NULL),(5,'mirador-drill-teto',2,3,'Mirador Kasane Teto','Un mirador con aire de drill, vistas triples y cero compasión para las escaleras.','Cerro del Peinado',NULL,NULL,'aprobado',NULL,1,'2026-11-26 23:55:20','2026-11-26 23:55:20','2026-11-26 23:55:20',NULL,NULL),(7,'hotel-de-las-horas-073c726e',2,1,'Hotel de las Horas','Prueba visual de amenidades y horarios',NULL,0.00000000,0.00000000,'aprobado',NULL,1,'2026-11-27 00:46:42','2026-11-27 00:12:15','2026-11-27 00:46:42',NULL,'Terraza.'),(8,'teto-24-7-tacos-357b7501',2,2,'Teto 24/7 Tacos','Tacos y drill a cualquier hora',NULL,0.00000000,0.00000000,'aprobado',NULL,1,'2026-11-27 00:46:43','2026-11-27 00:25:14','2026-11-27 00:46:43',NULL,NULL),(9,'miku-hotel-5b56d2c6',2,1,'Miku hotel','Es el hotel oficial de la MIKUU',NULL,20.24313120,-97.94010920,'aprobado',NULL,1,'2026-11-27 01:01:34','2026-11-27 00:30:05','2026-11-27 01:01:34',NULL,'Musica del Kendrick Lamar'),(11,'mirador-teto-24-7-3dffe6cc',2,3,'Mirador Teto 24/7','Acceso eterno al mirador',NULL,20.27960000,-97.95480000,'aprobado',NULL,1,'2026-11-27 00:46:49','2026-11-27 00:41:09','2026-11-27 00:46:49',NULL,NULL),(12,'hotel-recepcion-24-7-f0a09bdd',2,1,'Hotel Recepcion 24/7','Recepci�n siempre despierta',NULL,20.27960000,-97.95480000,'pendiente',NULL,NULL,NULL,'2026-11-27 00:41:22','2026-11-27 00:41:22',NULL,NULL);
/*!40000 ALTER TABLE `negocios` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `resenas`
--

DROP TABLE IF EXISTS `resenas`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `resenas` (
  `id_resena` int NOT NULL AUTO_INCREMENT,
  `id_negocio` int NOT NULL,
  `id_usuario` int NOT NULL,
  `calificacion` tinyint(1) DEFAULT NULL,
  `comentario` text,
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id_resena`),
  KEY `id_negocio` (`id_negocio`),
  KEY `id_usuario` (`id_usuario`),
  CONSTRAINT `resenas_ibfk_1` FOREIGN KEY (`id_negocio`) REFERENCES `negocios` (`id_negocio`) ON DELETE CASCADE,
  CONSTRAINT `resenas_ibfk_2` FOREIGN KEY (`id_usuario`) REFERENCES `usuarios` (`id_usuario`) ON DELETE CASCADE,
  CONSTRAINT `resenas_chk_1` CHECK ((`calificacion` between 1 and 5))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `resenas`
--

LOCK TABLES `resenas` WRITE;
/*!40000 ALTER TABLE `resenas` DISABLE KEYS */;
/*!40000 ALTER TABLE `resenas` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `restaurantes`
--

DROP TABLE IF EXISTS `restaurantes`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `restaurantes` (
  `id_negocio` int NOT NULL,
  `tipo_comida` varchar(100) DEFAULT NULL,
  `horario_apertura` time DEFAULT NULL,
  `horario_cierre` time DEFAULT NULL,
  `servicio_domicilio` tinyint(1) DEFAULT '0',
  `abierto_24_horas` tinyint(1) NOT NULL DEFAULT '0',
  PRIMARY KEY (`id_negocio`),
  CONSTRAINT `restaurantes_ibfk_1` FOREIGN KEY (`id_negocio`) REFERENCES `negocios` (`id_negocio`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `restaurantes`
--

LOCK TABLES `restaurantes` WRITE;
/*!40000 ALTER TABLE `restaurantes` DISABLE KEYS */;
INSERT INTO `restaurantes` VALUES (4,'Sushi',NULL,NULL,0,1),(8,'Tacos drill',NULL,NULL,1,1);
/*!40000 ALTER TABLE `restaurantes` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `roles`
--

DROP TABLE IF EXISTS `roles`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `roles` (
  `id_rol` int NOT NULL AUTO_INCREMENT,
  `nombre` varchar(50) NOT NULL,
  `descripcion` text,
  PRIMARY KEY (`id_rol`),
  UNIQUE KEY `nombre` (`nombre`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `roles`
--

LOCK TABLES `roles` WRITE;
/*!40000 ALTER TABLE `roles` DISABLE KEYS */;
INSERT INTO `roles` VALUES (1,'admin','Administrador de la app.'),(2,'turista','Perfil de turista (rol por defecto al crear la cuenta).'),(3,'proveedor','Peril autorizado para subir negocios.');
/*!40000 ALTER TABLE `roles` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sitios_turisticos`
--

DROP TABLE IF EXISTS `sitios_turisticos`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sitios_turisticos` (
  `id_negocio` int NOT NULL,
  `costo_acceso` decimal(10,2) DEFAULT NULL,
  `dificultad` enum('baja','media','alta') DEFAULT NULL,
  `recomendaciones` text,
  `abierto_24_horas` tinyint(1) NOT NULL DEFAULT '0',
  PRIMARY KEY (`id_negocio`),
  CONSTRAINT `sitios_turisticos_ibfk_1` FOREIGN KEY (`id_negocio`) REFERENCES `negocios` (`id_negocio`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sitios_turisticos`
--

LOCK TABLES `sitios_turisticos` WRITE;
/*!40000 ALTER TABLE `sitios_turisticos` DISABLE KEYS */;
INSERT INTO `sitios_turisticos` VALUES (5,25.00,'alta','Lleva agua, zapatos antideslizantes y mucha actitud Teto.',0),(11,0.00,'alta','Subir con casco',1);
/*!40000 ALTER TABLE `sitios_turisticos` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `usuario_roles`
--

DROP TABLE IF EXISTS `usuario_roles`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `usuario_roles` (
  `id_usuario` int NOT NULL,
  `id_rol` int NOT NULL,
  PRIMARY KEY (`id_usuario`,`id_rol`),
  KEY `id_rol` (`id_rol`),
  CONSTRAINT `usuario_roles_ibfk_1` FOREIGN KEY (`id_usuario`) REFERENCES `usuarios` (`id_usuario`) ON DELETE CASCADE,
  CONSTRAINT `usuario_roles_ibfk_2` FOREIGN KEY (`id_rol`) REFERENCES `roles` (`id_rol`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `usuario_roles`
--

LOCK TABLES `usuario_roles` WRITE;
/*!40000 ALTER TABLE `usuario_roles` DISABLE KEYS */;
INSERT INTO `usuario_roles` VALUES (1,1),(3,2),(4,2),(2,3),(4,3);
/*!40000 ALTER TABLE `usuario_roles` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `usuarios`
--

DROP TABLE IF EXISTS `usuarios`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `usuarios` (
  `id_usuario` int NOT NULL AUTO_INCREMENT,
  `nombre_completo` varchar(100) NOT NULL,
  `correo` varchar(100) NOT NULL,
  `password_hash` varchar(255) NOT NULL,
  `foto_perfil` varchar(255) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id_usuario`),
  UNIQUE KEY `correo` (`correo`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `usuarios`
--

LOCK TABLES `usuarios` WRITE;
/*!40000 ALTER TABLE `usuarios` DISABLE KEYS */;
INSERT INTO `usuarios` VALUES (1,'Panecitow','panecitow@gmail.com','$2b$10$SMe/ux3TCA5GSDo.sXLSNO4SA0qD1aivl2OrYhWeFExaACyya0vhm','https://i.pinimg.com/736x/9e/07/3b/9e073bbd735d77086621d81dffce4453.jpg','2026-11-26 23:19:34','2026-11-27 01:29:23',NULL),(2,'Hatsune Miku','miku@gmail.com','$2a$12$Cc.PMsiYcEFpihmtXDEKfOUSut8TqmUbf8G3N7feDL1to1faGQcP2','https://i.pinimg.com/originals/d9/fa/c3/d9fac3d552659e888bbecbd20b12f160.jpg','2026-11-26 23:19:34','2026-11-27 00:04:57',NULL),(3,'Boing de Mango','mango@gmail.com','$2a$12$Cc.PMsiYcEFpihmtXDEKfOUSut8TqmUbf8G3N7feDL1to1faGQcP2','https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTpjmuUspYoLAVMXGojM7K_0dEIXPm7tIJm30DMDsFVxDOt8bzhFpdsF0U_&s=10','2026-11-26 23:19:34','2026-11-27 00:04:57',NULL),(4,'Usuario Prueba','test-register-639313334595314032@pivot.test','$2b$2a$12$Cc.PMsiYcEFpihmtXDEKfOUSut8TqmUbf8G3N7feDL1to1faGQcP2','default.jpg','2026-11-26 23:44:19','2026-11-27 00:02:23',NULL);
/*!40000 ALTER TABLE `usuarios` ENABLE KEYS */;
UNLOCK TABLES;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-11-26 20:22:28
