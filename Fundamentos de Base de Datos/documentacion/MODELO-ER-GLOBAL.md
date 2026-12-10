# Modelo E-R global de SIGED

El [modelo E-R cotejado con los DDL vigentes](fundamentos/MODELO-ER.md) reúne las 250 FK de negocio, las 450 FK de auditoría, sus cardinalidades y las 150 relaciones. El documento siguiente conserva el registro de decisiones de la etapa de diseño.

Borrador de integración. Usa los 150 IDs del [inventario maestro](TABLAS.md). Cada enlace de la matriz expresa participación. Puede corresponder a una FK propuesta, una relación intermedia por definir o una relación derivada. Solo la tabla de cruces prioritarios establece cardinalidades y condiciones en esta versión.

## Vista del modelo integrado

```mermaid
erDiagram
    A11 ||--o{ A12 : tiene_variantes
    A12 o|--o{ A24 : se_vende_en_pos
    A01 o|--o{ A23 : identifica_cliente_pos
    A33 o|--o| A23 : origina_venta_digital
    A34 o|--o| A24 : origina_partida_digital
    A23 ||--o{ A24 : contiene
    A23 o|--o{ A25 : aplica_pago_pos
    A38 o|--o| A25 : respalda_aplicacion_digital
    A38 o|--o| A48 : origina_restitucion_directa
    A48 o|--o{ A38 : recibe_intentos_de_restitucion
    A01 ||--o{ A33 : realiza
    A33 ||--o{ A34 : contiene
    A33 ||--o{ A36 : reserva
    A36 ||--o{ A37 : detalla
    B24 ||--o{ A37 : aparta_posicion
    A33 o|--o{ B33 : origina_envio_digital
    B33 ||--o{ B34 : agrupa
    B34 ||--o{ B50 : contiene
    A34 ||--o{ B50 : se_empaca
    C01 ||--o{ B21 : aloja
    B21 ||--o{ B22 : organiza
    B22 ||--o{ B23 : contiene
    B23 ||--o{ B24 : identifica_posicion
    B01 ||--o{ B13 : surte
    B13 ||--o{ B14 : contiene
    B13 ||--o{ B15 : recibe_decision
    C31 ||--o{ B15 : decide
    B13 ||--o{ B16 : recibe
    B16 ||--o{ B17 : detalla
    B14 ||--o{ B17 : respalda
    B19 ||--o{ B18 : contiene
    B18 o|--o{ B20 : origina_aplicacion
    B17 o|--o{ B20 : respalda_aplicacion
    B19 o|--o| C27 : origina_obligacion
    C27 o|--o{ C26 : recibe_pago_bancario
    C28 o|--o{ C26 : recibe_cobro
    C22 ||--o{ C23 : contiene
    C21 ||--o{ C23 : recibe_imputacion
    C31 ||--o{ C34 : recibe_rol
    C32 ||--o{ C34 : asigna_rol
    C32 ||--o{ C35 : concede_permiso
    C33 ||--o{ C35 : identifica_permiso
    C31 o|--o{ C46 : publica_edicion
    C45 ||--o{ C46 : conserva_version
    A01 o|--o| C31 : titular_cliente
    C11 o|--o| C31 : titular_empleado
    A01 ||--o| A06 : tiene_cuenta_comercial
    A49 o|--o{ A06 : afilia_cuenta
    A06 ||--o{ A50 : registra_puntos
    B12 o|--o{ B14 : origina_partida
    C47 o|--o{ C41 : contextualiza_evento
    B39 o|--o{ B33 : asigna_transporte
    B16 o|--o{ B41 : origina_inspeccion_de_compra
    A46 o|--o{ B41 : origina_inspeccion_de_devolucion
    B24 o|--o{ B41 : origina_inspeccion_de_almacen
    B41 ||--o{ B42 : registra_resultado
    B26 o|--o{ C41 : respalda_evento_de_inventario
    C22 o|--o{ C41 : respalda_evento_contable
```

## Cruces prioritarios y estado

