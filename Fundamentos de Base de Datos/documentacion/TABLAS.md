# Inventario maestro v0.2
Propuesta preliminar; C catálogo, E entidad, T transacción, R relación, H histórico. No equivale a un esquema normalizado.

## Integrante 1 — Clientes y cuentas

| ID | Tabla | Tipo | Función |
|---|---|---|---|
| A01 | clientes | E | Compradores |
| A02 | direcciones_cliente | E | Domicilios de entrega y facturación |
| A03 | contactos_cliente | E | Medios de contacto |
| A04 | segmentos_cliente | C | Clasificación comercial |
| A05 | clientes_segmentos | R | Asignación de segmentos |
| A06 | cuentas_cliente | E | Cuentas comerciales |
| A07 | consentimientos_cliente | H | Autorizaciones de privacidad |
| A08 | solicitudes_datos_personales | T | Solicitudes ARCO |
| A09 | metodos_pago_cliente | E | Referencias tokenizadas |
| A10 | preferencias_cliente | E | Preferencias de comunicación y compra |

## Integrante 1 — Productos y precios

| ID | Tabla | Tipo | Función |
|---|---|---|---|
| A11 | productos | E | Mercancías |
| A12 | variantes_producto | E | Presentaciones y SKU |
| A13 | marcas | C | Marcas comerciales |
| A14 | categorias_producto | C | Clasificación jerárquica |
| A15 | atributos_producto | C | Definiciones de atributos |
| A16 | valores_atributo | E | Valores permitidos |
| A17 | variantes_atributos | R | Asignación de atributos |
| A18 | imagenes_producto | E | Recursos visuales |
| A19 | listas_precio | E | Políticas y vigencias |
| A20 | precios_producto | R | Precios por variante y lista |

## Integrante 1 — Ventas físicas

| ID | Tabla | Tipo | Función |
|---|---|---|---|
| A21 | terminales_venta | E | Cajas por sucursal |
| A22 | sesiones_caja | T | Apertura y cierre |
| A23 | ventas | T | Ventas de ambos canales |
| A24 | detalles_venta | T | Artículos y precios vendidos |
| A25 | pagos_venta | T | Pagos asociados |
| A26 | metodos_pago | C | Tipos de pago |
| A27 | movimientos_caja | T | Entradas y salidas |
| A28 | cortes_caja | T | Conciliaciones de caja |
| A29 | comprobantes_venta | T | Comprobantes simulados |
| A30 | historial_estado_venta | H | Cambios de estado |

## Integrante 1 — Comercio electrónico

| ID | Tabla | Tipo | Función |
|---|---|---|---|
| A31 | carritos_compra | E | Carritos digitales |
| A32 | articulos_carrito | R | Productos seleccionados |
| A33 | pedidos_online | T | Solicitudes de compra |
| A34 | detalles_pedido | T | Partidas de pedidos |
| A35 | historial_estado_pedido | H | Seguimiento de pedidos |
| A36 | reservas_producto | T | Reservas temporales |
| A37 | detalles_reserva | T | Cantidades reservadas |
| A38 | transacciones_pago | T | Pasarela simulada |
| A39 | resenas_producto | T | Opiniones |
| A40 | listas_deseos | R | Productos guardados |

## Integrante 1 — Promociones y posventa

| ID | Tabla | Tipo | Función |
|---|---|---|---|
| A41 | promociones | E | Ofertas y vigencias |
| A42 | reglas_promocion | E | Condiciones de descuentos |
| A43 | productos_promocion | R | Mercancías participantes |
| A44 | cupones | E | Códigos promocionales |
| A45 | redenciones_cupon | T | Uso de cupones |
| A46 | devoluciones_venta | T | Solicitudes de devolución |
| A47 | detalles_devolucion | T | Mercancías devueltas |
| A48 | reembolsos | T | Restitución de pagos |
| A49 | programas_fidelizacion | E | Planes de recompensas |
| A50 | movimientos_puntos | T | Acumulación y canje |

