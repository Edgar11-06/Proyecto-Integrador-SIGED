# SIGED · Matriz CRUD administrativa A01–C50

Diseño de AMSI para revisión. El rol WEB_ADMIN accede a las 150 tablas desde el panel. Tiene acciones de alta, consulta, modificación y baja, aplicadas según la regla de cada fila. Ver [diseño MVC y piloto A14](DISENO-WEB-MVC.md).

- **Alta y edición.** Los campos de la matriz provienen del DDL. Los nombres del formulario se mostrarán en español legible. El servidor asigna identificadores automáticos, auditoría y valores derivados por el flujo. En edición se bloquea la identidad de la fila y se aplican las reglas de estado de cada ruta. B50 genera `id` y conserva `UNIQUE(paquete, partida)`.
- **Referencias.** `campo → ID.columna` identifica una FK del DDL. Se usa selector por código o nombre, valor de contexto o asignación por el servicio según la operación. El signo `?` indica que la columna admite nulos. Los padres dados de baja siguen visibles en el historial y quedan fuera de altas ordinarias.
- **Consulta.** En las 150 tablas se propone listado paginado, búsqueda por campos permitidos, detalle y filtro de registros activos e inactivos. La consulta respeta reglas por dato, en particular para credenciales, medios de pago, nómina y auditoría.
- **Baja.** Para datos editables, la baja lógica registra actor, fecha y hora. En transacciones ya aplicadas e historiales, la acción equivalente es cancelar, revertir o invalidar con trazabilidad. El mecanismo concreto depende del flujo y queda sujeto a aprobación cuando el modelo carece de un vínculo de corrección explícito.
- **Prueba común por cada ID.** Probar alta válida, consulta del valor guardado, modificación o rectificación, baja lógica o anulación y persistencia de la evidencia anterior. Repetir las peticiones con WEB_CLIENTE y comprobar que se deniegan. La última columna añade un caso específico por tabla o tipo aplicable. Son pruebas de aceptación previstas.

Las PK, FK y restricciones se consultan en el [DDL de SQL Server](../base-datos/sqlserver/01_esquema_SIGED.sql) y en los diccionarios de [Comercio](DICCIONARIO-COMERCIO.md), [Logística](DICCIONARIO-LOGISTICA.md) y [Administración](DICCIONARIO-ADMINISTRACION.md). Las reglas del panel se complementan con [auditoría transversal](AUDITORIA-TRANSVERSAL.md).

Consulta la [cobertura administrativa actual y las pruebas ejecutadas](WEB-GESTORES-Y-CRUD.md) para cotejar las operaciones de la matriz con las que ya ofrece la web.

## Comercio

### Clientes y cuentas

| ID y tabla | Alta y edición según el flujo | Referencias | Modalidad | Modificación y baja | Prueba específica |
|---|---|---|---|---|---|
| A01 `clientes` | `codigo`, `nombre`, `registrado` | — | Maestro | Editar campos permitidos y validar dependencias activas antes de la baja. | Validar dependencia existente o campo obligatorio. |
| A02 `direcciones_cliente` | `alias`, `linea_1`, `localidad`, `codigo_postal`, `referencia?` | `cliente` → `A01.id` | Maestro | Editar campos permitidos y validar dependencias activas antes de la baja. | Validar dependencia existente o campo obligatorio. |
| A03 `contactos_cliente` | `tipo`, `valor`, `verificado_en?` | `cliente` → `A01.id` | Maestro | Editar campos permitidos y validar dependencias activas antes de la baja. | Validar dependencia existente o campo obligatorio. |
| A04 `segmentos_cliente` | `codigo`, `descripcion` | — | Catálogo | Editar campos de negocio; validar unicidad y bloquear baja si hay usos activos que requieran el catálogo. | Rechazar clave de negocio duplicada si aplica. |
| A05 `clientes_segmentos` | `desde`, `hasta?` | `cliente` → `A01.id`, `segmento` → `A04.id` | Relación | Editar atributos de vínculo permitidos; sustituir el vínculo cuando cambie su identidad y preservar el anterior. | Rechazar FK inválida o combinación repetida si la relación es única. |
| A06 `cuentas_cliente` | `afiliada_en?` | `cliente` → `A01.id`, `programa?` → `A49.id` | Maestro | Editar campos permitidos y validar dependencias activas antes de la baja. | Validar dependencia existente o campo obligatorio. |
| A07 `consentimientos_cliente` | `finalidad`, `decision`, `otorgado_en`, `version_aviso` | `cliente` → `A01.id` | Consentimiento | Registrar otorgamiento, revocación o rectificación preservando la evidencia original. | Revocar sin perder la fecha de otorgamiento. |
| A08 `solicitudes_datos_personales` | `tipo` capturado, `folio`, `recibida_en` y `estado` por el flujo. | `cliente` → `A01.id` | Solicitud ARCO | Registrar y consultar solicitudes y aplicar las transiciones de revisión, resolución o cancelación según el rol. | Comprobar que la resolución conserva la solicitud y registra sus eventos en C41. |
| A09 `metodos_pago_cliente` | `emisor`, `token_protegido` por servicio, oculto, `registrado_en`, `revocado_en?` | `cliente` → `A01.id`, `metodo` → `A26.id` | Método tokenizado | Registrar o sustituir referencia mediante el servicio simulado; revocar el método activo. | El token queda fuera de la respuesta. |
| A10 `preferencias_cliente` | `ambito`, `habilitada`, `actualizada_en` | `cliente` → `A01.id` | Maestro | Editar campos permitidos y validar dependencias activas antes de la baja. | Validar dependencia existente o campo obligatorio. |

### Productos y precios

