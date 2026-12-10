# Modelo entidad relación y transformación al esquema relacional

[Índice de Fundamentos](README.md) · [Diccionario de Comercio](DICCIONARIO-A.md) · [Diccionario de Logística](DICCIONARIO-B.md) · [Diccionario de Administración](DICCIONARIO-C.md)

Las quince vistas siguientes representan el mismo esquema. Cada vista tiene diez tablas propias y añade las entidades externas a las que apuntan. El catálogo de relaciones incluye las 250 FK de negocio y las dos cardinalidades de cada una. Las 450 FK de auditoría se describen como relaciones transversales. La entidad al extremo izquierdo en cada enlace del diagrama es el padre.

En el esquema estructural, una fila hija requiere un padre si todos sus campos de FK son obligatorios. Una FK opcional admite de cero a un padre. Un padre puede aparecer en cero o más hijas, con máximo uno si la referencia completa satisface una unicidad aplicable. En el sentido padre a hija, los mínimos operativos pueden ser mayores cuando se confirma un documento. Las líneas continuas identifican a la hija mediante la FK como parte de su PK.

## Vista global por módulo

Las flechas van de hija a padre. Los conteos resumen las relaciones cruzadas y los enlaces dentro de cada bloque se enumeran en sus vistas.

```mermaid
flowchart LR
    A["Comercio<br/>50 tablas<br/>68 FK internas"]
    B["Logística<br/>50 tablas<br/>77 FK internas"]
    C["Administración<br/>50 tablas<br/>57 FK internas"]
    A -->|3 FK| B
    A -->|4 FK| C
    B -->|17 FK| A
    B -->|13 FK| C
    C -->|2 FK| A
    C -->|9 FK| B
```

## Clientes y cuentas

```mermaid
erDiagram
    A01["A01 clientes"]
    A02["A02 direcciones_cliente"]
    A03["A03 contactos_cliente"]
    A04["A04 segmentos_cliente"]
    A05["A05 clientes_segmentos"]
    A06["A06 cuentas_cliente"]
    A07["A07 consentimientos_cliente"]
    A08["A08 solicitudes_datos_personales"]
    A09["A09 metodos_pago_cliente"]
    A10["A10 preferencias_cliente"]
    A26["A26 metodos_pago (referencia externa)"]
    A49["A49 programas_fidelizacion (referencia externa)"]
    A01 ||..o{ A02 : "cliente"
    A01 ||..o{ A03 : "cliente"
    A01 ||..o{ A05 : "cliente"
    A04 ||..o{ A05 : "segmento"
    A01 ||..o| A06 : "cliente"
    A49 o|..o{ A06 : "programa"
    A01 ||..o{ A07 : "cliente"
    A01 ||..o{ A08 : "cliente"
    A01 ||..o{ A09 : "cliente"
    A26 ||..o{ A09 : "metodo"
    A01 ||..o{ A10 : "cliente"
```

## Productos y precios

```mermaid
erDiagram
    A11["A11 productos"]
    A12["A12 variantes_producto"]
    A13["A13 marcas"]
    A14["A14 categorias_producto"]
    A15["A15 atributos_producto"]
    A16["A16 valores_atributo"]
    A17["A17 variantes_atributos"]
    A18["A18 imagenes_producto"]
    A19["A19 listas_precio"]
    A20["A20 precios_producto"]
    A13 ||..o{ A11 : "marca"
    A14 ||..o{ A11 : "categoria"
    A11 ||..o{ A12 : "producto"
    A14 o|..o{ A14 : "padre"
    A15 ||..o{ A16 : "atributo"
    A12 ||..o{ A17 : "variante"
    A16 ||..o{ A17 : "valor"
    A11 ||..o{ A18 : "producto"
    A19 ||..o{ A20 : "lista"
    A12 ||..o{ A20 : "variante"
```

## Ventas físicas

```mermaid
erDiagram
    A01["A01 clientes (referencia externa)"]
    A12["A12 variantes_producto (referencia externa)"]
    A21["A21 terminales_venta"]
    A22["A22 sesiones_caja"]
    A23["A23 ventas"]
    A24["A24 detalles_venta"]
    A25["A25 pagos_venta"]
    A26["A26 metodos_pago"]
    A27["A27 movimientos_caja"]
    A28["A28 cortes_caja"]
    A29["A29 comprobantes_venta"]
    A30["A30 historial_estado_venta"]
    A33["A33 pedidos_online (referencia externa)"]
    A34["A34 detalles_pedido (referencia externa)"]
    A38["A38 transacciones_pago (referencia externa)"]
    C01["C01 sucursales (referencia externa)"]
    C31["C31 usuarios (referencia externa)"]
    C01 ||..o{ A21 : "establecimiento"
    A21 ||..o{ A22 : "terminal"
    C31 ||..o{ A22 : "operador"
    A01 o|..o{ A23 : "cliente_pos"
    A22 o|..o{ A23 : "sesion_caja"
    A33 o|..o| A23 : "pedido"
    A23 ||..o{ A24 : "venta"
    A12 o|..o{ A24 : "variante_pos"
    A34 o|..o| A24 : "partida_pedido"
    A23 o|..o{ A25 : "venta_pos"
    A26 o|..o{ A25 : "metodo_pos"
    A38 o|..o| A25 : "captura"
    A22 ||..o{ A27 : "sesion"
    A22 ||..o{ A28 : "sesion"
    A23 ||..o{ A29 : "venta"
    A23 ||..o{ A30 : "venta"
    C31 o|..o{ A30 : "actor"
    A38 o|..o{ A30 : "captura"
```

## Comercio electrónico

```mermaid
erDiagram
    A01["A01 clientes (referencia externa)"]
    A06["A06 cuentas_cliente (referencia externa)"]
    A11["A11 productos (referencia externa)"]
    A12["A12 variantes_producto (referencia externa)"]
    A26["A26 metodos_pago (referencia externa)"]
    A31["A31 carritos_compra"]
    A32["A32 articulos_carrito"]
    A33["A33 pedidos_online"]
    A34["A34 detalles_pedido"]
    A35["A35 historial_estado_pedido"]
    A36["A36 reservas_producto"]
    A37["A37 detalles_reserva"]
    A38["A38 transacciones_pago"]
    A39["A39 resenas_producto"]
    A40["A40 listas_deseos"]
    A48["A48 reembolsos (referencia externa)"]
    B24["B24 existencias_inventario (referencia externa)"]
    B33["B33 envios (referencia externa)"]
    B40["B40 seguimientos_envio (referencia externa)"]
    C31["C31 usuarios (referencia externa)"]
    A06 ||..o{ A31 : "cuenta"
    A31 ||..o{ A32 : "carrito"
    A12 ||..o{ A32 : "variante"
    A01 ||..o{ A33 : "cliente"
    A33 ||..o{ A34 : "pedido"
    A12 ||..o{ A34 : "variante"
    A33 ||..o{ A35 : "pedido"
    C31 o|..o{ A35 : "actor"
    A38 o|..o{ A35 : "captura"
    B33 o|..o{ A35 : "envio"
    B40 o|..o{ A35 : "evento_entrega"
    A33 ||..o{ A36 : "pedido"
    A36 ||..o{ A37 : "reserva"
    A34 ||..o{ A37 : "partida"
    B24 ||..o{ A37 : "posicion"
    A33 o|..o{ A38 : "pedido"
    A26 o|..o{ A38 : "metodo"
    A48 o|..o{ A38 : "restitucion"
    A01 ||..o{ A39 : "cliente"
    A11 ||..o{ A39 : "producto"
    A01 ||..o{ A40 : "cliente"
    A11 ||..o{ A40 : "producto"
```

## Promociones y posventa

```mermaid
erDiagram
    A06["A06 cuentas_cliente (referencia externa)"]
    A12["A12 variantes_producto (referencia externa)"]
    A23["A23 ventas (referencia externa)"]
    A24["A24 detalles_venta (referencia externa)"]
    A25["A25 pagos_venta (referencia externa)"]
    A35["A35 historial_estado_pedido (referencia externa)"]
    A38["A38 transacciones_pago (referencia externa)"]
    A41["A41 promociones"]
    A42["A42 reglas_promocion"]
    A43["A43 productos_promocion"]
    A44["A44 cupones"]
    A45["A45 redenciones_cupon"]
    A46["A46 devoluciones_venta"]
    A47["A47 detalles_devolucion"]
    A48["A48 reembolsos"]
    A49["A49 programas_fidelizacion"]
    A50["A50 movimientos_puntos"]
    A41 ||..o{ A42 : "promocion"
    A41 ||..o{ A43 : "promocion"
    A12 ||..o{ A43 : "variante"
    A41 ||..o{ A44 : "promocion"
    A44 ||..o{ A45 : "cupon"
    A23 ||..o{ A45 : "venta"
    A23 ||..o{ A46 : "venta"
    A46 ||..o{ A47 : "devolucion"
    A24 ||..o{ A47 : "partida_venta"
    A25 o|..o{ A48 : "pago"
    A38 o|..o| A48 : "captura_sin_aplicar"
    A46 o|..o{ A48 : "devolucion"
    A35 o|..o{ A48 : "evento_cancelacion"
    A06 ||..o{ A50 : "cuenta"
```

## Proveedores

```mermaid
erDiagram
    A12["A12 variantes_producto (referencia externa)"]
    B01["B01 proveedores"]
    B02["B02 contactos_proveedor"]
    B03["B03 direcciones_proveedor"]
    B04["B04 contratos_proveedor"]
    B05["B05 productos_proveedor"]
    B06["B06 cotizaciones_proveedor"]
    B07["B07 detalles_cotizacion_proveedor"]
    B08["B08 evaluaciones_proveedor"]
    B09["B09 documentos_proveedor"]
    B10["B10 condiciones_comerciales_proveedor"]
    C31["C31 usuarios (referencia externa)"]
    B01 ||..o{ B02 : "proveedor"
    B01 ||..o{ B03 : "proveedor"
    B01 ||..o{ B04 : "proveedor"
    B01 ||..o{ B05 : "proveedor"
    A12 ||..o{ B05 : "variante"
    B01 ||..o{ B06 : "proveedor"
    B06 ||..o{ B07 : "cotizacion"
    A12 ||..o{ B07 : "variante"
    B01 ||..o{ B08 : "proveedor"
    C31 ||..o{ B08 : "evaluador"
    B01 ||..o{ B09 : "proveedor"
    B04 ||..o{ B10 : "contrato"
```

## Compras y recepción

```mermaid
erDiagram
    A12["A12 variantes_producto (referencia externa)"]
    B01["B01 proveedores (referencia externa)"]
    B11["B11 solicitudes_compra"]
    B12["B12 detalles_solicitud_compra"]
    B13["B13 ordenes_compra"]
    B14["B14 detalles_orden_compra"]
    B15["B15 aprobaciones_compra"]
    B16["B16 recepciones_compra"]
    B17["B17 detalles_recepcion"]
    B18["B18 partidas_factura_proveedor"]
    B19["B19 facturas_proveedor"]
    B20["B20 conciliaciones_factura_compra"]
    B46["B46 detalles_devolucion_proveedor (referencia externa)"]
    C31["C31 usuarios (referencia externa)"]
    C31 ||..o{ B11 : "solicitante"
    B11 ||..o{ B12 : "solicitud"
    A12 ||..o{ B12 : "variante"
    B01 ||..o{ B13 : "proveedor"
    C31 ||..o{ B13 : "preparador"
    B13 ||..o{ B14 : "revision"
    B12 o|..o{ B14 : "solicitud"
    A12 o|..o{ B14 : "variante_directa"
    B13 ||..o{ B15 : "revision"
    C31 ||..o{ B15 : "aprobador"
    B13 ||..o{ B16 : "revision"
    B16 ||..o{ B17 : "recepcion"
    B14 ||..o{ B17 : "partida_orden"
    B19 ||..o{ B18 : "documento"
    B18 o|..o{ B18 : "linea_original"
    B46 o|..o{ B18 : "detalle_devuelto"
    B01 o|..o{ B19 : "proveedor"
    B19 o|..o{ B19 : "factura_original"
    C31 ||..o{ B20 : "autor"
    B18 o|..o{ B20 : "partida_factura"
    B17 o|..o{ B20 : "detalle_recepcion"
    B20 o|..o| B20 : "aplicacion_original"
    B18 o|..o{ B20 : "linea_correctiva"
```

## Almacenes e inventarios

```mermaid
erDiagram
    A12["A12 variantes_producto (referencia externa)"]
    A23["A23 ventas (referencia externa)"]
    A24["A24 detalles_venta (referencia externa)"]
    A37["A37 detalles_reserva (referencia externa)"]
    A46["A46 devoluciones_venta (referencia externa)"]
    A47["A47 detalles_devolucion (referencia externa)"]
    B16["B16 recepciones_compra (referencia externa)"]
    B17["B17 detalles_recepcion (referencia externa)"]
    B21["B21 almacenes"]
    B22["B22 zonas_almacen"]
    B23["B23 ubicaciones_almacen"]
    B24["B24 existencias_inventario"]
    B25["B25 lotes_inventario"]
    B26["B26 movimientos_inventario"]
    B27["B27 detalles_movimiento_inventario"]
    B28["B28 conteos_fisicos"]
    B29["B29 detalles_conteo_fisico"]
    B30["B30 ajustes_inventario"]
    B31["B31 transferencias_inventario (referencia externa)"]
    B32["B32 detalles_transferencia (referencia externa)"]
    B33["B33 envios (referencia externa)"]
    B44["B44 mermas_inventario (referencia externa)"]
    B45["B45 devoluciones_proveedor (referencia externa)"]
    B46["B46 detalles_devolucion_proveedor (referencia externa)"]
    B50["B50 partidas_paquete (referencia externa)"]
    C01["C01 sucursales (referencia externa)"]
    C44["C44 aprobaciones_administrativas (referencia externa)"]
    C01 ||..o{ B21 : "establecimiento"
    B21 ||..o{ B22 : "almacen"
    B22 ||..o{ B23 : "zona"
    B23 ||..o{ B24 : "ubicacion"
    A12 o|..o{ B24 : "variante"
    B25 o|..o{ B24 : "lote"
    A12 ||..o{ B25 : "variante"
    B33 o|..o| B26 : "envio"
    B16 o|..o| B26 : "recepcion"
    A23 o|..o| B26 : "venta_pos"
    B31 o|..o{ B26 : "transferencia"
    A46 o|..o{ B26 : "devolucion_cliente"
    B45 o|..o{ B26 : "devolucion_proveedor"
    B30 o|..o| B26 : "ajuste"
    B44 o|..o{ B26 : "merma_recuperada"
    B26 o|..o| B26 : "movimiento_original"
    B26 o|..o{ B27 : "movimiento"
    B24 o|..o{ B27 : "posicion"
    B50 o|..o{ B27 : "asignacion"
    A37 o|..o{ B27 : "detalle_reserva"
    B17 o|..o{ B27 : "detalle_recepcion"
    A24 o|..o{ B27 : "partida_venta"
    B32 o|..o{ B27 : "partida_transferencia"
    B27 o|..o{ B27 : "tramo_salida"
    A47 o|..o{ B27 : "detalle_devolucion_cliente"
    B46 o|..o{ B27 : "detalle_devolucion_proveedor"
    B27 o|..o| B27 : "tramo_original"
    B21 ||..o{ B28 : "almacen"
    B28 ||..o{ B29 : "conteo"
    B24 ||..o{ B29 : "posicion"
    C44 o|..o| B30 : "aprobacion"
    B44 o|..o| B30 : "merma"
```

## Distribución y transporte

