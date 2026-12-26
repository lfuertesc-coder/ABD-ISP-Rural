/*M!999999\- enable the sandbox mode */ 
-- Proyecto ABD: ISP rural (MariaDB).
-- Exportacion de isp_rural, adaptada para reproduccion en una base NUEVA y VACIA.
-- No importar sobre la base original ni usar --force. No incluye registros iniciales.
-- Adaptaciones: DEFINER=CURRENT_USER, sin DROP de tablas/rutinas/eventos existentes.
-- Los DROP VIEW se conservan para reemplazar vistas temporales del volcado.
-- Evento mensual deshabilitado por defecto para evitar ejecuciones automaticas.

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `areas` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `nombre` varchar(60) NOT NULL,
  `distancia_km` smallint(6) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `nombre` (`nombre`),
  CONSTRAINT `areas_distancia_km_check` CHECK (`distancia_km` between 0 and 100)
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Áreas de la empresa y nodos de red; distancia en km desde la oficina matriz';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `atenciones` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `visita_id` int(11) NOT NULL,
  `codigo_falla` varchar(6) NOT NULL,
  `mediciones` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT 'Documento JSON: bajada_mbps, subida_mbps, latencia_ms, perdida_pct, senal_dbm y, si aplica, incidentes' CHECK (json_valid(`mediciones`)),
  `notas` text DEFAULT NULL,
  `fecha` datetime NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `visita_id` (`visita_id`),
  KEY `codigo_falla` (`codigo_falla`),
  CONSTRAINT `atenciones_ibfk_1` FOREIGN KEY (`visita_id`) REFERENCES `visitas` (`id`),
  CONSTRAINT `atenciones_ibfk_2` FOREIGN KEY (`codigo_falla`) REFERENCES `codigos_falla` (`codigo`)
) ENGINE=InnoDB AUTO_INCREMENT=41 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Visita realizada: falla diagnosticada y mediciones de la conexión en JSON';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `clientes` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `cedula` char(10) NOT NULL COMMENT 'Cédula ficticia: 10 dígitos que empiezan con 99',
  `nombres` varchar(60) NOT NULL,
  `apellidos` varchar(60) NOT NULL,
  `fecha_nacimiento` date NOT NULL,
  `sexo` char(1) NOT NULL,
  `telefono` varchar(10) DEFAULT NULL,
  `email` varchar(80) DEFAULT NULL,
  `plan_id` int(11) DEFAULT NULL COMMENT 'NULL = cliente sin plan vigente',
  `creado` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `cedula` (`cedula`),
  UNIQUE KEY `email` (`email`),
  KEY `plan_id` (`plan_id`),
  CONSTRAINT `clientes_ibfk_1` FOREIGN KEY (`plan_id`) REFERENCES `planes` (`id`),
  CONSTRAINT `clientes_cedula_check` CHECK (`cedula` regexp '^99[0-9]{8}$'),
  CONSTRAINT `clientes_fecha_nacimiento_check` CHECK (`fecha_nacimiento` > '1900-01-01'),
  CONSTRAINT `clientes_sexo_check` CHECK (`sexo` in ('F','M'))
) ENGINE=InnoDB AUTO_INCREMENT=51 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Clientes del ISP. Datos personales ficticios; en un sistema real son datos protegidos (LOPDP).';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `codigos_falla` (
  `codigo` varchar(6) NOT NULL,
  `descripcion` varchar(160) NOT NULL,
  PRIMARY KEY (`codigo`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Catálogo de fallas que el técnico diagnostica en una visita';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `conexiones` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `cliente_id` int(11) NOT NULL,
  `puerto_id` int(11) NOT NULL,
  `inicio` datetime NOT NULL,
  `fin` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `cliente_id` (`cliente_id`),
  KEY `puerto_id` (`puerto_id`),
  CONSTRAINT `conexiones_ibfk_1` FOREIGN KEY (`cliente_id`) REFERENCES `clientes` (`id`),
  CONSTRAINT `conexiones_ibfk_2` FOREIGN KEY (`puerto_id`) REFERENCES `puertos` (`id`),
  CONSTRAINT `conexiones_check` CHECK (`fin` is null or `fin` > `inicio`)
) ENGINE=InnoDB AUTO_INCREMENT=9 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Conexión de un cliente a un puerto; fin NULL significa que el servicio sigue activo';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `consumos` (
  `conexion_id` int(11) NOT NULL,
  `fecha` date NOT NULL,
  `mb_bajada` int(11) NOT NULL,
  `mb_subida` int(11) NOT NULL,
  PRIMARY KEY (`conexion_id`,`fecha`),
  CONSTRAINT `consumos_ibfk_1` FOREIGN KEY (`conexion_id`) REFERENCES `conexiones` (`id`),
  CONSTRAINT `consumos_mb_check` CHECK (`mb_bajada` >= 0 and `mb_subida` >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Consumo diario de ancho de banda (MB) de cada conexión';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `contratos` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `cliente_id` int(11) NOT NULL,
  `plan_id` int(11) NOT NULL,
  `fecha_inicio` date NOT NULL,
  `precio_mensual` decimal(10,2) NOT NULL,
  `estado` varchar(10) NOT NULL DEFAULT 'ACTIVO',
  PRIMARY KEY (`id`),
  KEY `fk_contratos_cliente` (`cliente_id`),
  KEY `fk_contratos_plan` (`plan_id`),
  CONSTRAINT `fk_contratos_cliente` FOREIGN KEY (`cliente_id`) REFERENCES `clientes` (`id`),
  CONSTRAINT `fk_contratos_plan` FOREIGN KEY (`plan_id`) REFERENCES `planes` (`id`),
  CONSTRAINT `chk_contratos_estado` CHECK (`estado` in ('ACTIVO','SUSPENDIDO','CANCELADO'))
) ENGINE=InnoDB AUTO_INCREMENT=43 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `cortes_servicio` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `contrato_id` int(11) NOT NULL,
  `fecha` datetime NOT NULL DEFAULT current_timestamp(),
  `deuda` decimal(12,2) NOT NULL,
  `motivo` varchar(100) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `fk_cortes_contrato` (`contrato_id`),
  CONSTRAINT `fk_cortes_contrato` FOREIGN KEY (`contrato_id`) REFERENCES `contratos` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=9 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=CURRENT_USER*/ /*!50003 TRIGGER trg_cortes_ai_suspender
AFTER INSERT ON cortes_servicio
FOR EACH ROW
  UPDATE contratos SET estado = 'SUSPENDIDO' WHERE id = NEW.contrato_id */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `despachos` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `atencion_id` int(11) NOT NULL,
  `emitido` datetime NOT NULL,
  PRIMARY KEY (`id`),
  KEY `atencion_id` (`atencion_id`),
  CONSTRAINT `despachos_ibfk_1` FOREIGN KEY (`atencion_id`) REFERENCES `atenciones` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=31 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Despacho de equipos y materiales de bodega para una atención';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `detalle_despacho` (
  `despacho_id` int(11) NOT NULL,
  `equipo_id` int(11) NOT NULL,
  `cantidad` int(11) NOT NULL,
  `observacion` varchar(200) NOT NULL,
  PRIMARY KEY (`despacho_id`,`equipo_id`),
  KEY `equipo_id` (`equipo_id`),
  CONSTRAINT `detalle_despacho_ibfk_1` FOREIGN KEY (`despacho_id`) REFERENCES `despachos` (`id`),
  CONSTRAINT `detalle_despacho_ibfk_2` FOREIGN KEY (`equipo_id`) REFERENCES `equipos` (`id`),
  CONSTRAINT `detalle_despacho_cantidad_check` CHECK (`cantidad` > 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Líneas de un despacho: qué equipo y cuántas unidades';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `equipos` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `nombre` varchar(60) NOT NULL,
  `modelo` varchar(60) NOT NULL,
  `precio` decimal(10,2) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `nombre` (`nombre`,`modelo`),
  CONSTRAINT `equipos_precio_check` CHECK (`precio` > 0)
) ENGINE=InnoDB AUTO_INCREMENT=16 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Equipos y materiales que se instalan o entregan al cliente';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `especialidades` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `nombre` varchar(60) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `nombre` (`nombre`)
) ENGINE=InnoDB AUTO_INCREMENT=9 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Especialidades de los técnicos de campo';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `facturas` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `cliente_id` int(11) NOT NULL,
  `atencion_id` int(11) DEFAULT NULL,
  `fecha` datetime NOT NULL,
  `total` decimal(12,2) NOT NULL,
  `estado` varchar(9) NOT NULL DEFAULT 'PENDIENTE',
  `contrato_id` int(11) DEFAULT NULL,
  `periodo` char(7) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `atencion_id` (`atencion_id`),
  UNIQUE KEY `uq_facturas_contrato_periodo` (`contrato_id`,`periodo`),
  KEY `cliente_id` (`cliente_id`),
  CONSTRAINT `facturas_ibfk_1` FOREIGN KEY (`cliente_id`) REFERENCES `clientes` (`id`),
  CONSTRAINT `facturas_ibfk_2` FOREIGN KEY (`atencion_id`) REFERENCES `atenciones` (`id`),
  CONSTRAINT `fk_facturas_contrato` FOREIGN KEY (`contrato_id`) REFERENCES `contratos` (`id`),
  CONSTRAINT `facturas_total_check` CHECK (`total` >= 0),
  CONSTRAINT `facturas_estado_check` CHECK (`estado` in ('PENDIENTE','PAGADA','ANULADA'))
) ENGINE=InnoDB AUTO_INCREMENT=76 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Facturas de servicio técnico: cargo por visita más equipos despachados';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `pagos` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `factura_id` int(11) NOT NULL,
  `monto` decimal(12,2) NOT NULL,
  `metodo` varchar(13) NOT NULL,
  `fecha` datetime NOT NULL,
  PRIMARY KEY (`id`),
  KEY `factura_id` (`factura_id`),
  CONSTRAINT `pagos_ibfk_1` FOREIGN KEY (`factura_id`) REFERENCES `facturas` (`id`),
  CONSTRAINT `pagos_monto_check` CHECK (`monto` > 0),
  CONSTRAINT `pagos_metodo_check` CHECK (`metodo` in ('EFECTIVO','TARJETA','TRANSFERENCIA'))
) ENGINE=InnoDB AUTO_INCREMENT=34 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Pagos de las facturas';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'IGNORE_SPACE,STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=CURRENT_USER*/ /*!50003 TRIGGER trg_pagos_ai_factura_pagada
AFTER INSERT ON pagos
FOR EACH ROW
  UPDATE facturas f
  SET f.estado = 'PAGADA'
  WHERE f.id = NEW.factura_id
    AND f.estado = 'PENDIENTE'
    AND (SELECT SUM(p.monto) FROM pagos p
         WHERE p.factura_id = NEW.factura_id) >= f.total */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=CURRENT_USER*/ /*!50003 TRIGGER trg_pagos_ai_reactivar
AFTER INSERT ON pagos
FOR EACH ROW
  UPDATE contratos SET estado = 'ACTIVO'
  WHERE estado = 'SUSPENDIDO'
    AND cliente_id = (SELECT f.cliente_id FROM facturas f WHERE f.id = NEW.factura_id)
    AND fn_deuda_cliente(cliente_id) = 0 */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `personal` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `cedula` char(10) NOT NULL,
  `nombres` varchar(60) NOT NULL,
  `apellidos` varchar(60) NOT NULL,
  `cargo` varchar(12) NOT NULL,
  `area_id` int(11) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `cedula` (`cedula`),
  KEY `area_id` (`area_id`),
  CONSTRAINT `personal_ibfk_1` FOREIGN KEY (`area_id`) REFERENCES `areas` (`id`),
  CONSTRAINT `personal_cedula_check` CHECK (`cedula` regexp '^99[0-9]{8}$'),
  CONSTRAINT `personal_cargo_check` CHECK (`cargo` in ('SOPORTE','ATENCION','BODEGA','FACTURACION'))
) ENGINE=InnoDB AUTO_INCREMENT=11 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Personal administrativo y de soporte';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `planes` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `nombre` varchar(80) NOT NULL,
  `tipo` varchar(11) NOT NULL,
  `velocidad_mbps` int(11) NOT NULL,
  `precio_mensual` decimal(10,2) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `nombre` (`nombre`),
  CONSTRAINT `planes_tipo_check` CHECK (`tipo` in ('RESIDENCIAL','EMPRESARIAL')),
  CONSTRAINT `planes_velocidad_mbps_check` CHECK (`velocidad_mbps` > 0),
  CONSTRAINT `planes_precio_mensual_check` CHECK (`precio_mensual` > 0)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Planes de internet que se ofrecen a los clientes';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `puertos` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `codigo` varchar(10) NOT NULL,
  `area_id` int(11) NOT NULL,
  `estado` varchar(13) NOT NULL DEFAULT 'LIBRE',
  PRIMARY KEY (`id`),
  UNIQUE KEY `codigo` (`codigo`),
  KEY `area_id` (`area_id`),
  CONSTRAINT `puertos_ibfk_1` FOREIGN KEY (`area_id`) REFERENCES `areas` (`id`),
  CONSTRAINT `puertos_estado_check` CHECK (`estado` in ('LIBRE','OCUPADO','MANTENIMIENTO'))
) ENGINE=InnoDB AUTO_INCREMENT=21 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Puertos de acceso de los nodos de red (uno por cliente conectado)';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `stock_bodega` (
  `equipo_id` int(11) NOT NULL,
  `cantidad` int(11) NOT NULL,
  `minimo` int(11) NOT NULL,
  PRIMARY KEY (`equipo_id`),
  CONSTRAINT `stock_bodega_ibfk_1` FOREIGN KEY (`equipo_id`) REFERENCES `equipos` (`id`),
  CONSTRAINT `stock_bodega_cantidad_check` CHECK (`cantidad` >= 0),
  CONSTRAINT `stock_bodega_minimo_check` CHECK (`minimo` >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Existencias de bodega: la cantidad nunca puede ser negativa';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `tecnicos` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `cedula` char(10) NOT NULL,
  `nombres` varchar(60) NOT NULL,
  `apellidos` varchar(60) NOT NULL,
  `especialidad_id` int(11) NOT NULL,
  `codigo_empleado` varchar(20) NOT NULL,
  `activo` tinyint(1) NOT NULL DEFAULT 1,
  PRIMARY KEY (`id`),
  UNIQUE KEY `cedula` (`cedula`),
  UNIQUE KEY `codigo_empleado` (`codigo_empleado`),
  KEY `especialidad_id` (`especialidad_id`),
  CONSTRAINT `tecnicos_ibfk_1` FOREIGN KEY (`especialidad_id`) REFERENCES `especialidades` (`id`),
  CONSTRAINT `tecnicos_cedula_check` CHECK (`cedula` regexp '^99[0-9]{8}$')
) ENGINE=InnoDB AUTO_INCREMENT=13 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Técnicos de campo que atienden las visitas';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!50001 DROP VIEW IF EXISTS `v_agenda_tecnica`*/;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8mb4;
/*!50001 CREATE VIEW `v_agenda_tecnica` AS SELECT
 1 AS `fecha_hora`,
  1 AS `vehiculo`,
  1 AS `tecnico`,
  1 AS `especialidad`,
  1 AS `cliente`,
  1 AS `estado` */;
