-- ABD - Proyecto ISP Rural
-- Datos sinteticos con asistencia de ChatGPT.
-- Ejecutar solamente en la base de pruebas vacia.

SET NAMES utf8mb4;
START TRANSACTION;

INSERT INTO areas (id,nombre,distancia_km)
SELECT seq,CONCAT('Nodo Demo ',seq),seq*5
FROM seq_1_to_6;

INSERT INTO planes VALUES
(1,'Residencial 20','RESIDENCIAL',20,18.00),
(2,'Residencial 50','RESIDENCIAL',50,25.00),
(3,'Residencial 100','RESIDENCIAL',100,35.00),
(4,'Empresarial 150','EMPRESARIAL',150,55.00);

INSERT INTO especialidades VALUES
(1,'Instalacion'),
(2,'Soporte'),
(3,'Redes');

INSERT INTO codigos_falla VALUES
('F001','Senal baja'),
('F002','Intermitencia'),
('F003','Equipo sin respuesta');

INSERT INTO equipos VALUES
(1,'Router Demo','R-DEMO',35.00),
(2,'Cable Demo','C-DEMO',2.50),
(3,'Conector Demo','K-DEMO',1.25),
(4,'Antena Demo','A-DEMO',48.00);

INSERT INTO personal
SELECT seq,CONCAT('991',LPAD(seq,7,'0')),
CONCAT('Personal Demo ',seq),'Ficticio',
ELT(MOD(seq-1,4)+1,'SOPORTE','ATENCION','BODEGA','FACTURACION'),
MOD(seq-1,6)+1
FROM seq_1_to_8;

INSERT INTO tecnicos
SELECT seq,CONCAT('992',LPAD(seq,7,'0')),
CONCAT('Tecnico Demo ',seq),'Ficticio',
MOD(seq-1,3)+1,CONCAT('T-DEMO-',seq),1
FROM seq_1_to_6;

INSERT INTO vehiculos
SELECT seq,CONCAT('V-DEMO-',seq),seq
FROM seq_1_to_6;

INSERT INTO stock_bodega VALUES
(1,24,5),(2,100,20),(3,80,20),(4,16,4);

INSERT INTO puertos
SELECT seq,CONCAT('P-DEMO-',seq),
MOD(seq-1,6)+1,
CASE WHEN seq<=8 THEN 'OCUPADO'
WHEN seq=20 THEN 'MANTENIMIENTO'
ELSE 'LIBRE' END
FROM seq_1_to_20;

INSERT INTO clientes
SELECT seq,CONCAT('99',LPAD(seq,8,'0')),
CONCAT('Cliente Demo ',seq),'Ficticio',
DATE_ADD('1980-01-01',INTERVAL seq DAY),
IF(MOD(seq,2)=1,'F','M'),
NULL,CONCAT('cliente',seq,'@example.invalid'),
IF(seq<=42,MOD(seq-1,4)+1,NULL),
'2026-10-01 08:00:00'
FROM seq_1_to_50;

INSERT INTO contratos
SELECT c.id,c.id,p.id,'2026-10-01',
p.precio_mensual,'ACTIVO'
FROM clientes c
JOIN planes p ON c.plan_id=p.id;

INSERT INTO conexiones
SELECT seq,seq,seq,'2026-11-01 00:00:00',NULL
FROM seq_1_to_8;

INSERT INTO consumos
SELECT c.seq,
DATE_ADD('2026-12-01',INTERVAL d.seq DAY),
500+130*c.seq+37*d.seq,
90+17*c.seq+9*d.seq
FROM seq_1_to_8 c
CROSS JOIN seq_0_to_15 d
WHERE c.seq<=4 OR d.seq<=14;

INSERT INTO visitas
SELECT seq,seq,MOD(seq-1,6)+1,
MOD(seq-1,6)+1,
DATE_ADD('2026-12-01 08:00:00',INTERVAL seq HOUR),
IF(seq<=8,'ATENDIDA','PROGRAMADA'),
'Visita de prueba'
FROM seq_1_to_12;

INSERT INTO atenciones
SELECT id,id,CONCAT('F00',MOD(id-1,3)+1),
JSON_OBJECT('bajada_mbps',20+id,
'subida_mbps',10+id,'latencia_ms',15+id,
'perdida_pct',0,'senal_dbm',-25),
'Medicion sintetica',
DATE_ADD(fecha_hora,INTERVAL 30 MINUTE)
FROM visitas WHERE id<=8;

INSERT INTO despachos
SELECT id,id,DATE_ADD(fecha,INTERVAL 10 MINUTE)
FROM atenciones WHERE id<=4;

INSERT INTO detalle_despacho
SELECT d.id,e.seq,1,'Material simulado'
FROM despachos d
CROSS JOIN seq_1_to_2 e;

INSERT INTO facturas
SELECT id,cliente_id,NULL,'2026-11-01 09:00:00',
precio_mensual,'PENDIENTE',id,'2026-11'
FROM contratos;

INSERT INTO facturas
SELECT 42+id,cliente_id,NULL,'2026-12-01 09:00:00',
precio_mensual,'PENDIENTE',id,'2026-12'
FROM contratos WHERE id<=33;

INSERT INTO pagos
SELECT seq,seq,
ELT(MOD(seq-1,4)+1,18,25,35,55),
ELT(MOD(seq-1,3)+1,'EFECTIVO','TARJETA','TRANSFERENCIA'),
'2026-11-10 10:00:00'
FROM seq_1_to_30;

INSERT INTO cortes_servicio VALUES
(1,40,'2026-12-15 09:00:00',55,'Mora ficticia'),
(2,41,'2026-12-15 09:00:00',18,'Mora ficticia');

COMMIT;

SELECT 'clientes' AS tabla, COUNT(*) AS registros FROM clientes
UNION ALL SELECT 'planes',COUNT(*) FROM planes
UNION ALL SELECT 'contratos',COUNT(*) FROM contratos
UNION ALL SELECT 'conexiones',COUNT(*) FROM conexiones
UNION ALL SELECT 'consumos',COUNT(*) FROM consumos
UNION ALL SELECT 'facturas',COUNT(*) FROM facturas;