## Integrante 2 — Proveedores

| ID | Tabla | Tipo | Función |
|---|---|---|---|
| B01 | proveedores | E | Empresas suministradoras |
| B02 | contactos_proveedor | E | Representantes |
| B03 | direcciones_proveedor | E | Domicilios |
| B04 | contratos_proveedor | E | Acuerdos de suministro |
| B05 | productos_proveedor | R | Mercancías ofrecidas |
| B06 | cotizaciones_proveedor | T | Propuestas económicas |
| B07 | detalles_cotizacion_proveedor | T | Partidas cotizadas |
| B08 | evaluaciones_proveedor | H | Desempeño |
| B09 | documentos_proveedor | E | Documentación |
| B10 | condiciones_comerciales_proveedor | E | Condiciones de suministro y pago |

## Integrante 2 — Compras y recepción

| ID | Tabla | Tipo | Función |
|---|---|---|---|
| B11 | solicitudes_compra | T | Requerimientos |
| B12 | detalles_solicitud_compra | T | Mercancías solicitadas |
| B13 | ordenes_compra | T | Órdenes a proveedores |
| B14 | detalles_orden_compra | T | Partidas y costos |
| B15 | aprobaciones_compra | T | Autorizaciones |
| B16 | recepciones_compra | T | Entradas recibidas |
| B17 | detalles_recepcion | T | Cantidades por partida |
| B18 | partidas_factura_proveedor | T | Renglones facturados con cantidades y precios |
| B19 | facturas_proveedor | T | Documentos de cobro |
| B20 | conciliaciones_factura_compra | R | Correspondencia factura compra |

## Integrante 2 — Almacenes e inventarios

| ID | Tabla | Tipo | Función |
|---|---|---|---|
| B21 | almacenes | E | Instalaciones |
| B22 | zonas_almacen | E | Divisiones internas |
| B23 | ubicaciones_almacen | E | Posiciones |
| B24 | existencias_inventario | R | Saldos por ubicación y variante |
| B25 | lotes_inventario | E | Lotes recibidos |
| B26 | movimientos_inventario | T | Entradas y salidas |
| B27 | detalles_movimiento_inventario | T | Cantidades afectadas |
| B28 | conteos_fisicos | T | Sesiones de conteo |
| B29 | detalles_conteo_fisico | T | Resultados por mercancía |
| B30 | ajustes_inventario | T | Correcciones autorizadas |

## Integrante 2 — Distribución y transporte

| ID | Tabla | Tipo | Función |
|---|---|---|---|
| B31 | transferencias_inventario | T | Traslados |
| B32 | detalles_transferencia | T | Mercancías trasladadas |
| B33 | envios | T | Despachos |
| B34 | paquetes_envio | E | Bultos |
| B35 | rutas_distribucion | E | Trayectos |
| B36 | paradas_ruta | E | Destinos |
| B37 | vehiculos | E | Unidades de transporte |
| B38 | conductores | E | Personal habilitado |
| B39 | asignaciones_transporte | R | Vehículos y conductores asignados |
| B40 | seguimientos_envio | H | Eventos de traslado e intentos de entrega por paquete |

## Integrante 2 — Calidad y reposición

| ID | Tabla | Tipo | Función |
|---|---|---|---|
| B41 | inspecciones_calidad | T | Revisiones |
| B42 | detalles_inspeccion | T | Resultados por artículo |
| B43 | incidencias_inventario | T | Anomalías de recepción, conteo, almacén, calidad y tránsito |
| B44 | mermas_inventario | T | Pérdidas |
| B45 | devoluciones_proveedor | T | Retornos al proveedor |
| B46 | detalles_devolucion_proveedor | T | Artículos retornados |
| B47 | ordenes_reposicion | T | Instrucciones de reabastecimiento |
| B48 | detalles_reposicion | T | Cantidades requeridas |
| B49 | mantenimientos_almacen | T | Intervenciones |
| B50 | partidas_paquete | R | Cantidad de cada partida del pedido incluida en un paquete |