| Cruce | Cardinalidad y condición | Estado |
|---|---|---|
| A33–A34, B33–B34 y B50 | Un pedido confirmado tiene 1..N partidas. Puede generar 0..N envíos. Un envío despachado tiene 1..N paquetes. Cada B50 identifica exactamente un paquete y una partida del mismo pedido. | Ajuste incorporado. Falta cerrar consumo de A37 y salida B27. |
| A23–A24–B27 | Una venta confirmada tiene 1..N partidas. La cantidad de una partida POS puede surtirse desde varias posiciones. | Ruta POS propuesta. |
| B13–B14–B17 | Una revisión emitida tiene 1..N partidas. Cada partida admite 0..N recepciones parciales de esa revisión. | Diseñado. Política de sustitución por aprobar. |
| B19–B18–B20–B17 | Una factura lista para conciliar tiene 1..N líneas. Cada línea puede aplicarse a varias recepciones y cada recepción puede vincular varias líneas. B20 exige ambos padres para una aplicación y referencia el acto original para una reversión. | Ajuste incorporado. Falta validar reglas monetarias y correcciones. |
| B19–C27 y C28–C26 | Una factura tiene 0..1 obligaciones originales. Un derecho C28 puede recibir 0..N cobros, cada uno aplicable a un solo derecho en el alcance inicial. | Propuesta de tesorería. |
| C31–C34–C32–C35–C33 | Usuarios y roles, y roles y permisos, son N:M mediante tablas intermedias. | Trazado en CU-05. Falta cerrar el enlace de usuarios con clientes y empleados. |
| B13–C46 | Una revisión presentada obtiene la edición aplicable desde su instante de presentación y el historial de política única. | Relación derivada. No representa una FK. |
| C31–C46 | Una edición publicada identifica a un usuario publicador. El borrador puede carecer de él. Un usuario puede publicar 0..N ediciones. | FK propuesta para preservar la autoría y verificar permisos del acto. |
| B12–B14 | Una solicitud puede dividirse en 0..N partidas. Cada B14 referencia 0..1 B12 en el alcance propuesto. | Validar la regla de cupos y si se necesita consolidar solicitudes. |
| A49–A50–A06 | Cada movimiento identifica una cuenta. Cada cuenta tiene 0..1 programas en el alcance inicial. | Validar afiliaciones simultáneas y cambios de programa. |
| C01–B21 | Se propone que un establecimiento tenga 0..N almacenes y cada almacén pertenezca a un establecimiento. | Pendiente confirmar alcance de tiendas, oficinas y centros de distribución. |
| C47–C41 | Un incidente puede agrupar 0..N eventos. Cada evento puede identificar 0..1 incidentes. | Validar asociación de evidencias previas y compartidas. |

El [diseño de cruces prioritarios](ER-CRUCES-PRIORITARIOS.md) precisa las FK propuestas, la opcionalidad y los escenarios de los cinco cruces. La matriz de participación conserva su papel como mapa preliminar. Se actualiza su comprobación de conectividad cuando se incorporan los enlaces aprobados.

## Matriz de participación de las 150 tablas

**Con detalle** indica que existe un caso o una ficha que describe parte de su diseño. **Propuesta inicial** indica que se debe precisar el grano y la relación. El estado corresponde a la tabla, no a cada enlace. La matriz permite recorrer el borrador completo por ID. Las líneas del diagrama resumen los cruces principales.

### Comercio

