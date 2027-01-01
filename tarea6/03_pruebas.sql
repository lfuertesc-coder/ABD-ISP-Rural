-- Tarea 6 · Pruebas de la matriz de acceso (se ejecutan con cada cuenta)
-- La clave se escribe solo cuando aparece "Enter password:".

-- app_isp (mariadb -u app_isp -p isp_rural)
SELECT COUNT(*) AS clientes FROM clientes;          -- permitida
DELETE FROM pagos WHERE id = 1;                     -- rechazada (ERROR 1142)
DROP TABLE cortes_servicio;                         -- rechazada (ERROR 1142)

-- dba_isp (mariadb -u dba_isp -p isp_rural)
CREATE TABLE prueba_futura (id INT PRIMARY KEY, nota VARCHAR(50));  -- permitida
SELECT user, host FROM mysql.user;                  -- rechazada (ERROR 1142)

-- E1: objeto futuro, con app_isp
INSERT INTO prueba_futura VALUES (1, 'creada despues de los GRANT'); -- permitida
SELECT * FROM prueba_futura;                        -- permitida

-- respaldo_isp
--   mariadb-dump -u respaldo_isp -p --routines --triggers --events --no-tablespaces isp_rural > /tmp/prueba_respaldo.sql   (permitida)
UPDATE clientes SET telefono = '0999999999' WHERE id = 1;  -- rechazada (ERROR 1142)

-- reportes_isp desde la MV (localhost): mariadb -u reportes_isp -p  -> ERROR 1045 (host no permitido)
-- reportes_isp desde DBeaver en Windows (10.0.2.2):
SELECT * FROM v_ingresos_por_plan;                  -- permitida
SELECT cedula, telefono FROM clientes;              -- rechazada (ERROR 1142)
SELECT * FROM prueba_futura;                        -- rechazada (ERROR 1142)
SELECT * FROM v_contratos_suspendidos;              -- permitida

-- Limpieza (como administrador)
DROP TABLE isp_rural.prueba_futura;