| ID y tabla | Alta y edición según el flujo | Referencias | Modalidad | Modificación y baja | Prueba específica |
|---|---|---|---|---|---|
| A11 `productos` | `nombre`, `descripcion?`, `activo` | `marca` → `A13.id`, `categoria` → `A14.id` | Maestro | Editar campos permitidos y validar dependencias activas antes de la baja. | Validar dependencia existente o campo obligatorio. |
| A12 `variantes_producto` | `sku`, `control_por_lote`, `activo` | `producto` → `A11.id` | Maestro | Editar campos permitidos y validar dependencias activas antes de la baja. | Validar dependencia existente o campo obligatorio. |
| A13 `marcas` | `codigo`, `nombre` | — | Catálogo | Editar campos de negocio; validar unicidad y bloquear baja si hay usos activos que requieran el catálogo. | Rechazar clave de negocio duplicada si aplica. |
| A14 `categorias_producto` | `codigo`, `nombre` | `padre?` → `A14.id` | Categoría | Aplicar las reglas del piloto A14. | Rechazar un ciclo y una baja con dependencias activas. |
| A15 `atributos_producto` | `codigo`, `nombre` | — | Catálogo | Editar campos de negocio; validar unicidad y bloquear baja si hay usos activos que requieran el catálogo. | Rechazar clave de negocio duplicada si aplica. |
| A16 `valores_atributo` | `codigo`, `etiqueta` | `atributo` → `A15.id` | Maestro | Editar campos permitidos y validar dependencias activas antes de la baja. | Validar dependencia existente o campo obligatorio. |
| A17 `variantes_atributos` | Vínculo mediante sus referencias. | `variante` → `A12.id`, `valor` → `A16.id` | Relación | Editar atributos de vínculo permitidos; sustituir el vínculo cuando cambie su identidad y preservar el anterior. | Rechazar FK inválida o combinación repetida si la relación es única. |
| A18 `imagenes_producto` | `ordinal`, `referencia_recurso`, `texto_alternativo?` | `producto` → `A11.id` | Maestro | Editar campos permitidos y validar dependencias activas antes de la baja. | Validar dependencia existente o campo obligatorio. |
| A19 `listas_precio` | `codigo`, `nombre`, `moneda`, `activa` | — | Maestro | Editar campos permitidos y validar dependencias activas antes de la baja. | Validar dependencia existente o campo obligatorio. |
| A20 `precios_producto` | `vigente_desde`, `vigente_hasta?`, `importe` | `lista` → `A19.id`, `variante` → `A12.id` | Precio | Crear y cerrar vigencias; corregir precios vigentes por nueva versión. | Rechazar solapamiento de vigencias en la misma variante y lista. |

### Ventas físicas

| ID y tabla | Alta y edición según el flujo | Referencias | Modalidad | Modificación y baja | Prueba específica |
|---|---|---|---|---|---|
| A21 `terminales_venta` | `codigo`, `activa` | `establecimiento` → `C01.id` | Maestro | Editar campos permitidos y validar dependencias activas antes de la baja. | Validar dependencia existente o campo obligatorio. |
| A22 `sesiones_caja` | `abierta_en`, `cerrada_en?`, `fondo_inicial` | `terminal` → `A21.id`, `operador` → `C31.id` | Caja | Abrir y cerrar la sesión; anular una apertura errónea conforme al estado. | Bloquear una segunda apertura simultánea de la terminal. |
| A23 `ventas` | `folio` | `cliente_pos?` → `A01.id`, `sesion_caja?` → `A22.id`, `pedido?` → `A33.id` | Venta | Editar borrador; corregir confirmadas mediante operación vinculada. | Bloquear cambio directo de una venta confirmada. |
| A24 `detalles_venta` | `numero_linea`, `cantidad`, `precio_pos?`, `descuento_pos?`, `impuesto_pos?` | `venta` → `A23.id`, `variante_pos?` → `A12.id`, `partida_pedido?` → `A34.id` | Venta | Gestionar partidas desde la venta; aplicar corrección después de confirmar. | Rechazar edición directa de una partida confirmada. |
| A25 `pagos_venta` | `referencia_acto`, `importe_pos?`, `aplicado_en` | `venta_pos?` → `A23.id`, `metodo_pos?` → `A26.id`, `captura?` → `A38.id` | Pago | Registrar aplicación y reversión desde la venta; conservar el pago confirmado. | Una reversión conserva la referencia al pago original. |
| A26 `metodos_pago` | `codigo`, `descripcion` | — | Catálogo | Editar campos de negocio; validar unicidad y bloquear baja si hay usos activos que requieran el catálogo. | Rechazar clave de negocio duplicada si aplica. |
| A27 `movimientos_caja` | `referencia`, `tipo`, `importe`, `ocurrido_en`, `motivo` | `sesion` → `A22.id` | Caja | Registrar movimiento, corregir por contramovimiento y retirar borrador inválido. | Conservar trazabilidad del movimiento corregido. |
| A28 `cortes_caja` | `numero_corte`, `contado_en`, `efectivo_contado` | `sesion` → `A22.id` | Caja | Preparar y conciliar el corte; rectificar con evidencia del corte previo. | El cierre conserva la información conciliada. |
| A29 `comprobantes_venta` | `folio`, `emitido_en`, `tipo` | `venta` → `A23.id` | Comprobante | Emitir, corregir o cancelar el comprobante simulado desde la venta. | Cancelar sin borrar el comprobante emitido. |
| A30 `historial_estado_venta` | `numero_evento`, `estado_destino`, `ocurrido_en`, `referencia_acto` | `venta` → `A23.id`, `actor?` → `C31.id`, `captura?` → `A38.id` | Historial | Registrar una transición validada; rectificar o invalidar mediante acto vinculado. | Conservar la transición original. |

### Comercio electrónico