## Integrante 3 — Organización empresarial

| ID | Tabla | Tipo | Función |
|---|---|---|---|
| C01 | sucursales | E | Establecimientos |
| C02 | departamentos_organizacionales | C | Divisiones administrativas |
| C03 | areas_sucursal | R | Áreas por sucursal |
| C04 | puestos_trabajo | C | Puestos |
| C05 | asignaciones_puesto | H | Historial laboral |
| C06 | horarios_sucursal | E | Horarios operativos |
| C07 | calendarios_operativos | E | Fechas operativas |
| C08 | centros_costo | E | Unidades presupuestales |
| C09 | asignaciones_centro_costo | R | Distribución de centros |
| C10 | activos_sucursal | E | Bienes e infraestructura |

## Integrante 3 — Recursos humanos

| ID | Tabla | Tipo | Función |
|---|---|---|---|
| C11 | empleados | E | Personal |
| C12 | contratos_laborales | E | Contratación |
| C13 | turnos_empleado | T | Jornadas |
| C14 | asistencias | T | Entradas y salidas |
| C15 | ausencias | T | Incidencias |
| C16 | solicitudes_vacaciones | T | Permisos |
| C17 | periodos_nomina | E | Periodos de cálculo |
| C18 | recibos_nomina | T | Remuneraciones |
| C19 | conceptos_nomina | C | Percepciones y deducciones |
| C20 | detalles_recibo_nomina | T | Importes por concepto |

## Integrante 3 — Finanzas y contabilidad

| ID | Tabla | Tipo | Función |
|---|---|---|---|
| C21 | cuentas_contables | E | Plan de cuentas |
| C22 | polizas_contables | T | Asientos |
| C23 | movimientos_poliza | T | Cargos y abonos |
| C24 | periodos_contables | E | Periodos financieros |
| C25 | cuentas_bancarias_empresa | E | Cuentas simuladas |
| C26 | movimientos_bancarios | T | Operaciones simuladas |
| C27 | cuentas_por_pagar | T | Obligaciones |
| C28 | cuentas_por_cobrar | T | Derechos de cobro |
| C29 | presupuestos | E | Planes financieros |
| C30 | partidas_presupuesto | T | Importes asignados |

## Integrante 3 — Seguridad y acceso

| ID | Tabla | Tipo | Función |
|---|---|---|---|
| C31 | usuarios | E | Identidades |
| C32 | roles | C | Perfiles |
| C33 | permisos | C | Operaciones autorizables |
| C34 | usuarios_roles | R | Asignación de roles |
| C35 | roles_permisos | R | Permisos por rol |
| C36 | sesiones_usuario | T | Sesiones |
| C37 | intentos_acceso | H | Intentos de autenticación |
| C38 | factores_autenticacion | E | Factores adicionales |
| C39 | tokens_recuperacion | T | Recuperación de acceso |
| C40 | bitacoras_acceso | H | Acceso a recursos |

## Integrante 3 — Auditoría y control administrativo

| ID | Tabla | Tipo | Función |
|---|---|---|---|
| C41 | eventos_auditoria | H | Acciones auditables |
| C42 | cambios_datos_auditados | H | Cambios de registros |
| C43 | solicitudes_autorizacion | T | Solicitudes administrativas |
| C44 | aprobaciones_administrativas | T | Resoluciones |
| C45 | documentos_corporativos | E | Documentación |
| C46 | versiones_documento | H | Historial documental |
| C47 | incidentes_seguridad | T | Incidentes |
| C48 | acciones_correctivas | T | Medidas de atención |
| C49 | notificaciones_sistema | T | Avisos |
| C50 | destinatarios_notificacion | R | Receptores |
