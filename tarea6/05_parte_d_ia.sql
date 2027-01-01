-- Tarea 6 · Parte D · Verificacion de la sentencia de la IA (ejecutar como administrador)
CREATE ROLE rol_ventas;
CREATE USER 'app_ventas'@'10.0.2.15' ACCOUNT LOCK;
GRANT rol_ventas TO 'app_ventas'@'10.0.2.15';

SET DEFAULT ROLE ALL TO 'app_ventas'@'10.0.2.15';          -- sentencia de la IA: ERROR 1064 en MariaDB
SET DEFAULT ROLE rol_ventas FOR 'app_ventas'@'10.0.2.15';  -- forma correcta en MariaDB
SELECT user, host, default_role FROM mysql.user WHERE user = 'app_ventas';

DROP USER 'app_ventas'@'10.0.2.15';
DROP ROLE rol_ventas;