| ID y tabla | Alta y edición según el flujo | Referencias | Modalidad | Modificación y baja | Prueba específica |
|---|---|---|---|---|---|
| A31 `carritos_compra` | `creado_en`, `cerrado_en?` | `cuenta` → `A06.id` | Maestro | Editar campos permitidos y validar dependencias activas antes de la baja. | Validar dependencia existente o campo obligatorio. |
| A32 `articulos_carrito` | `cantidad` | `carrito` → `A31.id`, `variante` → `A12.id` | Relación | Editar atributos de vínculo permitidos; sustituir el vínculo cuando cambie su identidad y preservar el anterior. | Rechazar FK inválida o combinación repetida si la relación es única. |
| A33 `pedidos_online` | `folio`, `creado_en`, `destino_linea`, `destino_localidad`, `destino_cp` | `cliente` → `A01.id` | Pedido | Modificar borrador; cancelar remanente según el flujo de pedido. | Cancelar solo unidades sin despacho. |
| A34 `detalles_pedido` | `numero_linea`, `cantidad_pedida`, `precio_unitario`, `descuento_linea`, `impuesto_linea`, `cantidad_cancelada_al_cierre?` | `pedido` → `A33.id`, `variante` → `A12.id` | Pedido | Gestionar partidas desde el pedido; corregir dentro del flujo de entrega. | Rechazar cantidad inferior a lo ya despachado. |
| A35 `historial_estado_pedido` | `numero_evento`, `estado_destino`, `ocurrido_en`, `referencia_acto` | `pedido` → `A33.id`, `actor?` → `C31.id`, `captura?` → `A38.id`, `envio?` → `B33.id`, `evento_entrega?` → `B40.id` | Historial | Registrar transición del pedido dentro de su flujo y rectificar con trazabilidad. | Conservar la transición original. |
| A36 `reservas_producto` | `creada_en`, `vence_en` | `pedido` → `A33.id` | Reserva | Crear o liberar reserva dentro del flujo de pedido; usar ajuste de reservas si se aplicó. | Liberar exactamente una vez al cancelar. |
| A37 `detalles_reserva` | `cantidad_reservada` | `reserva` → `A36.id`, `partida` → `A34.id`, `posicion` → `B24.id` | Reserva | Gestionar partidas con reserva y disponibilidad. | Rechazar una cantidad superior a las unidades disponibles. |
| A38 `transacciones_pago` | `origen`, `referencia`, `tipo`, `resultado`, `ocurrido_en`, `importe?` | `pedido?` → `A33.id`, `metodo?` → `A26.id`, `restitucion?` → `A48.id` | Pago | Registrar operación simulada; corregir por reversión y controlar reintentos. | Repetir referencia sin duplicar una confirmación. |
| A39 `resenas_producto` | `calificacion`, `comentario?`, `publicada_en?` | `cliente` → `A01.id`, `producto` → `A11.id` | Operación | Crear y editar durante el borrador o estado habilitado; cancelar o corregir mediante el flujo del documento si ya produjo efectos. | Bloquear edición o baja directa después del cierre cuando corresponda. |
| A40 `listas_deseos` | `guardado_en` | `cliente` → `A01.id`, `producto` → `A11.id` | Relación | Editar atributos de vínculo permitidos; sustituir el vínculo cuando cambie su identidad y preservar el anterior. | Rechazar FK inválida o combinación repetida si la relación es única. |

### Promociones y posventa

| ID y tabla | Alta y edición según el flujo | Referencias | Modalidad | Modificación y baja | Prueba específica |
|---|---|---|---|---|---|
| A41 `promociones` | `codigo`, `nombre`, `vigente_desde`, `vigente_hasta` | — | Maestro | Editar campos permitidos y validar dependencias activas antes de la baja. | Validar dependencia existente o campo obligatorio. |
| A42 `reglas_promocion` | `numero_regla`, `tipo`, `umbral?` | `promocion` → `A41.id` | Maestro | Editar campos permitidos y validar dependencias activas antes de la baja. | Validar dependencia existente o campo obligatorio. |
| A43 `productos_promocion` | Vínculo mediante sus referencias. | `promocion` → `A41.id`, `variante` → `A12.id` | Relación | Editar atributos de vínculo permitidos; sustituir el vínculo cuando cambie su identidad y preservar el anterior. | Rechazar FK inválida o combinación repetida si la relación es única. |
| A44 `cupones` | `codigo`, `limite_usos?`, `emitido_en` | `promocion` → `A41.id` | Maestro | Editar campos permitidos y validar dependencias activas antes de la baja. | Validar dependencia existente o campo obligatorio. |
| A45 `redenciones_cupon` | `registrado_en` | `cupon` → `A44.id`, `venta` → `A23.id` | Cupón | Registrar redención y revertir desde una operación autorizada. | Evitar redenciones duplicadas. |
| A46 `devoluciones_venta` | `folio`, `solicitada_en`, `estado` | `venta` → `A23.id` | Devolución | Tramitar solicitud; modificar pendiente y anular por flujo si ya resolvió. | Impedir devolución ajena a la venta. |
| A47 `detalles_devolucion` | `cantidad_solicitada`, `cantidad_aceptada?`, `inicio_asignacion?` | `devolucion` → `A46.id`, `partida_venta` → `A24.id` | Devolución | Gestionar partidas desde la devolución. | Bloquear retorno superior a las unidades devueltas disponibles. |
| A48 `reembolsos` | `referencia`, `importe?`, `motivo_conciliacion?`, `registrada_en`, `estado` | `pago?` → `A25.id`, `captura_sin_aplicar?` → `A38.id`, `devolucion?` → `A46.id`, `evento_cancelacion?` → `A35.id` | Pago | Capturar y restituir mediante flujo simulado; revertir con referencia al original. | El reintento conserva una sola restitución. |
| A49 `programas_fidelizacion` | `codigo`, `nombre`, `activo` | — | Maestro | Editar campos permitidos y validar dependencias activas antes de la baja. | Validar dependencia existente o campo obligatorio. |
| A50 `movimientos_puntos` | `tipo`, `variacion`, `referencia`, `confirmado_en` | `cuenta` → `A06.id` | Puntos | Registrar acumulación o canje y corregir por movimiento compensatorio. | Conservar el saldo correspondiente al original y la compensación. |

## Logística

### Proveedores

