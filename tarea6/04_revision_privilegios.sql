-- Tarea 6 · Revision final de privilegios (E5). Ejecutar: sudo mariadb < 04_revision_privilegios.sql
SELECT user, host, is_role, default_role FROM mysql.user
WHERE user LIKE 'rol%' OR user LIKE '%isp' ORDER BY is_role DESC, user;
SHOW GRANTS FOR rol_app;
SHOW GRANTS FOR rol_reportes;
SHOW GRANTS FOR rol_respaldo;
SHOW GRANTS FOR rol_admin_isp;