SET character_set_client = @saved_cs_client;
/*!50001 DROP VIEW IF EXISTS `v_consumo_conexiones`*/;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8mb4;
/*!50001 CREATE VIEW `v_consumo_conexiones` AS SELECT
 1 AS `conexion`,
  1 AS `cliente`,
  1 AS `plan`,
  1 AS `puerto`,
  1 AS `dias`,
  1 AS `gb_bajada`,
  1 AS `gb_subida` */;
SET character_set_client = @saved_cs_client;
/*!50001 DROP VIEW IF EXISTS `v_contratos_suspendidos`*/;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8mb4;
/*!50001 CREATE VIEW `v_contratos_suspendidos` AS SELECT
 1 AS `contrato`,
  1 AS `cliente`,
  1 AS `fecha_corte`,
  1 AS `deuda_actual` */;
SET character_set_client = @saved_cs_client;
/*!50001 DROP VIEW IF EXISTS `v_ingresos_por_plan`*/;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8mb4;
/*!50001 CREATE VIEW `v_ingresos_por_plan` AS SELECT
 1 AS `plan`,
  1 AS `tipo`,
  1 AS `contratos_activos`,
  1 AS `ingreso_mensual` */;
SET character_set_client = @saved_cs_client;
/*!50001 DROP VIEW IF EXISTS `v_ocupacion_puertos`*/;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8mb4;
/*!50001 CREATE VIEW `v_ocupacion_puertos` AS SELECT
 1 AS `area`,
  1 AS `puertos`,
  1 AS `ocupados`,
  1 AS `porcentaje_ocupacion` */;