| ID y tabla | Alta y edición según el flujo | Referencias | Modalidad | Modificación y baja | Prueba específica |
|---|---|---|---|---|---|
| B01 `proveedores` | `codigo`, `razon_social`, `activa` | — | Maestro | Editar campos permitidos y validar dependencias activas antes de la baja. | Validar dependencia existente o campo obligatorio. |
| B02 `contactos_proveedor` | `nombre`, `medio`, `valor` | `proveedor` → `B01.id` | Maestro | Editar campos permitidos y validar dependencias activas antes de la baja. | Validar dependencia existente o campo obligatorio. |
| B03 `direcciones_proveedor` | `alias`, `domicilio`, `localidad`, `codigo_postal` | `proveedor` → `B01.id` | Maestro | Editar campos permitidos y validar dependencias activas antes de la baja. | Validar dependencia existente o campo obligatorio. |
| B04 `contratos_proveedor` | `folio`, `inicio`, `fin?`, `estado` | `proveedor` → `B01.id` | Maestro | Editar campos permitidos y validar dependencias activas antes de la baja. | Validar dependencia existente o campo obligatorio. |
| B05 `productos_proveedor` | `sku_proveedor` | `proveedor` → `B01.id`, `variante` → `A12.id` | Relación | Editar atributos de vínculo permitidos; sustituir el vínculo cuando cambie su identidad y preservar el anterior. | Rechazar FK inválida o combinación repetida si la relación es única. |
| B06 `cotizaciones_proveedor` | `referencia`, `emitida_en`, `vence_en?`, `moneda` | `proveedor` → `B01.id` | Operación | Crear y editar durante el borrador o estado habilitado; cancelar o corregir mediante el flujo del documento si ya produjo efectos. | Bloquear edición o baja directa después del cierre cuando corresponda. |
| B07 `detalles_cotizacion_proveedor` | `numero_linea`, `cantidad`, `costo_unitario` | `cotizacion` → `B06.id`, `variante` → `A12.id` | Operación | Crear y editar durante el borrador o estado habilitado; cancelar o corregir mediante el flujo del documento si ya produjo efectos. | Bloquear edición o baja directa después del cierre cuando corresponda. |
| B08 `evaluaciones_proveedor` | `realizada_en`, `puntuacion`, `observacion?` | `proveedor` → `B01.id`, `evaluador` → `C31.id` | Historial | Registrar desde el acto de origen; corregir o invalidar mediante otro acto auditable que conserva la evidencia original. | Consultar el original y el acto de rectificación. |
| B09 `documentos_proveedor` | `referencia`, `tipo`, `emitido_el?`, `vence_el?`, `recurso` | `proveedor` → `B01.id` | Maestro | Editar campos permitidos y validar dependencias activas antes de la baja. | Validar dependencia existente o campo obligatorio. |
| B10 `condiciones_comerciales_proveedor` | `tipo`, `desde`, `hasta?`, `valor` | `contrato` → `B04.id` | Maestro | Editar campos permitidos y validar dependencias activas antes de la baja. | Validar dependencia existente o campo obligatorio. |

### Compras y recepción

| ID y tabla | Alta y edición según el flujo | Referencias | Modalidad | Modificación y baja | Prueba específica |
|---|---|---|---|---|---|
| B11 `solicitudes_compra` | `folio`, `presentada_en?`, `estado` | `solicitante` → `C31.id` | Operación | Crear y editar durante el borrador o estado habilitado; cancelar o corregir mediante el flujo del documento si ya produjo efectos. | Bloquear edición o baja directa después del cierre cuando corresponda. |
| B12 `detalles_solicitud_compra` | `numero_linea`, `cantidad_solicitada` | `solicitud` → `B11.id`, `variante` → `A12.id` | Operación | Crear y editar durante el borrador o estado habilitado; cancelar o corregir mediante el flujo del documento si ya produjo efectos. | Bloquear edición o baja directa después del cierre cuando corresponda. |
| B13 `ordenes_compra` | `folio`, `numero_revision`, `presentada_en?`, `estado` | `proveedor` → `B01.id`, `preparador` → `C31.id` | Orden | Editar borrador; sustituir revisión emitida y cerrar su remanente. | Conservar recepciones ligadas a la versión original. |
| B14 `detalles_orden_compra` | `numero_linea`, `cantidad_autorizada`, `costo_neto` | `revision` → `B13.id`, `solicitud?` → `B12.id`, `variante_directa?` → `A12.id` | Orden | Gestionar partidas desde su revisión; sustituir emitidas con la cabecera. | Conservar cantidades autorizadas de la revisión anterior. |
| B15 `aprobaciones_compra` | `nivel`, `decision`, `decidida_en` | `revision` → `B13.id`, `aprobador` → `C31.id` | Aprobación | Registrar decisión o revocación con trazabilidad. | Una revocación conserva la decisión original. |
| B16 `recepciones_compra` | `referencia`, `recibida_en`, `confirmada_en?`, `estado` | `revision` → `B13.id` | Recepción | Editar borrador; corregir confirmadas mediante flujo transaccional vinculado. | Rechazar doble confirmación del mismo ingreso. |
| B17 `detalles_recepcion` | `aceptada?`, `rechazada?` | `recepcion` → `B16.id`, `partida_orden` → `B14.id` | Recepción | Gestionar partidas dentro de la recepción y corregir por su flujo. | Lo rechazado no incrementa existencias. |
| B18 `partidas_factura_proveedor` | `numero_linea`, `cantidad`, `precio_unitario_neto`, `impuesto_informado` | `documento` → `B19.id`, `linea_original?` → `B18.id`, `detalle_devuelto?` → `B46.id` | Factura | Gestionar partidas desde la factura y conservar su referencia en las correcciones. | Rechazar conciliación superior a la cantidad facturada. |
| B19 `facturas_proveedor` | `referencia`, `tipo`, `moneda?`, `emitido_el`, `vence_el?`, `estado` | `proveedor?` → `B01.id`, `factura_original?` → `B19.id` | Factura | Registrar y conciliar; rectificar o anular mediante documento vinculado. | Conservar la factura original y su conciliación. |
| B20 `conciliaciones_factura_compra` | `referencia`, `tipo`, `confirmado_en`, `cantidad?`, `motivo?` | `autor` → `C31.id`, `partida_factura?` → `B18.id`, `detalle_recepcion?` → `B17.id`, `aplicacion_original?` → `B20.id`, `linea_correctiva?` → `B18.id` | Conciliación | Conciliar o acreditar mediante el flujo de compras. | Conservar el vínculo a la partida de factura y recepción. |

### Almacenes e inventarios

