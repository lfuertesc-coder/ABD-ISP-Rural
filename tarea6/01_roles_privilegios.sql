-- Tarea 6 · S08 ISP rural · MariaDB 10.5
-- Roles por funcion, privilegios minimos y cuentas limitadas por host.
-- Ejecutar: sudo mariadb < 01_roles_privilegios.sql
-- No contiene contrasenas: las cuentas se crean bloqueadas.

-- 1. Roles, uno por funcion
CREATE ROLE IF NOT EXISTS rol_app;
CREATE ROLE IF NOT EXISTS rol_reportes;
CREATE ROLE IF NOT EXISTS rol_respaldo;
CREATE ROLE IF NOT EXISTS rol_admin_isp;

-- 2. Privilegios
-- rol_app: lee, inserta, actualiza y ejecuta rutinas. Sin DELETE ni DDL.
-- A nivel de base (isp_rural.*): cubre tambien las tablas futuras.
GRANT SELECT, INSERT, UPDATE, EXECUTE ON isp_rural.* TO rol_app;

-- rol_reportes: solo las 6 vistas (sin cedula ni telefono).
GRANT SELECT ON isp_rural.v_resumen_clientes      TO rol_reportes;
GRANT SELECT ON isp_rural.v_ingresos_por_plan     TO rol_reportes;
GRANT SELECT ON isp_rural.v_contratos_suspendidos TO rol_reportes;
GRANT SELECT ON isp_rural.v_agenda_tecnica        TO rol_reportes;
GRANT SELECT ON isp_rural.v_consumo_conexiones    TO rol_reportes;
GRANT SELECT ON isp_rural.v_ocupacion_puertos     TO rol_reportes;

-- rol_respaldo: lo necesario para mariadb-dump. Solo lectura.
GRANT SELECT, LOCK TABLES, SHOW VIEW, TRIGGER, EVENT ON isp_rural.* TO rol_respaldo;
GRANT SELECT ON mysql.proc TO rol_respaldo;

-- rol_admin_isp: todo, pero solo en isp_rural.
GRANT ALL PRIVILEGES ON isp_rural.* TO rol_admin_isp;

-- 3. Cuentas limitadas por host, bloqueadas hasta asignar clave
CREATE USER IF NOT EXISTS 'app_isp'@'localhost'      ACCOUNT LOCK;
CREATE USER IF NOT EXISTS 'reportes_isp'@'10.0.2.2'  ACCOUNT LOCK;
CREATE USER IF NOT EXISTS 'respaldo_isp'@'localhost' ACCOUNT LOCK;
CREATE USER IF NOT EXISTS 'dba_isp'@'localhost'      ACCOUNT LOCK;

-- 4. Asignar roles y dejarlos activos al conectarse
GRANT rol_app       TO 'app_isp'@'localhost';
GRANT rol_reportes  TO 'reportes_isp'@'10.0.2.2';
GRANT rol_respaldo  TO 'respaldo_isp'@'localhost';
GRANT rol_admin_isp TO 'dba_isp'@'localhost';

SET DEFAULT ROLE rol_app       FOR 'app_isp'@'localhost';
SET DEFAULT ROLE rol_reportes  FOR 'reportes_isp'@'10.0.2.2';
SET DEFAULT ROLE rol_respaldo  FOR 'respaldo_isp'@'localhost';
SET DEFAULT ROLE rol_admin_isp FOR 'dba_isp'@'localhost';