SET character_set_client = @saved_cs_client;
/*!50001 DROP VIEW IF EXISTS `v_resumen_clientes`*/;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8mb4;
/*!50001 CREATE VIEW `v_resumen_clientes` AS SELECT
 1 AS `cliente`,
  1 AS `nombre`,
  1 AS `plan`,
  1 AS `contrato`,
  1 AS `deuda`,
  1 AS `pagado` */;
SET character_set_client = @saved_cs_client;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `vehiculos` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `codigo` varchar(10) NOT NULL,
  `area_id` int(11) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `codigo` (`codigo`),
  KEY `area_id` (`area_id`),
  CONSTRAINT `vehiculos_ibfk_1` FOREIGN KEY (`area_id`) REFERENCES `areas` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=9 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Vehículos con los que los técnicos salen a las visitas';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `visitas` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `cliente_id` int(11) NOT NULL,
  `tecnico_id` int(11) NOT NULL,
  `vehiculo_id` int(11) NOT NULL,
  `fecha_hora` datetime NOT NULL,
  `estado` varchar(12) NOT NULL DEFAULT 'PROGRAMADA',
  `motivo` varchar(200) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `tecnico_id` (`tecnico_id`,`fecha_hora`),
  KEY `cliente_id` (`cliente_id`),
  KEY `vehiculo_id` (`vehiculo_id`),
  CONSTRAINT `visitas_ibfk_1` FOREIGN KEY (`cliente_id`) REFERENCES `clientes` (`id`),
  CONSTRAINT `visitas_ibfk_2` FOREIGN KEY (`tecnico_id`) REFERENCES `tecnicos` (`id`),
  CONSTRAINT `visitas_ibfk_3` FOREIGN KEY (`vehiculo_id`) REFERENCES `vehiculos` (`id`),
  CONSTRAINT `visitas_estado_check` CHECK (`estado` in ('PROGRAMADA','ATENDIDA','CANCELADA','AUSENTE'))
) ENGINE=InnoDB AUTO_INCREMENT=51 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Agenda de visitas técnicas: un técnico no puede tener dos visitas a la misma hora';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!50106 SET @save_time_zone= @@TIME_ZONE */ ;
DELIMITER ;;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;;
/*!50003 SET character_set_client  = utf8 */ ;;
/*!50003 SET character_set_results = utf8 */ ;;
/*!50003 SET collation_connection  = utf8_general_ci */ ;;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;;
/*!50003 SET @saved_time_zone      = @@time_zone */ ;;
/*!50003 SET time_zone             = 'SYSTEM' */ ;;
/*!50106 CREATE*/ /*!50117 DEFINER=CURRENT_USER*/ /*!50106 EVENT `ev_facturacion_mensual` ON SCHEDULE EVERY 1 MONTH STARTS '2027-01-01 00:05:00' ON COMPLETION NOT PRESERVE DISABLE DO CALL sp_facturacion_mensual(DATE_FORMAT(CURDATE(), '%Y-%m'), @f) */ ;;
/*!50003 SET time_zone             = @saved_time_zone */ ;;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;;
/*!50003 SET character_set_client  = @saved_cs_client */ ;;
/*!50003 SET character_set_results = @saved_cs_results */ ;;
/*!50003 SET collation_connection  = @saved_col_connection */ ;;
DELIMITER ;
/*!50106 SET TIME_ZONE= @save_time_zone */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
DELIMITER ;;
CREATE DEFINER=CURRENT_USER FUNCTION `fn_deuda_cliente`(p_cliente_id INT) RETURNS decimal(12,2)
    READS SQL DATA