| ID y tabla | Alta y edición según el flujo | Referencias | Modalidad | Modificación y baja | Prueba específica |
|---|---|---|---|---|---|
| B21 `almacenes` | `codigo`, `nombre` | `establecimiento` → `C01.id` | Maestro | Editar campos permitidos y validar dependencias activas antes de la baja. | Validar dependencia existente o campo obligatorio. |
| B22 `zonas_almacen` | `codigo`, `nombre` | `almacen` → `B21.id` | Maestro | Editar campos permitidos y validar dependencias activas antes de la baja. | Validar dependencia existente o campo obligatorio. |
| B23 `ubicaciones_almacen` | `codigo`, `activa` | `zona` → `B22.id` | Maestro | Editar campos permitidos y validar dependencias activas antes de la baja. | Validar dependencia existente o campo obligatorio. |
| B24 `existencias_inventario` | Vínculo mediante sus referencias. | `ubicacion` → `B23.id`, `variante?` → `A12.id`, `lote?` → `B25.id` | Existencias | Abrir posición; actualizar saldo mediante entradas, salidas o ajustes; dar de baja solo una posición sin saldo ni compromisos. | Rechazar baja con saldo distinto de cero. |
| B25 `lotes_inventario` | `codigo_lote`, `fabricado_el?`, `vence_el?` | `variante` → `A12.id` | Maestro | Editar campos permitidos y validar dependencias activas antes de la baja. | Validar dependencia existente o campo obligatorio. |
| B26 `movimientos_inventario` | `contabilizado_en`, `etapa_transferencia?`, `referencia_confirmacion?` | `envio?` → `B33.id`, `recepcion?` → `B16.id`, `venta_pos?` → `A23.id`, `transferencia?` → `B31.id`, `devolucion_cliente?` → `A46.id`, `devolucion_proveedor?` → `B45.id`, `ajuste?` → `B30.id`, `merma_recuperada?` → `B44.id`, `movimiento_original?` → `B26.id` | Inventario | Registrar acto de inventario; corregir un acto aplicado por reversión. | Revertir sin borrar el movimiento original. |
| B27 `detalles_movimiento_inventario` | `cantidad?` | `movimiento?` → `B26.id`, `posicion?` → `B24.id`, `asignacion?` → `B50.id`, `detalle_reserva?` → `A37.id`, `detalle_recepcion?` → `B17.id`, `partida_venta?` → `A24.id`, `partida_transferencia?` → `B32.id`, `tramo_salida?` → `B27.id`, `detalle_devolucion_cliente?` → `A47.id`, `detalle_devolucion_proveedor?` → `B46.id`, `tramo_original?` → `B27.id` | Inventario | Gestionar tramos desde el movimiento; validar procedencia y corregir por reversión. | Rechazar una procedencia incompatible con el tipo. |
| B28 `conteos_fisicos` | `referencia`, `iniciada_en`, `cerrada_en?` | `almacen` → `B21.id` | Conteo | Abrir, conciliar y cerrar conteo; reabrir o rectificar mediante flujo autorizado. | Un conteo cerrado conserva su conciliación. |
| B29 `detalles_conteo_fisico` | `cantidad_contada`, `medida_en` | `conteo` → `B28.id`, `posicion` → `B24.id` | Conteo | Registrar partidas del conteo; corregir bajo su estado. | Evitar que una partida cerrada reescriba la existencia. |
| B30 `ajustes_inventario` | `confirmada_en` | `aprobacion?` → `C44.id`, `merma?` → `B44.id` | Ajuste | Registrar y autorizar ajuste; corregir aplicado por reversión. | Bloquear ajuste aplicado sin la autorización requerida. |

### Distribución y transporte

| ID y tabla | Alta y edición según el flujo | Referencias | Modalidad | Modificación y baja | Prueba específica |
|---|---|---|---|---|---|
| B31 `transferencias_inventario` | `solicitada_en` | `almacen_origen` → `B21.id`, `almacen_destino` → `B21.id` | Transferencia | Preparar, despachar y recibir; cancelar remanente o registrar resolución. | Conservar tramos de salida y recepciones parciales. |
| B32 `detalles_transferencia` | `numero_linea`, `cantidad_solicitada` | `transferencia` → `B31.id`, `variante` → `A12.id` | Transferencia | Gestionar partidas como parte de la transferencia. | Rechazar una recepción superior al remanente. |
| B33 `envios` | `referencia`, `estado`, `despachado_en?` | `pedido?` → `A33.id`, `asignacion_transporte?` → `B39.id` | Despacho | Preparar despacho; cancelar preparación o corregir mediante evento. | Conservar eventos de un despacho iniciado. |
| B34 `paquetes_envio` | `numero_paquete` | `envio` → `B33.id` | Despacho | Preparar paquetes y corregir o invalidar mediante flujo de despacho. | Rechazar baja de paquete despachado por formulario directo. |
| B35 `rutas_distribucion` | `codigo`, `numero_edicion`, `nombre`, `activa` | — | Maestro | Editar campos permitidos y validar dependencias activas antes de la baja. | Validar dependencia existente o campo obligatorio. |
| B36 `paradas_ruta` | `ordinal`, `destino?` | `ruta` → `B35.id`, `establecimiento?` → `C01.id` | Maestro | Editar campos permitidos y validar dependencias activas antes de la baja. | Validar dependencia existente o campo obligatorio. |
| B37 `vehiculos` | `codigo`, `referencia_unidad`, `activa` | — | Maestro | Editar campos permitidos y validar dependencias activas antes de la baja. | Validar dependencia existente o campo obligatorio. |
| B38 `conductores` | `identificador_habilitacion`, `vence_el?` | `empleado` → `C11.id` | Maestro | Editar campos permitidos y validar dependencias activas antes de la baja. | Validar dependencia existente o campo obligatorio. |
| B39 `asignaciones_transporte` | `desde`, `hasta?` | `ruta` → `B35.id`, `vehiculo` → `B37.id`, `conductor` → `B38.id` | Relación | Editar atributos de vínculo permitidos; sustituir el vínculo cuando cambie su identidad y preservar el anterior. | Rechazar FK inválida o combinación repetida si la relación es única. |
| B40 `seguimientos_envio` | `tipo`, `ocurrido_en`, `origen`, `referencia_evento` | `envio?` → `B33.id`, `paquete?` → `B34.id`, `aprobacion_correccion?` → `C44.id` | Historial | Registrar o rectificar evento del paquete con vínculo al original. | Conservar el evento original de entrega. |

### Calidad y reposición

