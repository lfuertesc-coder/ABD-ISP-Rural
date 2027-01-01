# Tarea 6 · Usuarios, roles y privilegios · S08 ISP rural

MariaDB 10.5 en la MV2 (CentOS Stream 9).

| Archivo | Qué hace | Cómo se ejecuta |
|---|---|---|
| `01_roles_privilegios.sql` | Crea 4 roles, sus privilegios y 4 cuentas bloqueadas | `sudo mariadb < 01_roles_privilegios.sql` |
| `01b_ajuste_funciones.sql` | Permiso EXECUTE solo sobre las funciones, necesario para el respaldo | `sudo mariadb < 01b_ajuste_funciones.sql` |
| `02_asignar_claves.sh` | Pide cada clave oculta y desbloquea la cuenta | `bash 02_asignar_claves.sh` |
| `03_pruebas.sql` | Pruebas permitidas y rechazadas por cuenta, y objetos futuros | Bloque por bloque, con cada cuenta |
| `04_revision_privilegios.sql` | Revisión final de roles y privilegios | `sudo mariadb < 04_revision_privilegios.sql` |
| `05_parte_d_ia.sql` | Verificación de la sentencia de la IA (Parte D) | `sudo mariadb`, línea por línea |

Ningún archivo de este repositorio contiene contraseñas.