BEGIN
  DECLARE v_deuda DECIMAL(12,2);
  SELECT COALESCE(SUM(fn_saldo_factura(id)), 0) INTO v_deuda
  FROM facturas
  WHERE cliente_id = p_cliente_id AND estado = 'PENDIENTE';
  RETURN v_deuda;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
DELIMITER ;;
CREATE DEFINER=CURRENT_USER FUNCTION `fn_dias_mora`(p_factura_id INT) RETURNS int(11)
    READS SQL DATA
BEGIN
  DECLARE v_fecha  DATETIME;
  DECLARE v_estado VARCHAR(9);
  SELECT fecha, estado INTO v_fecha, v_estado FROM facturas WHERE id = p_factura_id;
  IF v_estado = 'PENDIENTE' THEN
    RETURN GREATEST(DATEDIFF(CURDATE(), v_fecha), 0);
  END IF;
  RETURN 0;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
DELIMITER ;;
CREATE DEFINER=CURRENT_USER FUNCTION `fn_saldo_factura`(p_factura_id INT) RETURNS decimal(12,2)
    READS SQL DATA
BEGIN
  DECLARE v_total  DECIMAL(12,2);
  DECLARE v_pagado DECIMAL(12,2);
  SELECT total INTO v_total FROM facturas WHERE id = p_factura_id;
  SELECT COALESCE(SUM(monto), 0) INTO v_pagado FROM pagos WHERE factura_id = p_factura_id;
  RETURN v_total - v_pagado;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