| ID y tabla | Alta y edición según el flujo | Referencias | Modalidad | Modificación y baja | Prueba específica |
|---|---|---|---|---|---|
| B41 `inspecciones_calidad` | `iniciada_en`, `cerrada_en?`, `referencia` | `inspector` → `C31.id`, `recepcion?` → `B16.id`, `devolucion?` → `A46.id`, `posicion?` → `B24.id` | Operación | Crear y editar durante el borrador o estado habilitado; cancelar o corregir mediante el flujo del documento si ya produjo efectos. | Bloquear edición o baja directa después del cierre cuando corresponda. |
| B42 `detalles_inspeccion` | `numero_linea`, `cantidad_revisada`, `resultado` | `inspeccion` → `B41.id`, `detalle_recepcion?` → `B17.id`, `detalle_devolucion?` → `A47.id` | Operación | Crear y editar durante el borrador o estado habilitado; cancelar o corregir mediante el flujo del documento si ya produjo efectos. | Bloquear edición o baja directa después del cierre cuando corresponda. |
| B43 `incidencias_inventario` | `tipo`, `estado`, `reportada_en`, `descripcion` | `autor` → `C31.id`, `recepcion?` → `B16.id`, `detalle_recepcion?` → `B17.id`, `posicion?` → `B24.id`, `conteo?` → `B29.id`, `inspeccion?` → `B42.id`, `tramo?` → `B27.id` | Operación | Crear y editar durante el borrador o estado habilitado; cancelar o corregir mediante el flujo del documento si ya produjo efectos. | Bloquear edición o baja directa después del cierre cuando corresponda. |
| B44 `mermas_inventario` | `confirmada_en` | `aprobacion` → `C44.id` | Merma | Registrar pérdida con autorización y corregir mediante ajuste o reversión. | Rechazar merma aplicada sin resolución válida. |
| B45 `devoluciones_proveedor` | `folio`, `confirmada_en?`, `estado` | `proveedor` → `B01.id` | Devolución | Registrar devolución al proveedor y corregir el acto confirmado mediante flujo vinculado. | Conservar el documento conciliado. |
| B46 `detalles_devolucion_proveedor` | `numero_linea`, `cantidad_devuelta` | `devolucion` → `B45.id`, `recepcion` → `B17.id` | Devolución | Gestionar partida dentro de la devolución al proveedor. | Validar la pertenencia de la partida de factura. |
| B47 `ordenes_reposicion` | `folio`, `solicitada_en`, `estado` | `almacen_destino` → `B21.id` | Operación | Crear y editar durante el borrador o estado habilitado; cancelar o corregir mediante el flujo del documento si ya produjo efectos. | Bloquear edición o baja directa después del cierre cuando corresponda. |
| B48 `detalles_reposicion` | `numero_linea`, `cantidad` | `reposicion` → `B47.id`, `variante` → `A12.id` | Operación | Crear y editar durante el borrador o estado habilitado; cancelar o corregir mediante el flujo del documento si ya produjo efectos. | Bloquear edición o baja directa después del cierre cuando corresponda. |
| B49 `mantenimientos_almacen` | `referencia`, `programado_en`, `terminado_en?`, `descripcion` | `almacen` → `B21.id` | Operación | Crear y editar durante el borrador o estado habilitado; cancelar o corregir mediante el flujo del documento si ya produjo efectos. | Bloquear edición o baja directa después del cierre cuando corresponda. |
| B50 `partidas_paquete` | `cantidad_empacada` | `paquete` → `B34.id`, `partida` → `A34.id` | Despacho | Gestionar cantidad desde el paquete; corregir según su estado. | Rechazar partida de otro pedido y exceso de despacho. |

## Administración

### Organización empresarial

| ID y tabla | Alta y edición según el flujo | Referencias | Modalidad | Modificación y baja | Prueba específica |
|---|---|---|---|---|---|
| C01 `sucursales` | `codigo`, `nombre`, `tipo` | — | Maestro | Editar campos permitidos y validar dependencias activas antes de la baja. | Validar dependencia existente o campo obligatorio. |
| C02 `departamentos_organizacionales` | `codigo`, `nombre` | — | Catálogo | Editar campos de negocio; validar unicidad y bloquear baja si hay usos activos que requieran el catálogo. | Rechazar clave de negocio duplicada si aplica. |
| C03 `areas_sucursal` | `codigo`, `nombre` | `establecimiento` → `C01.id`, `departamento` → `C02.id` | Relación | Editar atributos de vínculo permitidos; sustituir el vínculo cuando cambie su identidad y preservar el anterior. | Rechazar FK inválida o combinación repetida si la relación es única. |
| C04 `puestos_trabajo` | `codigo`, `nombre`, `descripcion?` | — | Catálogo | Editar campos de negocio; validar unicidad y bloquear baja si hay usos activos que requieran el catálogo. | Rechazar clave de negocio duplicada si aplica. |
| C05 `asignaciones_puesto` | `desde`, `hasta?` | `empleado` → `C11.id`, `puesto` → `C04.id`, `area` → `C03.id` | Historial | Registrar desde el acto de origen; corregir o invalidar mediante otro acto auditable que conserva la evidencia original. | Consultar el original y el acto de rectificación. |
| C06 `horarios_sucursal` | `dia_semana`, `ordinal`, `abre`, `cierra` | `establecimiento` → `C01.id` | Maestro | Editar campos permitidos y validar dependencias activas antes de la baja. | Validar dependencia existente o campo obligatorio. |
| C07 `calendarios_operativos` | `fecha`, `tipo`, `motivo?` | `establecimiento` → `C01.id` | Maestro | Editar campos permitidos y validar dependencias activas antes de la baja. | Validar dependencia existente o campo obligatorio. |
| C08 `centros_costo` | `codigo`, `nombre`, `activo` | — | Maestro | Editar campos permitidos y validar dependencias activas antes de la baja. | Validar dependencia existente o campo obligatorio. |
| C09 `asignaciones_centro_costo` | `desde`, `hasta?` | `centro` → `C08.id`, `area` → `C03.id` | Relación | Editar atributos de vínculo permitidos; sustituir el vínculo cuando cambie su identidad y preservar el anterior. | Rechazar FK inválida o combinación repetida si la relación es única. |
| C10 `activos_sucursal` | `codigo`, `nombre`, `alta_el`, `baja_el?` | `establecimiento` → `C01.id` | Maestro | Editar campos permitidos y validar dependencias activas antes de la baja. | Validar dependencia existente o campo obligatorio. |

### Recursos humanos