```mermaid
erDiagram
    A12["A12 variantes_producto (referencia externa)"]
    A33["A33 pedidos_online (referencia externa)"]
    B21["B21 almacenes (referencia externa)"]
    B31["B31 transferencias_inventario"]
    B32["B32 detalles_transferencia"]
    B33["B33 envios"]
    B34["B34 paquetes_envio"]
    B35["B35 rutas_distribucion"]
    B36["B36 paradas_ruta"]
    B37["B37 vehiculos"]
    B38["B38 conductores"]
    B39["B39 asignaciones_transporte"]
    B40["B40 seguimientos_envio"]
    C01["C01 sucursales (referencia externa)"]
    C11["C11 empleados (referencia externa)"]
    C44["C44 aprobaciones_administrativas (referencia externa)"]
    B21 ||..o{ B31 : "almacen_origen"
    B21 ||..o{ B31 : "almacen_destino"
    B31 ||..o{ B32 : "transferencia"
    A12 ||..o{ B32 : "variante"
    A33 o|..o{ B33 : "pedido"
    B39 o|..o{ B33 : "asignacion_transporte"
    B33 ||..o{ B34 : "envio"
    B35 ||..o{ B36 : "ruta"
    C01 o|..o{ B36 : "establecimiento"
    C11 ||..o| B38 : "empleado"
    B35 ||..o{ B39 : "ruta"
    B37 ||..o{ B39 : "vehiculo"
    B38 ||..o{ B39 : "conductor"
    B33 o|..o{ B40 : "envio"
    B34 o|..o{ B40 : "paquete"
    C44 o|..o| B40 : "aprobacion_correccion"
```

## Calidad y reposición

```mermaid
erDiagram
    A12["A12 variantes_producto (referencia externa)"]
    A34["A34 detalles_pedido (referencia externa)"]
    A46["A46 devoluciones_venta (referencia externa)"]
    A47["A47 detalles_devolucion (referencia externa)"]
    B01["B01 proveedores (referencia externa)"]
    B16["B16 recepciones_compra (referencia externa)"]
    B17["B17 detalles_recepcion (referencia externa)"]
    B21["B21 almacenes (referencia externa)"]
    B24["B24 existencias_inventario (referencia externa)"]
    B27["B27 detalles_movimiento_inventario (referencia externa)"]
    B29["B29 detalles_conteo_fisico (referencia externa)"]
    B34["B34 paquetes_envio (referencia externa)"]
    B41["B41 inspecciones_calidad"]
    B42["B42 detalles_inspeccion"]
    B43["B43 incidencias_inventario"]
    B44["B44 mermas_inventario"]
    B45["B45 devoluciones_proveedor"]
    B46["B46 detalles_devolucion_proveedor"]
    B47["B47 ordenes_reposicion"]
    B48["B48 detalles_reposicion"]
    B49["B49 mantenimientos_almacen"]
    B50["B50 partidas_paquete"]
    C31["C31 usuarios (referencia externa)"]
    C44["C44 aprobaciones_administrativas (referencia externa)"]
    C31 ||..o{ B41 : "inspector"
    B16 o|..o{ B41 : "recepcion"
    A46 o|..o{ B41 : "devolucion"
    B24 o|..o{ B41 : "posicion"
    B41 ||..o{ B42 : "inspeccion"
    B17 o|..o{ B42 : "detalle_recepcion"
    A47 o|..o{ B42 : "detalle_devolucion"
    C31 ||..o{ B43 : "autor"
    B16 o|..o{ B43 : "recepcion"
    B17 o|..o{ B43 : "detalle_recepcion"
    B24 o|..o{ B43 : "posicion"
    B29 o|..o{ B43 : "conteo"
    B42 o|..o{ B43 : "inspeccion"
    B27 o|..o{ B43 : "tramo"
    C44 ||..o| B44 : "aprobacion"
    B01 ||..o{ B45 : "proveedor"
    B45 ||..o{ B46 : "devolucion"
    B17 ||..o{ B46 : "recepcion"
    B21 ||..o{ B47 : "almacen_destino"
    B47 ||..o{ B48 : "reposicion"
    A12 ||..o{ B48 : "variante"
    B21 ||..o{ B49 : "almacen"
    B34 ||..o{ B50 : "paquete"
    A34 ||..o{ B50 : "partida"
```

## Organización empresarial

```mermaid
erDiagram
    C01["C01 sucursales"]
    C02["C02 departamentos_organizacionales"]
    C03["C03 areas_sucursal"]
    C04["C04 puestos_trabajo"]
    C05["C05 asignaciones_puesto"]
    C06["C06 horarios_sucursal"]
    C07["C07 calendarios_operativos"]
    C08["C08 centros_costo"]
    C09["C09 asignaciones_centro_costo"]
    C10["C10 activos_sucursal"]
    C11["C11 empleados (referencia externa)"]
    C01 ||..o{ C03 : "establecimiento"
    C02 ||..o{ C03 : "departamento"
    C11 ||..o{ C05 : "empleado"
    C04 ||..o{ C05 : "puesto"
    C03 ||..o{ C05 : "area"
    C01 ||..o{ C06 : "establecimiento"
    C01 ||..o{ C07 : "establecimiento"
    C08 ||..o{ C09 : "centro"
    C03 ||..o{ C09 : "area"
    C01 ||..o{ C10 : "establecimiento"
```

## Recursos humanos

```mermaid
erDiagram
    C03["C03 areas_sucursal (referencia externa)"]
    C11["C11 empleados"]
    C12["C12 contratos_laborales"]
    C13["C13 turnos_empleado"]
    C14["C14 asistencias"]
    C15["C15 ausencias"]
    C16["C16 solicitudes_vacaciones"]
    C17["C17 periodos_nomina"]
    C18["C18 recibos_nomina"]
    C19["C19 conceptos_nomina"]
    C20["C20 detalles_recibo_nomina"]
    C11 ||..o{ C12 : "empleado"
    C11 ||..o{ C13 : "empleado"
    C03 ||..o{ C13 : "area"
    C13 ||..o{ C14 : "turno"
    C11 ||..o{ C15 : "empleado"
    C11 ||..o{ C16 : "empleado"
    C11 ||..o{ C18 : "empleado"
    C17 ||..o{ C18 : "periodo"
    C18 ||..o{ C20 : "recibo"
    C19 ||..o{ C20 : "concepto"
```

## Finanzas y contabilidad

```mermaid
erDiagram
    A23["A23 ventas (referencia externa)"]
    B19["B19 facturas_proveedor (referencia externa)"]
    C08["C08 centros_costo (referencia externa)"]
    C21["C21 cuentas_contables"]
    C22["C22 polizas_contables"]
    C23["C23 movimientos_poliza"]
    C24["C24 periodos_contables"]
    C25["C25 cuentas_bancarias_empresa"]
    C26["C26 movimientos_bancarios"]
    C27["C27 cuentas_por_pagar"]
    C28["C28 cuentas_por_cobrar"]
    C29["C29 presupuestos"]
    C30["C30 partidas_presupuesto"]
    C21 o|..o{ C21 : "padre"
    A23 o|..o{ C22 : "venta"
    B19 o|..o{ C22 : "factura"
    C22 o|..o{ C22 : "poliza_original"
    C22 ||..o{ C23 : "poliza"
    C21 ||..o{ C23 : "cuenta"
    C25 o|..o{ C26 : "cuenta"
    C27 o|..o{ C26 : "por_pagar"
    C28 o|..o{ C26 : "por_cobrar"
    C26 o|..o| C26 : "movimiento_original"
    B19 o|..o| C27 : "factura"
    B19 o|..o| C28 : "nota_credito"
    C24 ||..o{ C29 : "periodo"
    C29 ||..o{ C30 : "presupuesto"
    C08 ||..o{ C30 : "centro"
    C21 ||..o{ C30 : "cuenta"
```

## Seguridad y acceso

```mermaid
erDiagram
    A01["A01 clientes (referencia externa)"]
    C11["C11 empleados (referencia externa)"]
    C31["C31 usuarios"]
    C32["C32 roles"]
    C33["C33 permisos"]
    C34["C34 usuarios_roles"]
    C35["C35 roles_permisos"]
    C36["C36 sesiones_usuario"]
    C37["C37 intentos_acceso"]
    C38["C38 factores_autenticacion"]
    C39["C39 tokens_recuperacion"]
    C40["C40 bitacoras_acceso"]
    A01 o|..o| C31 : "cliente"
    C11 o|..o| C31 : "empleado"
    C31 ||..o{ C34 : "usuario"
    C32 ||..o{ C34 : "rol"
    C32 ||..o{ C35 : "rol"
    C33 ||..o{ C35 : "permiso"
    C31 ||..o{ C36 : "usuario"
    C31 o|..o{ C37 : "usuario"
    C31 ||..o{ C38 : "usuario"
    C31 ||..o{ C39 : "usuario"
    C31 o|..o{ C40 : "usuario"
```

## Auditoría y control administrativo

```mermaid
erDiagram
    B13["B13 ordenes_compra (referencia externa)"]
    B24["B24 existencias_inventario (referencia externa)"]
    B26["B26 movimientos_inventario (referencia externa)"]
    B27["B27 detalles_movimiento_inventario (referencia externa)"]
    B29["B29 detalles_conteo_fisico (referencia externa)"]
    B40["B40 seguimientos_envio (referencia externa)"]
    C22["C22 polizas_contables (referencia externa)"]
    C31["C31 usuarios (referencia externa)"]
    C41["C41 eventos_auditoria"]
    C42["C42 cambios_datos_auditados"]
    C43["C43 solicitudes_autorizacion"]
    C44["C44 aprobaciones_administrativas"]
    C45["C45 documentos_corporativos"]
    C46["C46 versiones_documento"]
    C47["C47 incidentes_seguridad"]
    C48["C48 acciones_correctivas"]
    C49["C49 notificaciones_sistema"]
    C50["C50 destinatarios_notificacion"]
    C31 o|..o{ C41 : "actor"
    C47 o|..o{ C41 : "incidente"
    C41 o|..o{ C41 : "evidencia"
    B13 o|..o{ C41 : "revision_compra"
    B26 o|..o{ C41 : "movimiento_inventario"
    C22 o|..o{ C41 : "poliza"
    C41 ||..o{ C42 : "evento"
    C31 ||..o{ C43 : "solicitante"
    B24 o|..o{ C43 : "posicion"
    B29 o|..o{ C43 : "detalle_conteo"
    B27 o|..o{ C43 : "tramo_salida"
    B40 o|..o{ C43 : "exito_entrega"
    C43 ||..o{ C44 : "solicitud"
    C31 ||..o{ C44 : "aprobador"
    C45 ||..o{ C46 : "documento"
    C31 o|..o{ C46 : "publicador"
    C31 o|..o{ C47 : "reportante"
    C47 ||..o{ C48 : "incidente"
    C31 ||..o{ C48 : "responsable"
    C49 ||..o{ C50 : "notificacion"
    C31 ||..o{ C50 : "usuario"
```

## Especialización y reglas de participación

```mermaid
flowchart TB
    U["C31 Usuario"] --> X{"Titular humano o identidad técnica"}
    X --> A["Cuenta de cliente con FK a A01"]
    X --> C["Cuenta de empleado con FK a C11"]
    X --> T["Identidad técnica inhabilitada para iniciar sesión"]
    U --> R["C34 asigna roles C32 y C35 asigna permisos C33"]
```

Cada C31 humana exige exactamente un titular. C31 admite identidades técnicas inhabilitadas sin titular personal. Las dos FK son opcionales por separado y el CHECK aplica exclusión. Los índices filtrados limitan la cuenta a un titular por ruta. El rol de administración es una asignación, independiente del subtipo de titular.

La especialización de B24 exige una variante directa o un lote B25. En la segunda ruta la variante se recupera del lote. La venta A23 se distingue por sesión de caja o pedido digital y sus referencias forman rutas excluyentes. En A24 y A25 las referencias, precios y aplicaciones se ajustan a la ruta. Los CHECK y los índices filtrados de las fichas documentan el alcance concreto.

| Regla operacional | Cardinalidad y operación | Referencia |
| --- | --- | --- |
| Pedido confirmado y despacho | Pedido confirmado 1..N partidas. Un envío despachado agrupa 1..N paquetes. B50 vincula partidas A34 con paquetes B34 del mismo pedido. | [CU 01](../CASO-PEDIDO-PARCIAL.md) |
| Recepción parcial | Revisión de compra emitida 1..N partidas. Una partida admite 0..N recepciones B17 sujetas a la cantidad autorizada. | [CU 02](../CASO-RECEPCION-PARCIAL.md) |
| Devolución y reembolso | Cada partida devuelta referencia 1 línea de venta. Las devoluciones acumuladas se limitan a lo vendido y el importe se valida contra su origen. | [CU 03](../CASO-DEVOLUCION-REEMBOLSO.md) |
| Contabilidad | Una póliza contabilizada exige al menos dos movimientos cuyo cargo y abono cuadran. | [Esquema operativo](../DISENO-RELACIONAL-OPERATIVO.md) |

## Transformación formal

Cada entidad se representa con una relación y una PK. Toda asociación 1:N se transforma trasladando la clave del padre a la hija. Una asociación N:M se representa con una relación intermedia y dos FK. Una unicidad global sobre las columnas de una FK impone máximo uno por padre. Una unicidad filtrada se aplica solo en su alcance.

B50 ilustra una relación intermedia con PK id y una clave candidata (paquete, partida). A14 ilustra una jerarquía autorreferenciada mediante padre opcional. C31 incorpora una especialización total y disjunta en una sola relación con dos FK y un CHECK. Las cardinalidades mínimas condicionadas al estado se validan en el flujo correspondiente.

## Esquema de las 150 relaciones

Los atributos entre paréntesis son las columnas de negocio. Cada tabla agrega los siete [atributos de auditoría](../AUDITORIA-TRANSVERSAL.md). Los dominios, tipos, CHECK y candidatas se consultan en su ficha.