| ID | Tabla | Enlaces de trabajo | Estado |
|---|---|---|---|
| A01 | clientes | A02, A03, A05, A06, A07, A08, A09, A10, A31, A33, A40, A50 | Propuesta inicial |
| A02 | direcciones_cliente | A01 | Propuesta inicial |
| A03 | contactos_cliente | A01 | Propuesta inicial |
| A04 | segmentos_cliente | A05 | Propuesta inicial |
| A05 | clientes_segmentos | A01, A04 | Propuesta inicial |
| A06 | cuentas_cliente | A01 | Propuesta inicial |
| A07 | consentimientos_cliente | A01 | Propuesta inicial |
| A08 | solicitudes_datos_personales | A01 | Propuesta inicial |
| A09 | metodos_pago_cliente | A01 | Propuesta inicial |
| A10 | preferencias_cliente | A01 | Propuesta inicial |
| A11 | productos | A12, A13, A14, A18, A39 | Propuesta inicial |
| A12 | variantes_producto | A11, A17, A20, A24, A32, A43, B05, B07, B14, B25, B48 | Propuesta inicial |
| A13 | marcas | A11 | Propuesta inicial |
| A14 | categorias_producto | A11 | Propuesta inicial |
| A15 | atributos_producto | A16 | Propuesta inicial |
| A16 | valores_atributo | A15, A17 | Propuesta inicial |
| A17 | variantes_atributos | A12, A16 | Propuesta inicial |
| A18 | imagenes_producto | A11 | Propuesta inicial |
| A19 | listas_precio | A20 | Propuesta inicial |
| A20 | precios_producto | A12, A19 | Propuesta inicial |
| A21 | terminales_venta | A22, C01 | Propuesta inicial |
| A22 | sesiones_caja | A21, A23, A27, A28, C11 | Propuesta inicial |
| A23 | ventas | A22, A24, A25, A29, A30, A33, A45, A46, B26, C28 | Con detalle |
| A24 | detalles_venta | A12, A23, A47 | Con detalle |
| A25 | pagos_venta | A23, A26, A48 | Con detalle |
| A26 | metodos_pago | A25 | Propuesta inicial |
| A27 | movimientos_caja | A22 | Propuesta inicial |
| A28 | cortes_caja | A22 | Propuesta inicial |
| A29 | comprobantes_venta | A23 | Propuesta inicial |
| A30 | historial_estado_venta | A23 | Propuesta inicial |
| A31 | carritos_compra | A01, A32 | Propuesta inicial |
| A32 | articulos_carrito | A12, A31 | Propuesta inicial |
| A33 | pedidos_online | A01, A23, A34, A35, A36, A38, B33 | Con detalle |
| A34 | detalles_pedido | A33, A37, B50 | Con detalle |
| A35 | historial_estado_pedido | A33 | Propuesta inicial |
| A36 | reservas_producto | A33, A37 | Con detalle |
| A37 | detalles_reserva | A34, A36, B24, B27 | Con detalle |
| A38 | transacciones_pago | A33 | Propuesta inicial |
| A39 | resenas_producto | A11 | Propuesta inicial |
| A40 | listas_deseos | A01 | Propuesta inicial |
| A41 | promociones | A42, A43, A44 | Propuesta inicial |
| A42 | reglas_promocion | A41 | Propuesta inicial |
| A43 | productos_promocion | A12, A41 | Propuesta inicial |
| A44 | cupones | A41, A45 | Propuesta inicial |
| A45 | redenciones_cupon | A23, A44 | Propuesta inicial |
| A46 | devoluciones_venta | A23, A47, A48 | Propuesta inicial |
| A47 | detalles_devolucion | A24, A46 | Propuesta inicial |
| A48 | reembolsos | A25, A46 | Propuesta inicial |
| A49 | programas_fidelizacion | A50 | Propuesta inicial |
| A50 | movimientos_puntos | A01, A49 | Propuesta inicial |

### Logística