| ID y tabla | Alta y edición según el flujo | Referencias | Modalidad | Modificación y baja | Prueba específica |
|---|---|---|---|---|---|
| C11 `empleados` | `numero_empleado`, `nombre`, `alta_el`, `baja_el?` | — | Maestro | Editar campos permitidos y validar dependencias activas antes de la baja. | Validar dependencia existente o campo obligatorio. |
| C12 `contratos_laborales` | `folio`, `tipo`, `inicio`, `fin?` | `empleado` → `C11.id` | Maestro | Editar campos permitidos y validar dependencias activas antes de la baja. | Validar dependencia existente o campo obligatorio. |
| C13 `turnos_empleado` | `inicio`, `fin` | `empleado` → `C11.id`, `area` → `C03.id` | Operación | Crear y editar durante el borrador o estado habilitado; cancelar o corregir mediante el flujo del documento si ya produjo efectos. | Bloquear edición o baja directa después del cierre cuando corresponda. |
| C14 `asistencias` | `tipo`, `ocurrido_en`, `referencia` | `turno` → `C13.id` | Asistencia | Registrar marcación; rectificar con evidencia de la anterior. | Una rectificación conserva fecha y actor originales. |
| C15 `ausencias` | `desde`, `hasta_exclusiva`, `tipo` | `empleado` → `C11.id` | Operación | Crear y editar durante el borrador o estado habilitado; cancelar o corregir mediante el flujo del documento si ya produjo efectos. | Bloquear edición o baja directa después del cierre cuando corresponda. |
| C16 `solicitudes_vacaciones` | `folio`, `desde`, `hasta_exclusiva`, `estado` | `empleado` → `C11.id` | Operación | Crear y editar durante el borrador o estado habilitado; cancelar o corregir mediante el flujo del documento si ya produjo efectos. | Bloquear edición o baja directa después del cierre cuando corresponda. |
| C17 `periodos_nomina` | `codigo`, `inicio`, `fin_exclusivo`, `estado` | — | Maestro | Editar campos permitidos y validar dependencias activas antes de la baja. | Validar dependencia existente o campo obligatorio. |
| C18 `recibos_nomina` | `folio`, `emitido_en?` | `empleado` → `C11.id`, `periodo` → `C17.id` | Nómina | Preparar recibo; corregir emitido mediante flujo de nómina. | Conservar recibo original después de sustituirlo. |
| C19 `conceptos_nomina` | `codigo`, `descripcion`, `tipo` | — | Catálogo | Editar campos de negocio; validar unicidad y bloquear baja si hay usos activos que requieran el catálogo. | Rechazar clave de negocio duplicada si aplica. |
| C20 `detalles_recibo_nomina` | `numero_linea`, `importe` | `recibo` → `C18.id`, `concepto` → `C19.id` | Nómina | Gestionar conceptos dentro del recibo y respetar su estado. | Bloquear modificación directa después de emitir. |

### Finanzas y contabilidad

| ID y tabla | Alta y edición según el flujo | Referencias | Modalidad | Modificación y baja | Prueba específica |
|---|---|---|---|---|---|
| C21 `cuentas_contables` | `codigo`, `nombre`, `activa` | `padre?` → `C21.id` | Maestro | Editar campos permitidos y validar dependencias activas antes de la baja. | Validar dependencia existente o campo obligatorio. |
| C22 `polizas_contables` | `folio`, `fecha_contable`, `tipo`, `concepto`, `estado` | `venta?` → `A23.id`, `factura?` → `B19.id`, `poliza_original?` → `C22.id` | Póliza | Editar borrador; contabilizar o revertir con documento vinculado. | Comprobar igualdad de cargos y abonos al contabilizar. |
| C23 `movimientos_poliza` | `numero_linea`, `lado`, `importe` | `poliza` → `C22.id`, `cuenta` → `C21.id` | Póliza | Gestionar movimientos desde su póliza; corregir contabilizado por reversión. | Rechazar editar un cargo contabilizado. |
| C24 `periodos_contables` | `fecha_inicio`, `fecha_fin_exclusiva`, `estado` | — | Período | Abrir o cerrar período y tramitar corrección autorizada. | Impedir contabilizar en período cerrado. |
| C25 `cuentas_bancarias_empresa` | `institucion`, `referencia_cuenta`, `moneda`, `activa` | — | Maestro | Editar campos permitidos y validar dependencias activas antes de la baja. | Validar dependencia existente o campo obligatorio. |
| C26 `movimientos_bancarios` | `referencia_acto`, `tipo`, `importe?`, `estado` | `cuenta?` → `C25.id`, `por_pagar?` → `C27.id`, `por_cobrar?` → `C28.id`, `movimiento_original?` → `C26.id` | Movimiento bancario | Registrar y revertir mediante operación simulada vinculada. | La reversión mantiene el original. |
| C27 `cuentas_por_pagar` | `reconocida_en` | `factura?` → `B19.id` | Cuentas por pagar | Registrar obligación; actualizar por aplicación o reversión. | Rechazar una aplicación superior al saldo disponible. |
| C28 `cuentas_por_cobrar` | `reconocido_en`, `importe_original` | `nota_credito?` → `B19.id` | Cuentas por cobrar | Registrar derecho de cobro; actualizar con actos vinculados. | La recuperación conserva el documento de origen. |
| C29 `presupuestos` | `codigo`, `moneda`, `estado` | `periodo` → `C24.id` | Maestro | Editar campos permitidos y validar dependencias activas antes de la baja. | Validar dependencia existente o campo obligatorio. |
| C30 `partidas_presupuesto` | `numero_linea`, `importe` | `presupuesto` → `C29.id`, `centro` → `C08.id`, `cuenta` → `C21.id` | Operación | Crear y editar durante el borrador o estado habilitado; cancelar o corregir mediante el flujo del documento si ya produjo efectos. | Bloquear edición o baja directa después del cierre cuando corresponda. |

### Seguridad y acceso