DELIMITER ;;
CREATE DEFINER=CURRENT_USER FUNCTION `fn_total_pagado_cliente`(p_cliente_id INT) RETURNS decimal(12,2)
    READS SQL DATA
BEGIN
  DECLARE v_total DECIMAL(12,2);
  SELECT COALESCE(SUM(p.monto), 0) INTO v_total
  FROM pagos p JOIN facturas f ON f.id = p.factura_id
  WHERE f.cliente_id = p_cliente_id;
  RETURN v_total;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
DELIMITER ;;
CREATE DEFINER=CURRENT_USER PROCEDURE `probar`(IN p_prueba VARCHAR(200), IN p_sentencia TEXT)
    SQL SECURITY INVOKER
    COMMENT 'Ejecuta una sentencia y muestra OK o el error, sin detener el script'
BEGIN
  DECLARE v_resultado TEXT;
  CALL probar_r(p_sentencia, v_resultado);
  SELECT p_prueba AS prueba, v_resultado AS resultado;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
DELIMITER ;;
CREATE DEFINER=CURRENT_USER PROCEDURE `probar_r`(IN p_sentencia TEXT, OUT p_resultado TEXT)
    SQL SECURITY INVOKER
    COMMENT 'Ejecuta una sentencia y deja OK o el error en el parámetro de salida'
