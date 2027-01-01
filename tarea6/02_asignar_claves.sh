#!/bin/bash
# Tarea 6 · Asigna la clave a cada cuenta y la desbloquea.
# Las claves se escriben ocultas y no quedan en ningun archivo.
for cuenta in "app_isp@localhost" "reportes_isp@10.0.2.2" "respaldo_isp@localhost" "dba_isp@localhost"; do
  usuario="${cuenta%@*}"
  host="${cuenta#*@}"
  read -rsp "Nueva clave para ${usuario}@${host}: " clave; echo
  sudo mariadb -e "ALTER USER '${usuario}'@'${host}' IDENTIFIED BY '${clave}' ACCOUNT UNLOCK;"
  unset clave
  echo "  ${usuario}@${host} listo."
done