| ID | Clase | Relación | PK | Ficha |
| --- | --- | --- | --- | --- |
| A01 | entidad maestra | `clientes(id, codigo, nombre, registrado)` | `(id)` | [Abrir](DICCIONARIO-A.md#a01-clientes) |
| A02 | entidad maestra | `direcciones_cliente(id, cliente, alias, linea_1, localidad, codigo_postal, referencia)` | `(id)` | [Abrir](DICCIONARIO-A.md#a02-direcciones_cliente) |
| A03 | entidad maestra | `contactos_cliente(id, cliente, tipo, valor, verificado_en)` | `(id)` | [Abrir](DICCIONARIO-A.md#a03-contactos_cliente) |
| A04 | catálogo | `segmentos_cliente(id, codigo, descripcion)` | `(id)` | [Abrir](DICCIONARIO-A.md#a04-segmentos_cliente) |
| A05 | asociación | `clientes_segmentos(id, cliente, segmento, desde, hasta)` | `(id)` | [Abrir](DICCIONARIO-A.md#a05-clientes_segmentos) |
| A06 | entidad maestra | `cuentas_cliente(id, cliente, programa, afiliada_en)` | `(id)` | [Abrir](DICCIONARIO-A.md#a06-cuentas_cliente) |
| A07 | histórico | `consentimientos_cliente(id, cliente, finalidad, decision, otorgado_en, version_aviso)` | `(id)` | [Abrir](DICCIONARIO-A.md#a07-consentimientos_cliente) |
| A08 | transacción | `solicitudes_datos_personales(id, cliente, folio, tipo, recibida_en, estado)` | `(id)` | [Abrir](DICCIONARIO-A.md#a08-solicitudes_datos_personales) |
| A09 | entidad maestra | `metodos_pago_cliente(id, cliente, metodo, emisor, token_protegido, registrado_en, revocado_en)` | `(id)` | [Abrir](DICCIONARIO-A.md#a09-metodos_pago_cliente) |
| A10 | entidad maestra | `preferencias_cliente(id, cliente, ambito, habilitada, actualizada_en)` | `(id)` | [Abrir](DICCIONARIO-A.md#a10-preferencias_cliente) |
| A11 | entidad maestra | `productos(id, marca, categoria, nombre, descripcion, activo)` | `(id)` | [Abrir](DICCIONARIO-A.md#a11-productos) |
| A12 | entidad maestra | `variantes_producto(id, producto, sku, control_por_lote, activo)` | `(id)` | [Abrir](DICCIONARIO-A.md#a12-variantes_producto) |
| A13 | catálogo | `marcas(id, codigo, nombre)` | `(id)` | [Abrir](DICCIONARIO-A.md#a13-marcas) |
| A14 | catálogo | `categorias_producto(id, codigo, nombre, padre)` | `(id)` | [Abrir](DICCIONARIO-A.md#a14-categorias_producto) |
| A15 | catálogo | `atributos_producto(id, codigo, nombre)` | `(id)` | [Abrir](DICCIONARIO-A.md#a15-atributos_producto) |
| A16 | entidad maestra | `valores_atributo(id, atributo, codigo, etiqueta)` | `(id)` | [Abrir](DICCIONARIO-A.md#a16-valores_atributo) |
| A17 | asociación | `variantes_atributos(id, variante, valor)` | `(id)` | [Abrir](DICCIONARIO-A.md#a17-variantes_atributos) |
| A18 | entidad maestra | `imagenes_producto(id, producto, ordinal, referencia_recurso, texto_alternativo)` | `(id)` | [Abrir](DICCIONARIO-A.md#a18-imagenes_producto) |
| A19 | entidad maestra | `listas_precio(id, codigo, nombre, moneda, activa)` | `(id)` | [Abrir](DICCIONARIO-A.md#a19-listas_precio) |
| A20 | asociación | `precios_producto(id, lista, variante, vigente_desde, vigente_hasta, importe)` | `(id)` | [Abrir](DICCIONARIO-A.md#a20-precios_producto) |
| A21 | entidad maestra | `terminales_venta(id, establecimiento, codigo, activa)` | `(id)` | [Abrir](DICCIONARIO-A.md#a21-terminales_venta) |
| A22 | transacción | `sesiones_caja(id, terminal, operador, abierta_en, cerrada_en, fondo_inicial)` | `(id)` | [Abrir](DICCIONARIO-A.md#a22-sesiones_caja) |
| A23 | transacción | `ventas(id, folio, cliente_pos, sesion_caja, pedido)` | `(id)` | [Abrir](DICCIONARIO-A.md#a23-ventas) |
| A24 | transacción | `detalles_venta(id, venta, numero_linea, variante_pos, partida_pedido, cantidad, precio_pos, descuento_pos, impuesto_pos)` | `(id)` | [Abrir](DICCIONARIO-A.md#a24-detalles_venta) |
| A25 | transacción | `pagos_venta(id, venta_pos, metodo_pos, referencia_acto, importe_pos, captura, aplicado_en)` | `(id)` | [Abrir](DICCIONARIO-A.md#a25-pagos_venta) |
| A26 | catálogo | `metodos_pago(id, codigo, descripcion)` | `(id)` | [Abrir](DICCIONARIO-A.md#a26-metodos_pago) |
| A27 | transacción | `movimientos_caja(id, sesion, referencia, tipo, importe, ocurrido_en, motivo)` | `(id)` | [Abrir](DICCIONARIO-A.md#a27-movimientos_caja) |
| A28 | transacción | `cortes_caja(id, sesion, numero_corte, contado_en, efectivo_contado)` | `(id)` | [Abrir](DICCIONARIO-A.md#a28-cortes_caja) |
| A29 | transacción | `comprobantes_venta(id, venta, folio, emitido_en, tipo)` | `(id)` | [Abrir](DICCIONARIO-A.md#a29-comprobantes_venta) |
| A30 | histórico | `historial_estado_venta(id, venta, numero_evento, estado_destino, ocurrido_en, referencia_acto, actor, captura)` | `(id)` | [Abrir](DICCIONARIO-A.md#a30-historial_estado_venta) |
| A31 | entidad maestra | `carritos_compra(id, cuenta, creado_en, cerrado_en)` | `(id)` | [Abrir](DICCIONARIO-A.md#a31-carritos_compra) |
| A32 | asociación | `articulos_carrito(id, carrito, variante, cantidad)` | `(id)` | [Abrir](DICCIONARIO-A.md#a32-articulos_carrito) |
| A33 | transacción | `pedidos_online(id, cliente, folio, creado_en, destino_linea, destino_localidad, destino_cp)` | `(id)` | [Abrir](DICCIONARIO-A.md#a33-pedidos_online) |
| A34 | transacción | `detalles_pedido(id, pedido, numero_linea, variante, cantidad_pedida, precio_unitario, descuento_linea, impuesto_linea, cantidad_cancelada_al_cierre)` | `(id)` | [Abrir](DICCIONARIO-A.md#a34-detalles_pedido) |
| A35 | histórico | `historial_estado_pedido(id, pedido, numero_evento, estado_destino, ocurrido_en, referencia_acto, actor, captura, envio, evento_entrega)` | `(id)` | [Abrir](DICCIONARIO-A.md#a35-historial_estado_pedido) |
| A36 | transacción | `reservas_producto(id, pedido, creada_en, vence_en)` | `(id)` | [Abrir](DICCIONARIO-A.md#a36-reservas_producto) |
| A37 | transacción | `detalles_reserva(id, reserva, partida, posicion, cantidad_reservada)` | `(id)` | [Abrir](DICCIONARIO-A.md#a37-detalles_reserva) |
| A38 | transacción | `transacciones_pago(id, pedido, metodo, restitucion, origen, referencia, tipo, resultado, ocurrido_en, importe)` | `(id)` | [Abrir](DICCIONARIO-A.md#a38-transacciones_pago) |
| A39 | transacción | `resenas_producto(id, cliente, producto, calificacion, comentario, publicada_en)` | `(id)` | [Abrir](DICCIONARIO-A.md#a39-resenas_producto) |
| A40 | asociación | `listas_deseos(id, cliente, producto, guardado_en)` | `(id)` | [Abrir](DICCIONARIO-A.md#a40-listas_deseos) |
| A41 | entidad maestra | `promociones(id, codigo, nombre, vigente_desde, vigente_hasta)` | `(id)` | [Abrir](DICCIONARIO-A.md#a41-promociones) |
| A42 | entidad maestra | `reglas_promocion(id, promocion, numero_regla, tipo, umbral)` | `(id)` | [Abrir](DICCIONARIO-A.md#a42-reglas_promocion) |
| A43 | asociación | `productos_promocion(id, promocion, variante)` | `(id)` | [Abrir](DICCIONARIO-A.md#a43-productos_promocion) |
| A44 | entidad maestra | `cupones(id, promocion, codigo, limite_usos, emitido_en)` | `(id)` | [Abrir](DICCIONARIO-A.md#a44-cupones) |
| A45 | transacción | `redenciones_cupon(id, cupon, venta, registrado_en)` | `(id)` | [Abrir](DICCIONARIO-A.md#a45-redenciones_cupon) |
| A46 | transacción | `devoluciones_venta(id, venta, folio, solicitada_en, estado)` | `(id)` | [Abrir](DICCIONARIO-A.md#a46-devoluciones_venta) |
| A47 | transacción | `detalles_devolucion(id, devolucion, partida_venta, cantidad_solicitada, cantidad_aceptada, inicio_asignacion)` | `(id)` | [Abrir](DICCIONARIO-A.md#a47-detalles_devolucion) |
| A48 | transacción | `reembolsos(id, pago, captura_sin_aplicar, devolucion, evento_cancelacion, referencia, importe, motivo_conciliacion, registrada_en, estado)` | `(id)` | [Abrir](DICCIONARIO-A.md#a48-reembolsos) |
| A49 | entidad maestra | `programas_fidelizacion(id, codigo, nombre, activo)` | `(id)` | [Abrir](DICCIONARIO-A.md#a49-programas_fidelizacion) |
| A50 | transacción | `movimientos_puntos(id, cuenta, tipo, variacion, referencia, confirmado_en)` | `(id)` | [Abrir](DICCIONARIO-A.md#a50-movimientos_puntos) |
| B01 | entidad maestra | `proveedores(id, codigo, razon_social, activa)` | `(id)` | [Abrir](DICCIONARIO-B.md#b01-proveedores) |
| B02 | entidad maestra | `contactos_proveedor(id, proveedor, nombre, medio, valor)` | `(id)` | [Abrir](DICCIONARIO-B.md#b02-contactos_proveedor) |
| B03 | entidad maestra | `direcciones_proveedor(id, proveedor, alias, domicilio, localidad, codigo_postal)` | `(id)` | [Abrir](DICCIONARIO-B.md#b03-direcciones_proveedor) |
| B04 | entidad maestra | `contratos_proveedor(id, proveedor, folio, inicio, fin, estado)` | `(id)` | [Abrir](DICCIONARIO-B.md#b04-contratos_proveedor) |
| B05 | asociación | `productos_proveedor(id, proveedor, variante, sku_proveedor)` | `(id)` | [Abrir](DICCIONARIO-B.md#b05-productos_proveedor) |
| B06 | transacción | `cotizaciones_proveedor(id, proveedor, referencia, emitida_en, vence_en, moneda)` | `(id)` | [Abrir](DICCIONARIO-B.md#b06-cotizaciones_proveedor) |
| B07 | transacción | `detalles_cotizacion_proveedor(id, cotizacion, numero_linea, variante, cantidad, costo_unitario)` | `(id)` | [Abrir](DICCIONARIO-B.md#b07-detalles_cotizacion_proveedor) |
| B08 | histórico | `evaluaciones_proveedor(id, proveedor, evaluador, realizada_en, puntuacion, observacion)` | `(id)` | [Abrir](DICCIONARIO-B.md#b08-evaluaciones_proveedor) |
| B09 | entidad maestra | `documentos_proveedor(id, proveedor, referencia, tipo, emitido_el, vence_el, recurso)` | `(id)` | [Abrir](DICCIONARIO-B.md#b09-documentos_proveedor) |
| B10 | entidad maestra | `condiciones_comerciales_proveedor(id, contrato, tipo, desde, hasta, valor)` | `(id)` | [Abrir](DICCIONARIO-B.md#b10-condiciones_comerciales_proveedor) |
| B11 | transacción | `solicitudes_compra(id, folio, solicitante, presentada_en, estado)` | `(id)` | [Abrir](DICCIONARIO-B.md#b11-solicitudes_compra) |
| B12 | transacción | `detalles_solicitud_compra(id, solicitud, numero_linea, variante, cantidad_solicitada)` | `(id)` | [Abrir](DICCIONARIO-B.md#b12-detalles_solicitud_compra) |
| B13 | transacción | `ordenes_compra(id, folio, numero_revision, proveedor, preparador, presentada_en, estado)` | `(id)` | [Abrir](DICCIONARIO-B.md#b13-ordenes_compra) |
| B14 | transacción | `detalles_orden_compra(id, revision, numero_linea, solicitud, variante_directa, cantidad_autorizada, costo_neto)` | `(id)` | [Abrir](DICCIONARIO-B.md#b14-detalles_orden_compra) |
| B15 | transacción | `aprobaciones_compra(id, revision, nivel, aprobador, decision, decidida_en)` | `(id)` | [Abrir](DICCIONARIO-B.md#b15-aprobaciones_compra) |
| B16 | transacción | `recepciones_compra(id, revision, referencia, recibida_en, confirmada_en, estado)` | `(id)` | [Abrir](DICCIONARIO-B.md#b16-recepciones_compra) |
| B17 | transacción | `detalles_recepcion(id, recepcion, partida_orden, aceptada, rechazada)` | `(id)` | [Abrir](DICCIONARIO-B.md#b17-detalles_recepcion) |
| B18 | transacción | `partidas_factura_proveedor(id, documento, numero_linea, cantidad, precio_unitario_neto, impuesto_informado, linea_original, detalle_devuelto)` | `(id)` | [Abrir](DICCIONARIO-B.md#b18-partidas_factura_proveedor) |
| B19 | transacción | `facturas_proveedor(id, proveedor, referencia, tipo, moneda, emitido_el, vence_el, factura_original, estado)` | `(id)` | [Abrir](DICCIONARIO-B.md#b19-facturas_proveedor) |
| B20 | asociación | `conciliaciones_factura_compra(id, referencia, tipo, autor, confirmado_en, partida_factura, detalle_recepcion, cantidad, aplicacion_original, motivo, linea_correctiva)` | `(id)` | [Abrir](DICCIONARIO-B.md#b20-conciliaciones_factura_compra) |
| B21 | entidad maestra | `almacenes(id, establecimiento, codigo, nombre)` | `(id)` | [Abrir](DICCIONARIO-B.md#b21-almacenes) |
| B22 | entidad maestra | `zonas_almacen(id, almacen, codigo, nombre)` | `(id)` | [Abrir](DICCIONARIO-B.md#b22-zonas_almacen) |
| B23 | entidad maestra | `ubicaciones_almacen(id, zona, codigo, activa)` | `(id)` | [Abrir](DICCIONARIO-B.md#b23-ubicaciones_almacen) |
| B24 | asociación | `existencias_inventario(id, ubicacion, variante, lote)` | `(id)` | [Abrir](DICCIONARIO-B.md#b24-existencias_inventario) |
| B25 | entidad maestra | `lotes_inventario(id, variante, codigo_lote, fabricado_el, vence_el)` | `(id)` | [Abrir](DICCIONARIO-B.md#b25-lotes_inventario) |
| B26 | transacción | `movimientos_inventario(id, contabilizado_en, envio, recepcion, venta_pos, transferencia, etapa_transferencia, devolucion_cliente, devolucion_proveedor, ajuste, merma_recuperada, movimiento_original, referencia_confirmacion)` | `(id)` | [Abrir](DICCIONARIO-B.md#b26-movimientos_inventario) |
| B27 | transacción | `detalles_movimiento_inventario(id, cantidad, movimiento, posicion, asignacion, detalle_reserva, detalle_recepcion, partida_venta, partida_transferencia, tramo_salida, detalle_devolucion_cliente, detalle_devolucion_proveedor, tramo_original)` | `(id)` | [Abrir](DICCIONARIO-B.md#b27-detalles_movimiento_inventario) |
| B28 | transacción | `conteos_fisicos(id, almacen, referencia, iniciada_en, cerrada_en)` | `(id)` | [Abrir](DICCIONARIO-B.md#b28-conteos_fisicos) |
| B29 | transacción | `detalles_conteo_fisico(id, conteo, posicion, cantidad_contada, medida_en)` | `(id)` | [Abrir](DICCIONARIO-B.md#b29-detalles_conteo_fisico) |
| B30 | transacción | `ajustes_inventario(id, aprobacion, merma, confirmada_en)` | `(id)` | [Abrir](DICCIONARIO-B.md#b30-ajustes_inventario) |
| B31 | transacción | `transferencias_inventario(id, almacen_origen, almacen_destino, solicitada_en)` | `(id)` | [Abrir](DICCIONARIO-B.md#b31-transferencias_inventario) |
| B32 | transacción | `detalles_transferencia(id, transferencia, numero_linea, variante, cantidad_solicitada)` | `(id)` | [Abrir](DICCIONARIO-B.md#b32-detalles_transferencia) |
| B33 | transacción | `envios(id, pedido, asignacion_transporte, referencia, estado, despachado_en)` | `(id)` | [Abrir](DICCIONARIO-B.md#b33-envios) |
| B34 | entidad maestra | `paquetes_envio(id, envio, numero_paquete)` | `(id)` | [Abrir](DICCIONARIO-B.md#b34-paquetes_envio) |
| B35 | entidad maestra | `rutas_distribucion(id, codigo, numero_edicion, nombre, activa)` | `(id)` | [Abrir](DICCIONARIO-B.md#b35-rutas_distribucion) |
| B36 | entidad maestra | `paradas_ruta(id, ruta, ordinal, establecimiento, destino)` | `(id)` | [Abrir](DICCIONARIO-B.md#b36-paradas_ruta) |
| B37 | entidad maestra | `vehiculos(id, codigo, referencia_unidad, activa)` | `(id)` | [Abrir](DICCIONARIO-B.md#b37-vehiculos) |
| B38 | entidad maestra | `conductores(id, empleado, identificador_habilitacion, vence_el)` | `(id)` | [Abrir](DICCIONARIO-B.md#b38-conductores) |
| B39 | asociación | `asignaciones_transporte(id, ruta, vehiculo, conductor, desde, hasta)` | `(id)` | [Abrir](DICCIONARIO-B.md#b39-asignaciones_transporte) |
| B40 | histórico | `seguimientos_envio(id, envio, paquete, aprobacion_correccion, tipo, ocurrido_en, origen, referencia_evento)` | `(id)` | [Abrir](DICCIONARIO-B.md#b40-seguimientos_envio) |
| B41 | transacción | `inspecciones_calidad(id, inspector, iniciada_en, cerrada_en, referencia, recepcion, devolucion, posicion)` | `(id)` | [Abrir](DICCIONARIO-B.md#b41-inspecciones_calidad) |
| B42 | transacción | `detalles_inspeccion(id, inspeccion, numero_linea, detalle_recepcion, detalle_devolucion, cantidad_revisada, resultado)` | `(id)` | [Abrir](DICCIONARIO-B.md#b42-detalles_inspeccion) |
| B43 | transacción | `incidencias_inventario(id, autor, tipo, estado, reportada_en, descripcion, recepcion, detalle_recepcion, posicion, conteo, inspeccion, tramo)` | `(id)` | [Abrir](DICCIONARIO-B.md#b43-incidencias_inventario) |
| B44 | transacción | `mermas_inventario(id, aprobacion, confirmada_en)` | `(id)` | [Abrir](DICCIONARIO-B.md#b44-mermas_inventario) |
| B45 | transacción | `devoluciones_proveedor(id, proveedor, folio, confirmada_en, estado)` | `(id)` | [Abrir](DICCIONARIO-B.md#b45-devoluciones_proveedor) |
| B46 | transacción | `detalles_devolucion_proveedor(id, devolucion, numero_linea, recepcion, cantidad_devuelta)` | `(id)` | [Abrir](DICCIONARIO-B.md#b46-detalles_devolucion_proveedor) |
| B47 | transacción | `ordenes_reposicion(id, almacen_destino, folio, solicitada_en, estado)` | `(id)` | [Abrir](DICCIONARIO-B.md#b47-ordenes_reposicion) |
| B48 | transacción | `detalles_reposicion(id, reposicion, numero_linea, variante, cantidad)` | `(id)` | [Abrir](DICCIONARIO-B.md#b48-detalles_reposicion) |
| B49 | transacción | `mantenimientos_almacen(id, almacen, referencia, programado_en, terminado_en, descripcion)` | `(id)` | [Abrir](DICCIONARIO-B.md#b49-mantenimientos_almacen) |
| B50 | asociación | `partidas_paquete(id, paquete, partida, cantidad_empacada)` | `(id)` | [Abrir](DICCIONARIO-B.md#b50-partidas_paquete) |
| C01 | entidad maestra | `sucursales(id, codigo, nombre, tipo)` | `(id)` | [Abrir](DICCIONARIO-C.md#c01-sucursales) |
| C02 | catálogo | `departamentos_organizacionales(id, codigo, nombre)` | `(id)` | [Abrir](DICCIONARIO-C.md#c02-departamentos_organizacionales) |
| C03 | asociación | `areas_sucursal(id, establecimiento, departamento, codigo, nombre)` | `(id)` | [Abrir](DICCIONARIO-C.md#c03-areas_sucursal) |
| C04 | catálogo | `puestos_trabajo(id, codigo, nombre, descripcion)` | `(id)` | [Abrir](DICCIONARIO-C.md#c04-puestos_trabajo) |
| C05 | histórico | `asignaciones_puesto(id, empleado, puesto, area, desde, hasta)` | `(id)` | [Abrir](DICCIONARIO-C.md#c05-asignaciones_puesto) |
| C06 | entidad maestra | `horarios_sucursal(id, establecimiento, dia_semana, ordinal, abre, cierra)` | `(id)` | [Abrir](DICCIONARIO-C.md#c06-horarios_sucursal) |
| C07 | entidad maestra | `calendarios_operativos(id, establecimiento, fecha, tipo, motivo)` | `(id)` | [Abrir](DICCIONARIO-C.md#c07-calendarios_operativos) |
| C08 | entidad maestra | `centros_costo(id, codigo, nombre, activo)` | `(id)` | [Abrir](DICCIONARIO-C.md#c08-centros_costo) |
| C09 | asociación | `asignaciones_centro_costo(id, centro, area, desde, hasta)` | `(id)` | [Abrir](DICCIONARIO-C.md#c09-asignaciones_centro_costo) |
| C10 | entidad maestra | `activos_sucursal(id, establecimiento, codigo, nombre, alta_el, baja_el)` | `(id)` | [Abrir](DICCIONARIO-C.md#c10-activos_sucursal) |
| C11 | entidad maestra | `empleados(id, numero_empleado, nombre, alta_el, baja_el)` | `(id)` | [Abrir](DICCIONARIO-C.md#c11-empleados) |
| C12 | entidad maestra | `contratos_laborales(id, empleado, folio, tipo, inicio, fin)` | `(id)` | [Abrir](DICCIONARIO-C.md#c12-contratos_laborales) |
| C13 | transacción | `turnos_empleado(id, empleado, area, inicio, fin)` | `(id)` | [Abrir](DICCIONARIO-C.md#c13-turnos_empleado) |
| C14 | transacción | `asistencias(id, turno, tipo, ocurrido_en, referencia)` | `(id)` | [Abrir](DICCIONARIO-C.md#c14-asistencias) |
| C15 | transacción | `ausencias(id, empleado, desde, hasta_exclusiva, tipo)` | `(id)` | [Abrir](DICCIONARIO-C.md#c15-ausencias) |
| C16 | transacción | `solicitudes_vacaciones(id, empleado, folio, desde, hasta_exclusiva, estado)` | `(id)` | [Abrir](DICCIONARIO-C.md#c16-solicitudes_vacaciones) |
| C17 | entidad maestra | `periodos_nomina(id, codigo, inicio, fin_exclusivo, estado)` | `(id)` | [Abrir](DICCIONARIO-C.md#c17-periodos_nomina) |
| C18 | transacción | `recibos_nomina(id, empleado, periodo, folio, emitido_en)` | `(id)` | [Abrir](DICCIONARIO-C.md#c18-recibos_nomina) |
| C19 | catálogo | `conceptos_nomina(id, codigo, descripcion, tipo)` | `(id)` | [Abrir](DICCIONARIO-C.md#c19-conceptos_nomina) |
| C20 | transacción | `detalles_recibo_nomina(id, recibo, numero_linea, concepto, importe)` | `(id)` | [Abrir](DICCIONARIO-C.md#c20-detalles_recibo_nomina) |
| C21 | entidad maestra | `cuentas_contables(id, codigo, nombre, padre, activa)` | `(id)` | [Abrir](DICCIONARIO-C.md#c21-cuentas_contables) |
| C22 | transacción | `polizas_contables(id, folio, fecha_contable, tipo, concepto, venta, factura, poliza_original, estado)` | `(id)` | [Abrir](DICCIONARIO-C.md#c22-polizas_contables) |
| C23 | transacción | `movimientos_poliza(id, poliza, numero_linea, cuenta, lado, importe)` | `(id)` | [Abrir](DICCIONARIO-C.md#c23-movimientos_poliza) |
| C24 | entidad maestra | `periodos_contables(id, fecha_inicio, fecha_fin_exclusiva, estado)` | `(id)` | [Abrir](DICCIONARIO-C.md#c24-periodos_contables) |
| C25 | entidad maestra | `cuentas_bancarias_empresa(id, institucion, referencia_cuenta, moneda, activa)` | `(id)` | [Abrir](DICCIONARIO-C.md#c25-cuentas_bancarias_empresa) |
| C26 | transacción | `movimientos_bancarios(id, cuenta, referencia_acto, tipo, importe, estado, por_pagar, por_cobrar, movimiento_original)` | `(id)` | [Abrir](DICCIONARIO-C.md#c26-movimientos_bancarios) |
| C27 | transacción | `cuentas_por_pagar(id, factura, reconocida_en)` | `(id)` | [Abrir](DICCIONARIO-C.md#c27-cuentas_por_pagar) |
| C28 | transacción | `cuentas_por_cobrar(id, nota_credito, reconocido_en, importe_original)` | `(id)` | [Abrir](DICCIONARIO-C.md#c28-cuentas_por_cobrar) |
| C29 | entidad maestra | `presupuestos(id, codigo, periodo, moneda, estado)` | `(id)` | [Abrir](DICCIONARIO-C.md#c29-presupuestos) |
| C30 | transacción | `partidas_presupuesto(id, presupuesto, numero_linea, centro, cuenta, importe)` | `(id)` | [Abrir](DICCIONARIO-C.md#c30-partidas_presupuesto) |
| C31 | entidad maestra | `usuarios(id, identificador, verificador, cliente, empleado, activa)` | `(id)` | [Abrir](DICCIONARIO-C.md#c31-usuarios) |
| C32 | catálogo | `roles(id, codigo, descripcion)` | `(id)` | [Abrir](DICCIONARIO-C.md#c32-roles) |
| C33 | catálogo | `permisos(id, codigo, descripcion)` | `(id)` | [Abrir](DICCIONARIO-C.md#c33-permisos) |
| C34 | asociación | `usuarios_roles(id, usuario, rol, desde, hasta)` | `(id)` | [Abrir](DICCIONARIO-C.md#c34-usuarios_roles) |
| C35 | asociación | `roles_permisos(id, rol, permiso)` | `(id)` | [Abrir](DICCIONARIO-C.md#c35-roles_permisos) |
| C36 | transacción | `sesiones_usuario(id, usuario, referencia_protegida, iniciada_en, vence_en, revocada_en)` | `(id)` | [Abrir](DICCIONARIO-C.md#c36-sesiones_usuario) |
| C37 | histórico | `intentos_acceso(id, usuario, referencia, ocurrido_en, resultado)` | `(id)` | [Abrir](DICCIONARIO-C.md#c37-intentos_acceso) |
| C38 | entidad maestra | `factores_autenticacion(id, usuario, tipo, referencia, material_protegido, registrado_en, revocado_en)` | `(id)` | [Abrir](DICCIONARIO-C.md#c38-factores_autenticacion) |
| C39 | transacción | `tokens_recuperacion(id, usuario, referencia_protegida, emitida_en, vence_en, usada_en)` | `(id)` | [Abrir](DICCIONARIO-C.md#c39-tokens_recuperacion) |
| C40 | histórico | `bitacoras_acceso(id, usuario, recurso, operacion, ocurrido_en, resultado)` | `(id)` | [Abrir](DICCIONARIO-C.md#c40-bitacoras_acceso) |
| C41 | histórico | `eventos_auditoria(id, referencia_acto, actor, tipo, ocurrido_en, incidente, evidencia, revision_compra, movimiento_inventario, poliza)` | `(id)` | [Abrir](DICCIONARIO-C.md#c41-eventos_auditoria) |
| C42 | histórico | `cambios_datos_auditados(id, evento, numero_cambio, campo, valor_anterior, valor_nuevo)` | `(id)` | [Abrir](DICCIONARIO-C.md#c42-cambios_datos_auditados) |
| C43 | transacción | `solicitudes_autorizacion(id, solicitante, tipo, presentada_en, posicion, detalle_conteo, tramo_salida, exito_entrega, cantidad, variacion, motivo)` | `(id)` | [Abrir](DICCIONARIO-C.md#c43-solicitudes_autorizacion) |
| C44 | transacción | `aprobaciones_administrativas(id, solicitud, aprobador, decision, decidida_en, observacion)` | `(id)` | [Abrir](DICCIONARIO-C.md#c44-aprobaciones_administrativas) |
| C45 | entidad maestra | `documentos_corporativos(id, codigo, titulo, clase)` | `(id)` | [Abrir](DICCIONARIO-C.md#c45-documentos_corporativos) |
| C46 | histórico | `versiones_documento(id, documento, numero_version, publicador, publicada_en, vigente_desde, moneda_umbral, umbral, formula)` | `(id)` | [Abrir](DICCIONARIO-C.md#c46-versiones_documento) |
| C47 | transacción | `incidentes_seguridad(id, referencia, reportante, abierto_en, estado)` | `(id)` | [Abrir](DICCIONARIO-C.md#c47-incidentes_seguridad) |
| C48 | transacción | `acciones_correctivas(id, incidente, numero_accion, responsable, descripcion, registrada_en, completada_en)` | `(id)` | [Abrir](DICCIONARIO-C.md#c48-acciones_correctivas) |
| C49 | transacción | `notificaciones_sistema(id, referencia, tipo, mensaje, creada_en)` | `(id)` | [Abrir](DICCIONARIO-C.md#c49-notificaciones_sistema) |
| C50 | asociación | `destinatarios_notificacion(id, notificacion, usuario, leida_en)` | `(id)` | [Abrir](DICCIONARIO-C.md#c50-destinatarios_notificacion) |

## Relaciones de auditoría

Cada una de las 150 tablas tiene tres FK BIGINT hacia C31.id. Para el creador la tabla hija tiene exactamente un padre, para modificación y baja puede tener 0..1. En sentido inverso cada cuenta puede estar relacionada con 0..N registros por función. En C31 estas relaciones son autorreferencias. Con ellas el modelo declara 700 FK en total.

## Referencias de Comercio

| Hija | FK | Origen | Padre | Destino | Padres por hija | Hijas por padre |
| --- | --- | --- | --- | --- | --- | --- |
| [A02](DICCIONARIO-A.md#a02-direcciones_cliente) | `fk_a02_cliente` | `(cliente)` | [A01 clientes](DICCIONARIO-A.md#a01-clientes) | `(id)` | 1..1 | 0..N |
| [A03](DICCIONARIO-A.md#a03-contactos_cliente) | `fk_a03_cliente` | `(cliente)` | [A01 clientes](DICCIONARIO-A.md#a01-clientes) | `(id)` | 1..1 | 0..N |
| [A05](DICCIONARIO-A.md#a05-clientes_segmentos) | `fk_a05_cliente` | `(cliente)` | [A01 clientes](DICCIONARIO-A.md#a01-clientes) | `(id)` | 1..1 | 0..N |
| [A05](DICCIONARIO-A.md#a05-clientes_segmentos) | `fk_a05_segmento` | `(segmento)` | [A04 segmentos_cliente](DICCIONARIO-A.md#a04-segmentos_cliente) | `(id)` | 1..1 | 0..N |
| [A06](DICCIONARIO-A.md#a06-cuentas_cliente) | `fk_a06_cliente` | `(cliente)` | [A01 clientes](DICCIONARIO-A.md#a01-clientes) | `(id)` | 1..1 | 0..1 |
| [A06](DICCIONARIO-A.md#a06-cuentas_cliente) | `fk_a06_programa` | `(programa)` | [A49 programas_fidelizacion](DICCIONARIO-A.md#a49-programas_fidelizacion) | `(id)` | 0..1 | 0..N |
| [A07](DICCIONARIO-A.md#a07-consentimientos_cliente) | `fk_a07_cliente` | `(cliente)` | [A01 clientes](DICCIONARIO-A.md#a01-clientes) | `(id)` | 1..1 | 0..N |
| [A08](DICCIONARIO-A.md#a08-solicitudes_datos_personales) | `fk_a08_cliente` | `(cliente)` | [A01 clientes](DICCIONARIO-A.md#a01-clientes) | `(id)` | 1..1 | 0..N |
| [A09](DICCIONARIO-A.md#a09-metodos_pago_cliente) | `fk_a09_cliente` | `(cliente)` | [A01 clientes](DICCIONARIO-A.md#a01-clientes) | `(id)` | 1..1 | 0..N |
| [A09](DICCIONARIO-A.md#a09-metodos_pago_cliente) | `fk_a09_metodo` | `(metodo)` | [A26 metodos_pago](DICCIONARIO-A.md#a26-metodos_pago) | `(id)` | 1..1 | 0..N |
| [A10](DICCIONARIO-A.md#a10-preferencias_cliente) | `fk_a10_cliente` | `(cliente)` | [A01 clientes](DICCIONARIO-A.md#a01-clientes) | `(id)` | 1..1 | 0..N |
| [A11](DICCIONARIO-A.md#a11-productos) | `fk_a11_marca` | `(marca)` | [A13 marcas](DICCIONARIO-A.md#a13-marcas) | `(id)` | 1..1 | 0..N |
| [A11](DICCIONARIO-A.md#a11-productos) | `fk_a11_categoria` | `(categoria)` | [A14 categorias_producto](DICCIONARIO-A.md#a14-categorias_producto) | `(id)` | 1..1 | 0..N |
| [A12](DICCIONARIO-A.md#a12-variantes_producto) | `fk_a12_producto` | `(producto)` | [A11 productos](DICCIONARIO-A.md#a11-productos) | `(id)` | 1..1 | 0..N |
| [A14](DICCIONARIO-A.md#a14-categorias_producto) | `fk_a14_padre` | `(padre)` | [A14 categorias_producto](DICCIONARIO-A.md#a14-categorias_producto) | `(id)` | 0..1 | 0..N |
| [A16](DICCIONARIO-A.md#a16-valores_atributo) | `fk_a16_atributo` | `(atributo)` | [A15 atributos_producto](DICCIONARIO-A.md#a15-atributos_producto) | `(id)` | 1..1 | 0..N |
| [A17](DICCIONARIO-A.md#a17-variantes_atributos) | `fk_a17_variante` | `(variante)` | [A12 variantes_producto](DICCIONARIO-A.md#a12-variantes_producto) | `(id)` | 1..1 | 0..N |
| [A17](DICCIONARIO-A.md#a17-variantes_atributos) | `fk_a17_valor` | `(valor)` | [A16 valores_atributo](DICCIONARIO-A.md#a16-valores_atributo) | `(id)` | 1..1 | 0..N |
| [A18](DICCIONARIO-A.md#a18-imagenes_producto) | `fk_a18_producto` | `(producto)` | [A11 productos](DICCIONARIO-A.md#a11-productos) | `(id)` | 1..1 | 0..N |
| [A20](DICCIONARIO-A.md#a20-precios_producto) | `fk_a20_lista` | `(lista)` | [A19 listas_precio](DICCIONARIO-A.md#a19-listas_precio) | `(id)` | 1..1 | 0..N |
| [A20](DICCIONARIO-A.md#a20-precios_producto) | `fk_a20_variante` | `(variante)` | [A12 variantes_producto](DICCIONARIO-A.md#a12-variantes_producto) | `(id)` | 1..1 | 0..N |
| [A21](DICCIONARIO-A.md#a21-terminales_venta) | `fk_a21_establecimiento` | `(establecimiento)` | [C01 sucursales](DICCIONARIO-C.md#c01-sucursales) | `(id)` | 1..1 | 0..N |
| [A22](DICCIONARIO-A.md#a22-sesiones_caja) | `fk_a22_terminal` | `(terminal)` | [A21 terminales_venta](DICCIONARIO-A.md#a21-terminales_venta) | `(id)` | 1..1 | 0..N |
| [A22](DICCIONARIO-A.md#a22-sesiones_caja) | `fk_a22_operador` | `(operador)` | [C31 usuarios](DICCIONARIO-C.md#c31-usuarios) | `(id)` | 1..1 | 0..N |
| [A23](DICCIONARIO-A.md#a23-ventas) | `fk_a23_cliente_pos` | `(cliente_pos)` | [A01 clientes](DICCIONARIO-A.md#a01-clientes) | `(id)` | 0..1 | 0..N |
| [A23](DICCIONARIO-A.md#a23-ventas) | `fk_a23_sesion_caja` | `(sesion_caja)` | [A22 sesiones_caja](DICCIONARIO-A.md#a22-sesiones_caja) | `(id)` | 0..1 | 0..N |
| [A23](DICCIONARIO-A.md#a23-ventas) | `fk_a23_pedido` | `(pedido)` | [A33 pedidos_online](DICCIONARIO-A.md#a33-pedidos_online) | `(id)` | 0..1 | 0..1 |
| [A24](DICCIONARIO-A.md#a24-detalles_venta) | `fk_a24_venta` | `(venta)` | [A23 ventas](DICCIONARIO-A.md#a23-ventas) | `(id)` | 1..1 | 0..N |
| [A24](DICCIONARIO-A.md#a24-detalles_venta) | `fk_a24_variante_pos` | `(variante_pos)` | [A12 variantes_producto](DICCIONARIO-A.md#a12-variantes_producto) | `(id)` | 0..1 | 0..N |
| [A24](DICCIONARIO-A.md#a24-detalles_venta) | `fk_a24_partida_pedido` | `(partida_pedido)` | [A34 detalles_pedido](DICCIONARIO-A.md#a34-detalles_pedido) | `(id)` | 0..1 | 0..1 |
| [A25](DICCIONARIO-A.md#a25-pagos_venta) | `fk_a25_venta_pos` | `(venta_pos)` | [A23 ventas](DICCIONARIO-A.md#a23-ventas) | `(id)` | 0..1 | 0..N |
| [A25](DICCIONARIO-A.md#a25-pagos_venta) | `fk_a25_metodo_pos` | `(metodo_pos)` | [A26 metodos_pago](DICCIONARIO-A.md#a26-metodos_pago) | `(id)` | 0..1 | 0..N |
| [A25](DICCIONARIO-A.md#a25-pagos_venta) | `fk_a25_captura` | `(captura)` | [A38 transacciones_pago](DICCIONARIO-A.md#a38-transacciones_pago) | `(id)` | 0..1 | 0..1 |
| [A27](DICCIONARIO-A.md#a27-movimientos_caja) | `fk_a27_sesion` | `(sesion)` | [A22 sesiones_caja](DICCIONARIO-A.md#a22-sesiones_caja) | `(id)` | 1..1 | 0..N |
| [A28](DICCIONARIO-A.md#a28-cortes_caja) | `fk_a28_sesion` | `(sesion)` | [A22 sesiones_caja](DICCIONARIO-A.md#a22-sesiones_caja) | `(id)` | 1..1 | 0..N |
| [A29](DICCIONARIO-A.md#a29-comprobantes_venta) | `fk_a29_venta` | `(venta)` | [A23 ventas](DICCIONARIO-A.md#a23-ventas) | `(id)` | 1..1 | 0..N |
| [A30](DICCIONARIO-A.md#a30-historial_estado_venta) | `fk_a30_venta` | `(venta)` | [A23 ventas](DICCIONARIO-A.md#a23-ventas) | `(id)` | 1..1 | 0..N |
| [A30](DICCIONARIO-A.md#a30-historial_estado_venta) | `fk_a30_actor` | `(actor)` | [C31 usuarios](DICCIONARIO-C.md#c31-usuarios) | `(id)` | 0..1 | 0..N |
| [A30](DICCIONARIO-A.md#a30-historial_estado_venta) | `fk_a30_captura` | `(captura)` | [A38 transacciones_pago](DICCIONARIO-A.md#a38-transacciones_pago) | `(id)` | 0..1 | 0..N |
| [A31](DICCIONARIO-A.md#a31-carritos_compra) | `fk_a31_cuenta` | `(cuenta)` | [A06 cuentas_cliente](DICCIONARIO-A.md#a06-cuentas_cliente) | `(id)` | 1..1 | 0..N |
| [A32](DICCIONARIO-A.md#a32-articulos_carrito) | `fk_a32_carrito` | `(carrito)` | [A31 carritos_compra](DICCIONARIO-A.md#a31-carritos_compra) | `(id)` | 1..1 | 0..N |
| [A32](DICCIONARIO-A.md#a32-articulos_carrito) | `fk_a32_variante` | `(variante)` | [A12 variantes_producto](DICCIONARIO-A.md#a12-variantes_producto) | `(id)` | 1..1 | 0..N |
| [A33](DICCIONARIO-A.md#a33-pedidos_online) | `fk_a33_cliente` | `(cliente)` | [A01 clientes](DICCIONARIO-A.md#a01-clientes) | `(id)` | 1..1 | 0..N |
| [A34](DICCIONARIO-A.md#a34-detalles_pedido) | `fk_a34_pedido` | `(pedido)` | [A33 pedidos_online](DICCIONARIO-A.md#a33-pedidos_online) | `(id)` | 1..1 | 0..N |
| [A34](DICCIONARIO-A.md#a34-detalles_pedido) | `fk_a34_variante` | `(variante)` | [A12 variantes_producto](DICCIONARIO-A.md#a12-variantes_producto) | `(id)` | 1..1 | 0..N |
| [A35](DICCIONARIO-A.md#a35-historial_estado_pedido) | `fk_a35_pedido` | `(pedido)` | [A33 pedidos_online](DICCIONARIO-A.md#a33-pedidos_online) | `(id)` | 1..1 | 0..N |
| [A35](DICCIONARIO-A.md#a35-historial_estado_pedido) | `fk_a35_actor` | `(actor)` | [C31 usuarios](DICCIONARIO-C.md#c31-usuarios) | `(id)` | 0..1 | 0..N |
| [A35](DICCIONARIO-A.md#a35-historial_estado_pedido) | `fk_a35_captura` | `(captura)` | [A38 transacciones_pago](DICCIONARIO-A.md#a38-transacciones_pago) | `(id)` | 0..1 | 0..N |
| [A35](DICCIONARIO-A.md#a35-historial_estado_pedido) | `fk_a35_envio` | `(envio)` | [B33 envios](DICCIONARIO-B.md#b33-envios) | `(id)` | 0..1 | 0..N |
| [A35](DICCIONARIO-A.md#a35-historial_estado_pedido) | `fk_a35_evento_entrega` | `(evento_entrega)` | [B40 seguimientos_envio](DICCIONARIO-B.md#b40-seguimientos_envio) | `(id)` | 0..1 | 0..N |
| [A36](DICCIONARIO-A.md#a36-reservas_producto) | `fk_a36_pedido` | `(pedido)` | [A33 pedidos_online](DICCIONARIO-A.md#a33-pedidos_online) | `(id)` | 1..1 | 0..N |
| [A37](DICCIONARIO-A.md#a37-detalles_reserva) | `fk_a37_reserva` | `(reserva)` | [A36 reservas_producto](DICCIONARIO-A.md#a36-reservas_producto) | `(id)` | 1..1 | 0..N |
| [A37](DICCIONARIO-A.md#a37-detalles_reserva) | `fk_a37_partida` | `(partida)` | [A34 detalles_pedido](DICCIONARIO-A.md#a34-detalles_pedido) | `(id)` | 1..1 | 0..N |
| [A37](DICCIONARIO-A.md#a37-detalles_reserva) | `fk_a37_posicion` | `(posicion)` | [B24 existencias_inventario](DICCIONARIO-B.md#b24-existencias_inventario) | `(id)` | 1..1 | 0..N |
| [A38](DICCIONARIO-A.md#a38-transacciones_pago) | `fk_a38_pedido` | `(pedido)` | [A33 pedidos_online](DICCIONARIO-A.md#a33-pedidos_online) | `(id)` | 0..1 | 0..N |
| [A38](DICCIONARIO-A.md#a38-transacciones_pago) | `fk_a38_metodo` | `(metodo)` | [A26 metodos_pago](DICCIONARIO-A.md#a26-metodos_pago) | `(id)` | 0..1 | 0..N |
| [A38](DICCIONARIO-A.md#a38-transacciones_pago) | `fk_a38_restitucion` | `(restitucion)` | [A48 reembolsos](DICCIONARIO-A.md#a48-reembolsos) | `(id)` | 0..1 | 0..N |
| [A39](DICCIONARIO-A.md#a39-resenas_producto) | `fk_a39_cliente` | `(cliente)` | [A01 clientes](DICCIONARIO-A.md#a01-clientes) | `(id)` | 1..1 | 0..N |
| [A39](DICCIONARIO-A.md#a39-resenas_producto) | `fk_a39_producto` | `(producto)` | [A11 productos](DICCIONARIO-A.md#a11-productos) | `(id)` | 1..1 | 0..N |
| [A40](DICCIONARIO-A.md#a40-listas_deseos) | `fk_a40_cliente` | `(cliente)` | [A01 clientes](DICCIONARIO-A.md#a01-clientes) | `(id)` | 1..1 | 0..N |
| [A40](DICCIONARIO-A.md#a40-listas_deseos) | `fk_a40_producto` | `(producto)` | [A11 productos](DICCIONARIO-A.md#a11-productos) | `(id)` | 1..1 | 0..N |
| [A42](DICCIONARIO-A.md#a42-reglas_promocion) | `fk_a42_promocion` | `(promocion)` | [A41 promociones](DICCIONARIO-A.md#a41-promociones) | `(id)` | 1..1 | 0..N |
| [A43](DICCIONARIO-A.md#a43-productos_promocion) | `fk_a43_promocion` | `(promocion)` | [A41 promociones](DICCIONARIO-A.md#a41-promociones) | `(id)` | 1..1 | 0..N |
| [A43](DICCIONARIO-A.md#a43-productos_promocion) | `fk_a43_variante` | `(variante)` | [A12 variantes_producto](DICCIONARIO-A.md#a12-variantes_producto) | `(id)` | 1..1 | 0..N |
| [A44](DICCIONARIO-A.md#a44-cupones) | `fk_a44_promocion` | `(promocion)` | [A41 promociones](DICCIONARIO-A.md#a41-promociones) | `(id)` | 1..1 | 0..N |
| [A45](DICCIONARIO-A.md#a45-redenciones_cupon) | `fk_a45_cupon` | `(cupon)` | [A44 cupones](DICCIONARIO-A.md#a44-cupones) | `(id)` | 1..1 | 0..N |
| [A45](DICCIONARIO-A.md#a45-redenciones_cupon) | `fk_a45_venta` | `(venta)` | [A23 ventas](DICCIONARIO-A.md#a23-ventas) | `(id)` | 1..1 | 0..N |
| [A46](DICCIONARIO-A.md#a46-devoluciones_venta) | `fk_a46_venta` | `(venta)` | [A23 ventas](DICCIONARIO-A.md#a23-ventas) | `(id)` | 1..1 | 0..N |
| [A47](DICCIONARIO-A.md#a47-detalles_devolucion) | `fk_a47_devolucion` | `(devolucion)` | [A46 devoluciones_venta](DICCIONARIO-A.md#a46-devoluciones_venta) | `(id)` | 1..1 | 0..N |
| [A47](DICCIONARIO-A.md#a47-detalles_devolucion) | `fk_a47_partida_venta` | `(partida_venta)` | [A24 detalles_venta](DICCIONARIO-A.md#a24-detalles_venta) | `(id)` | 1..1 | 0..N |
| [A48](DICCIONARIO-A.md#a48-reembolsos) | `fk_a48_pago` | `(pago)` | [A25 pagos_venta](DICCIONARIO-A.md#a25-pagos_venta) | `(id)` | 0..1 | 0..N |
| [A48](DICCIONARIO-A.md#a48-reembolsos) | `fk_a48_captura_sin_aplicar` | `(captura_sin_aplicar)` | [A38 transacciones_pago](DICCIONARIO-A.md#a38-transacciones_pago) | `(id)` | 0..1 | 0..1 |
| [A48](DICCIONARIO-A.md#a48-reembolsos) | `fk_a48_devolucion` | `(devolucion)` | [A46 devoluciones_venta](DICCIONARIO-A.md#a46-devoluciones_venta) | `(id)` | 0..1 | 0..N |
| [A48](DICCIONARIO-A.md#a48-reembolsos) | `fk_a48_evento_cancelacion` | `(evento_cancelacion)` | [A35 historial_estado_pedido](DICCIONARIO-A.md#a35-historial_estado_pedido) | `(id)` | 0..1 | 0..N |
| [A50](DICCIONARIO-A.md#a50-movimientos_puntos) | `fk_a50_cuenta` | `(cuenta)` | [A06 cuentas_cliente](DICCIONARIO-A.md#a06-cuentas_cliente) | `(id)` | 1..1 | 0..N |

## Referencias de Logística

| Hija | FK | Origen | Padre | Destino | Padres por hija | Hijas por padre |
| --- | --- | --- | --- | --- | --- | --- |
| [B02](DICCIONARIO-B.md#b02-contactos_proveedor) | `fk_b02_proveedor` | `(proveedor)` | [B01 proveedores](DICCIONARIO-B.md#b01-proveedores) | `(id)` | 1..1 | 0..N |
| [B03](DICCIONARIO-B.md#b03-direcciones_proveedor) | `fk_b03_proveedor` | `(proveedor)` | [B01 proveedores](DICCIONARIO-B.md#b01-proveedores) | `(id)` | 1..1 | 0..N |
| [B04](DICCIONARIO-B.md#b04-contratos_proveedor) | `fk_b04_proveedor` | `(proveedor)` | [B01 proveedores](DICCIONARIO-B.md#b01-proveedores) | `(id)` | 1..1 | 0..N |
| [B05](DICCIONARIO-B.md#b05-productos_proveedor) | `fk_b05_proveedor` | `(proveedor)` | [B01 proveedores](DICCIONARIO-B.md#b01-proveedores) | `(id)` | 1..1 | 0..N |
| [B05](DICCIONARIO-B.md#b05-productos_proveedor) | `fk_b05_variante` | `(variante)` | [A12 variantes_producto](DICCIONARIO-A.md#a12-variantes_producto) | `(id)` | 1..1 | 0..N |
| [B06](DICCIONARIO-B.md#b06-cotizaciones_proveedor) | `fk_b06_proveedor` | `(proveedor)` | [B01 proveedores](DICCIONARIO-B.md#b01-proveedores) | `(id)` | 1..1 | 0..N |
| [B07](DICCIONARIO-B.md#b07-detalles_cotizacion_proveedor) | `fk_b07_cotizacion` | `(cotizacion)` | [B06 cotizaciones_proveedor](DICCIONARIO-B.md#b06-cotizaciones_proveedor) | `(id)` | 1..1 | 0..N |
| [B07](DICCIONARIO-B.md#b07-detalles_cotizacion_proveedor) | `fk_b07_variante` | `(variante)` | [A12 variantes_producto](DICCIONARIO-A.md#a12-variantes_producto) | `(id)` | 1..1 | 0..N |
| [B08](DICCIONARIO-B.md#b08-evaluaciones_proveedor) | `fk_b08_proveedor` | `(proveedor)` | [B01 proveedores](DICCIONARIO-B.md#b01-proveedores) | `(id)` | 1..1 | 0..N |
| [B08](DICCIONARIO-B.md#b08-evaluaciones_proveedor) | `fk_b08_evaluador` | `(evaluador)` | [C31 usuarios](DICCIONARIO-C.md#c31-usuarios) | `(id)` | 1..1 | 0..N |
| [B09](DICCIONARIO-B.md#b09-documentos_proveedor) | `fk_b09_proveedor` | `(proveedor)` | [B01 proveedores](DICCIONARIO-B.md#b01-proveedores) | `(id)` | 1..1 | 0..N |
| [B10](DICCIONARIO-B.md#b10-condiciones_comerciales_proveedor) | `fk_b10_contrato` | `(contrato)` | [B04 contratos_proveedor](DICCIONARIO-B.md#b04-contratos_proveedor) | `(id)` | 1..1 | 0..N |
| [B11](DICCIONARIO-B.md#b11-solicitudes_compra) | `fk_b11_solicitante` | `(solicitante)` | [C31 usuarios](DICCIONARIO-C.md#c31-usuarios) | `(id)` | 1..1 | 0..N |
| [B12](DICCIONARIO-B.md#b12-detalles_solicitud_compra) | `fk_b12_solicitud` | `(solicitud)` | [B11 solicitudes_compra](DICCIONARIO-B.md#b11-solicitudes_compra) | `(id)` | 1..1 | 0..N |
| [B12](DICCIONARIO-B.md#b12-detalles_solicitud_compra) | `fk_b12_variante` | `(variante)` | [A12 variantes_producto](DICCIONARIO-A.md#a12-variantes_producto) | `(id)` | 1..1 | 0..N |
| [B13](DICCIONARIO-B.md#b13-ordenes_compra) | `fk_b13_proveedor` | `(proveedor)` | [B01 proveedores](DICCIONARIO-B.md#b01-proveedores) | `(id)` | 1..1 | 0..N |
| [B13](DICCIONARIO-B.md#b13-ordenes_compra) | `fk_b13_preparador` | `(preparador)` | [C31 usuarios](DICCIONARIO-C.md#c31-usuarios) | `(id)` | 1..1 | 0..N |
| [B14](DICCIONARIO-B.md#b14-detalles_orden_compra) | `fk_b14_revision` | `(revision)` | [B13 ordenes_compra](DICCIONARIO-B.md#b13-ordenes_compra) | `(id)` | 1..1 | 0..N |
| [B14](DICCIONARIO-B.md#b14-detalles_orden_compra) | `fk_b14_solicitud` | `(solicitud)` | [B12 detalles_solicitud_compra](DICCIONARIO-B.md#b12-detalles_solicitud_compra) | `(id)` | 0..1 | 0..N |
| [B14](DICCIONARIO-B.md#b14-detalles_orden_compra) | `fk_b14_variante_directa` | `(variante_directa)` | [A12 variantes_producto](DICCIONARIO-A.md#a12-variantes_producto) | `(id)` | 0..1 | 0..N |
| [B15](DICCIONARIO-B.md#b15-aprobaciones_compra) | `fk_b15_revision` | `(revision)` | [B13 ordenes_compra](DICCIONARIO-B.md#b13-ordenes_compra) | `(id)` | 1..1 | 0..N |
| [B15](DICCIONARIO-B.md#b15-aprobaciones_compra) | `fk_b15_aprobador` | `(aprobador)` | [C31 usuarios](DICCIONARIO-C.md#c31-usuarios) | `(id)` | 1..1 | 0..N |
| [B16](DICCIONARIO-B.md#b16-recepciones_compra) | `fk_b16_revision` | `(revision)` | [B13 ordenes_compra](DICCIONARIO-B.md#b13-ordenes_compra) | `(id)` | 1..1 | 0..N |
| [B17](DICCIONARIO-B.md#b17-detalles_recepcion) | `fk_b17_recepcion` | `(recepcion)` | [B16 recepciones_compra](DICCIONARIO-B.md#b16-recepciones_compra) | `(id)` | 1..1 | 0..N |
| [B17](DICCIONARIO-B.md#b17-detalles_recepcion) | `fk_b17_partida_orden` | `(partida_orden)` | [B14 detalles_orden_compra](DICCIONARIO-B.md#b14-detalles_orden_compra) | `(id)` | 1..1 | 0..N |
| [B18](DICCIONARIO-B.md#b18-partidas_factura_proveedor) | `fk_b18_documento` | `(documento)` | [B19 facturas_proveedor](DICCIONARIO-B.md#b19-facturas_proveedor) | `(id)` | 1..1 | 0..N |
| [B18](DICCIONARIO-B.md#b18-partidas_factura_proveedor) | `fk_b18_linea_original` | `(linea_original)` | [B18 partidas_factura_proveedor](DICCIONARIO-B.md#b18-partidas_factura_proveedor) | `(id)` | 0..1 | 0..N |
| [B18](DICCIONARIO-B.md#b18-partidas_factura_proveedor) | `fk_b18_detalle_devuelto` | `(detalle_devuelto)` | [B46 detalles_devolucion_proveedor](DICCIONARIO-B.md#b46-detalles_devolucion_proveedor) | `(id)` | 0..1 | 0..N |
| [B19](DICCIONARIO-B.md#b19-facturas_proveedor) | `fk_b19_proveedor` | `(proveedor)` | [B01 proveedores](DICCIONARIO-B.md#b01-proveedores) | `(id)` | 0..1 | 0..N |
| [B19](DICCIONARIO-B.md#b19-facturas_proveedor) | `fk_b19_factura_original` | `(factura_original)` | [B19 facturas_proveedor](DICCIONARIO-B.md#b19-facturas_proveedor) | `(id)` | 0..1 | 0..N |
| [B20](DICCIONARIO-B.md#b20-conciliaciones_factura_compra) | `fk_b20_autor` | `(autor)` | [C31 usuarios](DICCIONARIO-C.md#c31-usuarios) | `(id)` | 1..1 | 0..N |
| [B20](DICCIONARIO-B.md#b20-conciliaciones_factura_compra) | `fk_b20_partida_factura` | `(partida_factura)` | [B18 partidas_factura_proveedor](DICCIONARIO-B.md#b18-partidas_factura_proveedor) | `(id)` | 0..1 | 0..N |
| [B20](DICCIONARIO-B.md#b20-conciliaciones_factura_compra) | `fk_b20_detalle_recepcion` | `(detalle_recepcion)` | [B17 detalles_recepcion](DICCIONARIO-B.md#b17-detalles_recepcion) | `(id)` | 0..1 | 0..N |
| [B20](DICCIONARIO-B.md#b20-conciliaciones_factura_compra) | `fk_b20_aplicacion_original` | `(aplicacion_original)` | [B20 conciliaciones_factura_compra](DICCIONARIO-B.md#b20-conciliaciones_factura_compra) | `(id)` | 0..1 | 0..1 |
| [B20](DICCIONARIO-B.md#b20-conciliaciones_factura_compra) | `fk_b20_linea_correctiva` | `(linea_correctiva)` | [B18 partidas_factura_proveedor](DICCIONARIO-B.md#b18-partidas_factura_proveedor) | `(id)` | 0..1 | 0..N |
| [B21](DICCIONARIO-B.md#b21-almacenes) | `fk_b21_establecimiento` | `(establecimiento)` | [C01 sucursales](DICCIONARIO-C.md#c01-sucursales) | `(id)` | 1..1 | 0..N |
| [B22](DICCIONARIO-B.md#b22-zonas_almacen) | `fk_b22_almacen` | `(almacen)` | [B21 almacenes](DICCIONARIO-B.md#b21-almacenes) | `(id)` | 1..1 | 0..N |
| [B23](DICCIONARIO-B.md#b23-ubicaciones_almacen) | `fk_b23_zona` | `(zona)` | [B22 zonas_almacen](DICCIONARIO-B.md#b22-zonas_almacen) | `(id)` | 1..1 | 0..N |
| [B24](DICCIONARIO-B.md#b24-existencias_inventario) | `fk_b24_ubicacion` | `(ubicacion)` | [B23 ubicaciones_almacen](DICCIONARIO-B.md#b23-ubicaciones_almacen) | `(id)` | 1..1 | 0..N |
| [B24](DICCIONARIO-B.md#b24-existencias_inventario) | `fk_b24_variante` | `(variante)` | [A12 variantes_producto](DICCIONARIO-A.md#a12-variantes_producto) | `(id)` | 0..1 | 0..N |
| [B24](DICCIONARIO-B.md#b24-existencias_inventario) | `fk_b24_lote` | `(lote)` | [B25 lotes_inventario](DICCIONARIO-B.md#b25-lotes_inventario) | `(id)` | 0..1 | 0..N |
| [B25](DICCIONARIO-B.md#b25-lotes_inventario) | `fk_b25_variante` | `(variante)` | [A12 variantes_producto](DICCIONARIO-A.md#a12-variantes_producto) | `(id)` | 1..1 | 0..N |
| [B26](DICCIONARIO-B.md#b26-movimientos_inventario) | `fk_b26_envio` | `(envio)` | [B33 envios](DICCIONARIO-B.md#b33-envios) | `(id)` | 0..1 | 0..1 |
| [B26](DICCIONARIO-B.md#b26-movimientos_inventario) | `fk_b26_recepcion` | `(recepcion)` | [B16 recepciones_compra](DICCIONARIO-B.md#b16-recepciones_compra) | `(id)` | 0..1 | 0..1 |
| [B26](DICCIONARIO-B.md#b26-movimientos_inventario) | `fk_b26_venta_pos` | `(venta_pos)` | [A23 ventas](DICCIONARIO-A.md#a23-ventas) | `(id)` | 0..1 | 0..1 |
| [B26](DICCIONARIO-B.md#b26-movimientos_inventario) | `fk_b26_transferencia` | `(transferencia)` | [B31 transferencias_inventario](DICCIONARIO-B.md#b31-transferencias_inventario) | `(id)` | 0..1 | 0..N |
| [B26](DICCIONARIO-B.md#b26-movimientos_inventario) | `fk_b26_devolucion_cliente` | `(devolucion_cliente)` | [A46 devoluciones_venta](DICCIONARIO-A.md#a46-devoluciones_venta) | `(id)` | 0..1 | 0..N |
| [B26](DICCIONARIO-B.md#b26-movimientos_inventario) | `fk_b26_devolucion_proveedor` | `(devolucion_proveedor)` | [B45 devoluciones_proveedor](DICCIONARIO-B.md#b45-devoluciones_proveedor) | `(id)` | 0..1 | 0..N |
| [B26](DICCIONARIO-B.md#b26-movimientos_inventario) | `fk_b26_ajuste` | `(ajuste)` | [B30 ajustes_inventario](DICCIONARIO-B.md#b30-ajustes_inventario) | `(id)` | 0..1 | 0..1 |
| [B26](DICCIONARIO-B.md#b26-movimientos_inventario) | `fk_b26_merma_recuperada` | `(merma_recuperada)` | [B44 mermas_inventario](DICCIONARIO-B.md#b44-mermas_inventario) | `(id)` | 0..1 | 0..N |
| [B26](DICCIONARIO-B.md#b26-movimientos_inventario) | `fk_b26_movimiento_original` | `(movimiento_original)` | [B26 movimientos_inventario](DICCIONARIO-B.md#b26-movimientos_inventario) | `(id)` | 0..1 | 0..1 |
| [B27](DICCIONARIO-B.md#b27-detalles_movimiento_inventario) | `fk_b27_movimiento` | `(movimiento)` | [B26 movimientos_inventario](DICCIONARIO-B.md#b26-movimientos_inventario) | `(id)` | 0..1 | 0..N |
| [B27](DICCIONARIO-B.md#b27-detalles_movimiento_inventario) | `fk_b27_posicion` | `(posicion)` | [B24 existencias_inventario](DICCIONARIO-B.md#b24-existencias_inventario) | `(id)` | 0..1 | 0..N |
| [B27](DICCIONARIO-B.md#b27-detalles_movimiento_inventario) | `fk_b27_asignacion` | `(asignacion)` | [B50 partidas_paquete](DICCIONARIO-B.md#b50-partidas_paquete) | `(id)` | 0..1 | 0..N |
| [B27](DICCIONARIO-B.md#b27-detalles_movimiento_inventario) | `fk_b27_detalle_reserva` | `(detalle_reserva)` | [A37 detalles_reserva](DICCIONARIO-A.md#a37-detalles_reserva) | `(id)` | 0..1 | 0..N |
| [B27](DICCIONARIO-B.md#b27-detalles_movimiento_inventario) | `fk_b27_detalle_recepcion` | `(detalle_recepcion)` | [B17 detalles_recepcion](DICCIONARIO-B.md#b17-detalles_recepcion) | `(id)` | 0..1 | 0..N |
| [B27](DICCIONARIO-B.md#b27-detalles_movimiento_inventario) | `fk_b27_partida_venta` | `(partida_venta)` | [A24 detalles_venta](DICCIONARIO-A.md#a24-detalles_venta) | `(id)` | 0..1 | 0..N |
| [B27](DICCIONARIO-B.md#b27-detalles_movimiento_inventario) | `fk_b27_partida_transferencia` | `(partida_transferencia)` | [B32 detalles_transferencia](DICCIONARIO-B.md#b32-detalles_transferencia) | `(id)` | 0..1 | 0..N |
| [B27](DICCIONARIO-B.md#b27-detalles_movimiento_inventario) | `fk_b27_tramo_salida` | `(tramo_salida)` | [B27 detalles_movimiento_inventario](DICCIONARIO-B.md#b27-detalles_movimiento_inventario) | `(id)` | 0..1 | 0..N |
| [B27](DICCIONARIO-B.md#b27-detalles_movimiento_inventario) | `fk_b27_detalle_devolucion_cliente` | `(detalle_devolucion_cliente)` | [A47 detalles_devolucion](DICCIONARIO-A.md#a47-detalles_devolucion) | `(id)` | 0..1 | 0..N |
| [B27](DICCIONARIO-B.md#b27-detalles_movimiento_inventario) | `fk_b27_detalle_devolucion_proveedor` | `(detalle_devolucion_proveedor)` | [B46 detalles_devolucion_proveedor](DICCIONARIO-B.md#b46-detalles_devolucion_proveedor) | `(id)` | 0..1 | 0..N |
| [B27](DICCIONARIO-B.md#b27-detalles_movimiento_inventario) | `fk_b27_tramo_original` | `(tramo_original)` | [B27 detalles_movimiento_inventario](DICCIONARIO-B.md#b27-detalles_movimiento_inventario) | `(id)` | 0..1 | 0..1 |
| [B28](DICCIONARIO-B.md#b28-conteos_fisicos) | `fk_b28_almacen` | `(almacen)` | [B21 almacenes](DICCIONARIO-B.md#b21-almacenes) | `(id)` | 1..1 | 0..N |
| [B29](DICCIONARIO-B.md#b29-detalles_conteo_fisico) | `fk_b29_conteo` | `(conteo)` | [B28 conteos_fisicos](DICCIONARIO-B.md#b28-conteos_fisicos) | `(id)` | 1..1 | 0..N |
| [B29](DICCIONARIO-B.md#b29-detalles_conteo_fisico) | `fk_b29_posicion` | `(posicion)` | [B24 existencias_inventario](DICCIONARIO-B.md#b24-existencias_inventario) | `(id)` | 1..1 | 0..N |
| [B30](DICCIONARIO-B.md#b30-ajustes_inventario) | `fk_b30_aprobacion` | `(aprobacion)` | [C44 aprobaciones_administrativas](DICCIONARIO-C.md#c44-aprobaciones_administrativas) | `(id)` | 0..1 | 0..1 |
| [B30](DICCIONARIO-B.md#b30-ajustes_inventario) | `fk_b30_merma` | `(merma)` | [B44 mermas_inventario](DICCIONARIO-B.md#b44-mermas_inventario) | `(id)` | 0..1 | 0..1 |
| [B31](DICCIONARIO-B.md#b31-transferencias_inventario) | `fk_b31_almacen_origen` | `(almacen_origen)` | [B21 almacenes](DICCIONARIO-B.md#b21-almacenes) | `(id)` | 1..1 | 0..N |
| [B31](DICCIONARIO-B.md#b31-transferencias_inventario) | `fk_b31_almacen_destino` | `(almacen_destino)` | [B21 almacenes](DICCIONARIO-B.md#b21-almacenes) | `(id)` | 1..1 | 0..N |
| [B32](DICCIONARIO-B.md#b32-detalles_transferencia) | `fk_b32_transferencia` | `(transferencia)` | [B31 transferencias_inventario](DICCIONARIO-B.md#b31-transferencias_inventario) | `(id)` | 1..1 | 0..N |
| [B32](DICCIONARIO-B.md#b32-detalles_transferencia) | `fk_b32_variante` | `(variante)` | [A12 variantes_producto](DICCIONARIO-A.md#a12-variantes_producto) | `(id)` | 1..1 | 0..N |
| [B33](DICCIONARIO-B.md#b33-envios) | `fk_b33_pedido` | `(pedido)` | [A33 pedidos_online](DICCIONARIO-A.md#a33-pedidos_online) | `(id)` | 0..1 | 0..N |
| [B33](DICCIONARIO-B.md#b33-envios) | `fk_b33_asignacion_transporte` | `(asignacion_transporte)` | [B39 asignaciones_transporte](DICCIONARIO-B.md#b39-asignaciones_transporte) | `(id)` | 0..1 | 0..N |
| [B34](DICCIONARIO-B.md#b34-paquetes_envio) | `fk_b34_envio` | `(envio)` | [B33 envios](DICCIONARIO-B.md#b33-envios) | `(id)` | 1..1 | 0..N |
| [B36](DICCIONARIO-B.md#b36-paradas_ruta) | `fk_b36_ruta` | `(ruta)` | [B35 rutas_distribucion](DICCIONARIO-B.md#b35-rutas_distribucion) | `(id)` | 1..1 | 0..N |
| [B36](DICCIONARIO-B.md#b36-paradas_ruta) | `fk_b36_establecimiento` | `(establecimiento)` | [C01 sucursales](DICCIONARIO-C.md#c01-sucursales) | `(id)` | 0..1 | 0..N |
| [B38](DICCIONARIO-B.md#b38-conductores) | `fk_b38_empleado` | `(empleado)` | [C11 empleados](DICCIONARIO-C.md#c11-empleados) | `(id)` | 1..1 | 0..1 |
| [B39](DICCIONARIO-B.md#b39-asignaciones_transporte) | `fk_b39_ruta` | `(ruta)` | [B35 rutas_distribucion](DICCIONARIO-B.md#b35-rutas_distribucion) | `(id)` | 1..1 | 0..N |
| [B39](DICCIONARIO-B.md#b39-asignaciones_transporte) | `fk_b39_vehiculo` | `(vehiculo)` | [B37 vehiculos](DICCIONARIO-B.md#b37-vehiculos) | `(id)` | 1..1 | 0..N |
| [B39](DICCIONARIO-B.md#b39-asignaciones_transporte) | `fk_b39_conductor` | `(conductor)` | [B38 conductores](DICCIONARIO-B.md#b38-conductores) | `(id)` | 1..1 | 0..N |
| [B40](DICCIONARIO-B.md#b40-seguimientos_envio) | `fk_b40_envio` | `(envio)` | [B33 envios](DICCIONARIO-B.md#b33-envios) | `(id)` | 0..1 | 0..N |
| [B40](DICCIONARIO-B.md#b40-seguimientos_envio) | `fk_b40_paquete` | `(paquete)` | [B34 paquetes_envio](DICCIONARIO-B.md#b34-paquetes_envio) | `(id)` | 0..1 | 0..N |
| [B40](DICCIONARIO-B.md#b40-seguimientos_envio) | `fk_b40_aprobacion_correccion` | `(aprobacion_correccion)` | [C44 aprobaciones_administrativas](DICCIONARIO-C.md#c44-aprobaciones_administrativas) | `(id)` | 0..1 | 0..1 |
| [B41](DICCIONARIO-B.md#b41-inspecciones_calidad) | `fk_b41_inspector` | `(inspector)` | [C31 usuarios](DICCIONARIO-C.md#c31-usuarios) | `(id)` | 1..1 | 0..N |
| [B41](DICCIONARIO-B.md#b41-inspecciones_calidad) | `fk_b41_recepcion` | `(recepcion)` | [B16 recepciones_compra](DICCIONARIO-B.md#b16-recepciones_compra) | `(id)` | 0..1 | 0..N |
| [B41](DICCIONARIO-B.md#b41-inspecciones_calidad) | `fk_b41_devolucion` | `(devolucion)` | [A46 devoluciones_venta](DICCIONARIO-A.md#a46-devoluciones_venta) | `(id)` | 0..1 | 0..N |
| [B41](DICCIONARIO-B.md#b41-inspecciones_calidad) | `fk_b41_posicion` | `(posicion)` | [B24 existencias_inventario](DICCIONARIO-B.md#b24-existencias_inventario) | `(id)` | 0..1 | 0..N |
| [B42](DICCIONARIO-B.md#b42-detalles_inspeccion) | `fk_b42_inspeccion` | `(inspeccion)` | [B41 inspecciones_calidad](DICCIONARIO-B.md#b41-inspecciones_calidad) | `(id)` | 1..1 | 0..N |
| [B42](DICCIONARIO-B.md#b42-detalles_inspeccion) | `fk_b42_detalle_recepcion` | `(detalle_recepcion)` | [B17 detalles_recepcion](DICCIONARIO-B.md#b17-detalles_recepcion) | `(id)` | 0..1 | 0..N |
| [B42](DICCIONARIO-B.md#b42-detalles_inspeccion) | `fk_b42_detalle_devolucion` | `(detalle_devolucion)` | [A47 detalles_devolucion](DICCIONARIO-A.md#a47-detalles_devolucion) | `(id)` | 0..1 | 0..N |
| [B43](DICCIONARIO-B.md#b43-incidencias_inventario) | `fk_b43_autor` | `(autor)` | [C31 usuarios](DICCIONARIO-C.md#c31-usuarios) | `(id)` | 1..1 | 0..N |
| [B43](DICCIONARIO-B.md#b43-incidencias_inventario) | `fk_b43_recepcion` | `(recepcion)` | [B16 recepciones_compra](DICCIONARIO-B.md#b16-recepciones_compra) | `(id)` | 0..1 | 0..N |
| [B43](DICCIONARIO-B.md#b43-incidencias_inventario) | `fk_b43_detalle_recepcion` | `(detalle_recepcion)` | [B17 detalles_recepcion](DICCIONARIO-B.md#b17-detalles_recepcion) | `(id)` | 0..1 | 0..N |
| [B43](DICCIONARIO-B.md#b43-incidencias_inventario) | `fk_b43_posicion` | `(posicion)` | [B24 existencias_inventario](DICCIONARIO-B.md#b24-existencias_inventario) | `(id)` | 0..1 | 0..N |
| [B43](DICCIONARIO-B.md#b43-incidencias_inventario) | `fk_b43_conteo` | `(conteo)` | [B29 detalles_conteo_fisico](DICCIONARIO-B.md#b29-detalles_conteo_fisico) | `(id)` | 0..1 | 0..N |
| [B43](DICCIONARIO-B.md#b43-incidencias_inventario) | `fk_b43_inspeccion` | `(inspeccion)` | [B42 detalles_inspeccion](DICCIONARIO-B.md#b42-detalles_inspeccion) | `(id)` | 0..1 | 0..N |
| [B43](DICCIONARIO-B.md#b43-incidencias_inventario) | `fk_b43_tramo` | `(tramo)` | [B27 detalles_movimiento_inventario](DICCIONARIO-B.md#b27-detalles_movimiento_inventario) | `(id)` | 0..1 | 0..N |
| [B44](DICCIONARIO-B.md#b44-mermas_inventario) | `fk_b44_aprobacion` | `(aprobacion)` | [C44 aprobaciones_administrativas](DICCIONARIO-C.md#c44-aprobaciones_administrativas) | `(id)` | 1..1 | 0..1 |
| [B45](DICCIONARIO-B.md#b45-devoluciones_proveedor) | `fk_b45_proveedor` | `(proveedor)` | [B01 proveedores](DICCIONARIO-B.md#b01-proveedores) | `(id)` | 1..1 | 0..N |
| [B46](DICCIONARIO-B.md#b46-detalles_devolucion_proveedor) | `fk_b46_devolucion` | `(devolucion)` | [B45 devoluciones_proveedor](DICCIONARIO-B.md#b45-devoluciones_proveedor) | `(id)` | 1..1 | 0..N |
| [B46](DICCIONARIO-B.md#b46-detalles_devolucion_proveedor) | `fk_b46_recepcion` | `(recepcion)` | [B17 detalles_recepcion](DICCIONARIO-B.md#b17-detalles_recepcion) | `(id)` | 1..1 | 0..N |
| [B47](DICCIONARIO-B.md#b47-ordenes_reposicion) | `fk_b47_almacen_destino` | `(almacen_destino)` | [B21 almacenes](DICCIONARIO-B.md#b21-almacenes) | `(id)` | 1..1 | 0..N |
| [B48](DICCIONARIO-B.md#b48-detalles_reposicion) | `fk_b48_reposicion` | `(reposicion)` | [B47 ordenes_reposicion](DICCIONARIO-B.md#b47-ordenes_reposicion) | `(id)` | 1..1 | 0..N |
| [B48](DICCIONARIO-B.md#b48-detalles_reposicion) | `fk_b48_variante` | `(variante)` | [A12 variantes_producto](DICCIONARIO-A.md#a12-variantes_producto) | `(id)` | 1..1 | 0..N |
| [B49](DICCIONARIO-B.md#b49-mantenimientos_almacen) | `fk_b49_almacen` | `(almacen)` | [B21 almacenes](DICCIONARIO-B.md#b21-almacenes) | `(id)` | 1..1 | 0..N |
| [B50](DICCIONARIO-B.md#b50-partidas_paquete) | `fk_b50_paquete` | `(paquete)` | [B34 paquetes_envio](DICCIONARIO-B.md#b34-paquetes_envio) | `(id)` | 1..1 | 0..N |
| [B50](DICCIONARIO-B.md#b50-partidas_paquete) | `fk_b50_partida` | `(partida)` | [A34 detalles_pedido](DICCIONARIO-A.md#a34-detalles_pedido) | `(id)` | 1..1 | 0..N |

## Referencias de Administración

| Hija | FK | Origen | Padre | Destino | Padres por hija | Hijas por padre |
| --- | --- | --- | --- | --- | --- | --- |
| [C03](DICCIONARIO-C.md#c03-areas_sucursal) | `fk_c03_establecimiento` | `(establecimiento)` | [C01 sucursales](DICCIONARIO-C.md#c01-sucursales) | `(id)` | 1..1 | 0..N |
| [C03](DICCIONARIO-C.md#c03-areas_sucursal) | `fk_c03_departamento` | `(departamento)` | [C02 departamentos_organizacionales](DICCIONARIO-C.md#c02-departamentos_organizacionales) | `(id)` | 1..1 | 0..N |
| [C05](DICCIONARIO-C.md#c05-asignaciones_puesto) | `fk_c05_empleado` | `(empleado)` | [C11 empleados](DICCIONARIO-C.md#c11-empleados) | `(id)` | 1..1 | 0..N |
| [C05](DICCIONARIO-C.md#c05-asignaciones_puesto) | `fk_c05_puesto` | `(puesto)` | [C04 puestos_trabajo](DICCIONARIO-C.md#c04-puestos_trabajo) | `(id)` | 1..1 | 0..N |
| [C05](DICCIONARIO-C.md#c05-asignaciones_puesto) | `fk_c05_area` | `(area)` | [C03 areas_sucursal](DICCIONARIO-C.md#c03-areas_sucursal) | `(id)` | 1..1 | 0..N |
| [C06](DICCIONARIO-C.md#c06-horarios_sucursal) | `fk_c06_establecimiento` | `(establecimiento)` | [C01 sucursales](DICCIONARIO-C.md#c01-sucursales) | `(id)` | 1..1 | 0..N |
| [C07](DICCIONARIO-C.md#c07-calendarios_operativos) | `fk_c07_establecimiento` | `(establecimiento)` | [C01 sucursales](DICCIONARIO-C.md#c01-sucursales) | `(id)` | 1..1 | 0..N |
| [C09](DICCIONARIO-C.md#c09-asignaciones_centro_costo) | `fk_c09_centro` | `(centro)` | [C08 centros_costo](DICCIONARIO-C.md#c08-centros_costo) | `(id)` | 1..1 | 0..N |
| [C09](DICCIONARIO-C.md#c09-asignaciones_centro_costo) | `fk_c09_area` | `(area)` | [C03 areas_sucursal](DICCIONARIO-C.md#c03-areas_sucursal) | `(id)` | 1..1 | 0..N |
| [C10](DICCIONARIO-C.md#c10-activos_sucursal) | `fk_c10_establecimiento` | `(establecimiento)` | [C01 sucursales](DICCIONARIO-C.md#c01-sucursales) | `(id)` | 1..1 | 0..N |
| [C12](DICCIONARIO-C.md#c12-contratos_laborales) | `fk_c12_empleado` | `(empleado)` | [C11 empleados](DICCIONARIO-C.md#c11-empleados) | `(id)` | 1..1 | 0..N |
| [C13](DICCIONARIO-C.md#c13-turnos_empleado) | `fk_c13_empleado` | `(empleado)` | [C11 empleados](DICCIONARIO-C.md#c11-empleados) | `(id)` | 1..1 | 0..N |
| [C13](DICCIONARIO-C.md#c13-turnos_empleado) | `fk_c13_area` | `(area)` | [C03 areas_sucursal](DICCIONARIO-C.md#c03-areas_sucursal) | `(id)` | 1..1 | 0..N |
| [C14](DICCIONARIO-C.md#c14-asistencias) | `fk_c14_turno` | `(turno)` | [C13 turnos_empleado](DICCIONARIO-C.md#c13-turnos_empleado) | `(id)` | 1..1 | 0..N |
| [C15](DICCIONARIO-C.md#c15-ausencias) | `fk_c15_empleado` | `(empleado)` | [C11 empleados](DICCIONARIO-C.md#c11-empleados) | `(id)` | 1..1 | 0..N |
| [C16](DICCIONARIO-C.md#c16-solicitudes_vacaciones) | `fk_c16_empleado` | `(empleado)` | [C11 empleados](DICCIONARIO-C.md#c11-empleados) | `(id)` | 1..1 | 0..N |
| [C18](DICCIONARIO-C.md#c18-recibos_nomina) | `fk_c18_empleado` | `(empleado)` | [C11 empleados](DICCIONARIO-C.md#c11-empleados) | `(id)` | 1..1 | 0..N |
| [C18](DICCIONARIO-C.md#c18-recibos_nomina) | `fk_c18_periodo` | `(periodo)` | [C17 periodos_nomina](DICCIONARIO-C.md#c17-periodos_nomina) | `(id)` | 1..1 | 0..N |
| [C20](DICCIONARIO-C.md#c20-detalles_recibo_nomina) | `fk_c20_recibo` | `(recibo)` | [C18 recibos_nomina](DICCIONARIO-C.md#c18-recibos_nomina) | `(id)` | 1..1 | 0..N |
| [C20](DICCIONARIO-C.md#c20-detalles_recibo_nomina) | `fk_c20_concepto` | `(concepto)` | [C19 conceptos_nomina](DICCIONARIO-C.md#c19-conceptos_nomina) | `(id)` | 1..1 | 0..N |
| [C21](DICCIONARIO-C.md#c21-cuentas_contables) | `fk_c21_padre` | `(padre)` | [C21 cuentas_contables](DICCIONARIO-C.md#c21-cuentas_contables) | `(id)` | 0..1 | 0..N |
| [C22](DICCIONARIO-C.md#c22-polizas_contables) | `fk_c22_venta` | `(venta)` | [A23 ventas](DICCIONARIO-A.md#a23-ventas) | `(id)` | 0..1 | 0..N |
| [C22](DICCIONARIO-C.md#c22-polizas_contables) | `fk_c22_factura` | `(factura)` | [B19 facturas_proveedor](DICCIONARIO-B.md#b19-facturas_proveedor) | `(id)` | 0..1 | 0..N |
| [C22](DICCIONARIO-C.md#c22-polizas_contables) | `fk_c22_poliza_original` | `(poliza_original)` | [C22 polizas_contables](DICCIONARIO-C.md#c22-polizas_contables) | `(id)` | 0..1 | 0..N |
| [C23](DICCIONARIO-C.md#c23-movimientos_poliza) | `fk_c23_poliza` | `(poliza)` | [C22 polizas_contables](DICCIONARIO-C.md#c22-polizas_contables) | `(id)` | 1..1 | 0..N |
| [C23](DICCIONARIO-C.md#c23-movimientos_poliza) | `fk_c23_cuenta` | `(cuenta)` | [C21 cuentas_contables](DICCIONARIO-C.md#c21-cuentas_contables) | `(id)` | 1..1 | 0..N |
| [C26](DICCIONARIO-C.md#c26-movimientos_bancarios) | `fk_c26_cuenta` | `(cuenta)` | [C25 cuentas_bancarias_empresa](DICCIONARIO-C.md#c25-cuentas_bancarias_empresa) | `(id)` | 0..1 | 0..N |
| [C26](DICCIONARIO-C.md#c26-movimientos_bancarios) | `fk_c26_por_pagar` | `(por_pagar)` | [C27 cuentas_por_pagar](DICCIONARIO-C.md#c27-cuentas_por_pagar) | `(id)` | 0..1 | 0..N |
| [C26](DICCIONARIO-C.md#c26-movimientos_bancarios) | `fk_c26_por_cobrar` | `(por_cobrar)` | [C28 cuentas_por_cobrar](DICCIONARIO-C.md#c28-cuentas_por_cobrar) | `(id)` | 0..1 | 0..N |
| [C26](DICCIONARIO-C.md#c26-movimientos_bancarios) | `fk_c26_movimiento_original` | `(movimiento_original)` | [C26 movimientos_bancarios](DICCIONARIO-C.md#c26-movimientos_bancarios) | `(id)` | 0..1 | 0..1 |
| [C27](DICCIONARIO-C.md#c27-cuentas_por_pagar) | `fk_c27_factura` | `(factura)` | [B19 facturas_proveedor](DICCIONARIO-B.md#b19-facturas_proveedor) | `(id)` | 0..1 | 0..1 |
| [C28](DICCIONARIO-C.md#c28-cuentas_por_cobrar) | `fk_c28_nota_credito` | `(nota_credito)` | [B19 facturas_proveedor](DICCIONARIO-B.md#b19-facturas_proveedor) | `(id)` | 0..1 | 0..1 |
| [C29](DICCIONARIO-C.md#c29-presupuestos) | `fk_c29_periodo` | `(periodo)` | [C24 periodos_contables](DICCIONARIO-C.md#c24-periodos_contables) | `(id)` | 1..1 | 0..N |
| [C30](DICCIONARIO-C.md#c30-partidas_presupuesto) | `fk_c30_presupuesto` | `(presupuesto)` | [C29 presupuestos](DICCIONARIO-C.md#c29-presupuestos) | `(id)` | 1..1 | 0..N |
| [C30](DICCIONARIO-C.md#c30-partidas_presupuesto) | `fk_c30_centro` | `(centro)` | [C08 centros_costo](DICCIONARIO-C.md#c08-centros_costo) | `(id)` | 1..1 | 0..N |
| [C30](DICCIONARIO-C.md#c30-partidas_presupuesto) | `fk_c30_cuenta` | `(cuenta)` | [C21 cuentas_contables](DICCIONARIO-C.md#c21-cuentas_contables) | `(id)` | 1..1 | 0..N |
| [C31](DICCIONARIO-C.md#c31-usuarios) | `fk_c31_cliente` | `(cliente)` | [A01 clientes](DICCIONARIO-A.md#a01-clientes) | `(id)` | 0..1 | 0..1 |
| [C31](DICCIONARIO-C.md#c31-usuarios) | `fk_c31_empleado` | `(empleado)` | [C11 empleados](DICCIONARIO-C.md#c11-empleados) | `(id)` | 0..1 | 0..1 |
| [C34](DICCIONARIO-C.md#c34-usuarios_roles) | `fk_c34_usuario` | `(usuario)` | [C31 usuarios](DICCIONARIO-C.md#c31-usuarios) | `(id)` | 1..1 | 0..N |
| [C34](DICCIONARIO-C.md#c34-usuarios_roles) | `fk_c34_rol` | `(rol)` | [C32 roles](DICCIONARIO-C.md#c32-roles) | `(id)` | 1..1 | 0..N |
| [C35](DICCIONARIO-C.md#c35-roles_permisos) | `fk_c35_rol` | `(rol)` | [C32 roles](DICCIONARIO-C.md#c32-roles) | `(id)` | 1..1 | 0..N |
| [C35](DICCIONARIO-C.md#c35-roles_permisos) | `fk_c35_permiso` | `(permiso)` | [C33 permisos](DICCIONARIO-C.md#c33-permisos) | `(id)` | 1..1 | 0..N |
| [C36](DICCIONARIO-C.md#c36-sesiones_usuario) | `fk_c36_usuario` | `(usuario)` | [C31 usuarios](DICCIONARIO-C.md#c31-usuarios) | `(id)` | 1..1 | 0..N |
| [C37](DICCIONARIO-C.md#c37-intentos_acceso) | `fk_c37_usuario` | `(usuario)` | [C31 usuarios](DICCIONARIO-C.md#c31-usuarios) | `(id)` | 0..1 | 0..N |
| [C38](DICCIONARIO-C.md#c38-factores_autenticacion) | `fk_c38_usuario` | `(usuario)` | [C31 usuarios](DICCIONARIO-C.md#c31-usuarios) | `(id)` | 1..1 | 0..N |
| [C39](DICCIONARIO-C.md#c39-tokens_recuperacion) | `fk_c39_usuario` | `(usuario)` | [C31 usuarios](DICCIONARIO-C.md#c31-usuarios) | `(id)` | 1..1 | 0..N |
| [C40](DICCIONARIO-C.md#c40-bitacoras_acceso) | `fk_c40_usuario` | `(usuario)` | [C31 usuarios](DICCIONARIO-C.md#c31-usuarios) | `(id)` | 0..1 | 0..N |
| [C41](DICCIONARIO-C.md#c41-eventos_auditoria) | `fk_c41_actor` | `(actor)` | [C31 usuarios](DICCIONARIO-C.md#c31-usuarios) | `(id)` | 0..1 | 0..N |
| [C41](DICCIONARIO-C.md#c41-eventos_auditoria) | `fk_c41_incidente` | `(incidente)` | [C47 incidentes_seguridad](DICCIONARIO-C.md#c47-incidentes_seguridad) | `(id)` | 0..1 | 0..N |
| [C41](DICCIONARIO-C.md#c41-eventos_auditoria) | `fk_c41_evidencia` | `(evidencia)` | [C41 eventos_auditoria](DICCIONARIO-C.md#c41-eventos_auditoria) | `(id)` | 0..1 | 0..N |
| [C41](DICCIONARIO-C.md#c41-eventos_auditoria) | `fk_c41_revision_compra` | `(revision_compra)` | [B13 ordenes_compra](DICCIONARIO-B.md#b13-ordenes_compra) | `(id)` | 0..1 | 0..N |
| [C41](DICCIONARIO-C.md#c41-eventos_auditoria) | `fk_c41_movimiento_inventario` | `(movimiento_inventario)` | [B26 movimientos_inventario](DICCIONARIO-B.md#b26-movimientos_inventario) | `(id)` | 0..1 | 0..N |
| [C41](DICCIONARIO-C.md#c41-eventos_auditoria) | `fk_c41_poliza` | `(poliza)` | [C22 polizas_contables](DICCIONARIO-C.md#c22-polizas_contables) | `(id)` | 0..1 | 0..N |
| [C42](DICCIONARIO-C.md#c42-cambios_datos_auditados) | `fk_c42_evento` | `(evento)` | [C41 eventos_auditoria](DICCIONARIO-C.md#c41-eventos_auditoria) | `(id)` | 1..1 | 0..N |
| [C43](DICCIONARIO-C.md#c43-solicitudes_autorizacion) | `fk_c43_solicitante` | `(solicitante)` | [C31 usuarios](DICCIONARIO-C.md#c31-usuarios) | `(id)` | 1..1 | 0..N |
| [C43](DICCIONARIO-C.md#c43-solicitudes_autorizacion) | `fk_c43_posicion` | `(posicion)` | [B24 existencias_inventario](DICCIONARIO-B.md#b24-existencias_inventario) | `(id)` | 0..1 | 0..N |
| [C43](DICCIONARIO-C.md#c43-solicitudes_autorizacion) | `fk_c43_detalle_conteo` | `(detalle_conteo)` | [B29 detalles_conteo_fisico](DICCIONARIO-B.md#b29-detalles_conteo_fisico) | `(id)` | 0..1 | 0..N |
| [C43](DICCIONARIO-C.md#c43-solicitudes_autorizacion) | `fk_c43_tramo_salida` | `(tramo_salida)` | [B27 detalles_movimiento_inventario](DICCIONARIO-B.md#b27-detalles_movimiento_inventario) | `(id)` | 0..1 | 0..N |
| [C43](DICCIONARIO-C.md#c43-solicitudes_autorizacion) | `fk_c43_exito_entrega` | `(exito_entrega)` | [B40 seguimientos_envio](DICCIONARIO-B.md#b40-seguimientos_envio) | `(id)` | 0..1 | 0..N |
| [C44](DICCIONARIO-C.md#c44-aprobaciones_administrativas) | `fk_c44_solicitud` | `(solicitud)` | [C43 solicitudes_autorizacion](DICCIONARIO-C.md#c43-solicitudes_autorizacion) | `(id)` | 1..1 | 0..N |
| [C44](DICCIONARIO-C.md#c44-aprobaciones_administrativas) | `fk_c44_aprobador` | `(aprobador)` | [C31 usuarios](DICCIONARIO-C.md#c31-usuarios) | `(id)` | 1..1 | 0..N |
| [C46](DICCIONARIO-C.md#c46-versiones_documento) | `fk_c46_documento` | `(documento)` | [C45 documentos_corporativos](DICCIONARIO-C.md#c45-documentos_corporativos) | `(id)` | 1..1 | 0..N |
| [C46](DICCIONARIO-C.md#c46-versiones_documento) | `fk_c46_publicador` | `(publicador)` | [C31 usuarios](DICCIONARIO-C.md#c31-usuarios) | `(id)` | 0..1 | 0..N |
| [C47](DICCIONARIO-C.md#c47-incidentes_seguridad) | `fk_c47_reportante` | `(reportante)` | [C31 usuarios](DICCIONARIO-C.md#c31-usuarios) | `(id)` | 0..1 | 0..N |
| [C48](DICCIONARIO-C.md#c48-acciones_correctivas) | `fk_c48_incidente` | `(incidente)` | [C47 incidentes_seguridad](DICCIONARIO-C.md#c47-incidentes_seguridad) | `(id)` | 1..1 | 0..N |
| [C48](DICCIONARIO-C.md#c48-acciones_correctivas) | `fk_c48_responsable` | `(responsable)` | [C31 usuarios](DICCIONARIO-C.md#c31-usuarios) | `(id)` | 1..1 | 0..N |
| [C50](DICCIONARIO-C.md#c50-destinatarios_notificacion) | `fk_c50_notificacion` | `(notificacion)` | [C49 notificaciones_sistema](DICCIONARIO-C.md#c49-notificaciones_sistema) | `(id)` | 1..1 | 0..N |
| [C50](DICCIONARIO-C.md#c50-destinatarios_notificacion) | `fk_c50_usuario` | `(usuario)` | [C31 usuarios](DICCIONARIO-C.md#c31-usuarios) | `(id)` | 1..1 | 0..N |
