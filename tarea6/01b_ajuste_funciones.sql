-- Ajuste encontrado en las pruebas: las vistas usan funciones.
-- Se concede EXECUTE solo sobre las FUNCIONES (solo leen datos),
-- no sobre toda la base, para no permitir ejecutar procedimientos.
GRANT EXECUTE ON FUNCTION isp_rural.fn_saldo_factura        TO rol_respaldo;
GRANT EXECUTE ON FUNCTION isp_rural.fn_deuda_cliente        TO rol_respaldo;
GRANT EXECUTE ON FUNCTION isp_rural.fn_dias_mora            TO rol_respaldo;
GRANT EXECUTE ON FUNCTION isp_rural.fn_total_pagado_cliente TO rol_respaldo;
GRANT EXECUTE ON FUNCTION isp_rural.fn_facturas_pendientes  TO rol_respaldo;
