# ABD-ISP-Rural

## Administración de Bases de Datos - Semana 4

Proyecto S08: ISP rural, gestión de clientes y consumo de ancho de banda.

## Entorno tecnológico

| Máquina | Sistema operativo | SGBD |
|---|---|---|
| MV1 | CentOS Stream 9 | PostgreSQL 16 |
| MV2 | CentOS Stream 9 | MariaDB 10.5 |

MariaDB es el SGBD principal del proyecto y PostgreSQL el secundario.

## Archivos SQL

- `sql/01_esquema.sql`: estructura de la base de datos.
- `sql/02_datos_sinteticos.sql`: datos ficticios de prueba.

## Resultados verificados

- 21 tablas.
- 24 claves foráneas.
- 6 vistas.
- 3 triggers.
- 4 funciones.
- 6 procedimientos.
- 1 evento programado, desactivado en el script de prueba.

## Reproducción

En MariaDB, crear una base nueva y vacía:

```bash
sudo mariadb -e "CREATE DATABASE isp_rural_demo;"
sudo mariadb isp_rural_demo < 01_esquema.sql
sudo mariadb isp_rural_demo < 02_datos_sinteticos.sql
```

No ejecutar los scripts sobre la base original.

## Validación de registros

| Tabla | Registros |
|---|---:|
| Clientes | 50 |
| Planes | 4 |
| Contratos | 42 |
| Conexiones | 8 |
| Consumos | 124 |
| Facturas | 75 |

Se comprobó la importación del esquema y la carga de datos en una base de pruebas independiente.

## Uso de inteligencia artificial

ChatGPT se utilizó como apoyo para revisar el esquema, preparar datos sintéticos y orientar las pruebas de importación. Los resultados fueron comprobados en MariaDB.
