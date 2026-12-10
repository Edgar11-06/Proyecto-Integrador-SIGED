BEGIN;

GRANT INSERT, UPDATE ON siged.evaluaciones_proveedor, siged.asignaciones_puesto, siged.periodos_nomina TO siged_web;
GRANT INSERT ON siged.solicitudes_datos_personales TO siged_web;
GRANT UPDATE (estado, aud_modificado_por, aud_modificado_en) ON siged.solicitudes_datos_personales TO siged_web;
GRANT INSERT, UPDATE ON siged.facturas_proveedor, siged.partidas_factura_proveedor TO siged_web;
-- Formularios de catálogo, maestros y borradores habilitados en el panel administrativo.
GRANT INSERT, UPDATE ON
    siged.promociones, siged.reglas_promocion, siged.cupones, siged.programas_fidelizacion,
    siged.contratos_proveedor, siged.cotizaciones_proveedor, siged.detalles_cotizacion_proveedor,
    siged.conteos_fisicos, siged.detalles_conteo_fisico, siged.devoluciones_proveedor,
    siged.detalles_devolucion_proveedor, siged.ordenes_reposicion, siged.detalles_reposicion,
    siged.contratos_laborales, siged.turnos_empleado, siged.ausencias, siged.solicitudes_vacaciones,
    siged.recibos_nomina, siged.detalles_recibo_nomina, siged.versiones_documento
TO siged_web;

COMMIT;