| ID | Tabla | Enlaces de trabajo | Estado |
|---|---|---|---|
| B01 | proveedores | B02, B03, B04, B05, B06, B08, B09, B13, B19, B45 | Propuesta inicial |
| B02 | contactos_proveedor | B01 | Propuesta inicial |
| B03 | direcciones_proveedor | B01 | Propuesta inicial |
| B04 | contratos_proveedor | B01, B10 | Propuesta inicial |
| B05 | productos_proveedor | A12, B01 | Propuesta inicial |
| B06 | cotizaciones_proveedor | B01, B07 | Propuesta inicial |
| B07 | detalles_cotizacion_proveedor | A12, B06 | Propuesta inicial |
| B08 | evaluaciones_proveedor | B01 | Propuesta inicial |
| B09 | documentos_proveedor | B01 | Propuesta inicial |
| B10 | condiciones_comerciales_proveedor | B04 | Propuesta inicial |
| B11 | solicitudes_compra | B12 | Propuesta inicial |
| B12 | detalles_solicitud_compra | B11, B14 | Propuesta inicial |
| B13 | ordenes_compra | B01, B14, B15, B16 | Con detalle |
| B14 | detalles_orden_compra | A12, B12, B13, B17 | Con detalle |
| B15 | aprobaciones_compra | B13, C31 | Con detalle |
| B16 | recepciones_compra | B13, B17, B26 | Con detalle |
| B17 | detalles_recepcion | B14, B16, B20, B43, B46 | Con detalle |
| B18 | partidas_factura_proveedor | B19, B20 | Con detalle |
| B19 | facturas_proveedor | B01, B18, C22, C27 | Con detalle |
| B20 | conciliaciones_factura_compra | B17, B18 | Con detalle |
| B21 | almacenes | B22, B28, B31, B49, C01 | Propuesta inicial |
| B22 | zonas_almacen | B21, B23 | Propuesta inicial |
| B23 | ubicaciones_almacen | B22, B24 | Propuesta inicial |
| B24 | existencias_inventario | A37, B23, B25, B27, B32, B42, B43 | Con detalle |
| B25 | lotes_inventario | A12, B24 | Propuesta inicial |
| B26 | movimientos_inventario | A23, B16, B27, B33 | Con detalle |
| B27 | detalles_movimiento_inventario | A37, B24, B26, B44, B50, C43 | Con detalle |
| B28 | conteos_fisicos | B21, B29 | Propuesta inicial |
| B29 | detalles_conteo_fisico | B28, B30 | Propuesta inicial |
| B30 | ajustes_inventario | B29 | Propuesta inicial |
| B31 | transferencias_inventario | B21, B32 | Con detalle |
| B32 | detalles_transferencia | B24, B31 | Con detalle |
| B33 | envios | A33, B26, B34, B39, B40 | Con detalle |
| B34 | paquetes_envio | B33, B40, B50 | Con detalle |
| B35 | rutas_distribucion | B36, B39 | Propuesta inicial |
| B36 | paradas_ruta | B35 | Propuesta inicial |
| B37 | vehiculos | B39 | Propuesta inicial |
| B38 | conductores | C11 | Propuesta inicial |
| B39 | asignaciones_transporte | B33, B35, B37 | Propuesta inicial |
| B40 | seguimientos_envio | B33, B34 | Con detalle |
| B41 | inspecciones_calidad | B42 | Propuesta inicial |
| B42 | detalles_inspeccion | B24, B41 | Propuesta inicial |
| B43 | incidencias_inventario | B17, B24 | Con detalle |
| B44 | mermas_inventario | B27, C44 | Con detalle |
| B45 | devoluciones_proveedor | B01, B46 | Con detalle |
| B46 | detalles_devolucion_proveedor | B17, B45 | Con detalle |
| B47 | ordenes_reposicion | B48 | Propuesta inicial |
| B48 | detalles_reposicion | A12, B47 | Propuesta inicial |
| B49 | mantenimientos_almacen | B21 | Propuesta inicial |
| B50 | partidas_paquete | A34, B27, B34 | Con detalle |

### Administración