BEGIN
  DECLARE v_estado CHAR(5);
  DECLARE v_mensaje TEXT;
  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    GET DIAGNOSTICS CONDITION 1 v_estado = RETURNED_SQLSTATE, v_mensaje = MESSAGE_TEXT;
    SET p_resultado = CONCAT('ERROR (', v_estado, '): ', v_mensaje);
  END;
  SET @probar_sql = p_sentencia;
  PREPARE probar_st FROM @probar_sql;
  EXECUTE probar_st;
  DEALLOCATE PREPARE probar_st;
  SET p_resultado = 'OK';
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
DELIMITER ;;
CREATE DEFINER=CURRENT_USER PROCEDURE `sp_clientes_morosos`(IN p_minimo DECIMAL(12,2), OUT p_cantidad INT)
BEGIN
  DECLARE v_fin     INT DEFAULT 0;
  DECLARE v_cliente INT;
  DECLARE v_deuda   DECIMAL(12,2);

  DECLARE cur_clientes CURSOR FOR
    SELECT DISTINCT cliente_id FROM facturas WHERE estado = 'PENDIENTE';
  DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_fin = 1;

  SET p_cantidad = 0;
  DROP TEMPORARY TABLE IF EXISTS tmp_morosos;
  CREATE TEMPORARY TABLE tmp_morosos (cliente INT, deuda DECIMAL(12,2));

  OPEN cur_clientes;
  recorrer: LOOP
    FETCH cur_clientes INTO v_cliente;
    IF v_fin = 1 THEN LEAVE recorrer; END IF;
    SET v_deuda = fn_deuda_cliente(v_cliente);
    IF v_deuda >= p_minimo THEN
      INSERT INTO tmp_morosos VALUES (v_cliente, v_deuda);
      SET p_cantidad = p_cantidad + 1;
    END IF;
  END LOOP;
  CLOSE cur_clientes;

  SELECT * FROM tmp_morosos ORDER BY deuda DESC;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
DELIMITER ;;
CREATE DEFINER=CURRENT_USER PROCEDURE `sp_facturacion_mensual`(IN p_periodo CHAR(7), OUT p_facturas INT)
BEGIN
  DECLARE v_fin      INT DEFAULT 0;
  DECLARE v_contrato INT;
  DECLARE v_cliente  INT;
  DECLARE v_precio   DECIMAL(10,2);

  DECLARE cur_activos CURSOR FOR
    SELECT id, cliente_id, precio_mensual FROM contratos WHERE estado = 'ACTIVO';
  DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_fin = 1;

  SET p_facturas = 0;
  OPEN cur_activos;
  recorrer: LOOP
    FETCH cur_activos INTO v_contrato, v_cliente, v_precio;
    IF v_fin = 1 THEN LEAVE recorrer; END IF;
    IF NOT EXISTS (SELECT 1 FROM facturas
                   WHERE contrato_id = v_contrato AND periodo = p_periodo) THEN
      INSERT INTO facturas (cliente_id, contrato_id, periodo, fecha, total, estado)
      VALUES (v_cliente, v_contrato, p_periodo, NOW(), v_precio, 'PENDIENTE');
      SET p_facturas = p_facturas + 1;
    END IF;
  END LOOP;
  CLOSE cur_activos;

  SELECT p_periodo AS periodo, p_facturas AS facturas_generadas,
         SUM(total) AS total_facturado
  FROM facturas WHERE periodo = p_periodo;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