| ID y tabla | Alta y edición según el flujo | Referencias | Modalidad | Modificación y baja | Prueba específica |
|---|---|---|---|---|---|
| C31 `usuarios` | `identificador`, `verificador` por servicio, oculto, `activa` | `cliente?` → `A01.id`, `empleado?` → `C11.id` | Cuenta | Crear y cambiar credencial por el servicio de cuentas; desactivar y revocar sesiones. | Nunca mostrar ni aceptar la edición directa del verificador. |
| C32 `roles` | `codigo`, `descripcion` | — | Roles | Administrar roles y conservar una vía de administración activa. | Impedir deshabilitar el último acceso administrativo. |
| C33 `permisos` | `codigo`, `descripcion` | — | Permisos | Administrar permisos válidos del catálogo de acciones de la aplicación. | Rechazar permisos arbitrarios para rutas fuera del catálogo. |
| C34 `usuarios_roles` | `desde`, `hasta?` | `usuario` → `C31.id`, `rol` → `C32.id` | Asignaciones | Otorgar, cerrar vigencia o dar de baja; conservar el historial de la asignación. | La revocación deniega la siguiente petición protegida. |
| C35 `roles_permisos` | Vínculo mediante sus referencias. | `rol` → `C32.id`, `permiso` → `C33.id` | Permisos de rol | Asignar o retirar acciones y proteger el último acceso administrativo. | El retiro se aplica en la siguiente petición protegida. |
| C36 `sesiones_usuario` | `referencia_protegida` por servicio, oculto, `iniciada_en`, `vence_en`, `revocada_en?` | `usuario` → `C31.id` | Sesiones | Crear al autenticar, consultar metadatos y finalizar o revocar. | Una sesión revocada deja de autorizar peticiones. |
| C37 `intentos_acceso` | `referencia`, `ocurrido_en`, `resultado` | `usuario?` → `C31.id` | Historial | Registrar intentos desde autenticación; rectificar o invalidar mediante evidencia vinculada. | No exponer credenciales ni reescribir el intento. |
| C38 `factores_autenticacion` | `tipo`, `referencia`, `material_protegido?` por servicio, oculto, `registrado_en`, `revocado_en?` | `usuario` → `C31.id` | Factores | Enrolar, sustituir o revocar por el servicio de autenticación. | El material secreto queda fuera del panel. |
| C39 `tokens_recuperacion` | `referencia_protegida` por servicio, oculto, `emitida_en`, `vence_en`, `usada_en?` | `usuario` → `C31.id` | Recuperación | Emitir por el servicio; consumir o revocar desde su flujo. | Rechazar el segundo uso y ocultar la referencia protegida. |
| C40 `bitacoras_acceso` | `recurso`, `operacion`, `ocurrido_en`, `resultado` | `usuario?` → `C31.id` | Historial | Registrar accesos desde el controlador; rectificar o invalidar por acto vinculado. | Preservar la evidencia original. |

### Auditoría y control administrativo

| ID y tabla | Alta y edición según el flujo | Referencias | Modalidad | Modificación y baja | Prueba específica |
|---|---|---|---|---|---|
| C41 `eventos_auditoria` | `referencia_acto`, `tipo`, `ocurrido_en` | `actor?` → `C31.id`, `incidente?` → `C47.id`, `evidencia?` → `C41.id`, `revision_compra?` → `B13.id`, `movimiento_inventario?` → `B26.id`, `poliza?` → `C22.id` | Historial | Registrar actos y rectificar o invalidar con evento vinculado. | La rectificación referencia al acto original. |
| C42 `cambios_datos_auditados` | `numero_cambio`, `campo`, `valor_anterior?` generado y filtrado, `valor_nuevo?` generado y filtrado | `evento` → `C41.id` | Historial | Generar detalle desde su evento y corregir por un nuevo acto auditable. | Ocultar valores sensibles por lista explícita. |
| C43 `solicitudes_autorizacion` | `tipo`, `presentada_en`, `cantidad?`, `variacion?`, `motivo?` | `solicitante` → `C31.id`, `posicion?` → `B24.id`, `detalle_conteo?` → `B29.id`, `tramo_salida?` → `B27.id`, `exito_entrega?` → `B40.id` | Operación | Crear y editar durante el borrador o estado habilitado; cancelar o corregir mediante el flujo del documento si ya produjo efectos. | Bloquear edición o baja directa después del cierre cuando corresponda. |
| C44 `aprobaciones_administrativas` | `decision`, `decidida_en`, `observacion?` | `solicitud` → `C43.id`, `aprobador` → `C31.id` | Aprobación | Registrar decisión, rectificar o revocar por flujo vinculado. | Conservar actor, instante y decisión original. |
| C45 `documentos_corporativos` | `codigo`, `titulo`, `clase` | — | Maestro | Editar campos permitidos y validar dependencias activas antes de la baja. | Validar dependencia existente o campo obligatorio. |
| C46 `versiones_documento` | `numero_version`, `publicada_en?`, `vigente_desde?`, `moneda_umbral?`, `umbral?`, `formula?` | `documento` → `C45.id`, `publicador?` → `C31.id` | Versión | Crear borrador; publicar o sustituir por otra edición y retirar con historial. | Conservar la versión publicada al sustituirla. |
| C47 `incidentes_seguridad` | `referencia`, `abierto_en`, `estado` | `reportante?` → `C31.id` | Operación | Crear y editar durante el borrador o estado habilitado; cancelar o corregir mediante el flujo del documento si ya produjo efectos. | Bloquear edición o baja directa después del cierre cuando corresponda. |
| C48 `acciones_correctivas` | `numero_accion`, `descripcion`, `registrada_en`, `completada_en?` | `incidente` → `C47.id`, `responsable` → `C31.id` | Operación | Crear y editar durante el borrador o estado habilitado; cancelar o corregir mediante el flujo del documento si ya produjo efectos. | Bloquear edición o baja directa después del cierre cuando corresponda. |
| C49 `notificaciones_sistema` | `referencia`, `tipo`, `mensaje`, `creada_en` | — | Operación | Crear y editar durante el borrador o estado habilitado; cancelar o corregir mediante el flujo del documento si ya produjo efectos. | Bloquear edición o baja directa después del cierre cuando corresponda. |
| C50 `destinatarios_notificacion` | `leida_en?` | `notificacion` → `C49.id`, `usuario` → `C31.id` | Relación | Editar atributos de vínculo permitidos; sustituir el vínculo cuando cambie su identidad y preservar el anterior. | Rechazar FK inválida o combinación repetida si la relación es única. |