| ID | Tabla | Enlaces de trabajo | Estado |
|---|---|---|---|
| C01 | sucursales | A21, B21, C03, C06, C07, C10 | Propuesta inicial |
| C02 | departamentos_organizacionales | C03 | Propuesta inicial |
| C03 | areas_sucursal | C01, C02, C09, C11 | Propuesta inicial |
| C04 | puestos_trabajo | C05 | Propuesta inicial |
| C05 | asignaciones_puesto | C04, C11 | Propuesta inicial |
| C06 | horarios_sucursal | C01 | Propuesta inicial |
| C07 | calendarios_operativos | C01 | Propuesta inicial |
| C08 | centros_costo | C09, C30 | Propuesta inicial |
| C09 | asignaciones_centro_costo | C03, C08 | Propuesta inicial |
| C10 | activos_sucursal | C01 | Propuesta inicial |
| C11 | empleados | A22, B38, C03, C05, C12, C13, C15, C16, C18 | Propuesta inicial |
| C12 | contratos_laborales | C11 | Propuesta inicial |
| C13 | turnos_empleado | C11, C14 | Propuesta inicial |
| C14 | asistencias | C13 | Propuesta inicial |
| C15 | ausencias | C11 | Propuesta inicial |
| C16 | solicitudes_vacaciones | C11 | Propuesta inicial |
| C17 | periodos_nomina | C18 | Propuesta inicial |
| C18 | recibos_nomina | C11, C17, C20 | Propuesta inicial |
| C19 | conceptos_nomina | C20 | Propuesta inicial |
| C20 | detalles_recibo_nomina | C18, C19 | Propuesta inicial |
| C21 | cuentas_contables | C23 | Con detalle |
| C22 | polizas_contables | B19, C23, C24 | Con detalle |
| C23 | movimientos_poliza | C21, C22 | Con detalle |
| C24 | periodos_contables | C22 | Con detalle |
| C25 | cuentas_bancarias_empresa | C26 | Con detalle |
| C26 | movimientos_bancarios | C25, C27, C28 | Con detalle |
| C27 | cuentas_por_pagar | B19, C26 | Con detalle |
| C28 | cuentas_por_cobrar | A23, C26 | Con detalle |
| C29 | presupuestos | C30 | Propuesta inicial |
| C30 | partidas_presupuesto | C08, C29 | Propuesta inicial |
| C31 | usuarios | B15, C34, C36, C37, C38, C39, C40, C41, C43, C46, C50 | Con detalle |
| C32 | roles | C34, C35 | Propuesta inicial |
| C33 | permisos | C35 | Propuesta inicial |
| C34 | usuarios_roles | C31, C32 | Propuesta inicial |
| C35 | roles_permisos | C32, C33 | Propuesta inicial |
| C36 | sesiones_usuario | C31 | Propuesta inicial |
| C37 | intentos_acceso | C31 | Propuesta inicial |
| C38 | factores_autenticacion | C31 | Propuesta inicial |
| C39 | tokens_recuperacion | C31 | Propuesta inicial |
| C40 | bitacoras_acceso | C31 | Propuesta inicial |
| C41 | eventos_auditoria | C31, C42, C47 | Propuesta inicial |
| C42 | cambios_datos_auditados | C41 | Propuesta inicial |
| C43 | solicitudes_autorizacion | B27, C31, C44 | Con detalle |
| C44 | aprobaciones_administrativas | B44, C43 | Con detalle |
| C45 | documentos_corporativos | C46 | Con detalle |
| C46 | versiones_documento | C31, C45 | Con detalle |
| C47 | incidentes_seguridad | C41, C48 | Propuesta inicial |
| C48 | acciones_correctivas | C47 | Propuesta inicial |
| C49 | notificaciones_sistema | C50 | Propuesta inicial |
| C50 | destinatarios_notificacion | C31, C49 | Propuesta inicial |

## Verificación y siguiente paso

Se comprobaron 150 IDs, 50 por integrante, 174 pares relacionados y 20 cruces entre módulos. Un recorrido no dirigido desde A01 alcanzó los 150 IDs. Es una comprobación documental que incluye enlaces propuestos. La ausencia de tablas aisladas por FK activa y el renderizado del E-R quedan pendientes.

Completar cada enlace con dominio, cardinalidades, opcionalidad y forma de integridad. Revisar primero los cruces de titularidad de usuarios, establecimientos, afiliación, solicitudes de compra y auditoría. Después contrastar los vínculos contra las fichas de A01–C50 y sus dependencias antes de aprobar el modelo.