DELIMITER ;;
CREATE DEFINER=CURRENT_USER PROCEDURE `sp_registrar_cortes`(IN p_minimo DECIMAL(12,2), OUT p_cortes INT)
BEGIN
  DECLARE v_fin      INT DEFAULT 0;
  DECLARE v_contrato INT;
  DECLARE v_cliente  INT;
  DECLARE v_deuda    DECIMAL(12,2);

  DECLARE cur_contratos CURSOR FOR
    SELECT id, cliente_id FROM contratos WHERE estado = 'ACTIVO';
  DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_fin = 1;

  SET p_cortes = 0;
  OPEN cur_contratos;
  recorrer: LOOP
    FETCH cur_contratos INTO v_contrato, v_cliente;
    IF v_fin = 1 THEN LEAVE recorrer; END IF;
    SET v_deuda = fn_deuda_cliente(v_cliente);
    IF v_deuda >= p_minimo THEN
      INSERT INTO cortes_servicio (contrato_id, deuda, motivo)
      VALUES (v_contrato, v_deuda, 'Falta de pago');
      SET p_cortes = p_cortes + 1;
    END IF;
  END LOOP;
  CLOSE cur_contratos;

  SELECT cs.id AS corte, c.cliente_id, cs.deuda, c.estado, cs.fecha
  FROM cortes_servicio cs JOIN contratos c ON c.id = cs.contrato_id
  ORDER BY cs.id;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
DELIMITER ;;
CREATE DEFINER=CURRENT_USER PROCEDURE `sp_reporte_saldos`()
BEGIN
  DECLARE v_fin     INT DEFAULT 0;
  DECLARE v_id      INT;
  DECLARE v_cliente INT;
  DECLARE v_total   DECIMAL(12,2);
  DECLARE v_saldo   DECIMAL(12,2);
  DECLARE v_suma    DECIMAL(12,2) DEFAULT 0;

  DECLARE cur_facturas CURSOR FOR
    SELECT id, cliente_id, total FROM facturas WHERE estado = 'PENDIENTE';
  DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_fin = 1;

  DROP TEMPORARY TABLE IF EXISTS tmp_saldos;
  CREATE TEMPORARY TABLE tmp_saldos (
    factura INT, cliente INT, total DECIMAL(12,2), saldo DECIMAL(12,2));

  OPEN cur_facturas;
  recorrer: LOOP
    FETCH cur_facturas INTO v_id, v_cliente, v_total;
    IF v_fin = 1 THEN LEAVE recorrer; END IF;
    SET v_saldo = fn_saldo_factura(v_id);
    SET v_suma  = v_suma + v_saldo;
    INSERT INTO tmp_saldos VALUES (v_id, v_cliente, v_total, v_saldo);
  END LOOP;
  CLOSE cur_facturas;

  SELECT * FROM tmp_saldos;
  SELECT v_suma AS total_por_cobrar;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50001 DROP VIEW IF EXISTS `v_agenda_tecnica`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_general_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=CURRENT_USER SQL SECURITY DEFINER */
