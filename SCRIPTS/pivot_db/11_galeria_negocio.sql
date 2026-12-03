-- ============================================================
-- Script: 11_galeria_negocio.sql
-- Tabla: galeria_negocio
-- Qué contiene: Galería de fotos de negocio
-- Dónde se usa: Almacena las fotos asociadas a un negocio y cuál es portada. Se usa en la galería/detalle del negocio y en la carga de imágenes.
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

/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

