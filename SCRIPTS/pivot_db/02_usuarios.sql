-- ============================================================
-- Script: 02_usuarios.sql
-- Tabla: usuarios
-- Qué contiene: Usuarios
-- Dónde se usa: Almacena las cuentas de usuario (datos de perfil, correo, hash de contraseña). Es la base de autenticación y se relaciona con `usuario_roles`, `negocios` (propietario/aprobador), `favoritos`, `resenas` y `auditoria_logs`.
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

/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