/*!50001 VIEW `v_agenda_tecnica` AS select `v`.`fecha_hora` AS `fecha_hora`,`ve`.`codigo` AS `vehiculo`,concat(`t`.`apellidos`,', ',`t`.`nombres`) AS `tecnico`,`e`.`nombre` AS `especialidad`,concat(`c`.`apellidos`,', ',`c`.`nombres`) AS `cliente`,`v`.`estado` AS `estado` from ((((`visitas` `v` join `tecnicos` `t` on(`t`.`id` = `v`.`tecnico_id`)) join `especialidades` `e` on(`e`.`id` = `t`.`especialidad_id`)) join `clientes` `c` on(`c`.`id` = `v`.`cliente_id`)) join `vehiculos` `ve` on(`ve`.`id` = `v`.`vehiculo_id`)) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;
/*!50001 DROP VIEW IF EXISTS `v_consumo_conexiones`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_general_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=CURRENT_USER SQL SECURITY DEFINER */
/*!50001 VIEW `v_consumo_conexiones` AS select `co`.`id` AS `conexion`,concat(`c`.`apellidos`,', ',`c`.`nombres`) AS `cliente`,`pl`.`nombre` AS `plan`,`p`.`codigo` AS `puerto`,count(`cs`.`fecha`) AS `dias`,round(sum(`cs`.`mb_bajada`) / 1024,2) AS `gb_bajada`,round(sum(`cs`.`mb_subida`) / 1024,2) AS `gb_subida` from ((((`conexiones` `co` join `clientes` `c` on(`c`.`id` = `co`.`cliente_id`)) left join `planes` `pl` on(`pl`.`id` = `c`.`plan_id`)) join `puertos` `p` on(`p`.`id` = `co`.`puerto_id`)) left join `consumos` `cs` on(`cs`.`conexion_id` = `co`.`id`)) group by `co`.`id`,`c`.`apellidos`,`c`.`nombres`,`pl`.`nombre`,`p`.`codigo` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;
/*!50001 DROP VIEW IF EXISTS `v_contratos_suspendidos`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8 */;
/*!50001 SET character_set_results     = utf8 */;
/*!50001 SET collation_connection      = utf8_general_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=CURRENT_USER SQL SECURITY DEFINER */
/*!50001 VIEW `v_contratos_suspendidos` AS select `co`.`id` AS `contrato`,concat(`c`.`nombres`,' ',`c`.`apellidos`) AS `cliente`,max(`cs`.`fecha`) AS `fecha_corte`,`fn_deuda_cliente`(`c`.`id`) AS `deuda_actual` from ((`contratos` `co` join `clientes` `c` on(`c`.`id` = `co`.`cliente_id`)) join `cortes_servicio` `cs` on(`cs`.`contrato_id` = `co`.`id`)) where `co`.`estado` = 'SUSPENDIDO' group by `co`.`id`,`c`.`id`,`c`.`nombres`,`c`.`apellidos` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;
/*!50001 DROP VIEW IF EXISTS `v_ingresos_por_plan`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8 */;
/*!50001 SET character_set_results     = utf8 */;
/*!50001 SET collation_connection      = utf8_general_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=CURRENT_USER SQL SECURITY DEFINER */
/*!50001 VIEW `v_ingresos_por_plan` AS select `p`.`nombre` AS `plan`,`p`.`tipo` AS `tipo`,count(`co`.`id`) AS `contratos_activos`,coalesce(sum(`co`.`precio_mensual`),0) AS `ingreso_mensual` from (`planes` `p` left join `contratos` `co` on(`co`.`plan_id` = `p`.`id` and `co`.`estado` = 'ACTIVO')) group by `p`.`id`,`p`.`nombre`,`p`.`tipo` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;
/*!50001 DROP VIEW IF EXISTS `v_ocupacion_puertos`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_general_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=CURRENT_USER SQL SECURITY DEFINER */
/*!50001 VIEW `v_ocupacion_puertos` AS select `a`.`nombre` AS `area`,count(0) AS `puertos`,sum(`p`.`estado` = 'OCUPADO') AS `ocupados`,round(100.0 * sum(`p`.`estado` = 'OCUPADO') / count(0),1) AS `porcentaje_ocupacion` from (`puertos` `p` join `areas` `a` on(`a`.`id` = `p`.`area_id`)) group by `a`.`nombre` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;
/*!50001 DROP VIEW IF EXISTS `v_resumen_clientes`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8 */;
/*!50001 SET character_set_results     = utf8 */;
/*!50001 SET collation_connection      = utf8_general_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=CURRENT_USER SQL SECURITY DEFINER */
/*!50001 VIEW `v_resumen_clientes` AS select `c`.`id` AS `cliente`,concat(`c`.`nombres`,' ',`c`.`apellidos`) AS `nombre`,`p`.`nombre` AS `plan`,`co`.`estado` AS `contrato`,`fn_deuda_cliente`(`c`.`id`) AS `deuda`,`fn_total_pagado_cliente`(`c`.`id`) AS `pagado` from ((`clientes` `c` left join `contratos` `co` on(`co`.`cliente_id` = `c`.`id`)) left join `planes` `p` on(`p`.`id` = `co`.`plan_id`)) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

