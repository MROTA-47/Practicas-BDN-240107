-- ============================================================
-- Script: 06_negocios.sql
-- Tabla: negocios
-- Qué contiene: Negocios (entidad central)
-- Dónde se usa: Entidad principal del sistema. Guarda la información general de cada negocio/lugar, su dueño (`usuarios`), categoría (`categorias`), estado de aprobación y ubicación. Es referenciada por `hoteles`, `restaurantes`, `sitios_turisticos`, `negocio_amenidades`, `galeria_negocio`, `favoritos` y `resenas`.
-- Fuente: pivot_db_reestructuracion_26-11-2026.sql
-- Nota: ejecutar respetando dependencias de llaves foráneas.
-- ============================================================

CREATE DATABASE IF NOT EXISTS `pivot_db` /*!40100 DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci */ /*!80016 DEFAULT ENCRYPTION='N' */;
USE `pivot_db`;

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

/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

