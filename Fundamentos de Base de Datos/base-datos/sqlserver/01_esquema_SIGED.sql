-- SIGED | SQL Server | Esquema estructural A01-C50.
-- Ejecutar en una base nueva y vacía. El script no elimina objetos.
-- Las reglas transaccionales y los alcances pendientes se documentan en base-datos/README.md.
SET XACT_ABORT ON;
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET ARITHABORT ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET NUMERIC_ROUNDABORT OFF;
BEGIN TRANSACTION;
IF EXISTS (SELECT 1 FROM sys.tables WHERE schema_id IN (SCHEMA_ID('dbo'), SCHEMA_ID('siged')))
    THROW 51022, 'Ejecute el esquema en una base nueva y vacia', 1;

-- A01
CREATE TABLE dbo.clientes (
    id bigint IDENTITY(1,1) NOT NULL,
    codigo varchar(40) COLLATE Latin1_General_100_BIN2 NOT NULL,
    nombre nvarchar(160) NOT NULL,
    registrado datetimeoffset(6) NOT NULL,
    CONSTRAINT pk_a01 PRIMARY KEY (id),
    CONSTRAINT ck_a01_1 CHECK (id > 0)
);

-- A02
CREATE TABLE dbo.direcciones_cliente (
    id bigint IDENTITY(1,1) NOT NULL,
    cliente bigint NOT NULL,
    alias varchar(40) COLLATE Latin1_General_100_BIN2 NOT NULL,
    linea_1 nvarchar(160) NOT NULL,
    localidad nvarchar(100) NOT NULL,
    codigo_postal varchar(12) COLLATE Latin1_General_100_BIN2 NOT NULL,
    referencia nvarchar(160) NULL,
    CONSTRAINT pk_a02 PRIMARY KEY (id),
    CONSTRAINT ck_a02_1 CHECK (id > 0),
    CONSTRAINT ck_a02_2 CHECK (cliente > 0)
);

-- A03
CREATE TABLE dbo.contactos_cliente (
    id bigint IDENTITY(1,1) NOT NULL,
    cliente bigint NOT NULL,
    tipo varchar(24) COLLATE Latin1_General_100_BIN2 NOT NULL,
    valor nvarchar(160) NOT NULL,
    verificado_en datetimeoffset(6) NULL,
    CONSTRAINT pk_a03 PRIMARY KEY (id),
    CONSTRAINT ck_a03_1 CHECK (id > 0),
    CONSTRAINT ck_a03_2 CHECK (cliente > 0)
);

-- A04
CREATE TABLE dbo.segmentos_cliente (
    id bigint IDENTITY(1,1) NOT NULL,
    codigo varchar(40) COLLATE Latin1_General_100_BIN2 NOT NULL,
    descripcion nvarchar(120) NOT NULL,
    CONSTRAINT pk_a04 PRIMARY KEY (id),
    CONSTRAINT ck_a04_1 CHECK (id > 0)
);

-- A05
CREATE TABLE dbo.clientes_segmentos (
    id bigint IDENTITY(1,1) NOT NULL,
    cliente bigint NOT NULL,
    segmento bigint NOT NULL,
    desde datetimeoffset(6) NOT NULL,
    hasta datetimeoffset(6) NULL,
    CONSTRAINT pk_a05 PRIMARY KEY (id),
    CONSTRAINT ck_a05_1 CHECK (id > 0),
    CONSTRAINT ck_a05_2 CHECK (cliente > 0),
    CONSTRAINT ck_a05_3 CHECK (segmento > 0)
);

-- A06
CREATE TABLE dbo.cuentas_cliente (
    id bigint IDENTITY(1,1) NOT NULL,
    cliente bigint NOT NULL,
    programa bigint NULL,
    afiliada_en datetimeoffset(6) NULL,
    CONSTRAINT pk_a06 PRIMARY KEY (id),
    CONSTRAINT ck_a06_1 CHECK (id > 0),
    CONSTRAINT ck_a06_2 CHECK (cliente > 0),
    CONSTRAINT ck_a06_3 CHECK (programa > 0),
    CONSTRAINT ck_a06_4 CHECK ((programa IS NULL AND afiliada_en IS NULL) OR (programa IS NOT NULL AND afiliada_en IS NOT NULL))
);

-- A07
CREATE TABLE dbo.consentimientos_cliente (
    id bigint IDENTITY(1,1) NOT NULL,
    cliente bigint NOT NULL,
    finalidad varchar(40) COLLATE Latin1_General_100_BIN2 NOT NULL,
    decision varchar(24) COLLATE Latin1_General_100_BIN2 NOT NULL,
    otorgado_en datetimeoffset(6) NOT NULL,
    version_aviso varchar(40) COLLATE Latin1_General_100_BIN2 NOT NULL,
    CONSTRAINT pk_a07 PRIMARY KEY (id),
    CONSTRAINT ck_a07_1 CHECK (id > 0),
    CONSTRAINT ck_a07_2 CHECK (cliente > 0)
);

-- A08
CREATE TABLE dbo.solicitudes_datos_personales (
    id bigint IDENTITY(1,1) NOT NULL,
    cliente bigint NOT NULL,
    folio varchar(40) COLLATE Latin1_General_100_BIN2 NOT NULL,
    tipo varchar(24) COLLATE Latin1_General_100_BIN2 NOT NULL,
    recibida_en datetimeoffset(6) NOT NULL,
    estado varchar(24) COLLATE Latin1_General_100_BIN2 NOT NULL,
    CONSTRAINT pk_a08 PRIMARY KEY (id),
    CONSTRAINT ck_a08_1 CHECK (id > 0),
    CONSTRAINT ck_a08_2 CHECK (cliente > 0)
);

-- A09
CREATE TABLE dbo.metodos_pago_cliente (
    id bigint IDENTITY(1,1) NOT NULL,
    cliente bigint NOT NULL,
    metodo bigint NOT NULL,
    emisor varchar(40) COLLATE Latin1_General_100_BIN2 NOT NULL,
    token_protegido varbinary(512) NOT NULL,
    registrado_en datetimeoffset(6) NOT NULL,
    revocado_en datetimeoffset(6) NULL,
    CONSTRAINT pk_a09 PRIMARY KEY (id),
    CONSTRAINT ck_a09_1 CHECK (id > 0),
    CONSTRAINT ck_a09_2 CHECK (cliente > 0),
    CONSTRAINT ck_a09_3 CHECK (metodo > 0)
);

-- A10
CREATE TABLE dbo.preferencias_cliente (
    id bigint IDENTITY(1,1) NOT NULL,
    cliente bigint NOT NULL,
    ambito varchar(40) COLLATE Latin1_General_100_BIN2 NOT NULL,
    habilitada bit NOT NULL,
    actualizada_en datetimeoffset(6) NOT NULL,
    CONSTRAINT pk_a10 PRIMARY KEY (id),
    CONSTRAINT ck_a10_1 CHECK (id > 0),
    CONSTRAINT ck_a10_2 CHECK (cliente > 0)
);

-- A11
CREATE TABLE dbo.productos (
    id bigint IDENTITY(1,1) NOT NULL,
    marca bigint NOT NULL,
    categoria bigint NOT NULL,
    nombre nvarchar(160) NOT NULL,
    descripcion nvarchar(250) NULL,
    activo bit NOT NULL,
    CONSTRAINT pk_a11 PRIMARY KEY (id),
    CONSTRAINT ck_a11_1 CHECK (id > 0),
    CONSTRAINT ck_a11_2 CHECK (marca > 0),
    CONSTRAINT ck_a11_3 CHECK (categoria > 0)
);

-- A12
CREATE TABLE dbo.variantes_producto (
    id bigint IDENTITY(1,1) NOT NULL,
    producto bigint NOT NULL,
    sku varchar(64) COLLATE Latin1_General_100_BIN2 NOT NULL,
    control_por_lote bit NOT NULL,
    activo bit NOT NULL,
    CONSTRAINT pk_a12 PRIMARY KEY (id),
    CONSTRAINT ck_a12_1 CHECK (id > 0),
    CONSTRAINT ck_a12_2 CHECK (producto > 0)
);

-- A13
CREATE TABLE dbo.marcas (
    id bigint IDENTITY(1,1) NOT NULL,
    codigo varchar(40) COLLATE Latin1_General_100_BIN2 NOT NULL,
    nombre nvarchar(120) NOT NULL,
    CONSTRAINT pk_a13 PRIMARY KEY (id),
    CONSTRAINT ck_a13_1 CHECK (id > 0)
);

-- A14
CREATE TABLE dbo.categorias_producto (
    id bigint IDENTITY(1,1) NOT NULL,
    codigo varchar(40) COLLATE Latin1_General_100_BIN2 NOT NULL,
    nombre nvarchar(120) NOT NULL,
    padre bigint NULL,
    CONSTRAINT pk_a14 PRIMARY KEY (id),
    CONSTRAINT ck_a14_1 CHECK (id > 0),
    CONSTRAINT ck_a14_2 CHECK (padre > 0),
    CONSTRAINT ck_a14_3 CHECK (padre IS NULL OR padre <> id)
);

-- A15
CREATE TABLE dbo.atributos_producto (
    id bigint IDENTITY(1,1) NOT NULL,
    codigo varchar(40) COLLATE Latin1_General_100_BIN2 NOT NULL,
    nombre nvarchar(120) NOT NULL,
    CONSTRAINT pk_a15 PRIMARY KEY (id),
    CONSTRAINT ck_a15_1 CHECK (id > 0)
);

-- A16
CREATE TABLE dbo.valores_atributo (
    id bigint IDENTITY(1,1) NOT NULL,
    atributo bigint NOT NULL,
    codigo varchar(40) COLLATE Latin1_General_100_BIN2 NOT NULL,
    etiqueta nvarchar(120) NOT NULL,
    CONSTRAINT pk_a16 PRIMARY KEY (id),
    CONSTRAINT ck_a16_1 CHECK (id > 0),
    CONSTRAINT ck_a16_2 CHECK (atributo > 0)
);

-- A17
CREATE TABLE dbo.variantes_atributos (
    id bigint IDENTITY(1,1) NOT NULL,
    variante bigint NOT NULL,
    valor bigint NOT NULL,
    CONSTRAINT pk_a17 PRIMARY KEY (id),
    CONSTRAINT ck_a17_1 CHECK (id > 0),
    CONSTRAINT ck_a17_2 CHECK (variante > 0),
    CONSTRAINT ck_a17_3 CHECK (valor > 0)
);

-- A18
CREATE TABLE dbo.imagenes_producto (
    id bigint IDENTITY(1,1) NOT NULL,
    producto bigint NOT NULL,
    ordinal integer NOT NULL,
    referencia_recurso varchar(200) COLLATE Latin1_General_100_BIN2 NOT NULL,
    texto_alternativo nvarchar(160) NULL,
    CONSTRAINT pk_a18 PRIMARY KEY (id),
    CONSTRAINT ck_a18_1 CHECK (id > 0),
    CONSTRAINT ck_a18_2 CHECK (producto > 0),
    CONSTRAINT ck_a18_3 CHECK (ordinal > 0)
);

-- A19
CREATE TABLE dbo.listas_precio (
    id bigint IDENTITY(1,1) NOT NULL,
    codigo varchar(40) COLLATE Latin1_General_100_BIN2 NOT NULL,
    nombre nvarchar(120) NOT NULL,
    moneda varchar(3) COLLATE Latin1_General_100_BIN2 NOT NULL,
    activa bit NOT NULL,
    CONSTRAINT pk_a19 PRIMARY KEY (id),
    CONSTRAINT ck_a19_1 CHECK (id > 0)
);

-- A20
CREATE TABLE dbo.precios_producto (
    id bigint IDENTITY(1,1) NOT NULL,
    lista bigint NOT NULL,
    variante bigint NOT NULL,
    vigente_desde datetimeoffset(6) NOT NULL,
    vigente_hasta datetimeoffset(6) NULL,
    importe decimal(19,4) NOT NULL,
    CONSTRAINT pk_a20 PRIMARY KEY (id),
    CONSTRAINT ck_a20_1 CHECK (id > 0),
    CONSTRAINT ck_a20_2 CHECK (lista > 0),
    CONSTRAINT ck_a20_3 CHECK (variante > 0),
    CONSTRAINT ck_a20_4 CHECK (importe >= 0)
);

-- A21
CREATE TABLE dbo.terminales_venta (
    id bigint IDENTITY(1,1) NOT NULL,
    establecimiento bigint NOT NULL,
    codigo varchar(40) COLLATE Latin1_General_100_BIN2 NOT NULL,
    activa bit NOT NULL,
    CONSTRAINT pk_a21 PRIMARY KEY (id),
    CONSTRAINT ck_a21_1 CHECK (id > 0),
    CONSTRAINT ck_a21_2 CHECK (establecimiento > 0)
);

-- A22
CREATE TABLE dbo.sesiones_caja (
    id bigint IDENTITY(1,1) NOT NULL,
    terminal bigint NOT NULL,
    operador bigint NOT NULL,
    abierta_en datetimeoffset(6) NOT NULL,
    cerrada_en datetimeoffset(6) NULL,
    fondo_inicial decimal(19,2) NOT NULL,
    CONSTRAINT pk_a22 PRIMARY KEY (id),
    CONSTRAINT ck_a22_1 CHECK (id > 0),
    CONSTRAINT ck_a22_2 CHECK (terminal > 0),
    CONSTRAINT ck_a22_3 CHECK (operador > 0),
    CONSTRAINT ck_a22_4 CHECK (fondo_inicial >= 0),
    CONSTRAINT ck_a22_5 CHECK (cerrada_en IS NULL OR cerrada_en > abierta_en)
);

-- A23
CREATE TABLE dbo.ventas (
    id bigint IDENTITY(1,1) NOT NULL,
    folio varchar(40) COLLATE Latin1_General_100_BIN2 NOT NULL,
    cliente_pos bigint NULL,
    sesion_caja bigint NULL,
    pedido bigint NULL,
    CONSTRAINT pk_a23 PRIMARY KEY (id),
    CONSTRAINT ck_a23_1 CHECK (id > 0),
    CONSTRAINT ck_a23_2 CHECK (cliente_pos > 0),
    CONSTRAINT ck_a23_3 CHECK (sesion_caja > 0),
    CONSTRAINT ck_a23_4 CHECK (pedido > 0),
    CONSTRAINT ck_a23_5 CHECK ((CASE WHEN sesion_caja IS NULL THEN 0 ELSE 1 END + CASE WHEN pedido IS NULL THEN 0 ELSE 1 END) = 1),
    CONSTRAINT ck_a23_6 CHECK (pedido IS NULL OR cliente_pos IS NULL)
);

-- A24
CREATE TABLE dbo.detalles_venta (
    id bigint IDENTITY(1,1) NOT NULL,
    venta bigint NOT NULL,
    numero_linea integer NOT NULL,
    variante_pos bigint NULL,
    partida_pedido bigint NULL,
    cantidad integer NOT NULL,
    precio_pos decimal(19,4) NULL,
    descuento_pos decimal(19,4) NULL,
    impuesto_pos decimal(19,2) NULL,
    CONSTRAINT pk_a24 PRIMARY KEY (id),
    CONSTRAINT ck_a24_1 CHECK (id > 0),
    CONSTRAINT ck_a24_2 CHECK (venta > 0),
    CONSTRAINT ck_a24_3 CHECK (numero_linea > 0),
    CONSTRAINT ck_a24_4 CHECK (variante_pos > 0),
    CONSTRAINT ck_a24_5 CHECK (partida_pedido > 0),
    CONSTRAINT ck_a24_6 CHECK (cantidad > 0),
    CONSTRAINT ck_a24_7 CHECK (precio_pos >= 0),
    CONSTRAINT ck_a24_8 CHECK (descuento_pos >= 0),
    CONSTRAINT ck_a24_9 CHECK (impuesto_pos >= 0),
    CONSTRAINT ck_a24_10 CHECK ((variante_pos IS NOT NULL AND partida_pedido IS NULL AND precio_pos IS NOT NULL AND descuento_pos IS NOT NULL AND impuesto_pos IS NOT NULL) OR (variante_pos IS NULL AND partida_pedido IS NOT NULL AND precio_pos IS NULL AND descuento_pos IS NULL AND impuesto_pos IS NULL)),
    CONSTRAINT ck_a24_11 CHECK (descuento_pos IS NULL OR descuento_pos <= cantidad * precio_pos)
);

-- A25
CREATE TABLE dbo.pagos_venta (
    id bigint IDENTITY(1,1) NOT NULL,
    venta_pos bigint NULL,
    metodo_pos bigint NULL,
    referencia_acto varchar(64) COLLATE Latin1_General_100_BIN2 NOT NULL,
    importe_pos decimal(19,2) NULL,
    captura bigint NULL,
    aplicado_en datetimeoffset(6) NOT NULL,
    CONSTRAINT pk_a25 PRIMARY KEY (id),
    CONSTRAINT ck_a25_1 CHECK (id > 0),
    CONSTRAINT ck_a25_2 CHECK (venta_pos > 0),
    CONSTRAINT ck_a25_3 CHECK (metodo_pos > 0),
    CONSTRAINT ck_a25_4 CHECK (importe_pos >= 0),
    CONSTRAINT ck_a25_5 CHECK (captura > 0),
    CONSTRAINT ck_a25_6 CHECK ((venta_pos IS NOT NULL AND metodo_pos IS NOT NULL AND importe_pos IS NOT NULL AND captura IS NULL) OR (venta_pos IS NULL AND metodo_pos IS NULL AND importe_pos IS NULL AND captura IS NOT NULL)),
    CONSTRAINT ck_a25_7 CHECK (importe_pos IS NULL OR importe_pos > 0)
);

-- A26
CREATE TABLE dbo.metodos_pago (
    id bigint IDENTITY(1,1) NOT NULL,
    codigo varchar(40) COLLATE Latin1_General_100_BIN2 NOT NULL,
    descripcion nvarchar(120) NOT NULL,
    CONSTRAINT pk_a26 PRIMARY KEY (id),
    CONSTRAINT ck_a26_1 CHECK (id > 0)
);

-- A27
CREATE TABLE dbo.movimientos_caja (
    id bigint IDENTITY(1,1) NOT NULL,
    sesion bigint NOT NULL,
    referencia varchar(64) COLLATE Latin1_General_100_BIN2 NOT NULL,
    tipo varchar(24) COLLATE Latin1_General_100_BIN2 NOT NULL,
    importe decimal(19,2) NOT NULL,
    ocurrido_en datetimeoffset(6) NOT NULL,
    motivo nvarchar(160) NOT NULL,
    CONSTRAINT pk_a27 PRIMARY KEY (id),
    CONSTRAINT ck_a27_1 CHECK (id > 0),
    CONSTRAINT ck_a27_2 CHECK (sesion > 0),
    CONSTRAINT ck_a27_3 CHECK (importe >= 0)
);

-- A28
CREATE TABLE dbo.cortes_caja (
    id bigint IDENTITY(1,1) NOT NULL,
    sesion bigint NOT NULL,
    numero_corte integer NOT NULL,
    contado_en datetimeoffset(6) NOT NULL,
    efectivo_contado decimal(19,2) NOT NULL,
    CONSTRAINT pk_a28 PRIMARY KEY (id),
    CONSTRAINT ck_a28_1 CHECK (id > 0),
    CONSTRAINT ck_a28_2 CHECK (sesion > 0),
    CONSTRAINT ck_a28_3 CHECK (numero_corte > 0),
    CONSTRAINT ck_a28_4 CHECK (efectivo_contado >= 0)
);

-- A29
CREATE TABLE dbo.comprobantes_venta (
    id bigint IDENTITY(1,1) NOT NULL,
    venta bigint NOT NULL,
    folio varchar(40) COLLATE Latin1_General_100_BIN2 NOT NULL,
    emitido_en datetimeoffset(6) NOT NULL,
    tipo varchar(24) COLLATE Latin1_General_100_BIN2 NOT NULL,
    CONSTRAINT pk_a29 PRIMARY KEY (id),
    CONSTRAINT ck_a29_1 CHECK (id > 0),
    CONSTRAINT ck_a29_2 CHECK (venta > 0)
);

-- A30
CREATE TABLE dbo.historial_estado_venta (
    id bigint IDENTITY(1,1) NOT NULL,
    venta bigint NOT NULL,
    numero_evento integer NOT NULL,
    estado_destino varchar(24) COLLATE Latin1_General_100_BIN2 NOT NULL,
    ocurrido_en datetimeoffset(6) NOT NULL,
    referencia_acto varchar(64) COLLATE Latin1_General_100_BIN2 NOT NULL,
    actor bigint NULL,
    captura bigint NULL,
    CONSTRAINT pk_a30 PRIMARY KEY (id),
    CONSTRAINT ck_a30_1 CHECK (id > 0),
    CONSTRAINT ck_a30_2 CHECK (venta > 0),
    CONSTRAINT ck_a30_3 CHECK (numero_evento > 0),
    CONSTRAINT ck_a30_4 CHECK (actor > 0),
    CONSTRAINT ck_a30_5 CHECK (captura > 0),
    CONSTRAINT ck_a30_6 CHECK (estado_destino IN ('PREPARACION','CONFIRMADA','ABANDONADA')),
    CONSTRAINT ck_a30_7 CHECK (captura IS NULL OR estado_destino = 'CONFIRMADA')
);

-- A31
CREATE TABLE dbo.carritos_compra (
    id bigint IDENTITY(1,1) NOT NULL,
    cuenta bigint NOT NULL,
    creado_en datetimeoffset(6) NOT NULL,
    cerrado_en datetimeoffset(6) NULL,
    CONSTRAINT pk_a31 PRIMARY KEY (id),
    CONSTRAINT ck_a31_1 CHECK (id > 0),
    CONSTRAINT ck_a31_2 CHECK (cuenta > 0)
);

-- A32
CREATE TABLE dbo.articulos_carrito (
    id bigint IDENTITY(1,1) NOT NULL,
    carrito bigint NOT NULL,
    variante bigint NOT NULL,
    cantidad integer NOT NULL,
    CONSTRAINT pk_a32 PRIMARY KEY (id),
    CONSTRAINT ck_a32_1 CHECK (id > 0),
    CONSTRAINT ck_a32_2 CHECK (carrito > 0),
    CONSTRAINT ck_a32_3 CHECK (variante > 0),
    CONSTRAINT ck_a32_4 CHECK (cantidad > 0)
);

-- A33
CREATE TABLE dbo.pedidos_online (
    id bigint IDENTITY(1,1) NOT NULL,
    cliente bigint NOT NULL,
    folio varchar(40) COLLATE Latin1_General_100_BIN2 NOT NULL,
    creado_en datetimeoffset(6) NOT NULL,
    destino_linea nvarchar(160) NOT NULL,
    destino_localidad nvarchar(100) NOT NULL,
    destino_cp varchar(12) COLLATE Latin1_General_100_BIN2 NOT NULL,
    CONSTRAINT pk_a33 PRIMARY KEY (id),
    CONSTRAINT ck_a33_1 CHECK (id > 0),
    CONSTRAINT ck_a33_2 CHECK (cliente > 0)
);

-- A34
CREATE TABLE dbo.detalles_pedido (
    id bigint IDENTITY(1,1) NOT NULL,
    pedido bigint NOT NULL,
    numero_linea integer NOT NULL,
    variante bigint NOT NULL,
    cantidad_pedida integer NOT NULL,
    precio_unitario decimal(19,4) NOT NULL,
    descuento_linea decimal(19,4) NOT NULL,
    impuesto_linea decimal(19,2) NOT NULL,
    cantidad_cancelada_al_cierre integer NULL,
    CONSTRAINT pk_a34 PRIMARY KEY (id),
    CONSTRAINT ck_a34_1 CHECK (id > 0),
    CONSTRAINT ck_a34_2 CHECK (pedido > 0),
    CONSTRAINT ck_a34_3 CHECK (numero_linea > 0),
    CONSTRAINT ck_a34_4 CHECK (variante > 0),
    CONSTRAINT ck_a34_5 CHECK (cantidad_pedida > 0),
    CONSTRAINT ck_a34_6 CHECK (precio_unitario >= 0),
    CONSTRAINT ck_a34_7 CHECK (descuento_linea >= 0),
    CONSTRAINT ck_a34_8 CHECK (impuesto_linea >= 0),
    CONSTRAINT ck_a34_9 CHECK (cantidad_cancelada_al_cierre >= 0),
    CONSTRAINT ck_a34_10 CHECK (descuento_linea <= cantidad_pedida * precio_unitario),
    CONSTRAINT ck_a34_11 CHECK (cantidad_cancelada_al_cierre IS NULL OR cantidad_cancelada_al_cierre <= cantidad_pedida)
);

-- A35
CREATE TABLE dbo.historial_estado_pedido (
    id bigint IDENTITY(1,1) NOT NULL,
    pedido bigint NOT NULL,
    numero_evento integer NOT NULL,
    estado_destino varchar(24) COLLATE Latin1_General_100_BIN2 NOT NULL,
    ocurrido_en datetimeoffset(6) NOT NULL,
    referencia_acto varchar(64) COLLATE Latin1_General_100_BIN2 NOT NULL,
    actor bigint NULL,
    captura bigint NULL,
    envio bigint NULL,
    evento_entrega bigint NULL,
    CONSTRAINT pk_a35 PRIMARY KEY (id),
    CONSTRAINT ck_a35_1 CHECK (id > 0),
    CONSTRAINT ck_a35_2 CHECK (pedido > 0),
    CONSTRAINT ck_a35_3 CHECK (numero_evento > 0),
    CONSTRAINT ck_a35_4 CHECK (actor > 0),
    CONSTRAINT ck_a35_5 CHECK (captura > 0),
    CONSTRAINT ck_a35_6 CHECK (envio > 0),
    CONSTRAINT ck_a35_7 CHECK (evento_entrega > 0),
    CONSTRAINT ck_a35_8 CHECK ((estado_destino = 'CONFIRMADO' AND captura IS NOT NULL AND envio IS NULL AND evento_entrega IS NULL) OR (estado_destino = 'DESPACHADO' AND captura IS NULL AND envio IS NOT NULL AND evento_entrega IS NULL) OR (estado_destino IN ('ENTREGA_PARCIAL','COMPLETADO') AND captura IS NULL AND envio IS NULL AND evento_entrega IS NOT NULL) OR (estado_destino IN ('PENDIENTE','EN_PREPARACION','CANCELADO','CERRADO_PARCIAL') AND captura IS NULL AND envio IS NULL AND evento_entrega IS NULL))
);

-- A36
CREATE TABLE dbo.reservas_producto (
    id bigint IDENTITY(1,1) NOT NULL,
    pedido bigint NOT NULL,
    creada_en datetimeoffset(6) NOT NULL,
    vence_en datetimeoffset(6) NOT NULL,
    CONSTRAINT pk_a36 PRIMARY KEY (id),
    CONSTRAINT ck_a36_1 CHECK (id > 0),
    CONSTRAINT ck_a36_2 CHECK (pedido > 0),
    CONSTRAINT ck_a36_3 CHECK (vence_en > creada_en)
);

-- A37
CREATE TABLE dbo.detalles_reserva (
    id bigint IDENTITY(1,1) NOT NULL,
    reserva bigint NOT NULL,
    partida bigint NOT NULL,
    posicion bigint NOT NULL,
    cantidad_reservada integer NOT NULL,
    CONSTRAINT pk_a37 PRIMARY KEY (id),
    CONSTRAINT ck_a37_1 CHECK (id > 0),
    CONSTRAINT ck_a37_2 CHECK (reserva > 0),
    CONSTRAINT ck_a37_3 CHECK (partida > 0),
    CONSTRAINT ck_a37_4 CHECK (posicion > 0),
    CONSTRAINT ck_a37_5 CHECK (cantidad_reservada > 0)
);

-- A38
CREATE TABLE dbo.transacciones_pago (
    id bigint IDENTITY(1,1) NOT NULL,
    pedido bigint NULL,
    metodo bigint NULL,
    restitucion bigint NULL,
    origen varchar(40) COLLATE Latin1_General_100_BIN2 NOT NULL,
    referencia varchar(64) COLLATE Latin1_General_100_BIN2 NOT NULL,
    tipo varchar(24) COLLATE Latin1_General_100_BIN2 NOT NULL,
    resultado varchar(24) COLLATE Latin1_General_100_BIN2 NOT NULL,
    ocurrido_en datetimeoffset(6) NOT NULL,
    importe decimal(19,2) NULL,
    CONSTRAINT pk_a38 PRIMARY KEY (id),
    CONSTRAINT ck_a38_1 CHECK (id > 0),
    CONSTRAINT ck_a38_2 CHECK (pedido > 0),
    CONSTRAINT ck_a38_3 CHECK (metodo > 0),
    CONSTRAINT ck_a38_4 CHECK (restitucion > 0),
    CONSTRAINT ck_a38_5 CHECK (importe >= 0),
    CONSTRAINT ck_a38_6 CHECK ((pedido IS NOT NULL AND metodo IS NOT NULL AND importe IS NOT NULL AND restitucion IS NULL) OR (pedido IS NULL AND metodo IS NULL AND importe IS NULL AND restitucion IS NOT NULL))
);

-- A39
CREATE TABLE dbo.resenas_producto (
    id bigint IDENTITY(1,1) NOT NULL,
    cliente bigint NOT NULL,
    producto bigint NOT NULL,
    calificacion integer NOT NULL,
    comentario nvarchar(250) NULL,
    publicada_en datetimeoffset(6) NULL,
    CONSTRAINT pk_a39 PRIMARY KEY (id),
    CONSTRAINT ck_a39_1 CHECK (id > 0),
    CONSTRAINT ck_a39_2 CHECK (cliente > 0),
    CONSTRAINT ck_a39_3 CHECK (producto > 0),
    CONSTRAINT ck_a39_4 CHECK (calificacion > 0),
    CONSTRAINT ck_a39_5 CHECK (calificacion BETWEEN 1 AND 5)
);

-- A40
CREATE TABLE dbo.listas_deseos (
    id bigint IDENTITY(1,1) NOT NULL,
    cliente bigint NOT NULL,
    producto bigint NOT NULL,
    guardado_en datetimeoffset(6) NOT NULL,
    CONSTRAINT pk_a40 PRIMARY KEY (id),
    CONSTRAINT ck_a40_1 CHECK (id > 0),
    CONSTRAINT ck_a40_2 CHECK (cliente > 0),
    CONSTRAINT ck_a40_3 CHECK (producto > 0)
);

-- A41
CREATE TABLE dbo.promociones (
    id bigint IDENTITY(1,1) NOT NULL,
    codigo varchar(40) COLLATE Latin1_General_100_BIN2 NOT NULL,
    nombre nvarchar(120) NOT NULL,
    vigente_desde datetimeoffset(6) NOT NULL,
    vigente_hasta datetimeoffset(6) NOT NULL,
    CONSTRAINT pk_a41 PRIMARY KEY (id),
    CONSTRAINT ck_a41_1 CHECK (id > 0),
    CONSTRAINT ck_a41_2 CHECK (vigente_hasta > vigente_desde)
);

-- A42
CREATE TABLE dbo.reglas_promocion (
    id bigint IDENTITY(1,1) NOT NULL,
    promocion bigint NOT NULL,
    numero_regla integer NOT NULL,
    tipo varchar(24) COLLATE Latin1_General_100_BIN2 NOT NULL,
    umbral decimal(19,4) NULL,
    CONSTRAINT pk_a42 PRIMARY KEY (id),
    CONSTRAINT ck_a42_1 CHECK (id > 0),
    CONSTRAINT ck_a42_2 CHECK (promocion > 0),
    CONSTRAINT ck_a42_3 CHECK (numero_regla > 0),
    CONSTRAINT ck_a42_4 CHECK (umbral >= 0)
);

-- A43
CREATE TABLE dbo.productos_promocion (
    id bigint IDENTITY(1,1) NOT NULL,
    promocion bigint NOT NULL,
    variante bigint NOT NULL,
    CONSTRAINT pk_a43 PRIMARY KEY (id),
    CONSTRAINT ck_a43_1 CHECK (id > 0),
    CONSTRAINT ck_a43_2 CHECK (promocion > 0),
    CONSTRAINT ck_a43_3 CHECK (variante > 0)
);

-- A44
CREATE TABLE dbo.cupones (
    id bigint IDENTITY(1,1) NOT NULL,
    promocion bigint NOT NULL,
    codigo varchar(40) COLLATE Latin1_General_100_BIN2 NOT NULL,
    limite_usos integer NULL,
    emitido_en datetimeoffset(6) NOT NULL,
    CONSTRAINT pk_a44 PRIMARY KEY (id),
    CONSTRAINT ck_a44_1 CHECK (id > 0),
    CONSTRAINT ck_a44_2 CHECK (promocion > 0),
    CONSTRAINT ck_a44_3 CHECK (limite_usos > 0)
);

-- A45
CREATE TABLE dbo.redenciones_cupon (
    id bigint IDENTITY(1,1) NOT NULL,
    cupon bigint NOT NULL,
    venta bigint NOT NULL,
    registrado_en datetimeoffset(6) NOT NULL,
    CONSTRAINT pk_a45 PRIMARY KEY (id),
    CONSTRAINT ck_a45_1 CHECK (id > 0),
    CONSTRAINT ck_a45_2 CHECK (cupon > 0),
    CONSTRAINT ck_a45_3 CHECK (venta > 0)
);

-- A46
CREATE TABLE dbo.devoluciones_venta (
    id bigint IDENTITY(1,1) NOT NULL,
    venta bigint NOT NULL,
    folio varchar(40) COLLATE Latin1_General_100_BIN2 NOT NULL,
    solicitada_en datetimeoffset(6) NOT NULL,
    estado varchar(24) COLLATE Latin1_General_100_BIN2 NOT NULL,
    CONSTRAINT pk_a46 PRIMARY KEY (id),
    CONSTRAINT ck_a46_1 CHECK (id > 0),
    CONSTRAINT ck_a46_2 CHECK (venta > 0)
);

-- A47
CREATE TABLE dbo.detalles_devolucion (
    id bigint IDENTITY(1,1) NOT NULL,
    devolucion bigint NOT NULL,
    partida_venta bigint NOT NULL,
    cantidad_solicitada integer NOT NULL,
    cantidad_aceptada integer NULL,
    inicio_asignacion integer NULL,
    CONSTRAINT pk_a47 PRIMARY KEY (id),
    CONSTRAINT ck_a47_1 CHECK (id > 0),
    CONSTRAINT ck_a47_2 CHECK (devolucion > 0),
    CONSTRAINT ck_a47_3 CHECK (partida_venta > 0),
    CONSTRAINT ck_a47_4 CHECK (cantidad_solicitada > 0),
    CONSTRAINT ck_a47_5 CHECK (cantidad_aceptada >= 0),
    CONSTRAINT ck_a47_6 CHECK (inicio_asignacion > 0),
    CONSTRAINT ck_a47_7 CHECK (cantidad_aceptada IS NULL OR cantidad_aceptada <= cantidad_solicitada),
    CONSTRAINT ck_a47_8 CHECK ((cantidad_aceptada IS NOT NULL AND cantidad_aceptada > 0 AND inicio_asignacion IS NOT NULL) OR ((cantidad_aceptada IS NULL OR cantidad_aceptada = 0) AND inicio_asignacion IS NULL))
);

-- A48
CREATE TABLE dbo.reembolsos (
    id bigint IDENTITY(1,1) NOT NULL,
    pago bigint NULL,
    captura_sin_aplicar bigint NULL,
    devolucion bigint NULL,
    evento_cancelacion bigint NULL,
    referencia varchar(64) COLLATE Latin1_General_100_BIN2 NOT NULL,
    importe decimal(19,2) NULL,
    motivo_conciliacion nvarchar(250) NULL,
    registrada_en datetimeoffset(6) NOT NULL,
    estado varchar(24) COLLATE Latin1_General_100_BIN2 NOT NULL,
    CONSTRAINT pk_a48 PRIMARY KEY (id),
    CONSTRAINT ck_a48_1 CHECK (id > 0),
    CONSTRAINT ck_a48_2 CHECK (pago > 0),
    CONSTRAINT ck_a48_3 CHECK (captura_sin_aplicar > 0),
    CONSTRAINT ck_a48_4 CHECK (devolucion > 0),
    CONSTRAINT ck_a48_5 CHECK (evento_cancelacion > 0),
    CONSTRAINT ck_a48_6 CHECK (importe >= 0),
    CONSTRAINT ck_a48_7 CHECK ((pago IS NOT NULL AND captura_sin_aplicar IS NULL AND importe IS NOT NULL AND importe > 0 AND motivo_conciliacion IS NULL AND (CASE WHEN devolucion IS NULL THEN 0 ELSE 1 END + CASE WHEN evento_cancelacion IS NULL THEN 0 ELSE 1 END) = 1) OR (pago IS NULL AND captura_sin_aplicar IS NOT NULL AND importe IS NULL AND devolucion IS NULL AND evento_cancelacion IS NULL AND motivo_conciliacion IS NOT NULL))
);

-- A49
CREATE TABLE dbo.programas_fidelizacion (
    id bigint IDENTITY(1,1) NOT NULL,
    codigo varchar(40) COLLATE Latin1_General_100_BIN2 NOT NULL,
    nombre nvarchar(120) NOT NULL,
    activo bit NOT NULL,
    CONSTRAINT pk_a49 PRIMARY KEY (id),
    CONSTRAINT ck_a49_1 CHECK (id > 0)
);

-- A50
CREATE TABLE dbo.movimientos_puntos (
    id bigint IDENTITY(1,1) NOT NULL,
    cuenta bigint NOT NULL,
    tipo varchar(24) COLLATE Latin1_General_100_BIN2 NOT NULL,
    variacion integer NOT NULL,
    referencia varchar(64) COLLATE Latin1_General_100_BIN2 NOT NULL,
    confirmado_en datetimeoffset(6) NOT NULL,
    CONSTRAINT pk_a50 PRIMARY KEY (id),
    CONSTRAINT ck_a50_1 CHECK (id > 0),
    CONSTRAINT ck_a50_2 CHECK (cuenta > 0),
    CONSTRAINT ck_a50_3 CHECK (variacion <> 0)
);

-- B01
CREATE TABLE dbo.proveedores (
    id bigint IDENTITY(1,1) NOT NULL,
    codigo varchar(40) COLLATE Latin1_General_100_BIN2 NOT NULL,
    razon_social nvarchar(200) NOT NULL,
    activa bit NOT NULL,
    CONSTRAINT pk_b01 PRIMARY KEY (id),
    CONSTRAINT ck_b01_1 CHECK (id > 0)
);

-- B02
CREATE TABLE dbo.contactos_proveedor (
    id bigint IDENTITY(1,1) NOT NULL,
    proveedor bigint NOT NULL,
    nombre nvarchar(160) NOT NULL,
    medio varchar(24) COLLATE Latin1_General_100_BIN2 NOT NULL,
    valor nvarchar(160) NOT NULL,
    CONSTRAINT pk_b02 PRIMARY KEY (id),
    CONSTRAINT ck_b02_1 CHECK (id > 0),
    CONSTRAINT ck_b02_2 CHECK (proveedor > 0)
);

-- B03
CREATE TABLE dbo.direcciones_proveedor (
    id bigint IDENTITY(1,1) NOT NULL,
    proveedor bigint NOT NULL,
    alias varchar(40) COLLATE Latin1_General_100_BIN2 NOT NULL,
    domicilio nvarchar(200) NOT NULL,
    localidad nvarchar(100) NOT NULL,
    codigo_postal varchar(12) COLLATE Latin1_General_100_BIN2 NOT NULL,
    CONSTRAINT pk_b03 PRIMARY KEY (id),
    CONSTRAINT ck_b03_1 CHECK (id > 0),
    CONSTRAINT ck_b03_2 CHECK (proveedor > 0)
);

-- B04
CREATE TABLE dbo.contratos_proveedor (
    id bigint IDENTITY(1,1) NOT NULL,
    proveedor bigint NOT NULL,
    folio varchar(40) COLLATE Latin1_General_100_BIN2 NOT NULL,
    inicio date NOT NULL,
    fin date NULL,
    estado varchar(24) COLLATE Latin1_General_100_BIN2 NOT NULL,
    CONSTRAINT pk_b04 PRIMARY KEY (id),
    CONSTRAINT ck_b04_1 CHECK (id > 0),
    CONSTRAINT ck_b04_2 CHECK (proveedor > 0)
);

-- B05
CREATE TABLE dbo.productos_proveedor (
    id bigint IDENTITY(1,1) NOT NULL,
    proveedor bigint NOT NULL,
    variante bigint NOT NULL,
    sku_proveedor varchar(64) COLLATE Latin1_General_100_BIN2 NOT NULL,
    CONSTRAINT pk_b05 PRIMARY KEY (id),
    CONSTRAINT ck_b05_1 CHECK (id > 0),
    CONSTRAINT ck_b05_2 CHECK (proveedor > 0),
    CONSTRAINT ck_b05_3 CHECK (variante > 0)
);

-- B06
CREATE TABLE dbo.cotizaciones_proveedor (
    id bigint IDENTITY(1,1) NOT NULL,
    proveedor bigint NOT NULL,
    referencia varchar(64) COLLATE Latin1_General_100_BIN2 NOT NULL,
    emitida_en datetimeoffset(6) NOT NULL,
    vence_en datetimeoffset(6) NULL,
    moneda varchar(3) COLLATE Latin1_General_100_BIN2 NOT NULL,
    CONSTRAINT pk_b06 PRIMARY KEY (id),
    CONSTRAINT ck_b06_1 CHECK (id > 0),
    CONSTRAINT ck_b06_2 CHECK (proveedor > 0)
);

-- B07
CREATE TABLE dbo.detalles_cotizacion_proveedor (
    id bigint IDENTITY(1,1) NOT NULL,
    cotizacion bigint NOT NULL,
    numero_linea integer NOT NULL,
    variante bigint NOT NULL,
    cantidad integer NOT NULL,
    costo_unitario decimal(19,4) NOT NULL,
    CONSTRAINT pk_b07 PRIMARY KEY (id),
    CONSTRAINT ck_b07_1 CHECK (id > 0),
    CONSTRAINT ck_b07_2 CHECK (cotizacion > 0),
    CONSTRAINT ck_b07_3 CHECK (numero_linea > 0),
    CONSTRAINT ck_b07_4 CHECK (variante > 0),
    CONSTRAINT ck_b07_5 CHECK (cantidad > 0),
    CONSTRAINT ck_b07_6 CHECK (costo_unitario >= 0)
);

-- B08
CREATE TABLE dbo.evaluaciones_proveedor (
    id bigint IDENTITY(1,1) NOT NULL,
    proveedor bigint NOT NULL,
    evaluador bigint NOT NULL,
    realizada_en datetimeoffset(6) NOT NULL,
    puntuacion integer NOT NULL,
    observacion nvarchar(250) NULL,
    CONSTRAINT pk_b08 PRIMARY KEY (id),
    CONSTRAINT ck_b08_1 CHECK (id > 0),
    CONSTRAINT ck_b08_2 CHECK (proveedor > 0),
    CONSTRAINT ck_b08_3 CHECK (evaluador > 0),
    CONSTRAINT ck_b08_4 CHECK (puntuacion > 0)
);

-- B09
CREATE TABLE dbo.documentos_proveedor (
    id bigint IDENTITY(1,1) NOT NULL,
    proveedor bigint NOT NULL,
    referencia varchar(64) COLLATE Latin1_General_100_BIN2 NOT NULL,
    tipo varchar(24) COLLATE Latin1_General_100_BIN2 NOT NULL,
    emitido_el date NULL,
    vence_el date NULL,
    recurso varchar(200) COLLATE Latin1_General_100_BIN2 NOT NULL,
    CONSTRAINT pk_b09 PRIMARY KEY (id),
    CONSTRAINT ck_b09_1 CHECK (id > 0),
    CONSTRAINT ck_b09_2 CHECK (proveedor > 0)
);

-- B10
CREATE TABLE dbo.condiciones_comerciales_proveedor (
    id bigint IDENTITY(1,1) NOT NULL,
    contrato bigint NOT NULL,
    tipo varchar(24) COLLATE Latin1_General_100_BIN2 NOT NULL,
    desde date NOT NULL,
    hasta date NULL,
    valor nvarchar(160) NOT NULL,
    CONSTRAINT pk_b10 PRIMARY KEY (id),
    CONSTRAINT ck_b10_1 CHECK (id > 0),
    CONSTRAINT ck_b10_2 CHECK (contrato > 0)
);

-- B11
CREATE TABLE dbo.solicitudes_compra (
    id bigint IDENTITY(1,1) NOT NULL,
    folio varchar(40) COLLATE Latin1_General_100_BIN2 NOT NULL,
    solicitante bigint NOT NULL,
    presentada_en datetimeoffset(6) NULL,
    estado varchar(24) COLLATE Latin1_General_100_BIN2 NOT NULL,
    CONSTRAINT pk_b11 PRIMARY KEY (id),
    CONSTRAINT ck_b11_1 CHECK (id > 0),
    CONSTRAINT ck_b11_2 CHECK (solicitante > 0)
);

-- B12
CREATE TABLE dbo.detalles_solicitud_compra (
    id bigint IDENTITY(1,1) NOT NULL,
    solicitud bigint NOT NULL,
    numero_linea integer NOT NULL,
    variante bigint NOT NULL,
    cantidad_solicitada integer NOT NULL,
    CONSTRAINT pk_b12 PRIMARY KEY (id),
    CONSTRAINT ck_b12_1 CHECK (id > 0),
    CONSTRAINT ck_b12_2 CHECK (solicitud > 0),
    CONSTRAINT ck_b12_3 CHECK (numero_linea > 0),
    CONSTRAINT ck_b12_4 CHECK (variante > 0),
    CONSTRAINT ck_b12_5 CHECK (cantidad_solicitada > 0)
);

-- B13
CREATE TABLE dbo.ordenes_compra (
    id bigint IDENTITY(1,1) NOT NULL,
    folio varchar(40) COLLATE Latin1_General_100_BIN2 NOT NULL,
    numero_revision integer NOT NULL,
    proveedor bigint NOT NULL,
    preparador bigint NOT NULL,
    presentada_en datetimeoffset(6) NULL,
    estado varchar(24) COLLATE Latin1_General_100_BIN2 NOT NULL,
    CONSTRAINT pk_b13 PRIMARY KEY (id),
    CONSTRAINT ck_b13_1 CHECK (id > 0),
    CONSTRAINT ck_b13_2 CHECK (numero_revision > 0),
    CONSTRAINT ck_b13_3 CHECK (proveedor > 0),
    CONSTRAINT ck_b13_4 CHECK (preparador > 0)
);

-- B14
CREATE TABLE dbo.detalles_orden_compra (
    id bigint IDENTITY(1,1) NOT NULL,
    revision bigint NOT NULL,
    numero_linea integer NOT NULL,
    solicitud bigint NULL,
    variante_directa bigint NULL,
    cantidad_autorizada integer NOT NULL,
    costo_neto decimal(19,4) NOT NULL,
    CONSTRAINT pk_b14 PRIMARY KEY (id),
    CONSTRAINT ck_b14_1 CHECK (id > 0),
    CONSTRAINT ck_b14_2 CHECK (revision > 0),
    CONSTRAINT ck_b14_3 CHECK (numero_linea > 0),
    CONSTRAINT ck_b14_4 CHECK (solicitud > 0),
    CONSTRAINT ck_b14_5 CHECK (variante_directa > 0),
    CONSTRAINT ck_b14_6 CHECK (cantidad_autorizada > 0),
    CONSTRAINT ck_b14_7 CHECK (costo_neto >= 0),
    CONSTRAINT ck_b14_8 CHECK ((CASE WHEN solicitud IS NULL THEN 0 ELSE 1 END + CASE WHEN variante_directa IS NULL THEN 0 ELSE 1 END) = 1)
);

-- B15
CREATE TABLE dbo.aprobaciones_compra (
    id bigint IDENTITY(1,1) NOT NULL,
    revision bigint NOT NULL,
    nivel integer NOT NULL,
    aprobador bigint NOT NULL,
    decision varchar(1) COLLATE Latin1_General_100_BIN2 NOT NULL,
    decidida_en datetimeoffset(6) NOT NULL,
    CONSTRAINT pk_b15 PRIMARY KEY (id),
    CONSTRAINT ck_b15_1 CHECK (id > 0),
    CONSTRAINT ck_b15_2 CHECK (revision > 0),
    CONSTRAINT ck_b15_3 CHECK (nivel > 0),
    CONSTRAINT ck_b15_4 CHECK (aprobador > 0),
    CONSTRAINT ck_b15_5 CHECK (nivel IN (1,2)),
    CONSTRAINT ck_b15_6 CHECK (decision IN ('A','R'))
);

-- B16
CREATE TABLE dbo.recepciones_compra (
    id bigint IDENTITY(1,1) NOT NULL,
    revision bigint NOT NULL,
    referencia varchar(64) COLLATE Latin1_General_100_BIN2 NOT NULL,
    recibida_en datetimeoffset(6) NOT NULL,
    confirmada_en datetimeoffset(6) NULL,
    estado varchar(24) COLLATE Latin1_General_100_BIN2 NOT NULL,
    CONSTRAINT pk_b16 PRIMARY KEY (id),
    CONSTRAINT ck_b16_1 CHECK (id > 0),
    CONSTRAINT ck_b16_2 CHECK (revision > 0)
);

-- B17
CREATE TABLE dbo.detalles_recepcion (
    id bigint IDENTITY(1,1) NOT NULL,
    recepcion bigint NOT NULL,
    partida_orden bigint NOT NULL,
    aceptada integer NULL,
    rechazada integer NULL,
    CONSTRAINT pk_b17 PRIMARY KEY (id),
    CONSTRAINT ck_b17_1 CHECK (id > 0),
    CONSTRAINT ck_b17_2 CHECK (recepcion > 0),
    CONSTRAINT ck_b17_3 CHECK (partida_orden > 0),
    CONSTRAINT ck_b17_4 CHECK (aceptada >= 0),
    CONSTRAINT ck_b17_5 CHECK (rechazada >= 0),
    CONSTRAINT ck_b17_6 CHECK ((aceptada IS NULL AND rechazada IS NULL) OR (aceptada IS NOT NULL AND rechazada IS NOT NULL AND (aceptada > 0 OR rechazada > 0)))
);

-- B18
CREATE TABLE dbo.partidas_factura_proveedor (
    id bigint IDENTITY(1,1) NOT NULL,
    documento bigint NOT NULL,
    numero_linea integer NOT NULL,
    cantidad integer NOT NULL,
    precio_unitario_neto decimal(19,4) NOT NULL,
    impuesto_informado decimal(19,2) NOT NULL,
    linea_original bigint NULL,
    detalle_devuelto bigint NULL,
    CONSTRAINT pk_b18 PRIMARY KEY (id),
    CONSTRAINT ck_b18_1 CHECK (id > 0),
    CONSTRAINT ck_b18_2 CHECK (documento > 0),
    CONSTRAINT ck_b18_3 CHECK (numero_linea > 0),
    CONSTRAINT ck_b18_4 CHECK (cantidad > 0),
    CONSTRAINT ck_b18_5 CHECK (precio_unitario_neto >= 0),
    CONSTRAINT ck_b18_6 CHECK (impuesto_informado >= 0),
    CONSTRAINT ck_b18_7 CHECK (linea_original > 0),
    CONSTRAINT ck_b18_8 CHECK (detalle_devuelto > 0)
);

-- B19
CREATE TABLE dbo.facturas_proveedor (
    id bigint IDENTITY(1,1) NOT NULL,
    proveedor bigint NULL,
    referencia varchar(64) COLLATE Latin1_General_100_BIN2 NOT NULL,
    tipo varchar(24) COLLATE Latin1_General_100_BIN2 NOT NULL,
    moneda varchar(3) COLLATE Latin1_General_100_BIN2 NULL,
    emitido_el date NOT NULL,
    vence_el date NULL,
    factura_original bigint NULL,
    estado varchar(24) COLLATE Latin1_General_100_BIN2 NOT NULL,
    CONSTRAINT pk_b19 PRIMARY KEY (id),
    CONSTRAINT ck_b19_1 CHECK (id > 0),
    CONSTRAINT ck_b19_2 CHECK (proveedor > 0),
    CONSTRAINT ck_b19_3 CHECK (factura_original > 0),
    CONSTRAINT ck_b19_4 CHECK ((proveedor IS NOT NULL AND moneda IS NOT NULL AND factura_original IS NULL) OR (proveedor IS NULL AND moneda IS NULL AND factura_original IS NOT NULL)),
    CONSTRAINT ck_b19_5 CHECK (factura_original IS NULL OR (factura_original <> id AND vence_el IS NULL))
);

-- B20
CREATE TABLE dbo.conciliaciones_factura_compra (
    id bigint IDENTITY(1,1) NOT NULL,
    referencia varchar(64) COLLATE Latin1_General_100_BIN2 NOT NULL,
    tipo varchar(24) COLLATE Latin1_General_100_BIN2 NOT NULL,
    autor bigint NOT NULL,
    confirmado_en datetimeoffset(6) NOT NULL,
    partida_factura bigint NULL,
    detalle_recepcion bigint NULL,
    cantidad integer NULL,
    aplicacion_original bigint NULL,
    motivo nvarchar(250) NULL,
    linea_correctiva bigint NULL,
    CONSTRAINT pk_b20 PRIMARY KEY (id),
    CONSTRAINT ck_b20_1 CHECK (id > 0),
    CONSTRAINT ck_b20_2 CHECK (autor > 0),
    CONSTRAINT ck_b20_3 CHECK (partida_factura > 0),
    CONSTRAINT ck_b20_4 CHECK (detalle_recepcion > 0),
    CONSTRAINT ck_b20_5 CHECK (cantidad > 0),
    CONSTRAINT ck_b20_6 CHECK (aplicacion_original > 0),
    CONSTRAINT ck_b20_7 CHECK (linea_correctiva > 0),
    CONSTRAINT ck_b20_8 CHECK ((partida_factura IS NOT NULL AND detalle_recepcion IS NOT NULL AND cantidad IS NOT NULL AND aplicacion_original IS NULL AND motivo IS NULL) OR (partida_factura IS NULL AND detalle_recepcion IS NULL AND cantidad IS NULL AND aplicacion_original IS NOT NULL AND motivo IS NOT NULL)),
    CONSTRAINT ck_b20_9 CHECK (aplicacion_original IS NULL OR aplicacion_original <> id)
);

-- B21
CREATE TABLE dbo.almacenes (
    id bigint IDENTITY(1,1) NOT NULL,
    establecimiento bigint NOT NULL,
    codigo varchar(40) COLLATE Latin1_General_100_BIN2 NOT NULL,
    nombre nvarchar(120) NOT NULL,
    CONSTRAINT pk_b21 PRIMARY KEY (id),
    CONSTRAINT ck_b21_1 CHECK (id > 0),
    CONSTRAINT ck_b21_2 CHECK (establecimiento > 0)
);

-- B22
CREATE TABLE dbo.zonas_almacen (
    id bigint IDENTITY(1,1) NOT NULL,
    almacen bigint NOT NULL,
    codigo varchar(40) COLLATE Latin1_General_100_BIN2 NOT NULL,
    nombre nvarchar(120) NOT NULL,
    CONSTRAINT pk_b22 PRIMARY KEY (id),
    CONSTRAINT ck_b22_1 CHECK (id > 0),
    CONSTRAINT ck_b22_2 CHECK (almacen > 0)
);

-- B23
CREATE TABLE dbo.ubicaciones_almacen (
    id bigint IDENTITY(1,1) NOT NULL,
    zona bigint NOT NULL,
    codigo varchar(40) COLLATE Latin1_General_100_BIN2 NOT NULL,
    activa bit NOT NULL,
    CONSTRAINT pk_b23 PRIMARY KEY (id),
    CONSTRAINT ck_b23_1 CHECK (id > 0),
    CONSTRAINT ck_b23_2 CHECK (zona > 0)
);

-- B24
CREATE TABLE dbo.existencias_inventario (
    id bigint IDENTITY(1,1) NOT NULL,
    ubicacion bigint NOT NULL,
    variante bigint NULL,
    lote bigint NULL,
    CONSTRAINT pk_b24 PRIMARY KEY (id),
    CONSTRAINT ck_b24_1 CHECK (id > 0),
    CONSTRAINT ck_b24_2 CHECK (ubicacion > 0),
    CONSTRAINT ck_b24_3 CHECK (variante > 0),
    CONSTRAINT ck_b24_4 CHECK (lote > 0),
    CONSTRAINT ck_b24_5 CHECK ((CASE WHEN variante IS NULL THEN 0 ELSE 1 END + CASE WHEN lote IS NULL THEN 0 ELSE 1 END) = 1)
);

-- B25
CREATE TABLE dbo.lotes_inventario (
    id bigint IDENTITY(1,1) NOT NULL,
    variante bigint NOT NULL,
    codigo_lote varchar(64) COLLATE Latin1_General_100_BIN2 NOT NULL,
    fabricado_el date NULL,
    vence_el date NULL,
    CONSTRAINT pk_b25 PRIMARY KEY (id),
    CONSTRAINT ck_b25_1 CHECK (id > 0),
    CONSTRAINT ck_b25_2 CHECK (variante > 0)
);

-- B26
CREATE TABLE dbo.movimientos_inventario (
    id bigint IDENTITY(1,1) NOT NULL,
    contabilizado_en datetimeoffset(6) NOT NULL,
    envio bigint NULL,
    recepcion bigint NULL,
    venta_pos bigint NULL,
    transferencia bigint NULL,
    etapa_transferencia varchar(24) COLLATE Latin1_General_100_BIN2 NULL,
    devolucion_cliente bigint NULL,
    devolucion_proveedor bigint NULL,
    ajuste bigint NULL,
    merma_recuperada bigint NULL,
    movimiento_original bigint NULL,
    referencia_confirmacion varchar(64) COLLATE Latin1_General_100_BIN2 NULL,
    CONSTRAINT pk_b26 PRIMARY KEY (id),
    CONSTRAINT ck_b26_1 CHECK (id > 0),
    CONSTRAINT ck_b26_2 CHECK (envio > 0),
    CONSTRAINT ck_b26_3 CHECK (recepcion > 0),
    CONSTRAINT ck_b26_4 CHECK (venta_pos > 0),
    CONSTRAINT ck_b26_5 CHECK (transferencia > 0),
    CONSTRAINT ck_b26_6 CHECK (devolucion_cliente > 0),
    CONSTRAINT ck_b26_7 CHECK (devolucion_proveedor > 0),
    CONSTRAINT ck_b26_8 CHECK (ajuste > 0),
    CONSTRAINT ck_b26_9 CHECK (merma_recuperada > 0),
    CONSTRAINT ck_b26_10 CHECK (movimiento_original > 0),
    CONSTRAINT ck_b26_11 CHECK ((CASE WHEN envio IS NULL THEN 0 ELSE 1 END + CASE WHEN recepcion IS NULL THEN 0 ELSE 1 END + CASE WHEN venta_pos IS NULL THEN 0 ELSE 1 END + CASE WHEN transferencia IS NULL THEN 0 ELSE 1 END + CASE WHEN devolucion_cliente IS NULL THEN 0 ELSE 1 END + CASE WHEN devolucion_proveedor IS NULL THEN 0 ELSE 1 END + CASE WHEN ajuste IS NULL THEN 0 ELSE 1 END + CASE WHEN merma_recuperada IS NULL THEN 0 ELSE 1 END + CASE WHEN movimiento_original IS NULL THEN 0 ELSE 1 END) = 1),
    CONSTRAINT ck_b26_12 CHECK ((transferencia IS NOT NULL AND etapa_transferencia IS NOT NULL AND etapa_transferencia IN ('DESPACHO','RECEPCION','RETORNO')) OR (transferencia IS NULL AND etapa_transferencia IS NULL)),
    CONSTRAINT ck_b26_13 CHECK ((referencia_confirmacion IS NOT NULL AND (transferencia IS NOT NULL OR devolucion_cliente IS NOT NULL OR devolucion_proveedor IS NOT NULL OR merma_recuperada IS NOT NULL)) OR (referencia_confirmacion IS NULL AND transferencia IS NULL AND devolucion_cliente IS NULL AND devolucion_proveedor IS NULL AND merma_recuperada IS NULL)),
    CONSTRAINT ck_b26_14 CHECK (movimiento_original IS NULL OR movimiento_original <> id)
);

-- B27
CREATE TABLE dbo.detalles_movimiento_inventario (
    id bigint IDENTITY(1,1) NOT NULL,
    cantidad integer NULL,
    movimiento bigint NULL,
    posicion bigint NULL,
    asignacion bigint NULL,
    detalle_reserva bigint NULL,
    detalle_recepcion bigint NULL,
    partida_venta bigint NULL,
    partida_transferencia bigint NULL,
    tramo_salida bigint NULL,
    detalle_devolucion_cliente bigint NULL,
    detalle_devolucion_proveedor bigint NULL,
    tramo_original bigint NULL,
    CONSTRAINT pk_b27 PRIMARY KEY (id),
    CONSTRAINT ck_b27_1 CHECK (id > 0),
    CONSTRAINT ck_b27_2 CHECK (cantidad > 0),
    CONSTRAINT ck_b27_3 CHECK (movimiento > 0),
    CONSTRAINT ck_b27_4 CHECK (posicion > 0),
    CONSTRAINT ck_b27_5 CHECK (asignacion > 0),
    CONSTRAINT ck_b27_6 CHECK (detalle_reserva > 0),
    CONSTRAINT ck_b27_7 CHECK (detalle_recepcion > 0),
    CONSTRAINT ck_b27_8 CHECK (partida_venta > 0),
    CONSTRAINT ck_b27_9 CHECK (partida_transferencia > 0),
    CONSTRAINT ck_b27_10 CHECK (tramo_salida > 0),
    CONSTRAINT ck_b27_11 CHECK (detalle_devolucion_cliente > 0),
    CONSTRAINT ck_b27_12 CHECK (detalle_devolucion_proveedor > 0),
    CONSTRAINT ck_b27_13 CHECK (tramo_original > 0),
    CONSTRAINT ck_b27_14 CHECK ((cantidad IS NOT NULL AND movimiento IS NULL AND posicion IS NULL AND asignacion IS NOT NULL AND detalle_reserva IS NOT NULL AND detalle_recepcion IS NULL AND partida_venta IS NULL AND partida_transferencia IS NULL AND tramo_salida IS NULL AND detalle_devolucion_cliente IS NULL AND detalle_devolucion_proveedor IS NULL AND tramo_original IS NULL) OR (cantidad IS NOT NULL AND movimiento IS NULL AND posicion IS NOT NULL AND asignacion IS NULL AND detalle_reserva IS NULL AND detalle_recepcion IS NOT NULL AND partida_venta IS NULL AND partida_transferencia IS NULL AND tramo_salida IS NULL AND detalle_devolucion_cliente IS NULL AND detalle_devolucion_proveedor IS NULL AND tramo_original IS NULL) OR (cantidad IS NOT NULL AND movimiento IS NULL AND posicion IS NOT NULL AND asignacion IS NULL AND detalle_reserva IS NULL AND detalle_recepcion IS NULL AND partida_venta IS NOT NULL AND partida_transferencia IS NULL AND tramo_salida IS NULL AND detalle_devolucion_cliente IS NULL AND detalle_devolucion_proveedor IS NULL AND tramo_original IS NULL) OR (cantidad IS NOT NULL AND movimiento IS NOT NULL AND posicion IS NOT NULL AND asignacion IS NULL AND detalle_reserva IS NULL AND detalle_recepcion IS NULL AND partida_venta IS NULL AND partida_transferencia IS NOT NULL AND tramo_salida IS NULL AND detalle_devolucion_cliente IS NULL AND detalle_devolucion_proveedor IS NULL AND tramo_original IS NULL) OR (cantidad IS NOT NULL AND movimiento IS NOT NULL AND posicion IS NOT NULL AND asignacion IS NULL AND detalle_reserva IS NULL AND detalle_recepcion IS NULL AND partida_venta IS NULL AND partida_transferencia IS NULL AND tramo_salida IS NOT NULL AND detalle_devolucion_cliente IS NULL AND detalle_devolucion_proveedor IS NULL AND tramo_original IS NULL) OR (cantidad IS NOT NULL AND movimiento IS NOT NULL AND posicion IS NOT NULL AND asignacion IS NULL AND detalle_reserva IS NULL AND detalle_recepcion IS NULL AND partida_venta IS NULL AND partida_transferencia IS NULL AND tramo_salida IS NULL AND detalle_devolucion_cliente IS NOT NULL AND detalle_devolucion_proveedor IS NULL AND tramo_original IS NULL) OR (cantidad IS NOT NULL AND movimiento IS NOT NULL AND posicion IS NOT NULL AND asignacion IS NULL AND detalle_reserva IS NULL AND detalle_recepcion IS NULL AND partida_venta IS NULL AND partida_transferencia IS NULL AND tramo_salida IS NULL AND detalle_devolucion_cliente IS NULL AND detalle_devolucion_proveedor IS NOT NULL AND tramo_original IS NULL) OR (cantidad IS NULL AND movimiento IS NOT NULL AND posicion IS NULL AND asignacion IS NULL AND detalle_reserva IS NULL AND detalle_recepcion IS NULL AND partida_venta IS NULL AND partida_transferencia IS NULL AND tramo_salida IS NULL AND detalle_devolucion_cliente IS NULL AND detalle_devolucion_proveedor IS NULL AND tramo_original IS NULL) OR (cantidad IS NOT NULL AND movimiento IS NOT NULL AND posicion IS NOT NULL AND asignacion IS NULL AND detalle_reserva IS NULL AND detalle_recepcion IS NULL AND partida_venta IS NULL AND partida_transferencia IS NULL AND tramo_salida IS NULL AND detalle_devolucion_cliente IS NULL AND detalle_devolucion_proveedor IS NULL AND tramo_original IS NULL) OR (cantidad IS NULL AND movimiento IS NULL AND posicion IS NULL AND asignacion IS NULL AND detalle_reserva IS NULL AND detalle_recepcion IS NULL AND partida_venta IS NULL AND partida_transferencia IS NULL AND tramo_salida IS NULL AND detalle_devolucion_cliente IS NULL AND detalle_devolucion_proveedor IS NULL AND tramo_original IS NOT NULL)),
    CONSTRAINT ck_b27_15 CHECK (tramo_original IS NULL OR tramo_original <> id)
);

-- B28
CREATE TABLE dbo.conteos_fisicos (
    id bigint IDENTITY(1,1) NOT NULL,
    almacen bigint NOT NULL,
    referencia varchar(64) COLLATE Latin1_General_100_BIN2 NOT NULL,
    iniciada_en datetimeoffset(6) NOT NULL,
    cerrada_en datetimeoffset(6) NULL,
    CONSTRAINT pk_b28 PRIMARY KEY (id),
    CONSTRAINT ck_b28_1 CHECK (id > 0),
    CONSTRAINT ck_b28_2 CHECK (almacen > 0)
);

-- B29
CREATE TABLE dbo.detalles_conteo_fisico (
    id bigint IDENTITY(1,1) NOT NULL,
    conteo bigint NOT NULL,
    posicion bigint NOT NULL,
    cantidad_contada integer NOT NULL,
    medida_en datetimeoffset(6) NOT NULL,
    CONSTRAINT pk_b29 PRIMARY KEY (id),
    CONSTRAINT ck_b29_1 CHECK (id > 0),
    CONSTRAINT ck_b29_2 CHECK (conteo > 0),
    CONSTRAINT ck_b29_3 CHECK (posicion > 0),
    CONSTRAINT ck_b29_4 CHECK (cantidad_contada >= 0)
);

-- B30
CREATE TABLE dbo.ajustes_inventario (
    id bigint IDENTITY(1,1) NOT NULL,
    aprobacion bigint NULL,
    merma bigint NULL,
    confirmada_en datetimeoffset(6) NOT NULL,
    CONSTRAINT pk_b30 PRIMARY KEY (id),
    CONSTRAINT ck_b30_1 CHECK (id > 0),
    CONSTRAINT ck_b30_2 CHECK (aprobacion > 0),
    CONSTRAINT ck_b30_3 CHECK (merma > 0),
    CONSTRAINT ck_b30_4 CHECK ((CASE WHEN aprobacion IS NULL THEN 0 ELSE 1 END + CASE WHEN merma IS NULL THEN 0 ELSE 1 END) = 1)
);

-- B31
CREATE TABLE dbo.transferencias_inventario (
    id bigint IDENTITY(1,1) NOT NULL,
    almacen_origen bigint NOT NULL,
    almacen_destino bigint NOT NULL,
    solicitada_en datetimeoffset(6) NOT NULL,
    CONSTRAINT pk_b31 PRIMARY KEY (id),
    CONSTRAINT ck_b31_1 CHECK (id > 0),
    CONSTRAINT ck_b31_2 CHECK (almacen_origen > 0),
    CONSTRAINT ck_b31_3 CHECK (almacen_destino > 0),
    CONSTRAINT ck_b31_4 CHECK (almacen_origen <> almacen_destino)
);

-- B32
CREATE TABLE dbo.detalles_transferencia (
    id bigint IDENTITY(1,1) NOT NULL,
    transferencia bigint NOT NULL,
    numero_linea integer NOT NULL,
    variante bigint NOT NULL,
    cantidad_solicitada integer NOT NULL,
    CONSTRAINT pk_b32 PRIMARY KEY (id),
    CONSTRAINT ck_b32_1 CHECK (id > 0),
    CONSTRAINT ck_b32_2 CHECK (transferencia > 0),
    CONSTRAINT ck_b32_3 CHECK (numero_linea > 0),
    CONSTRAINT ck_b32_4 CHECK (variante > 0),
    CONSTRAINT ck_b32_5 CHECK (cantidad_solicitada > 0)
);

-- B33
CREATE TABLE dbo.envios (
    id bigint IDENTITY(1,1) NOT NULL,
    pedido bigint NULL,
    asignacion_transporte bigint NULL,
    referencia varchar(64) COLLATE Latin1_General_100_BIN2 NOT NULL,
    estado varchar(24) COLLATE Latin1_General_100_BIN2 NOT NULL,
    despachado_en datetimeoffset(6) NULL,
    CONSTRAINT pk_b33 PRIMARY KEY (id),
    CONSTRAINT ck_b33_1 CHECK (id > 0),
    CONSTRAINT ck_b33_2 CHECK (pedido > 0),
    CONSTRAINT ck_b33_3 CHECK (asignacion_transporte > 0)
);

-- B34
CREATE TABLE dbo.paquetes_envio (
    id bigint IDENTITY(1,1) NOT NULL,
    envio bigint NOT NULL,
    numero_paquete integer NOT NULL,
    CONSTRAINT pk_b34 PRIMARY KEY (id),
    CONSTRAINT ck_b34_1 CHECK (id > 0),
    CONSTRAINT ck_b34_2 CHECK (envio > 0),
    CONSTRAINT ck_b34_3 CHECK (numero_paquete > 0)
);

-- B35
CREATE TABLE dbo.rutas_distribucion (
    id bigint IDENTITY(1,1) NOT NULL,
    codigo varchar(40) COLLATE Latin1_General_100_BIN2 NOT NULL,
    numero_edicion integer NOT NULL,
    nombre nvarchar(120) NOT NULL,
    activa bit NOT NULL,
    CONSTRAINT pk_b35 PRIMARY KEY (id),
    CONSTRAINT ck_b35_1 CHECK (id > 0),
    CONSTRAINT ck_b35_2 CHECK (numero_edicion > 0)
);

-- B36
CREATE TABLE dbo.paradas_ruta (
    id bigint IDENTITY(1,1) NOT NULL,
    ruta bigint NOT NULL,
    ordinal integer NOT NULL,
    establecimiento bigint NULL,
    destino nvarchar(200) NULL,
    CONSTRAINT pk_b36 PRIMARY KEY (id),
    CONSTRAINT ck_b36_1 CHECK (id > 0),
    CONSTRAINT ck_b36_2 CHECK (ruta > 0),
    CONSTRAINT ck_b36_3 CHECK (ordinal > 0),
    CONSTRAINT ck_b36_4 CHECK (establecimiento > 0)
);

-- B37
CREATE TABLE dbo.vehiculos (
    id bigint IDENTITY(1,1) NOT NULL,
    codigo varchar(40) COLLATE Latin1_General_100_BIN2 NOT NULL,
    referencia_unidad varchar(64) COLLATE Latin1_General_100_BIN2 NOT NULL,
    activa bit NOT NULL,
    CONSTRAINT pk_b37 PRIMARY KEY (id),
    CONSTRAINT ck_b37_1 CHECK (id > 0)
);

-- B38
CREATE TABLE dbo.conductores (
    id bigint IDENTITY(1,1) NOT NULL,
    empleado bigint NOT NULL,
    identificador_habilitacion varchar(64) COLLATE Latin1_General_100_BIN2 NOT NULL,
    vence_el date NULL,
    CONSTRAINT pk_b38 PRIMARY KEY (id),
    CONSTRAINT ck_b38_1 CHECK (id > 0),
    CONSTRAINT ck_b38_2 CHECK (empleado > 0)
);

-- B39
CREATE TABLE dbo.asignaciones_transporte (
    id bigint IDENTITY(1,1) NOT NULL,
    ruta bigint NOT NULL,
    vehiculo bigint NOT NULL,
    conductor bigint NOT NULL,
    desde datetimeoffset(6) NOT NULL,
    hasta datetimeoffset(6) NULL,
    CONSTRAINT pk_b39 PRIMARY KEY (id),
    CONSTRAINT ck_b39_1 CHECK (id > 0),
    CONSTRAINT ck_b39_2 CHECK (ruta > 0),
    CONSTRAINT ck_b39_3 CHECK (vehiculo > 0),
    CONSTRAINT ck_b39_4 CHECK (conductor > 0),
    CONSTRAINT ck_b39_5 CHECK (hasta IS NULL OR hasta > desde)
);

-- B40
CREATE TABLE dbo.seguimientos_envio (
    id bigint IDENTITY(1,1) NOT NULL,
    envio bigint NULL,
    paquete bigint NULL,
    aprobacion_correccion bigint NULL,
    tipo varchar(24) COLLATE Latin1_General_100_BIN2 NOT NULL,
    ocurrido_en datetimeoffset(6) NOT NULL,
    origen varchar(40) COLLATE Latin1_General_100_BIN2 NOT NULL,
    referencia_evento varchar(64) COLLATE Latin1_General_100_BIN2 NOT NULL,
    CONSTRAINT pk_b40 PRIMARY KEY (id),
    CONSTRAINT ck_b40_1 CHECK (id > 0),
    CONSTRAINT ck_b40_2 CHECK (envio > 0),
    CONSTRAINT ck_b40_3 CHECK (paquete > 0),
    CONSTRAINT ck_b40_4 CHECK (aprobacion_correccion > 0),
    CONSTRAINT ck_b40_5 CHECK ((CASE WHEN envio IS NULL THEN 0 ELSE 1 END + CASE WHEN paquete IS NULL THEN 0 ELSE 1 END + CASE WHEN aprobacion_correccion IS NULL THEN 0 ELSE 1 END) = 1)
);

-- B41
CREATE TABLE dbo.inspecciones_calidad (
    id bigint IDENTITY(1,1) NOT NULL,
    inspector bigint NOT NULL,
    iniciada_en datetimeoffset(6) NOT NULL,
    cerrada_en datetimeoffset(6) NULL,
    referencia varchar(64) COLLATE Latin1_General_100_BIN2 NOT NULL,
    recepcion bigint NULL,
    devolucion bigint NULL,
    posicion bigint NULL,
    CONSTRAINT pk_b41 PRIMARY KEY (id),
    CONSTRAINT ck_b41_1 CHECK (id > 0),
    CONSTRAINT ck_b41_2 CHECK (inspector > 0),
    CONSTRAINT ck_b41_3 CHECK (recepcion > 0),
    CONSTRAINT ck_b41_4 CHECK (devolucion > 0),
    CONSTRAINT ck_b41_5 CHECK (posicion > 0),
    CONSTRAINT ck_b41_6 CHECK ((CASE WHEN recepcion IS NULL THEN 0 ELSE 1 END + CASE WHEN devolucion IS NULL THEN 0 ELSE 1 END + CASE WHEN posicion IS NULL THEN 0 ELSE 1 END) = 1)
);

-- B42
CREATE TABLE dbo.detalles_inspeccion (
    id bigint IDENTITY(1,1) NOT NULL,
    inspeccion bigint NOT NULL,
    numero_linea integer NOT NULL,
    detalle_recepcion bigint NULL,
    detalle_devolucion bigint NULL,
    cantidad_revisada integer NOT NULL,
    resultado varchar(24) COLLATE Latin1_General_100_BIN2 NOT NULL,
    CONSTRAINT pk_b42 PRIMARY KEY (id),
    CONSTRAINT ck_b42_1 CHECK (id > 0),
    CONSTRAINT ck_b42_2 CHECK (inspeccion > 0),
    CONSTRAINT ck_b42_3 CHECK (numero_linea > 0),
    CONSTRAINT ck_b42_4 CHECK (detalle_recepcion > 0),
    CONSTRAINT ck_b42_5 CHECK (detalle_devolucion > 0),
    CONSTRAINT ck_b42_6 CHECK (cantidad_revisada > 0),
    CONSTRAINT ck_b42_7 CHECK (detalle_recepcion IS NULL OR detalle_devolucion IS NULL)
);

-- B43
CREATE TABLE dbo.incidencias_inventario (
    id bigint IDENTITY(1,1) NOT NULL,
    autor bigint NOT NULL,
    tipo varchar(24) COLLATE Latin1_General_100_BIN2 NOT NULL,
    estado varchar(24) COLLATE Latin1_General_100_BIN2 NOT NULL,
    reportada_en datetimeoffset(6) NOT NULL,
    descripcion nvarchar(250) NOT NULL,
    recepcion bigint NULL,
    detalle_recepcion bigint NULL,
    posicion bigint NULL,
    conteo bigint NULL,
    inspeccion bigint NULL,
    tramo bigint NULL,
    CONSTRAINT pk_b43 PRIMARY KEY (id),
    CONSTRAINT ck_b43_1 CHECK (id > 0),
    CONSTRAINT ck_b43_2 CHECK (autor > 0),
    CONSTRAINT ck_b43_3 CHECK (recepcion > 0),
    CONSTRAINT ck_b43_4 CHECK (detalle_recepcion > 0),
    CONSTRAINT ck_b43_5 CHECK (posicion > 0),
    CONSTRAINT ck_b43_6 CHECK (conteo > 0),
    CONSTRAINT ck_b43_7 CHECK (inspeccion > 0),
    CONSTRAINT ck_b43_8 CHECK (tramo > 0)
);

-- B44
CREATE TABLE dbo.mermas_inventario (
    id bigint IDENTITY(1,1) NOT NULL,
    aprobacion bigint NOT NULL,
    confirmada_en datetimeoffset(6) NOT NULL,
    CONSTRAINT pk_b44 PRIMARY KEY (id),
    CONSTRAINT ck_b44_1 CHECK (id > 0),
    CONSTRAINT ck_b44_2 CHECK (aprobacion > 0)
);

-- B45
CREATE TABLE dbo.devoluciones_proveedor (
    id bigint IDENTITY(1,1) NOT NULL,
    proveedor bigint NOT NULL,
    folio varchar(40) COLLATE Latin1_General_100_BIN2 NOT NULL,
    confirmada_en datetimeoffset(6) NULL,
    estado varchar(24) COLLATE Latin1_General_100_BIN2 NOT NULL,
    CONSTRAINT pk_b45 PRIMARY KEY (id),
    CONSTRAINT ck_b45_1 CHECK (id > 0),
    CONSTRAINT ck_b45_2 CHECK (proveedor > 0)
);

-- B46
CREATE TABLE dbo.detalles_devolucion_proveedor (
    id bigint IDENTITY(1,1) NOT NULL,
    devolucion bigint NOT NULL,
    numero_linea integer NOT NULL,
    recepcion bigint NOT NULL,
    cantidad_devuelta integer NOT NULL,
    CONSTRAINT pk_b46 PRIMARY KEY (id),
    CONSTRAINT ck_b46_1 CHECK (id > 0),
    CONSTRAINT ck_b46_2 CHECK (devolucion > 0),
    CONSTRAINT ck_b46_3 CHECK (numero_linea > 0),
    CONSTRAINT ck_b46_4 CHECK (recepcion > 0),
    CONSTRAINT ck_b46_5 CHECK (cantidad_devuelta > 0)
);

-- B47
CREATE TABLE dbo.ordenes_reposicion (
    id bigint IDENTITY(1,1) NOT NULL,
    almacen_destino bigint NOT NULL,
    folio varchar(40) COLLATE Latin1_General_100_BIN2 NOT NULL,
    solicitada_en datetimeoffset(6) NOT NULL,
    estado varchar(24) COLLATE Latin1_General_100_BIN2 NOT NULL,
    CONSTRAINT pk_b47 PRIMARY KEY (id),
    CONSTRAINT ck_b47_1 CHECK (id > 0),
    CONSTRAINT ck_b47_2 CHECK (almacen_destino > 0)
);

-- B48
CREATE TABLE dbo.detalles_reposicion (
    id bigint IDENTITY(1,1) NOT NULL,
    reposicion bigint NOT NULL,
    numero_linea integer NOT NULL,
    variante bigint NOT NULL,
    cantidad integer NOT NULL,
    CONSTRAINT pk_b48 PRIMARY KEY (id),
    CONSTRAINT ck_b48_1 CHECK (id > 0),
    CONSTRAINT ck_b48_2 CHECK (reposicion > 0),
    CONSTRAINT ck_b48_3 CHECK (numero_linea > 0),
    CONSTRAINT ck_b48_4 CHECK (variante > 0),
    CONSTRAINT ck_b48_5 CHECK (cantidad > 0)
);

-- B49
CREATE TABLE dbo.mantenimientos_almacen (
    id bigint IDENTITY(1,1) NOT NULL,
    almacen bigint NOT NULL,
    referencia varchar(64) COLLATE Latin1_General_100_BIN2 NOT NULL,
    programado_en datetimeoffset(6) NOT NULL,
    terminado_en datetimeoffset(6) NULL,
    descripcion nvarchar(250) NOT NULL,
    CONSTRAINT pk_b49 PRIMARY KEY (id),
    CONSTRAINT ck_b49_1 CHECK (id > 0),
    CONSTRAINT ck_b49_2 CHECK (almacen > 0)
);

-- B50
CREATE TABLE dbo.partidas_paquete (
    id bigint IDENTITY(1,1) NOT NULL,
    paquete bigint NOT NULL,
    partida bigint NOT NULL,
    cantidad_empacada integer NOT NULL,
    CONSTRAINT pk_b50 PRIMARY KEY (id),
    CONSTRAINT ck_b50_1 CHECK (paquete > 0),
    CONSTRAINT ck_b50_2 CHECK (partida > 0),
    CONSTRAINT ck_b50_3 CHECK (id > 0),
    CONSTRAINT ck_b50_4 CHECK (cantidad_empacada > 0)
);

-- C01
CREATE TABLE dbo.sucursales (
    id bigint IDENTITY(1,1) NOT NULL,
    codigo varchar(40) COLLATE Latin1_General_100_BIN2 NOT NULL,
    nombre nvarchar(160) NOT NULL,
    tipo varchar(24) COLLATE Latin1_General_100_BIN2 NOT NULL,
    CONSTRAINT pk_c01 PRIMARY KEY (id),
    CONSTRAINT ck_c01_1 CHECK (id > 0)
);

-- C02
CREATE TABLE dbo.departamentos_organizacionales (
    id bigint IDENTITY(1,1) NOT NULL,
    codigo varchar(40) COLLATE Latin1_General_100_BIN2 NOT NULL,
    nombre nvarchar(120) NOT NULL,
    CONSTRAINT pk_c02 PRIMARY KEY (id),
    CONSTRAINT ck_c02_1 CHECK (id > 0)
);

-- C03
CREATE TABLE dbo.areas_sucursal (
    id bigint IDENTITY(1,1) NOT NULL,
    establecimiento bigint NOT NULL,
    departamento bigint NOT NULL,
    codigo varchar(40) COLLATE Latin1_General_100_BIN2 NOT NULL,
    nombre nvarchar(120) NOT NULL,
    CONSTRAINT pk_c03 PRIMARY KEY (id),
    CONSTRAINT ck_c03_1 CHECK (id > 0),
    CONSTRAINT ck_c03_2 CHECK (establecimiento > 0),
    CONSTRAINT ck_c03_3 CHECK (departamento > 0)
);

-- C04
CREATE TABLE dbo.puestos_trabajo (
    id bigint IDENTITY(1,1) NOT NULL,
    codigo varchar(40) COLLATE Latin1_General_100_BIN2 NOT NULL,
    nombre nvarchar(120) NOT NULL,
    descripcion nvarchar(250) NULL,
    CONSTRAINT pk_c04 PRIMARY KEY (id),
    CONSTRAINT ck_c04_1 CHECK (id > 0)
);

-- C05
CREATE TABLE dbo.asignaciones_puesto (
    id bigint IDENTITY(1,1) NOT NULL,
    empleado bigint NOT NULL,
    puesto bigint NOT NULL,
    area bigint NOT NULL,
    desde date NOT NULL,
    hasta date NULL,
    CONSTRAINT pk_c05 PRIMARY KEY (id),
    CONSTRAINT ck_c05_1 CHECK (id > 0),
    CONSTRAINT ck_c05_2 CHECK (empleado > 0),
    CONSTRAINT ck_c05_3 CHECK (puesto > 0),
    CONSTRAINT ck_c05_4 CHECK (area > 0)
);

-- C06
CREATE TABLE dbo.horarios_sucursal (
    id bigint IDENTITY(1,1) NOT NULL,
    establecimiento bigint NOT NULL,
    dia_semana integer NOT NULL,
    ordinal integer NOT NULL,
    abre time(0) NOT NULL,
    cierra time(0) NOT NULL,
    CONSTRAINT pk_c06 PRIMARY KEY (id),
    CONSTRAINT ck_c06_1 CHECK (id > 0),
    CONSTRAINT ck_c06_2 CHECK (establecimiento > 0),
    CONSTRAINT ck_c06_3 CHECK (dia_semana > 0),
    CONSTRAINT ck_c06_4 CHECK (ordinal > 0),
    CONSTRAINT ck_c06_5 CHECK (dia_semana BETWEEN 1 AND 7),
    CONSTRAINT ck_c06_6 CHECK (abre <> cierra)
);

-- C07
CREATE TABLE dbo.calendarios_operativos (
    id bigint IDENTITY(1,1) NOT NULL,
    establecimiento bigint NOT NULL,
    fecha date NOT NULL,
    tipo varchar(24) COLLATE Latin1_General_100_BIN2 NOT NULL,
    motivo nvarchar(160) NULL,
    CONSTRAINT pk_c07 PRIMARY KEY (id),
    CONSTRAINT ck_c07_1 CHECK (id > 0),
    CONSTRAINT ck_c07_2 CHECK (establecimiento > 0)
);

-- C08
CREATE TABLE dbo.centros_costo (
    id bigint IDENTITY(1,1) NOT NULL,
    codigo varchar(40) COLLATE Latin1_General_100_BIN2 NOT NULL,
    nombre nvarchar(120) NOT NULL,
    activo bit NOT NULL,
    CONSTRAINT pk_c08 PRIMARY KEY (id),
    CONSTRAINT ck_c08_1 CHECK (id > 0)
);

-- C09
CREATE TABLE dbo.asignaciones_centro_costo (
    id bigint IDENTITY(1,1) NOT NULL,
    centro bigint NOT NULL,
    area bigint NOT NULL,
    desde date NOT NULL,
    hasta date NULL,
    CONSTRAINT pk_c09 PRIMARY KEY (id),
    CONSTRAINT ck_c09_1 CHECK (id > 0),
    CONSTRAINT ck_c09_2 CHECK (centro > 0),
    CONSTRAINT ck_c09_3 CHECK (area > 0)
);

-- C10
CREATE TABLE dbo.activos_sucursal (
    id bigint IDENTITY(1,1) NOT NULL,
    establecimiento bigint NOT NULL,
    codigo varchar(40) COLLATE Latin1_General_100_BIN2 NOT NULL,
    nombre nvarchar(160) NOT NULL,
    alta_el date NOT NULL,
    baja_el date NULL,
    CONSTRAINT pk_c10 PRIMARY KEY (id),
    CONSTRAINT ck_c10_1 CHECK (id > 0),
    CONSTRAINT ck_c10_2 CHECK (establecimiento > 0)
);

-- C11
CREATE TABLE dbo.empleados (
    id bigint IDENTITY(1,1) NOT NULL,
    numero_empleado varchar(40) COLLATE Latin1_General_100_BIN2 NOT NULL,
    nombre nvarchar(160) NOT NULL,
    alta_el date NOT NULL,
    baja_el date NULL,
    CONSTRAINT pk_c11 PRIMARY KEY (id),
    CONSTRAINT ck_c11_1 CHECK (id > 0)
);

-- C12
CREATE TABLE dbo.contratos_laborales (
    id bigint IDENTITY(1,1) NOT NULL,
    empleado bigint NOT NULL,
    folio varchar(40) COLLATE Latin1_General_100_BIN2 NOT NULL,
    tipo varchar(24) COLLATE Latin1_General_100_BIN2 NOT NULL,
    inicio date NOT NULL,
    fin date NULL,
    CONSTRAINT pk_c12 PRIMARY KEY (id),
    CONSTRAINT ck_c12_1 CHECK (id > 0),
    CONSTRAINT ck_c12_2 CHECK (empleado > 0)
);

-- C13
CREATE TABLE dbo.turnos_empleado (
    id bigint IDENTITY(1,1) NOT NULL,
    empleado bigint NOT NULL,
    area bigint NOT NULL,
    inicio datetimeoffset(6) NOT NULL,
    fin datetimeoffset(6) NOT NULL,
    CONSTRAINT pk_c13 PRIMARY KEY (id),
    CONSTRAINT ck_c13_1 CHECK (id > 0),
    CONSTRAINT ck_c13_2 CHECK (empleado > 0),
    CONSTRAINT ck_c13_3 CHECK (area > 0)
);

-- C14
CREATE TABLE dbo.asistencias (
    id bigint IDENTITY(1,1) NOT NULL,
    turno bigint NOT NULL,
    tipo varchar(24) COLLATE Latin1_General_100_BIN2 NOT NULL,
    ocurrido_en datetimeoffset(6) NOT NULL,
    referencia varchar(64) COLLATE Latin1_General_100_BIN2 NOT NULL,
    CONSTRAINT pk_c14 PRIMARY KEY (id),
    CONSTRAINT ck_c14_1 CHECK (id > 0),
    CONSTRAINT ck_c14_2 CHECK (turno > 0)
);

-- C15
CREATE TABLE dbo.ausencias (
    id bigint IDENTITY(1,1) NOT NULL,
    empleado bigint NOT NULL,
    desde date NOT NULL,
    hasta_exclusiva date NOT NULL,
    tipo varchar(24) COLLATE Latin1_General_100_BIN2 NOT NULL,
    CONSTRAINT pk_c15 PRIMARY KEY (id),
    CONSTRAINT ck_c15_1 CHECK (id > 0),
    CONSTRAINT ck_c15_2 CHECK (empleado > 0)
);

-- C16
CREATE TABLE dbo.solicitudes_vacaciones (
    id bigint IDENTITY(1,1) NOT NULL,
    empleado bigint NOT NULL,
    folio varchar(40) COLLATE Latin1_General_100_BIN2 NOT NULL,
    desde date NOT NULL,
    hasta_exclusiva date NOT NULL,
    estado varchar(24) COLLATE Latin1_General_100_BIN2 NOT NULL,
    CONSTRAINT pk_c16 PRIMARY KEY (id),
    CONSTRAINT ck_c16_1 CHECK (id > 0),
    CONSTRAINT ck_c16_2 CHECK (empleado > 0)
);

-- C17
CREATE TABLE dbo.periodos_nomina (
    id bigint IDENTITY(1,1) NOT NULL,
    codigo varchar(40) COLLATE Latin1_General_100_BIN2 NOT NULL,
    inicio date NOT NULL,
    fin_exclusivo date NOT NULL,
    estado varchar(24) COLLATE Latin1_General_100_BIN2 NOT NULL,
    CONSTRAINT pk_c17 PRIMARY KEY (id),
    CONSTRAINT ck_c17_1 CHECK (id > 0)
);

-- C18
CREATE TABLE dbo.recibos_nomina (
    id bigint IDENTITY(1,1) NOT NULL,
    empleado bigint NOT NULL,
    periodo bigint NOT NULL,
    folio varchar(40) COLLATE Latin1_General_100_BIN2 NOT NULL,
    emitido_en datetimeoffset(6) NULL,
    CONSTRAINT pk_c18 PRIMARY KEY (id),
    CONSTRAINT ck_c18_1 CHECK (id > 0),
    CONSTRAINT ck_c18_2 CHECK (empleado > 0),
    CONSTRAINT ck_c18_3 CHECK (periodo > 0)
);

-- C19
CREATE TABLE dbo.conceptos_nomina (
    id bigint IDENTITY(1,1) NOT NULL,
    codigo varchar(40) COLLATE Latin1_General_100_BIN2 NOT NULL,
    descripcion nvarchar(120) NOT NULL,
    tipo varchar(24) COLLATE Latin1_General_100_BIN2 NOT NULL,
    CONSTRAINT pk_c19 PRIMARY KEY (id),
    CONSTRAINT ck_c19_1 CHECK (id > 0)
);

-- C20
CREATE TABLE dbo.detalles_recibo_nomina (
    id bigint IDENTITY(1,1) NOT NULL,
    recibo bigint NOT NULL,
    numero_linea integer NOT NULL,
    concepto bigint NOT NULL,
    importe decimal(19,2) NOT NULL,
    CONSTRAINT pk_c20 PRIMARY KEY (id),
    CONSTRAINT ck_c20_1 CHECK (id > 0),
    CONSTRAINT ck_c20_2 CHECK (recibo > 0),
    CONSTRAINT ck_c20_3 CHECK (numero_linea > 0),
    CONSTRAINT ck_c20_4 CHECK (concepto > 0),
    CONSTRAINT ck_c20_5 CHECK (importe >= 0)
);

-- C21
CREATE TABLE dbo.cuentas_contables (
    id bigint IDENTITY(1,1) NOT NULL,
    codigo varchar(40) COLLATE Latin1_General_100_BIN2 NOT NULL,
    nombre nvarchar(120) NOT NULL,
    padre bigint NULL,
    activa bit NOT NULL,
    CONSTRAINT pk_c21 PRIMARY KEY (id),
    CONSTRAINT ck_c21_1 CHECK (id > 0),
    CONSTRAINT ck_c21_2 CHECK (padre > 0),
    CONSTRAINT ck_c21_3 CHECK (padre IS NULL OR padre <> id)
);

-- C22
CREATE TABLE dbo.polizas_contables (
    id bigint IDENTITY(1,1) NOT NULL,
    folio varchar(40) COLLATE Latin1_General_100_BIN2 NOT NULL,
    fecha_contable date NOT NULL,
    tipo varchar(24) COLLATE Latin1_General_100_BIN2 NOT NULL,
    concepto nvarchar(250) NOT NULL,
    venta bigint NULL,
    factura bigint NULL,
    poliza_original bigint NULL,
    estado varchar(24) COLLATE Latin1_General_100_BIN2 NOT NULL,
    CONSTRAINT pk_c22 PRIMARY KEY (id),
    CONSTRAINT ck_c22_1 CHECK (id > 0),
    CONSTRAINT ck_c22_2 CHECK (venta > 0),
    CONSTRAINT ck_c22_3 CHECK (factura > 0),
    CONSTRAINT ck_c22_4 CHECK (poliza_original > 0),
    CONSTRAINT ck_c22_5 CHECK ((CASE WHEN venta IS NULL THEN 0 ELSE 1 END + CASE WHEN factura IS NULL THEN 0 ELSE 1 END + CASE WHEN poliza_original IS NULL THEN 0 ELSE 1 END) <= 1),
    CONSTRAINT ck_c22_6 CHECK (poliza_original IS NULL OR poliza_original <> id)
);

-- C23
CREATE TABLE dbo.movimientos_poliza (
    id bigint IDENTITY(1,1) NOT NULL,
    poliza bigint NOT NULL,
    numero_linea integer NOT NULL,
    cuenta bigint NOT NULL,
    lado varchar(1) COLLATE Latin1_General_100_BIN2 NOT NULL,
    importe decimal(19,4) NOT NULL,
    CONSTRAINT pk_c23 PRIMARY KEY (id),
    CONSTRAINT ck_c23_1 CHECK (id > 0),
    CONSTRAINT ck_c23_2 CHECK (poliza > 0),
    CONSTRAINT ck_c23_3 CHECK (numero_linea > 0),
    CONSTRAINT ck_c23_4 CHECK (cuenta > 0),
    CONSTRAINT ck_c23_5 CHECK (importe >= 0),
    CONSTRAINT ck_c23_6 CHECK (lado IN ('C','A')),
    CONSTRAINT ck_c23_7 CHECK (importe > 0)
);

-- C24
CREATE TABLE dbo.periodos_contables (
    id bigint IDENTITY(1,1) NOT NULL,
    fecha_inicio date NOT NULL,
    fecha_fin_exclusiva date NOT NULL,
    estado varchar(1) COLLATE Latin1_General_100_BIN2 NOT NULL,
    CONSTRAINT pk_c24 PRIMARY KEY (id),
    CONSTRAINT ck_c24_1 CHECK (id > 0),
    CONSTRAINT ck_c24_2 CHECK (fecha_fin_exclusiva > fecha_inicio),
    CONSTRAINT ck_c24_3 CHECK (estado IN ('A','C'))
);

-- C25
CREATE TABLE dbo.cuentas_bancarias_empresa (
    id bigint IDENTITY(1,1) NOT NULL,
    institucion varchar(40) COLLATE Latin1_General_100_BIN2 NOT NULL,
    referencia_cuenta varchar(64) COLLATE Latin1_General_100_BIN2 NOT NULL,
    moneda varchar(3) COLLATE Latin1_General_100_BIN2 NOT NULL,
    activa bit NOT NULL,
    CONSTRAINT pk_c25 PRIMARY KEY (id),
    CONSTRAINT ck_c25_1 CHECK (id > 0)
);

-- C26
CREATE TABLE dbo.movimientos_bancarios (
    id bigint IDENTITY(1,1) NOT NULL,
    cuenta bigint NULL,
    referencia_acto varchar(64) COLLATE Latin1_General_100_BIN2 NOT NULL,
    tipo varchar(24) COLLATE Latin1_General_100_BIN2 NOT NULL,
    importe decimal(19,2) NULL,
    estado varchar(24) COLLATE Latin1_General_100_BIN2 NOT NULL,
    por_pagar bigint NULL,
    por_cobrar bigint NULL,
    movimiento_original bigint NULL,
    CONSTRAINT pk_c26 PRIMARY KEY (id),
    CONSTRAINT ck_c26_1 CHECK (id > 0),
    CONSTRAINT ck_c26_2 CHECK (cuenta > 0),
    CONSTRAINT ck_c26_3 CHECK (importe >= 0),
    CONSTRAINT ck_c26_4 CHECK (por_pagar > 0),
    CONSTRAINT ck_c26_5 CHECK (por_cobrar > 0),
    CONSTRAINT ck_c26_6 CHECK (movimiento_original > 0),
    CONSTRAINT ck_c26_7 CHECK ((cuenta IS NOT NULL AND importe IS NOT NULL AND por_pagar IS NOT NULL AND por_cobrar IS NULL AND movimiento_original IS NULL) OR (cuenta IS NOT NULL AND importe IS NOT NULL AND por_pagar IS NULL AND por_cobrar IS NOT NULL AND movimiento_original IS NULL) OR (cuenta IS NULL AND importe IS NULL AND por_pagar IS NULL AND por_cobrar IS NULL AND movimiento_original IS NOT NULL)),
    CONSTRAINT ck_c26_8 CHECK (importe IS NULL OR importe > 0),
    CONSTRAINT ck_c26_9 CHECK (movimiento_original IS NULL OR movimiento_original <> id)
);

-- C27
CREATE TABLE dbo.cuentas_por_pagar (
    id bigint IDENTITY(1,1) NOT NULL,
    factura bigint NULL,
    reconocida_en datetimeoffset(6) NOT NULL,
    CONSTRAINT pk_c27 PRIMARY KEY (id),
    CONSTRAINT ck_c27_1 CHECK (id > 0),
    CONSTRAINT ck_c27_2 CHECK (factura > 0)
);

-- C28
CREATE TABLE dbo.cuentas_por_cobrar (
    id bigint IDENTITY(1,1) NOT NULL,
    nota_credito bigint NULL,
    reconocido_en datetimeoffset(6) NOT NULL,
    importe_original decimal(19,2) NOT NULL,
    CONSTRAINT pk_c28 PRIMARY KEY (id),
    CONSTRAINT ck_c28_1 CHECK (id > 0),
    CONSTRAINT ck_c28_2 CHECK (nota_credito > 0),
    CONSTRAINT ck_c28_3 CHECK (importe_original >= 0),
    CONSTRAINT ck_c28_4 CHECK (importe_original > 0)
);

-- C29
CREATE TABLE dbo.presupuestos (
    id bigint IDENTITY(1,1) NOT NULL,
    codigo varchar(40) COLLATE Latin1_General_100_BIN2 NOT NULL,
    periodo bigint NOT NULL,
    moneda varchar(3) COLLATE Latin1_General_100_BIN2 NOT NULL,
    estado varchar(24) COLLATE Latin1_General_100_BIN2 NOT NULL,
    CONSTRAINT pk_c29 PRIMARY KEY (id),
    CONSTRAINT ck_c29_1 CHECK (id > 0),
    CONSTRAINT ck_c29_2 CHECK (periodo > 0)
);

-- C30
CREATE TABLE dbo.partidas_presupuesto (
    id bigint IDENTITY(1,1) NOT NULL,
    presupuesto bigint NOT NULL,
    numero_linea integer NOT NULL,
    centro bigint NOT NULL,
    cuenta bigint NOT NULL,
    importe decimal(19,2) NOT NULL,
    CONSTRAINT pk_c30 PRIMARY KEY (id),
    CONSTRAINT ck_c30_1 CHECK (id > 0),
    CONSTRAINT ck_c30_2 CHECK (presupuesto > 0),
    CONSTRAINT ck_c30_3 CHECK (numero_linea > 0),
    CONSTRAINT ck_c30_4 CHECK (centro > 0),
    CONSTRAINT ck_c30_5 CHECK (cuenta > 0),
    CONSTRAINT ck_c30_6 CHECK (importe >= 0)
);

-- C31
CREATE TABLE dbo.usuarios (
    id bigint IDENTITY(1,1) NOT NULL,
    identificador varchar(64) COLLATE Latin1_General_100_BIN2 NOT NULL,
    verificador varbinary(512) NOT NULL,
    cliente bigint NULL,
    empleado bigint NULL,
    activa bit NOT NULL,
    CONSTRAINT pk_c31 PRIMARY KEY (id),
    CONSTRAINT ck_c31_1 CHECK (id > 0 OR id BETWEEN -8 AND -1),
    CONSTRAINT ck_c31_2 CHECK (cliente > 0),
    CONSTRAINT ck_c31_3 CHECK (empleado > 0),
    CONSTRAINT ck_c31_4 CHECK ((id > 0 AND (CASE WHEN cliente IS NULL THEN 0 ELSE 1 END + CASE WHEN empleado IS NULL THEN 0 ELSE 1 END) = 1 AND identificador NOT LIKE 'siged-tecnico-%') OR (id BETWEEN -8 AND -1 AND cliente IS NULL AND empleado IS NULL AND activa = 0 AND identificador LIKE 'siged-tecnico-%'))
);

-- C32
CREATE TABLE dbo.roles (
    id bigint IDENTITY(1,1) NOT NULL,
    codigo varchar(40) COLLATE Latin1_General_100_BIN2 NOT NULL,
    descripcion nvarchar(120) NOT NULL,
    CONSTRAINT pk_c32 PRIMARY KEY (id),
    CONSTRAINT ck_c32_1 CHECK (id > 0)
);

-- C33
CREATE TABLE dbo.permisos (
    id bigint IDENTITY(1,1) NOT NULL,
    codigo varchar(40) COLLATE Latin1_General_100_BIN2 NOT NULL,
    descripcion nvarchar(120) NOT NULL,
    CONSTRAINT pk_c33 PRIMARY KEY (id),
    CONSTRAINT ck_c33_1 CHECK (id > 0)
);

-- C34
CREATE TABLE dbo.usuarios_roles (
    id bigint IDENTITY(1,1) NOT NULL,
    usuario bigint NOT NULL,
    rol bigint NOT NULL,
    desde datetimeoffset(6) NOT NULL,
    hasta datetimeoffset(6) NULL,
    CONSTRAINT pk_c34 PRIMARY KEY (id),
    CONSTRAINT ck_c34_1 CHECK (id > 0),
    CONSTRAINT ck_c34_2 CHECK (usuario > 0),
    CONSTRAINT ck_c34_3 CHECK (rol > 0)
);

-- C35
CREATE TABLE dbo.roles_permisos (
    id bigint IDENTITY(1,1) NOT NULL,
    rol bigint NOT NULL,
    permiso bigint NOT NULL,
    CONSTRAINT pk_c35 PRIMARY KEY (id),
    CONSTRAINT ck_c35_1 CHECK (id > 0),
    CONSTRAINT ck_c35_2 CHECK (rol > 0),
    CONSTRAINT ck_c35_3 CHECK (permiso > 0)
);

-- C36
CREATE TABLE dbo.sesiones_usuario (
    id bigint IDENTITY(1,1) NOT NULL,
    usuario bigint NOT NULL,
    referencia_protegida varbinary(512) NOT NULL,
    iniciada_en datetimeoffset(6) NOT NULL,
    vence_en datetimeoffset(6) NOT NULL,
    revocada_en datetimeoffset(6) NULL,
    CONSTRAINT pk_c36 PRIMARY KEY (id),
    CONSTRAINT ck_c36_1 CHECK (id > 0),
    CONSTRAINT ck_c36_2 CHECK (usuario > 0),
    CONSTRAINT ck_c36_3 CHECK (vence_en > iniciada_en),
    CONSTRAINT ck_c36_4 CHECK (revocada_en IS NULL OR revocada_en >= iniciada_en)
);

-- C37
CREATE TABLE dbo.intentos_acceso (
    id bigint IDENTITY(1,1) NOT NULL,
    usuario bigint NULL,
    referencia varchar(64) COLLATE Latin1_General_100_BIN2 NOT NULL,
    ocurrido_en datetimeoffset(6) NOT NULL,
    resultado varchar(24) COLLATE Latin1_General_100_BIN2 NOT NULL,
    CONSTRAINT pk_c37 PRIMARY KEY (id),
    CONSTRAINT ck_c37_1 CHECK (id > 0),
    CONSTRAINT ck_c37_2 CHECK (usuario > 0)
);

-- C38
CREATE TABLE dbo.factores_autenticacion (
    id bigint IDENTITY(1,1) NOT NULL,
    usuario bigint NOT NULL,
    tipo varchar(24) COLLATE Latin1_General_100_BIN2 NOT NULL,
    referencia varchar(64) COLLATE Latin1_General_100_BIN2 NOT NULL,
    material_protegido varbinary(512) NULL,
    registrado_en datetimeoffset(6) NOT NULL,
    revocado_en datetimeoffset(6) NULL,
    CONSTRAINT pk_c38 PRIMARY KEY (id),
    CONSTRAINT ck_c38_1 CHECK (id > 0),
    CONSTRAINT ck_c38_2 CHECK (usuario > 0)
);

-- C39
CREATE TABLE dbo.tokens_recuperacion (
    id bigint IDENTITY(1,1) NOT NULL,
    usuario bigint NOT NULL,
    referencia_protegida varbinary(512) NOT NULL,
    emitida_en datetimeoffset(6) NOT NULL,
    vence_en datetimeoffset(6) NOT NULL,
    usada_en datetimeoffset(6) NULL,
    CONSTRAINT pk_c39 PRIMARY KEY (id),
    CONSTRAINT ck_c39_1 CHECK (id > 0),
    CONSTRAINT ck_c39_2 CHECK (usuario > 0),
    CONSTRAINT ck_c39_3 CHECK (vence_en > emitida_en),
    CONSTRAINT ck_c39_4 CHECK (usada_en IS NULL OR (usada_en >= emitida_en AND usada_en < vence_en))
);

-- C40
CREATE TABLE dbo.bitacoras_acceso (
    id bigint IDENTITY(1,1) NOT NULL,
    usuario bigint NULL,
    recurso varchar(64) COLLATE Latin1_General_100_BIN2 NOT NULL,
    operacion varchar(40) COLLATE Latin1_General_100_BIN2 NOT NULL,
    ocurrido_en datetimeoffset(6) NOT NULL,
    resultado varchar(24) COLLATE Latin1_General_100_BIN2 NOT NULL,
    CONSTRAINT pk_c40 PRIMARY KEY (id),
    CONSTRAINT ck_c40_1 CHECK (id > 0),
    CONSTRAINT ck_c40_2 CHECK (usuario > 0)
);

-- C41
CREATE TABLE dbo.eventos_auditoria (
    id bigint IDENTITY(1,1) NOT NULL,
    referencia_acto varchar(64) COLLATE Latin1_General_100_BIN2 NOT NULL,
    actor bigint NULL,
    tipo varchar(24) COLLATE Latin1_General_100_BIN2 NOT NULL,
    ocurrido_en datetimeoffset(6) NOT NULL,
    incidente bigint NULL,
    evidencia bigint NULL,
    revision_compra bigint NULL,
    movimiento_inventario bigint NULL,
    poliza bigint NULL,
    CONSTRAINT pk_c41 PRIMARY KEY (id),
    CONSTRAINT ck_c41_1 CHECK (id > 0),
    CONSTRAINT ck_c41_2 CHECK (actor > 0),
    CONSTRAINT ck_c41_3 CHECK (incidente > 0),
    CONSTRAINT ck_c41_4 CHECK (evidencia > 0),
    CONSTRAINT ck_c41_5 CHECK (revision_compra > 0),
    CONSTRAINT ck_c41_6 CHECK (movimiento_inventario > 0),
    CONSTRAINT ck_c41_7 CHECK (poliza > 0)
);

-- C42
CREATE TABLE dbo.cambios_datos_auditados (
    id bigint IDENTITY(1,1) NOT NULL,
    evento bigint NOT NULL,
    numero_cambio integer NOT NULL,
    campo varchar(64) COLLATE Latin1_General_100_BIN2 NOT NULL,
    valor_anterior nvarchar(250) NULL,
    valor_nuevo nvarchar(250) NULL,
    CONSTRAINT pk_c42 PRIMARY KEY (id),
    CONSTRAINT ck_c42_1 CHECK (id > 0),
    CONSTRAINT ck_c42_2 CHECK (evento > 0),
    CONSTRAINT ck_c42_3 CHECK (numero_cambio > 0)
);

-- C43
CREATE TABLE dbo.solicitudes_autorizacion (
    id bigint IDENTITY(1,1) NOT NULL,
    solicitante bigint NOT NULL,
    tipo varchar(24) COLLATE Latin1_General_100_BIN2 NOT NULL,
    presentada_en datetimeoffset(6) NOT NULL,
    posicion bigint NULL,
    detalle_conteo bigint NULL,
    tramo_salida bigint NULL,
    exito_entrega bigint NULL,
    cantidad integer NULL,
    variacion integer NULL,
    motivo nvarchar(250) NULL,
    CONSTRAINT pk_c43 PRIMARY KEY (id),
    CONSTRAINT ck_c43_1 CHECK (id > 0),
    CONSTRAINT ck_c43_2 CHECK (solicitante > 0),
    CONSTRAINT ck_c43_3 CHECK (posicion > 0),
    CONSTRAINT ck_c43_4 CHECK (detalle_conteo > 0),
    CONSTRAINT ck_c43_5 CHECK (tramo_salida > 0),
    CONSTRAINT ck_c43_6 CHECK (exito_entrega > 0),
    CONSTRAINT ck_c43_7 CHECK (cantidad > 0),
    CONSTRAINT ck_c43_8 CHECK (variacion <> 0)
);

-- C44
CREATE TABLE dbo.aprobaciones_administrativas (
    id bigint IDENTITY(1,1) NOT NULL,
    solicitud bigint NOT NULL,
    aprobador bigint NOT NULL,
    decision varchar(1) COLLATE Latin1_General_100_BIN2 NOT NULL,
    decidida_en datetimeoffset(6) NOT NULL,
    observacion nvarchar(250) NULL,
    CONSTRAINT pk_c44 PRIMARY KEY (id),
    CONSTRAINT ck_c44_1 CHECK (id > 0),
    CONSTRAINT ck_c44_2 CHECK (solicitud > 0),
    CONSTRAINT ck_c44_3 CHECK (aprobador > 0),
    CONSTRAINT ck_c44_4 CHECK (decision IN ('A','R'))
);

-- C45
CREATE TABLE dbo.documentos_corporativos (
    id bigint IDENTITY(1,1) NOT NULL,
    codigo varchar(40) COLLATE Latin1_General_100_BIN2 NOT NULL,
    titulo nvarchar(200) NOT NULL,
    clase varchar(24) COLLATE Latin1_General_100_BIN2 NOT NULL,
    CONSTRAINT pk_c45 PRIMARY KEY (id),
    CONSTRAINT ck_c45_1 CHECK (id > 0)
);

-- C46
CREATE TABLE dbo.versiones_documento (
    id bigint IDENTITY(1,1) NOT NULL,
    documento bigint NOT NULL,
    numero_version integer NOT NULL,
    publicador bigint NULL,
    publicada_en datetimeoffset(6) NULL,
    vigente_desde datetimeoffset(6) NULL,
    moneda_umbral varchar(3) COLLATE Latin1_General_100_BIN2 NULL,
    umbral decimal(19,4) NULL,
    formula varchar(40) COLLATE Latin1_General_100_BIN2 NULL,
    CONSTRAINT pk_c46 PRIMARY KEY (id),
    CONSTRAINT ck_c46_1 CHECK (id > 0),
    CONSTRAINT ck_c46_2 CHECK (documento > 0),
    CONSTRAINT ck_c46_3 CHECK (numero_version > 0),
    CONSTRAINT ck_c46_4 CHECK (publicador > 0),
    CONSTRAINT ck_c46_5 CHECK (umbral >= 0),
    CONSTRAINT ck_c46_6 CHECK ((publicador IS NULL AND publicada_en IS NULL) OR (publicador IS NOT NULL AND publicada_en IS NOT NULL)),
    CONSTRAINT ck_c46_7 CHECK (vigente_desde IS NULL OR (publicada_en IS NOT NULL AND vigente_desde >= publicada_en)),
    CONSTRAINT ck_c46_8 CHECK (umbral IS NULL OR umbral > 0)
);

-- C47
CREATE TABLE dbo.incidentes_seguridad (
    id bigint IDENTITY(1,1) NOT NULL,
    referencia varchar(64) COLLATE Latin1_General_100_BIN2 NOT NULL,
    reportante bigint NULL,
    abierto_en datetimeoffset(6) NOT NULL,
    estado varchar(24) COLLATE Latin1_General_100_BIN2 NOT NULL,
    CONSTRAINT pk_c47 PRIMARY KEY (id),
    CONSTRAINT ck_c47_1 CHECK (id > 0),
    CONSTRAINT ck_c47_2 CHECK (reportante > 0)
);

-- C48
CREATE TABLE dbo.acciones_correctivas (
    id bigint IDENTITY(1,1) NOT NULL,
    incidente bigint NOT NULL,
    numero_accion integer NOT NULL,
    responsable bigint NOT NULL,
    descripcion nvarchar(250) NOT NULL,
    registrada_en datetimeoffset(6) NOT NULL,
    completada_en datetimeoffset(6) NULL,
    CONSTRAINT pk_c48 PRIMARY KEY (id),
    CONSTRAINT ck_c48_1 CHECK (id > 0),
    CONSTRAINT ck_c48_2 CHECK (incidente > 0),
    CONSTRAINT ck_c48_3 CHECK (numero_accion > 0),
    CONSTRAINT ck_c48_4 CHECK (responsable > 0)
);

-- C49
CREATE TABLE dbo.notificaciones_sistema (
    id bigint IDENTITY(1,1) NOT NULL,
    referencia varchar(64) COLLATE Latin1_General_100_BIN2 NOT NULL,
    tipo varchar(24) COLLATE Latin1_General_100_BIN2 NOT NULL,
    mensaje nvarchar(250) NOT NULL,
    creada_en datetimeoffset(6) NOT NULL,
    CONSTRAINT pk_c49 PRIMARY KEY (id),
    CONSTRAINT ck_c49_1 CHECK (id > 0)
);

-- C50
CREATE TABLE dbo.destinatarios_notificacion (
    id bigint IDENTITY(1,1) NOT NULL,
    notificacion bigint NOT NULL,
    usuario bigint NOT NULL,
    leida_en datetimeoffset(6) NULL,
    CONSTRAINT pk_c50 PRIMARY KEY (id),
    CONSTRAINT ck_c50_1 CHECK (id > 0),
    CONSTRAINT ck_c50_2 CHECK (notificacion > 0),
    CONSTRAINT ck_c50_3 CHECK (usuario > 0)
);

-- Claves candidatas y unicidades condicionales.
CREATE UNIQUE INDEX uq_a01_1 ON dbo.clientes (codigo);
CREATE UNIQUE INDEX uq_a02_1 ON dbo.direcciones_cliente (cliente, alias);
CREATE UNIQUE INDEX uq_a03_1 ON dbo.contactos_cliente (cliente, tipo, valor);
CREATE UNIQUE INDEX uq_a04_1 ON dbo.segmentos_cliente (codigo);
CREATE UNIQUE INDEX uq_a05_1 ON dbo.clientes_segmentos (cliente, segmento, desde);
CREATE UNIQUE INDEX uq_a06_1 ON dbo.cuentas_cliente (cliente);
CREATE UNIQUE INDEX uq_a08_1 ON dbo.solicitudes_datos_personales (folio);
CREATE UNIQUE INDEX uq_a10_1 ON dbo.preferencias_cliente (cliente, ambito);
CREATE UNIQUE INDEX uq_a12_1 ON dbo.variantes_producto (sku);
CREATE UNIQUE INDEX uq_a13_1 ON dbo.marcas (codigo);
CREATE UNIQUE INDEX uq_a14_1 ON dbo.categorias_producto (codigo);
CREATE UNIQUE INDEX uq_a15_1 ON dbo.atributos_producto (codigo);
CREATE UNIQUE INDEX uq_a16_1 ON dbo.valores_atributo (atributo, codigo);
CREATE UNIQUE INDEX uq_a17_1 ON dbo.variantes_atributos (variante, valor);
CREATE UNIQUE INDEX uq_a18_1 ON dbo.imagenes_producto (producto, ordinal);
CREATE UNIQUE INDEX uq_a19_1 ON dbo.listas_precio (codigo);
CREATE UNIQUE INDEX uq_a20_1 ON dbo.precios_producto (lista, variante, vigente_desde);
CREATE UNIQUE INDEX uq_a21_1 ON dbo.terminales_venta (establecimiento, codigo);
CREATE UNIQUE INDEX uq_a22_1 ON dbo.sesiones_caja (terminal) WHERE cerrada_en IS NULL;
CREATE UNIQUE INDEX uq_a23_1 ON dbo.ventas (folio);
CREATE UNIQUE INDEX uq_a23_2 ON dbo.ventas (pedido) WHERE pedido IS NOT NULL;
CREATE UNIQUE INDEX uq_a24_1 ON dbo.detalles_venta (partida_pedido) WHERE partida_pedido IS NOT NULL;
CREATE UNIQUE INDEX uq_a24_2 ON dbo.detalles_venta (venta, numero_linea);
CREATE UNIQUE INDEX uq_a25_1 ON dbo.pagos_venta (referencia_acto);
CREATE UNIQUE INDEX uq_a25_2 ON dbo.pagos_venta (captura) WHERE captura IS NOT NULL;
CREATE UNIQUE INDEX uq_a26_1 ON dbo.metodos_pago (codigo);
CREATE UNIQUE INDEX uq_a27_1 ON dbo.movimientos_caja (referencia);
CREATE UNIQUE INDEX uq_a28_1 ON dbo.cortes_caja (sesion, numero_corte);
CREATE UNIQUE INDEX uq_a29_1 ON dbo.comprobantes_venta (folio);
CREATE UNIQUE INDEX uq_a30_1 ON dbo.historial_estado_venta (venta, numero_evento);
CREATE UNIQUE INDEX uq_a30_2 ON dbo.historial_estado_venta (venta, referencia_acto);
CREATE UNIQUE INDEX uq_a32_1 ON dbo.articulos_carrito (carrito, variante);
CREATE UNIQUE INDEX uq_a33_1 ON dbo.pedidos_online (folio);
CREATE UNIQUE INDEX uq_a34_1 ON dbo.detalles_pedido (pedido, numero_linea);
CREATE UNIQUE INDEX uq_a35_1 ON dbo.historial_estado_pedido (pedido, numero_evento);
CREATE UNIQUE INDEX uq_a35_2 ON dbo.historial_estado_pedido (pedido, referencia_acto);
CREATE UNIQUE INDEX uq_a37_1 ON dbo.detalles_reserva (reserva, partida, posicion);
CREATE UNIQUE INDEX uq_a38_1 ON dbo.transacciones_pago (origen, referencia);
CREATE UNIQUE INDEX uq_a39_1 ON dbo.resenas_producto (cliente, producto);
CREATE UNIQUE INDEX uq_a40_1 ON dbo.listas_deseos (cliente, producto);
CREATE UNIQUE INDEX uq_a41_1 ON dbo.promociones (codigo);
CREATE UNIQUE INDEX uq_a42_1 ON dbo.reglas_promocion (promocion, numero_regla);
CREATE UNIQUE INDEX uq_a43_1 ON dbo.productos_promocion (promocion, variante);
CREATE UNIQUE INDEX uq_a44_1 ON dbo.cupones (codigo);
CREATE UNIQUE INDEX uq_a45_1 ON dbo.redenciones_cupon (cupon, venta);
CREATE UNIQUE INDEX uq_a46_1 ON dbo.devoluciones_venta (folio);
CREATE UNIQUE INDEX uq_a47_1 ON dbo.detalles_devolucion (partida_venta, inicio_asignacion) WHERE inicio_asignacion IS NOT NULL;
CREATE UNIQUE INDEX uq_a47_2 ON dbo.detalles_devolucion (devolucion, partida_venta);
CREATE UNIQUE INDEX uq_a48_1 ON dbo.reembolsos (referencia);
CREATE UNIQUE INDEX uq_a48_2 ON dbo.reembolsos (captura_sin_aplicar) WHERE captura_sin_aplicar IS NOT NULL;
CREATE UNIQUE INDEX uq_a49_1 ON dbo.programas_fidelizacion (codigo);
CREATE UNIQUE INDEX uq_a50_1 ON dbo.movimientos_puntos (referencia);
CREATE UNIQUE INDEX uq_b01_1 ON dbo.proveedores (codigo);
CREATE UNIQUE INDEX uq_b02_1 ON dbo.contactos_proveedor (proveedor, medio, valor);
CREATE UNIQUE INDEX uq_b03_1 ON dbo.direcciones_proveedor (proveedor, alias);
CREATE UNIQUE INDEX uq_b04_1 ON dbo.contratos_proveedor (proveedor, folio);
CREATE UNIQUE INDEX uq_b05_1 ON dbo.productos_proveedor (proveedor, variante);
CREATE UNIQUE INDEX uq_b05_2 ON dbo.productos_proveedor (proveedor, sku_proveedor);
CREATE UNIQUE INDEX uq_b06_1 ON dbo.cotizaciones_proveedor (proveedor, referencia);
CREATE UNIQUE INDEX uq_b07_1 ON dbo.detalles_cotizacion_proveedor (cotizacion, numero_linea);
CREATE UNIQUE INDEX uq_b09_1 ON dbo.documentos_proveedor (proveedor, referencia);
CREATE UNIQUE INDEX uq_b10_1 ON dbo.condiciones_comerciales_proveedor (contrato, tipo, desde);
CREATE UNIQUE INDEX uq_b11_1 ON dbo.solicitudes_compra (folio);
CREATE UNIQUE INDEX uq_b12_1 ON dbo.detalles_solicitud_compra (solicitud, numero_linea);
CREATE UNIQUE INDEX uq_b13_1 ON dbo.ordenes_compra (folio, numero_revision);
CREATE UNIQUE INDEX uq_b14_1 ON dbo.detalles_orden_compra (revision, numero_linea);
CREATE UNIQUE INDEX uq_b15_1 ON dbo.aprobaciones_compra (revision, nivel);
CREATE UNIQUE INDEX uq_b16_1 ON dbo.recepciones_compra (revision, referencia);
CREATE UNIQUE INDEX uq_b17_1 ON dbo.detalles_recepcion (recepcion, partida_orden);
CREATE UNIQUE INDEX uq_b18_1 ON dbo.partidas_factura_proveedor (documento, numero_linea);
CREATE UNIQUE INDEX uq_b20_1 ON dbo.conciliaciones_factura_compra (referencia);
CREATE UNIQUE INDEX uq_b20_2 ON dbo.conciliaciones_factura_compra (aplicacion_original) WHERE aplicacion_original IS NOT NULL;
CREATE UNIQUE INDEX uq_b21_1 ON dbo.almacenes (establecimiento, codigo);
CREATE UNIQUE INDEX uq_b22_1 ON dbo.zonas_almacen (almacen, codigo);
CREATE UNIQUE INDEX uq_b23_1 ON dbo.ubicaciones_almacen (zona, codigo);
CREATE UNIQUE INDEX uq_b24_1 ON dbo.existencias_inventario (ubicacion, variante) WHERE variante IS NOT NULL;
CREATE UNIQUE INDEX uq_b24_2 ON dbo.existencias_inventario (ubicacion, lote) WHERE lote IS NOT NULL;
CREATE UNIQUE INDEX uq_b25_1 ON dbo.lotes_inventario (variante, codigo_lote);
CREATE UNIQUE INDEX uq_b26_1 ON dbo.movimientos_inventario (envio) WHERE envio IS NOT NULL;
CREATE UNIQUE INDEX uq_b26_2 ON dbo.movimientos_inventario (recepcion) WHERE recepcion IS NOT NULL;
CREATE UNIQUE INDEX uq_b26_3 ON dbo.movimientos_inventario (venta_pos) WHERE venta_pos IS NOT NULL;
CREATE UNIQUE INDEX uq_b26_4 ON dbo.movimientos_inventario (ajuste) WHERE ajuste IS NOT NULL;
CREATE UNIQUE INDEX uq_b26_5 ON dbo.movimientos_inventario (movimiento_original) WHERE movimiento_original IS NOT NULL;
CREATE UNIQUE INDEX uq_b26_6 ON dbo.movimientos_inventario (transferencia, referencia_confirmacion) WHERE transferencia IS NOT NULL AND referencia_confirmacion IS NOT NULL;
CREATE UNIQUE INDEX uq_b26_7 ON dbo.movimientos_inventario (devolucion_cliente, referencia_confirmacion) WHERE devolucion_cliente IS NOT NULL AND referencia_confirmacion IS NOT NULL;
CREATE UNIQUE INDEX uq_b26_8 ON dbo.movimientos_inventario (devolucion_proveedor, referencia_confirmacion) WHERE devolucion_proveedor IS NOT NULL AND referencia_confirmacion IS NOT NULL;
CREATE UNIQUE INDEX uq_b26_9 ON dbo.movimientos_inventario (merma_recuperada, referencia_confirmacion) WHERE merma_recuperada IS NOT NULL AND referencia_confirmacion IS NOT NULL;
CREATE UNIQUE INDEX uq_b27_1 ON dbo.detalles_movimiento_inventario (asignacion, detalle_reserva) WHERE asignacion IS NOT NULL AND detalle_reserva IS NOT NULL;
CREATE UNIQUE INDEX uq_b27_2 ON dbo.detalles_movimiento_inventario (detalle_recepcion, posicion) WHERE detalle_recepcion IS NOT NULL AND posicion IS NOT NULL;
CREATE UNIQUE INDEX uq_b27_3 ON dbo.detalles_movimiento_inventario (partida_venta, posicion) WHERE partida_venta IS NOT NULL AND posicion IS NOT NULL;
CREATE UNIQUE INDEX uq_b27_4 ON dbo.detalles_movimiento_inventario (movimiento, partida_transferencia, posicion) WHERE movimiento IS NOT NULL AND partida_transferencia IS NOT NULL AND posicion IS NOT NULL;
CREATE UNIQUE INDEX uq_b27_5 ON dbo.detalles_movimiento_inventario (movimiento, tramo_salida, posicion) WHERE movimiento IS NOT NULL AND tramo_salida IS NOT NULL AND posicion IS NOT NULL;
CREATE UNIQUE INDEX uq_b27_6 ON dbo.detalles_movimiento_inventario (movimiento, detalle_devolucion_cliente, posicion) WHERE movimiento IS NOT NULL AND detalle_devolucion_cliente IS NOT NULL AND posicion IS NOT NULL;
CREATE UNIQUE INDEX uq_b27_7 ON dbo.detalles_movimiento_inventario (movimiento, detalle_devolucion_proveedor, posicion) WHERE movimiento IS NOT NULL AND detalle_devolucion_proveedor IS NOT NULL AND posicion IS NOT NULL;
CREATE UNIQUE INDEX uq_b27_8 ON dbo.detalles_movimiento_inventario (tramo_original) WHERE tramo_original IS NOT NULL;
CREATE UNIQUE INDEX uq_b27_9 ON dbo.detalles_movimiento_inventario (movimiento) WHERE movimiento IS NOT NULL AND posicion IS NULL;
CREATE UNIQUE INDEX uq_b27_10 ON dbo.detalles_movimiento_inventario (movimiento, posicion) WHERE movimiento IS NOT NULL AND posicion IS NOT NULL AND partida_transferencia IS NULL AND tramo_salida IS NULL AND detalle_devolucion_cliente IS NULL AND detalle_devolucion_proveedor IS NULL;
CREATE UNIQUE INDEX uq_b28_1 ON dbo.conteos_fisicos (almacen, referencia);
CREATE UNIQUE INDEX uq_b29_1 ON dbo.detalles_conteo_fisico (conteo, posicion);
CREATE UNIQUE INDEX uq_b30_1 ON dbo.ajustes_inventario (aprobacion) WHERE aprobacion IS NOT NULL;
CREATE UNIQUE INDEX uq_b30_2 ON dbo.ajustes_inventario (merma) WHERE merma IS NOT NULL;
CREATE UNIQUE INDEX uq_b32_1 ON dbo.detalles_transferencia (transferencia, numero_linea);
CREATE UNIQUE INDEX uq_b33_1 ON dbo.envios (referencia);
CREATE UNIQUE INDEX uq_b34_1 ON dbo.paquetes_envio (envio, numero_paquete);
CREATE UNIQUE INDEX uq_b35_1 ON dbo.rutas_distribucion (codigo, numero_edicion);
CREATE UNIQUE INDEX uq_b36_1 ON dbo.paradas_ruta (ruta, ordinal);
CREATE UNIQUE INDEX uq_b37_1 ON dbo.vehiculos (codigo);
CREATE UNIQUE INDEX uq_b38_1 ON dbo.conductores (empleado);
CREATE UNIQUE INDEX uq_b40_1 ON dbo.seguimientos_envio (aprobacion_correccion) WHERE aprobacion_correccion IS NOT NULL;
CREATE UNIQUE INDEX uq_b40_2 ON dbo.seguimientos_envio (origen, referencia_evento);
CREATE UNIQUE INDEX uq_b41_1 ON dbo.inspecciones_calidad (referencia);
CREATE UNIQUE INDEX uq_b42_1 ON dbo.detalles_inspeccion (inspeccion, detalle_recepcion) WHERE detalle_recepcion IS NOT NULL;
CREATE UNIQUE INDEX uq_b42_2 ON dbo.detalles_inspeccion (inspeccion, detalle_devolucion) WHERE detalle_devolucion IS NOT NULL;
CREATE UNIQUE INDEX uq_b42_3 ON dbo.detalles_inspeccion (inspeccion, numero_linea);
CREATE UNIQUE INDEX uq_b42_4 ON dbo.detalles_inspeccion (inspeccion) WHERE detalle_recepcion IS NULL AND detalle_devolucion IS NULL;
CREATE UNIQUE INDEX uq_b44_1 ON dbo.mermas_inventario (aprobacion);
CREATE UNIQUE INDEX uq_b45_1 ON dbo.devoluciones_proveedor (proveedor, folio);
CREATE UNIQUE INDEX uq_b46_1 ON dbo.detalles_devolucion_proveedor (devolucion, numero_linea);
CREATE UNIQUE INDEX uq_b47_1 ON dbo.ordenes_reposicion (folio);
CREATE UNIQUE INDEX uq_b48_1 ON dbo.detalles_reposicion (reposicion, numero_linea);
CREATE UNIQUE INDEX uq_b49_1 ON dbo.mantenimientos_almacen (almacen, referencia);
CREATE UNIQUE INDEX uq_b50_1 ON dbo.partidas_paquete (paquete, partida);
CREATE UNIQUE INDEX uq_c01_1 ON dbo.sucursales (codigo);
CREATE UNIQUE INDEX uq_c02_1 ON dbo.departamentos_organizacionales (codigo);
CREATE UNIQUE INDEX uq_c03_1 ON dbo.areas_sucursal (establecimiento, codigo);
CREATE UNIQUE INDEX uq_c04_1 ON dbo.puestos_trabajo (codigo);
CREATE UNIQUE INDEX uq_c05_1 ON dbo.asignaciones_puesto (empleado, puesto, area, desde);
CREATE UNIQUE INDEX uq_c06_1 ON dbo.horarios_sucursal (establecimiento, dia_semana, ordinal);
CREATE UNIQUE INDEX uq_c07_1 ON dbo.calendarios_operativos (establecimiento, fecha);
CREATE UNIQUE INDEX uq_c08_1 ON dbo.centros_costo (codigo);
CREATE UNIQUE INDEX uq_c09_1 ON dbo.asignaciones_centro_costo (centro, area, desde);
CREATE UNIQUE INDEX uq_c10_1 ON dbo.activos_sucursal (codigo);
CREATE UNIQUE INDEX uq_c11_1 ON dbo.empleados (numero_empleado);
CREATE UNIQUE INDEX uq_c12_1 ON dbo.contratos_laborales (folio);
CREATE UNIQUE INDEX uq_c13_1 ON dbo.turnos_empleado (empleado, inicio);
CREATE UNIQUE INDEX uq_c14_1 ON dbo.asistencias (referencia);
CREATE UNIQUE INDEX uq_c16_1 ON dbo.solicitudes_vacaciones (folio);
CREATE UNIQUE INDEX uq_c17_1 ON dbo.periodos_nomina (codigo);
CREATE UNIQUE INDEX uq_c18_1 ON dbo.recibos_nomina (folio);
CREATE UNIQUE INDEX uq_c18_2 ON dbo.recibos_nomina (empleado, periodo);
CREATE UNIQUE INDEX uq_c19_1 ON dbo.conceptos_nomina (codigo);
CREATE UNIQUE INDEX uq_c20_1 ON dbo.detalles_recibo_nomina (recibo, numero_linea);
CREATE UNIQUE INDEX uq_c21_1 ON dbo.cuentas_contables (codigo);
CREATE UNIQUE INDEX uq_c22_1 ON dbo.polizas_contables (folio);
CREATE UNIQUE INDEX uq_c23_1 ON dbo.movimientos_poliza (poliza, numero_linea);
CREATE UNIQUE INDEX uq_c24_1 ON dbo.periodos_contables (fecha_inicio);
CREATE UNIQUE INDEX uq_c24_2 ON dbo.periodos_contables (fecha_fin_exclusiva);
CREATE UNIQUE INDEX uq_c25_1 ON dbo.cuentas_bancarias_empresa (institucion, referencia_cuenta);
CREATE UNIQUE INDEX uq_c26_1 ON dbo.movimientos_bancarios (referencia_acto);
CREATE UNIQUE INDEX uq_c26_2 ON dbo.movimientos_bancarios (movimiento_original) WHERE movimiento_original IS NOT NULL;
CREATE UNIQUE INDEX uq_c27_1 ON dbo.cuentas_por_pagar (factura) WHERE factura IS NOT NULL;
CREATE UNIQUE INDEX uq_c28_1 ON dbo.cuentas_por_cobrar (nota_credito) WHERE nota_credito IS NOT NULL;
CREATE UNIQUE INDEX uq_c29_1 ON dbo.presupuestos (codigo);
CREATE UNIQUE INDEX uq_c30_1 ON dbo.partidas_presupuesto (presupuesto, numero_linea);
CREATE UNIQUE INDEX uq_c31_1 ON dbo.usuarios (identificador);
CREATE UNIQUE INDEX uq_c31_2 ON dbo.usuarios (cliente) WHERE cliente IS NOT NULL;
CREATE UNIQUE INDEX uq_c31_3 ON dbo.usuarios (empleado) WHERE empleado IS NOT NULL;
CREATE UNIQUE INDEX uq_c32_1 ON dbo.roles (codigo);
CREATE UNIQUE INDEX uq_c33_1 ON dbo.permisos (codigo);
CREATE UNIQUE INDEX uq_c34_1 ON dbo.usuarios_roles (usuario, rol, desde);
CREATE UNIQUE INDEX uq_c35_1 ON dbo.roles_permisos (rol, permiso);
CREATE UNIQUE INDEX uq_c37_1 ON dbo.intentos_acceso (referencia);
CREATE UNIQUE INDEX uq_c38_1 ON dbo.factores_autenticacion (usuario, referencia);
CREATE UNIQUE INDEX uq_c41_1 ON dbo.eventos_auditoria (referencia_acto);
CREATE UNIQUE INDEX uq_c42_1 ON dbo.cambios_datos_auditados (evento, numero_cambio);
CREATE UNIQUE INDEX uq_c45_1 ON dbo.documentos_corporativos (codigo);
CREATE UNIQUE INDEX uq_c46_1 ON dbo.versiones_documento (documento, numero_version);
CREATE UNIQUE INDEX uq_c46_2 ON dbo.versiones_documento (documento, vigente_desde) WHERE publicada_en IS NOT NULL AND vigente_desde IS NOT NULL;
CREATE UNIQUE INDEX uq_c47_1 ON dbo.incidentes_seguridad (referencia);
CREATE UNIQUE INDEX uq_c48_1 ON dbo.acciones_correctivas (incidente, numero_accion);
CREATE UNIQUE INDEX uq_c49_1 ON dbo.notificaciones_sistema (referencia);
CREATE UNIQUE INDEX uq_c50_1 ON dbo.destinatarios_notificacion (notificacion, usuario);

-- Se agregan las FK después de crear todas las tablas y claves de destino.
ALTER TABLE dbo.direcciones_cliente ADD CONSTRAINT fk_a02_cliente FOREIGN KEY (cliente) REFERENCES dbo.clientes (id);
ALTER TABLE dbo.contactos_cliente ADD CONSTRAINT fk_a03_cliente FOREIGN KEY (cliente) REFERENCES dbo.clientes (id);
ALTER TABLE dbo.clientes_segmentos ADD CONSTRAINT fk_a05_cliente FOREIGN KEY (cliente) REFERENCES dbo.clientes (id);
ALTER TABLE dbo.clientes_segmentos ADD CONSTRAINT fk_a05_segmento FOREIGN KEY (segmento) REFERENCES dbo.segmentos_cliente (id);
ALTER TABLE dbo.cuentas_cliente ADD CONSTRAINT fk_a06_cliente FOREIGN KEY (cliente) REFERENCES dbo.clientes (id);
ALTER TABLE dbo.cuentas_cliente ADD CONSTRAINT fk_a06_programa FOREIGN KEY (programa) REFERENCES dbo.programas_fidelizacion (id);
ALTER TABLE dbo.consentimientos_cliente ADD CONSTRAINT fk_a07_cliente FOREIGN KEY (cliente) REFERENCES dbo.clientes (id);
ALTER TABLE dbo.solicitudes_datos_personales ADD CONSTRAINT fk_a08_cliente FOREIGN KEY (cliente) REFERENCES dbo.clientes (id);
ALTER TABLE dbo.metodos_pago_cliente ADD CONSTRAINT fk_a09_cliente FOREIGN KEY (cliente) REFERENCES dbo.clientes (id);
ALTER TABLE dbo.metodos_pago_cliente ADD CONSTRAINT fk_a09_metodo FOREIGN KEY (metodo) REFERENCES dbo.metodos_pago (id);
ALTER TABLE dbo.preferencias_cliente ADD CONSTRAINT fk_a10_cliente FOREIGN KEY (cliente) REFERENCES dbo.clientes (id);
ALTER TABLE dbo.productos ADD CONSTRAINT fk_a11_marca FOREIGN KEY (marca) REFERENCES dbo.marcas (id);
ALTER TABLE dbo.productos ADD CONSTRAINT fk_a11_categoria FOREIGN KEY (categoria) REFERENCES dbo.categorias_producto (id);
ALTER TABLE dbo.variantes_producto ADD CONSTRAINT fk_a12_producto FOREIGN KEY (producto) REFERENCES dbo.productos (id);
ALTER TABLE dbo.categorias_producto ADD CONSTRAINT fk_a14_padre FOREIGN KEY (padre) REFERENCES dbo.categorias_producto (id);
ALTER TABLE dbo.valores_atributo ADD CONSTRAINT fk_a16_atributo FOREIGN KEY (atributo) REFERENCES dbo.atributos_producto (id);
ALTER TABLE dbo.variantes_atributos ADD CONSTRAINT fk_a17_variante FOREIGN KEY (variante) REFERENCES dbo.variantes_producto (id);
ALTER TABLE dbo.variantes_atributos ADD CONSTRAINT fk_a17_valor FOREIGN KEY (valor) REFERENCES dbo.valores_atributo (id);
ALTER TABLE dbo.imagenes_producto ADD CONSTRAINT fk_a18_producto FOREIGN KEY (producto) REFERENCES dbo.productos (id);
ALTER TABLE dbo.precios_producto ADD CONSTRAINT fk_a20_lista FOREIGN KEY (lista) REFERENCES dbo.listas_precio (id);
ALTER TABLE dbo.precios_producto ADD CONSTRAINT fk_a20_variante FOREIGN KEY (variante) REFERENCES dbo.variantes_producto (id);
ALTER TABLE dbo.terminales_venta ADD CONSTRAINT fk_a21_establecimiento FOREIGN KEY (establecimiento) REFERENCES dbo.sucursales (id);
ALTER TABLE dbo.sesiones_caja ADD CONSTRAINT fk_a22_terminal FOREIGN KEY (terminal) REFERENCES dbo.terminales_venta (id);
ALTER TABLE dbo.sesiones_caja ADD CONSTRAINT fk_a22_operador FOREIGN KEY (operador) REFERENCES dbo.usuarios (id);
ALTER TABLE dbo.ventas ADD CONSTRAINT fk_a23_cliente_pos FOREIGN KEY (cliente_pos) REFERENCES dbo.clientes (id);
ALTER TABLE dbo.ventas ADD CONSTRAINT fk_a23_sesion_caja FOREIGN KEY (sesion_caja) REFERENCES dbo.sesiones_caja (id);
ALTER TABLE dbo.ventas ADD CONSTRAINT fk_a23_pedido FOREIGN KEY (pedido) REFERENCES dbo.pedidos_online (id);
ALTER TABLE dbo.detalles_venta ADD CONSTRAINT fk_a24_venta FOREIGN KEY (venta) REFERENCES dbo.ventas (id);
ALTER TABLE dbo.detalles_venta ADD CONSTRAINT fk_a24_variante_pos FOREIGN KEY (variante_pos) REFERENCES dbo.variantes_producto (id);
ALTER TABLE dbo.detalles_venta ADD CONSTRAINT fk_a24_partida_pedido FOREIGN KEY (partida_pedido) REFERENCES dbo.detalles_pedido (id);
ALTER TABLE dbo.pagos_venta ADD CONSTRAINT fk_a25_venta_pos FOREIGN KEY (venta_pos) REFERENCES dbo.ventas (id);
ALTER TABLE dbo.pagos_venta ADD CONSTRAINT fk_a25_metodo_pos FOREIGN KEY (metodo_pos) REFERENCES dbo.metodos_pago (id);
ALTER TABLE dbo.pagos_venta ADD CONSTRAINT fk_a25_captura FOREIGN KEY (captura) REFERENCES dbo.transacciones_pago (id);
ALTER TABLE dbo.movimientos_caja ADD CONSTRAINT fk_a27_sesion FOREIGN KEY (sesion) REFERENCES dbo.sesiones_caja (id);
ALTER TABLE dbo.cortes_caja ADD CONSTRAINT fk_a28_sesion FOREIGN KEY (sesion) REFERENCES dbo.sesiones_caja (id);
ALTER TABLE dbo.comprobantes_venta ADD CONSTRAINT fk_a29_venta FOREIGN KEY (venta) REFERENCES dbo.ventas (id);
ALTER TABLE dbo.historial_estado_venta ADD CONSTRAINT fk_a30_venta FOREIGN KEY (venta) REFERENCES dbo.ventas (id);
ALTER TABLE dbo.historial_estado_venta ADD CONSTRAINT fk_a30_actor FOREIGN KEY (actor) REFERENCES dbo.usuarios (id);
ALTER TABLE dbo.historial_estado_venta ADD CONSTRAINT fk_a30_captura FOREIGN KEY (captura) REFERENCES dbo.transacciones_pago (id);
ALTER TABLE dbo.carritos_compra ADD CONSTRAINT fk_a31_cuenta FOREIGN KEY (cuenta) REFERENCES dbo.cuentas_cliente (id);
ALTER TABLE dbo.articulos_carrito ADD CONSTRAINT fk_a32_carrito FOREIGN KEY (carrito) REFERENCES dbo.carritos_compra (id);
ALTER TABLE dbo.articulos_carrito ADD CONSTRAINT fk_a32_variante FOREIGN KEY (variante) REFERENCES dbo.variantes_producto (id);
ALTER TABLE dbo.pedidos_online ADD CONSTRAINT fk_a33_cliente FOREIGN KEY (cliente) REFERENCES dbo.clientes (id);
ALTER TABLE dbo.detalles_pedido ADD CONSTRAINT fk_a34_pedido FOREIGN KEY (pedido) REFERENCES dbo.pedidos_online (id);
ALTER TABLE dbo.detalles_pedido ADD CONSTRAINT fk_a34_variante FOREIGN KEY (variante) REFERENCES dbo.variantes_producto (id);
ALTER TABLE dbo.historial_estado_pedido ADD CONSTRAINT fk_a35_pedido FOREIGN KEY (pedido) REFERENCES dbo.pedidos_online (id);
ALTER TABLE dbo.historial_estado_pedido ADD CONSTRAINT fk_a35_actor FOREIGN KEY (actor) REFERENCES dbo.usuarios (id);
ALTER TABLE dbo.historial_estado_pedido ADD CONSTRAINT fk_a35_captura FOREIGN KEY (captura) REFERENCES dbo.transacciones_pago (id);
ALTER TABLE dbo.historial_estado_pedido ADD CONSTRAINT fk_a35_envio FOREIGN KEY (envio) REFERENCES dbo.envios (id);
ALTER TABLE dbo.historial_estado_pedido ADD CONSTRAINT fk_a35_evento_entrega FOREIGN KEY (evento_entrega) REFERENCES dbo.seguimientos_envio (id);
ALTER TABLE dbo.reservas_producto ADD CONSTRAINT fk_a36_pedido FOREIGN KEY (pedido) REFERENCES dbo.pedidos_online (id);
ALTER TABLE dbo.detalles_reserva ADD CONSTRAINT fk_a37_reserva FOREIGN KEY (reserva) REFERENCES dbo.reservas_producto (id);
ALTER TABLE dbo.detalles_reserva ADD CONSTRAINT fk_a37_partida FOREIGN KEY (partida) REFERENCES dbo.detalles_pedido (id);
ALTER TABLE dbo.detalles_reserva ADD CONSTRAINT fk_a37_posicion FOREIGN KEY (posicion) REFERENCES dbo.existencias_inventario (id);
ALTER TABLE dbo.transacciones_pago ADD CONSTRAINT fk_a38_pedido FOREIGN KEY (pedido) REFERENCES dbo.pedidos_online (id);
ALTER TABLE dbo.transacciones_pago ADD CONSTRAINT fk_a38_metodo FOREIGN KEY (metodo) REFERENCES dbo.metodos_pago (id);
ALTER TABLE dbo.transacciones_pago ADD CONSTRAINT fk_a38_restitucion FOREIGN KEY (restitucion) REFERENCES dbo.reembolsos (id);
ALTER TABLE dbo.resenas_producto ADD CONSTRAINT fk_a39_cliente FOREIGN KEY (cliente) REFERENCES dbo.clientes (id);
ALTER TABLE dbo.resenas_producto ADD CONSTRAINT fk_a39_producto FOREIGN KEY (producto) REFERENCES dbo.productos (id);
ALTER TABLE dbo.listas_deseos ADD CONSTRAINT fk_a40_cliente FOREIGN KEY (cliente) REFERENCES dbo.clientes (id);
ALTER TABLE dbo.listas_deseos ADD CONSTRAINT fk_a40_producto FOREIGN KEY (producto) REFERENCES dbo.productos (id);
ALTER TABLE dbo.reglas_promocion ADD CONSTRAINT fk_a42_promocion FOREIGN KEY (promocion) REFERENCES dbo.promociones (id);
ALTER TABLE dbo.productos_promocion ADD CONSTRAINT fk_a43_promocion FOREIGN KEY (promocion) REFERENCES dbo.promociones (id);
ALTER TABLE dbo.productos_promocion ADD CONSTRAINT fk_a43_variante FOREIGN KEY (variante) REFERENCES dbo.variantes_producto (id);
ALTER TABLE dbo.cupones ADD CONSTRAINT fk_a44_promocion FOREIGN KEY (promocion) REFERENCES dbo.promociones (id);
ALTER TABLE dbo.redenciones_cupon ADD CONSTRAINT fk_a45_cupon FOREIGN KEY (cupon) REFERENCES dbo.cupones (id);
ALTER TABLE dbo.redenciones_cupon ADD CONSTRAINT fk_a45_venta FOREIGN KEY (venta) REFERENCES dbo.ventas (id);
ALTER TABLE dbo.devoluciones_venta ADD CONSTRAINT fk_a46_venta FOREIGN KEY (venta) REFERENCES dbo.ventas (id);
ALTER TABLE dbo.detalles_devolucion ADD CONSTRAINT fk_a47_devolucion FOREIGN KEY (devolucion) REFERENCES dbo.devoluciones_venta (id);
ALTER TABLE dbo.detalles_devolucion ADD CONSTRAINT fk_a47_partida_venta FOREIGN KEY (partida_venta) REFERENCES dbo.detalles_venta (id);
ALTER TABLE dbo.reembolsos ADD CONSTRAINT fk_a48_pago FOREIGN KEY (pago) REFERENCES dbo.pagos_venta (id);
ALTER TABLE dbo.reembolsos ADD CONSTRAINT fk_a48_captura_sin_aplicar FOREIGN KEY (captura_sin_aplicar) REFERENCES dbo.transacciones_pago (id);
ALTER TABLE dbo.reembolsos ADD CONSTRAINT fk_a48_devolucion FOREIGN KEY (devolucion) REFERENCES dbo.devoluciones_venta (id);
ALTER TABLE dbo.reembolsos ADD CONSTRAINT fk_a48_evento_cancelacion FOREIGN KEY (evento_cancelacion) REFERENCES dbo.historial_estado_pedido (id);
ALTER TABLE dbo.movimientos_puntos ADD CONSTRAINT fk_a50_cuenta FOREIGN KEY (cuenta) REFERENCES dbo.cuentas_cliente (id);
ALTER TABLE dbo.contactos_proveedor ADD CONSTRAINT fk_b02_proveedor FOREIGN KEY (proveedor) REFERENCES dbo.proveedores (id);
ALTER TABLE dbo.direcciones_proveedor ADD CONSTRAINT fk_b03_proveedor FOREIGN KEY (proveedor) REFERENCES dbo.proveedores (id);
ALTER TABLE dbo.contratos_proveedor ADD CONSTRAINT fk_b04_proveedor FOREIGN KEY (proveedor) REFERENCES dbo.proveedores (id);
ALTER TABLE dbo.productos_proveedor ADD CONSTRAINT fk_b05_proveedor FOREIGN KEY (proveedor) REFERENCES dbo.proveedores (id);
ALTER TABLE dbo.productos_proveedor ADD CONSTRAINT fk_b05_variante FOREIGN KEY (variante) REFERENCES dbo.variantes_producto (id);
ALTER TABLE dbo.cotizaciones_proveedor ADD CONSTRAINT fk_b06_proveedor FOREIGN KEY (proveedor) REFERENCES dbo.proveedores (id);
ALTER TABLE dbo.detalles_cotizacion_proveedor ADD CONSTRAINT fk_b07_cotizacion FOREIGN KEY (cotizacion) REFERENCES dbo.cotizaciones_proveedor (id);
ALTER TABLE dbo.detalles_cotizacion_proveedor ADD CONSTRAINT fk_b07_variante FOREIGN KEY (variante) REFERENCES dbo.variantes_producto (id);
ALTER TABLE dbo.evaluaciones_proveedor ADD CONSTRAINT fk_b08_proveedor FOREIGN KEY (proveedor) REFERENCES dbo.proveedores (id);
ALTER TABLE dbo.evaluaciones_proveedor ADD CONSTRAINT fk_b08_evaluador FOREIGN KEY (evaluador) REFERENCES dbo.usuarios (id);
ALTER TABLE dbo.documentos_proveedor ADD CONSTRAINT fk_b09_proveedor FOREIGN KEY (proveedor) REFERENCES dbo.proveedores (id);
ALTER TABLE dbo.condiciones_comerciales_proveedor ADD CONSTRAINT fk_b10_contrato FOREIGN KEY (contrato) REFERENCES dbo.contratos_proveedor (id);
ALTER TABLE dbo.solicitudes_compra ADD CONSTRAINT fk_b11_solicitante FOREIGN KEY (solicitante) REFERENCES dbo.usuarios (id);
ALTER TABLE dbo.detalles_solicitud_compra ADD CONSTRAINT fk_b12_solicitud FOREIGN KEY (solicitud) REFERENCES dbo.solicitudes_compra (id);
ALTER TABLE dbo.detalles_solicitud_compra ADD CONSTRAINT fk_b12_variante FOREIGN KEY (variante) REFERENCES dbo.variantes_producto (id);
ALTER TABLE dbo.ordenes_compra ADD CONSTRAINT fk_b13_proveedor FOREIGN KEY (proveedor) REFERENCES dbo.proveedores (id);
ALTER TABLE dbo.ordenes_compra ADD CONSTRAINT fk_b13_preparador FOREIGN KEY (preparador) REFERENCES dbo.usuarios (id);
ALTER TABLE dbo.detalles_orden_compra ADD CONSTRAINT fk_b14_revision FOREIGN KEY (revision) REFERENCES dbo.ordenes_compra (id);
ALTER TABLE dbo.detalles_orden_compra ADD CONSTRAINT fk_b14_solicitud FOREIGN KEY (solicitud) REFERENCES dbo.detalles_solicitud_compra (id);
ALTER TABLE dbo.detalles_orden_compra ADD CONSTRAINT fk_b14_variante_directa FOREIGN KEY (variante_directa) REFERENCES dbo.variantes_producto (id);
ALTER TABLE dbo.aprobaciones_compra ADD CONSTRAINT fk_b15_revision FOREIGN KEY (revision) REFERENCES dbo.ordenes_compra (id);
ALTER TABLE dbo.aprobaciones_compra ADD CONSTRAINT fk_b15_aprobador FOREIGN KEY (aprobador) REFERENCES dbo.usuarios (id);
ALTER TABLE dbo.recepciones_compra ADD CONSTRAINT fk_b16_revision FOREIGN KEY (revision) REFERENCES dbo.ordenes_compra (id);
ALTER TABLE dbo.detalles_recepcion ADD CONSTRAINT fk_b17_recepcion FOREIGN KEY (recepcion) REFERENCES dbo.recepciones_compra (id);
ALTER TABLE dbo.detalles_recepcion ADD CONSTRAINT fk_b17_partida_orden FOREIGN KEY (partida_orden) REFERENCES dbo.detalles_orden_compra (id);
ALTER TABLE dbo.partidas_factura_proveedor ADD CONSTRAINT fk_b18_documento FOREIGN KEY (documento) REFERENCES dbo.facturas_proveedor (id);
ALTER TABLE dbo.partidas_factura_proveedor ADD CONSTRAINT fk_b18_linea_original FOREIGN KEY (linea_original) REFERENCES dbo.partidas_factura_proveedor (id);
ALTER TABLE dbo.partidas_factura_proveedor ADD CONSTRAINT fk_b18_detalle_devuelto FOREIGN KEY (detalle_devuelto) REFERENCES dbo.detalles_devolucion_proveedor (id);
ALTER TABLE dbo.facturas_proveedor ADD CONSTRAINT fk_b19_proveedor FOREIGN KEY (proveedor) REFERENCES dbo.proveedores (id);
ALTER TABLE dbo.facturas_proveedor ADD CONSTRAINT fk_b19_factura_original FOREIGN KEY (factura_original) REFERENCES dbo.facturas_proveedor (id);
ALTER TABLE dbo.conciliaciones_factura_compra ADD CONSTRAINT fk_b20_autor FOREIGN KEY (autor) REFERENCES dbo.usuarios (id);
ALTER TABLE dbo.conciliaciones_factura_compra ADD CONSTRAINT fk_b20_partida_factura FOREIGN KEY (partida_factura) REFERENCES dbo.partidas_factura_proveedor (id);
ALTER TABLE dbo.conciliaciones_factura_compra ADD CONSTRAINT fk_b20_detalle_recepcion FOREIGN KEY (detalle_recepcion) REFERENCES dbo.detalles_recepcion (id);
ALTER TABLE dbo.conciliaciones_factura_compra ADD CONSTRAINT fk_b20_aplicacion_original FOREIGN KEY (aplicacion_original) REFERENCES dbo.conciliaciones_factura_compra (id);
ALTER TABLE dbo.conciliaciones_factura_compra ADD CONSTRAINT fk_b20_linea_correctiva FOREIGN KEY (linea_correctiva) REFERENCES dbo.partidas_factura_proveedor (id);
ALTER TABLE dbo.almacenes ADD CONSTRAINT fk_b21_establecimiento FOREIGN KEY (establecimiento) REFERENCES dbo.sucursales (id);
ALTER TABLE dbo.zonas_almacen ADD CONSTRAINT fk_b22_almacen FOREIGN KEY (almacen) REFERENCES dbo.almacenes (id);
ALTER TABLE dbo.ubicaciones_almacen ADD CONSTRAINT fk_b23_zona FOREIGN KEY (zona) REFERENCES dbo.zonas_almacen (id);
ALTER TABLE dbo.existencias_inventario ADD CONSTRAINT fk_b24_ubicacion FOREIGN KEY (ubicacion) REFERENCES dbo.ubicaciones_almacen (id);
ALTER TABLE dbo.existencias_inventario ADD CONSTRAINT fk_b24_variante FOREIGN KEY (variante) REFERENCES dbo.variantes_producto (id);
ALTER TABLE dbo.existencias_inventario ADD CONSTRAINT fk_b24_lote FOREIGN KEY (lote) REFERENCES dbo.lotes_inventario (id);
ALTER TABLE dbo.lotes_inventario ADD CONSTRAINT fk_b25_variante FOREIGN KEY (variante) REFERENCES dbo.variantes_producto (id);
ALTER TABLE dbo.movimientos_inventario ADD CONSTRAINT fk_b26_envio FOREIGN KEY (envio) REFERENCES dbo.envios (id);
ALTER TABLE dbo.movimientos_inventario ADD CONSTRAINT fk_b26_recepcion FOREIGN KEY (recepcion) REFERENCES dbo.recepciones_compra (id);
ALTER TABLE dbo.movimientos_inventario ADD CONSTRAINT fk_b26_venta_pos FOREIGN KEY (venta_pos) REFERENCES dbo.ventas (id);
ALTER TABLE dbo.movimientos_inventario ADD CONSTRAINT fk_b26_transferencia FOREIGN KEY (transferencia) REFERENCES dbo.transferencias_inventario (id);
ALTER TABLE dbo.movimientos_inventario ADD CONSTRAINT fk_b26_devolucion_cliente FOREIGN KEY (devolucion_cliente) REFERENCES dbo.devoluciones_venta (id);
ALTER TABLE dbo.movimientos_inventario ADD CONSTRAINT fk_b26_devolucion_proveedor FOREIGN KEY (devolucion_proveedor) REFERENCES dbo.devoluciones_proveedor (id);
ALTER TABLE dbo.movimientos_inventario ADD CONSTRAINT fk_b26_ajuste FOREIGN KEY (ajuste) REFERENCES dbo.ajustes_inventario (id);
ALTER TABLE dbo.movimientos_inventario ADD CONSTRAINT fk_b26_merma_recuperada FOREIGN KEY (merma_recuperada) REFERENCES dbo.mermas_inventario (id);
ALTER TABLE dbo.movimientos_inventario ADD CONSTRAINT fk_b26_movimiento_original FOREIGN KEY (movimiento_original) REFERENCES dbo.movimientos_inventario (id);
ALTER TABLE dbo.detalles_movimiento_inventario ADD CONSTRAINT fk_b27_movimiento FOREIGN KEY (movimiento) REFERENCES dbo.movimientos_inventario (id);
ALTER TABLE dbo.detalles_movimiento_inventario ADD CONSTRAINT fk_b27_posicion FOREIGN KEY (posicion) REFERENCES dbo.existencias_inventario (id);
ALTER TABLE dbo.detalles_movimiento_inventario ADD CONSTRAINT fk_b27_asignacion FOREIGN KEY (asignacion) REFERENCES dbo.partidas_paquete (id);
ALTER TABLE dbo.detalles_movimiento_inventario ADD CONSTRAINT fk_b27_detalle_reserva FOREIGN KEY (detalle_reserva) REFERENCES dbo.detalles_reserva (id);
ALTER TABLE dbo.detalles_movimiento_inventario ADD CONSTRAINT fk_b27_detalle_recepcion FOREIGN KEY (detalle_recepcion) REFERENCES dbo.detalles_recepcion (id);
ALTER TABLE dbo.detalles_movimiento_inventario ADD CONSTRAINT fk_b27_partida_venta FOREIGN KEY (partida_venta) REFERENCES dbo.detalles_venta (id);
ALTER TABLE dbo.detalles_movimiento_inventario ADD CONSTRAINT fk_b27_partida_transferencia FOREIGN KEY (partida_transferencia) REFERENCES dbo.detalles_transferencia (id);
ALTER TABLE dbo.detalles_movimiento_inventario ADD CONSTRAINT fk_b27_tramo_salida FOREIGN KEY (tramo_salida) REFERENCES dbo.detalles_movimiento_inventario (id);
ALTER TABLE dbo.detalles_movimiento_inventario ADD CONSTRAINT fk_b27_detalle_devolucion_cliente FOREIGN KEY (detalle_devolucion_cliente) REFERENCES dbo.detalles_devolucion (id);
ALTER TABLE dbo.detalles_movimiento_inventario ADD CONSTRAINT fk_b27_detalle_devolucion_proveedor FOREIGN KEY (detalle_devolucion_proveedor) REFERENCES dbo.detalles_devolucion_proveedor (id);
ALTER TABLE dbo.detalles_movimiento_inventario ADD CONSTRAINT fk_b27_tramo_original FOREIGN KEY (tramo_original) REFERENCES dbo.detalles_movimiento_inventario (id);
ALTER TABLE dbo.conteos_fisicos ADD CONSTRAINT fk_b28_almacen FOREIGN KEY (almacen) REFERENCES dbo.almacenes (id);
ALTER TABLE dbo.detalles_conteo_fisico ADD CONSTRAINT fk_b29_conteo FOREIGN KEY (conteo) REFERENCES dbo.conteos_fisicos (id);
ALTER TABLE dbo.detalles_conteo_fisico ADD CONSTRAINT fk_b29_posicion FOREIGN KEY (posicion) REFERENCES dbo.existencias_inventario (id);
ALTER TABLE dbo.ajustes_inventario ADD CONSTRAINT fk_b30_aprobacion FOREIGN KEY (aprobacion) REFERENCES dbo.aprobaciones_administrativas (id);
ALTER TABLE dbo.ajustes_inventario ADD CONSTRAINT fk_b30_merma FOREIGN KEY (merma) REFERENCES dbo.mermas_inventario (id);
ALTER TABLE dbo.transferencias_inventario ADD CONSTRAINT fk_b31_almacen_origen FOREIGN KEY (almacen_origen) REFERENCES dbo.almacenes (id);
ALTER TABLE dbo.transferencias_inventario ADD CONSTRAINT fk_b31_almacen_destino FOREIGN KEY (almacen_destino) REFERENCES dbo.almacenes (id);
ALTER TABLE dbo.detalles_transferencia ADD CONSTRAINT fk_b32_transferencia FOREIGN KEY (transferencia) REFERENCES dbo.transferencias_inventario (id);
ALTER TABLE dbo.detalles_transferencia ADD CONSTRAINT fk_b32_variante FOREIGN KEY (variante) REFERENCES dbo.variantes_producto (id);
ALTER TABLE dbo.envios ADD CONSTRAINT fk_b33_pedido FOREIGN KEY (pedido) REFERENCES dbo.pedidos_online (id);
ALTER TABLE dbo.envios ADD CONSTRAINT fk_b33_asignacion_transporte FOREIGN KEY (asignacion_transporte) REFERENCES dbo.asignaciones_transporte (id);
ALTER TABLE dbo.paquetes_envio ADD CONSTRAINT fk_b34_envio FOREIGN KEY (envio) REFERENCES dbo.envios (id);
ALTER TABLE dbo.paradas_ruta ADD CONSTRAINT fk_b36_ruta FOREIGN KEY (ruta) REFERENCES dbo.rutas_distribucion (id);
ALTER TABLE dbo.paradas_ruta ADD CONSTRAINT fk_b36_establecimiento FOREIGN KEY (establecimiento) REFERENCES dbo.sucursales (id);
ALTER TABLE dbo.conductores ADD CONSTRAINT fk_b38_empleado FOREIGN KEY (empleado) REFERENCES dbo.empleados (id);
ALTER TABLE dbo.asignaciones_transporte ADD CONSTRAINT fk_b39_ruta FOREIGN KEY (ruta) REFERENCES dbo.rutas_distribucion (id);
ALTER TABLE dbo.asignaciones_transporte ADD CONSTRAINT fk_b39_vehiculo FOREIGN KEY (vehiculo) REFERENCES dbo.vehiculos (id);
ALTER TABLE dbo.asignaciones_transporte ADD CONSTRAINT fk_b39_conductor FOREIGN KEY (conductor) REFERENCES dbo.conductores (id);
ALTER TABLE dbo.seguimientos_envio ADD CONSTRAINT fk_b40_envio FOREIGN KEY (envio) REFERENCES dbo.envios (id);
ALTER TABLE dbo.seguimientos_envio ADD CONSTRAINT fk_b40_paquete FOREIGN KEY (paquete) REFERENCES dbo.paquetes_envio (id);
ALTER TABLE dbo.seguimientos_envio ADD CONSTRAINT fk_b40_aprobacion_correccion FOREIGN KEY (aprobacion_correccion) REFERENCES dbo.aprobaciones_administrativas (id);
ALTER TABLE dbo.inspecciones_calidad ADD CONSTRAINT fk_b41_inspector FOREIGN KEY (inspector) REFERENCES dbo.usuarios (id);
ALTER TABLE dbo.inspecciones_calidad ADD CONSTRAINT fk_b41_recepcion FOREIGN KEY (recepcion) REFERENCES dbo.recepciones_compra (id);
ALTER TABLE dbo.inspecciones_calidad ADD CONSTRAINT fk_b41_devolucion FOREIGN KEY (devolucion) REFERENCES dbo.devoluciones_venta (id);
ALTER TABLE dbo.inspecciones_calidad ADD CONSTRAINT fk_b41_posicion FOREIGN KEY (posicion) REFERENCES dbo.existencias_inventario (id);
ALTER TABLE dbo.detalles_inspeccion ADD CONSTRAINT fk_b42_inspeccion FOREIGN KEY (inspeccion) REFERENCES dbo.inspecciones_calidad (id);
ALTER TABLE dbo.detalles_inspeccion ADD CONSTRAINT fk_b42_detalle_recepcion FOREIGN KEY (detalle_recepcion) REFERENCES dbo.detalles_recepcion (id);
ALTER TABLE dbo.detalles_inspeccion ADD CONSTRAINT fk_b42_detalle_devolucion FOREIGN KEY (detalle_devolucion) REFERENCES dbo.detalles_devolucion (id);
ALTER TABLE dbo.incidencias_inventario ADD CONSTRAINT fk_b43_autor FOREIGN KEY (autor) REFERENCES dbo.usuarios (id);
ALTER TABLE dbo.incidencias_inventario ADD CONSTRAINT fk_b43_recepcion FOREIGN KEY (recepcion) REFERENCES dbo.recepciones_compra (id);
ALTER TABLE dbo.incidencias_inventario ADD CONSTRAINT fk_b43_detalle_recepcion FOREIGN KEY (detalle_recepcion) REFERENCES dbo.detalles_recepcion (id);
ALTER TABLE dbo.incidencias_inventario ADD CONSTRAINT fk_b43_posicion FOREIGN KEY (posicion) REFERENCES dbo.existencias_inventario (id);
ALTER TABLE dbo.incidencias_inventario ADD CONSTRAINT fk_b43_conteo FOREIGN KEY (conteo) REFERENCES dbo.detalles_conteo_fisico (id);
ALTER TABLE dbo.incidencias_inventario ADD CONSTRAINT fk_b43_inspeccion FOREIGN KEY (inspeccion) REFERENCES dbo.detalles_inspeccion (id);
ALTER TABLE dbo.incidencias_inventario ADD CONSTRAINT fk_b43_tramo FOREIGN KEY (tramo) REFERENCES dbo.detalles_movimiento_inventario (id);
ALTER TABLE dbo.mermas_inventario ADD CONSTRAINT fk_b44_aprobacion FOREIGN KEY (aprobacion) REFERENCES dbo.aprobaciones_administrativas (id);
ALTER TABLE dbo.devoluciones_proveedor ADD CONSTRAINT fk_b45_proveedor FOREIGN KEY (proveedor) REFERENCES dbo.proveedores (id);
ALTER TABLE dbo.detalles_devolucion_proveedor ADD CONSTRAINT fk_b46_devolucion FOREIGN KEY (devolucion) REFERENCES dbo.devoluciones_proveedor (id);
ALTER TABLE dbo.detalles_devolucion_proveedor ADD CONSTRAINT fk_b46_recepcion FOREIGN KEY (recepcion) REFERENCES dbo.detalles_recepcion (id);
ALTER TABLE dbo.ordenes_reposicion ADD CONSTRAINT fk_b47_almacen_destino FOREIGN KEY (almacen_destino) REFERENCES dbo.almacenes (id);
ALTER TABLE dbo.detalles_reposicion ADD CONSTRAINT fk_b48_reposicion FOREIGN KEY (reposicion) REFERENCES dbo.ordenes_reposicion (id);
ALTER TABLE dbo.detalles_reposicion ADD CONSTRAINT fk_b48_variante FOREIGN KEY (variante) REFERENCES dbo.variantes_producto (id);
ALTER TABLE dbo.mantenimientos_almacen ADD CONSTRAINT fk_b49_almacen FOREIGN KEY (almacen) REFERENCES dbo.almacenes (id);
ALTER TABLE dbo.partidas_paquete ADD CONSTRAINT fk_b50_paquete FOREIGN KEY (paquete) REFERENCES dbo.paquetes_envio (id);
ALTER TABLE dbo.partidas_paquete ADD CONSTRAINT fk_b50_partida FOREIGN KEY (partida) REFERENCES dbo.detalles_pedido (id);
ALTER TABLE dbo.areas_sucursal ADD CONSTRAINT fk_c03_establecimiento FOREIGN KEY (establecimiento) REFERENCES dbo.sucursales (id);
ALTER TABLE dbo.areas_sucursal ADD CONSTRAINT fk_c03_departamento FOREIGN KEY (departamento) REFERENCES dbo.departamentos_organizacionales (id);
ALTER TABLE dbo.asignaciones_puesto ADD CONSTRAINT fk_c05_empleado FOREIGN KEY (empleado) REFERENCES dbo.empleados (id);
ALTER TABLE dbo.asignaciones_puesto ADD CONSTRAINT fk_c05_puesto FOREIGN KEY (puesto) REFERENCES dbo.puestos_trabajo (id);
ALTER TABLE dbo.asignaciones_puesto ADD CONSTRAINT fk_c05_area FOREIGN KEY (area) REFERENCES dbo.areas_sucursal (id);
ALTER TABLE dbo.horarios_sucursal ADD CONSTRAINT fk_c06_establecimiento FOREIGN KEY (establecimiento) REFERENCES dbo.sucursales (id);
ALTER TABLE dbo.calendarios_operativos ADD CONSTRAINT fk_c07_establecimiento FOREIGN KEY (establecimiento) REFERENCES dbo.sucursales (id);
ALTER TABLE dbo.asignaciones_centro_costo ADD CONSTRAINT fk_c09_centro FOREIGN KEY (centro) REFERENCES dbo.centros_costo (id);
ALTER TABLE dbo.asignaciones_centro_costo ADD CONSTRAINT fk_c09_area FOREIGN KEY (area) REFERENCES dbo.areas_sucursal (id);
ALTER TABLE dbo.activos_sucursal ADD CONSTRAINT fk_c10_establecimiento FOREIGN KEY (establecimiento) REFERENCES dbo.sucursales (id);
ALTER TABLE dbo.contratos_laborales ADD CONSTRAINT fk_c12_empleado FOREIGN KEY (empleado) REFERENCES dbo.empleados (id);
ALTER TABLE dbo.turnos_empleado ADD CONSTRAINT fk_c13_empleado FOREIGN KEY (empleado) REFERENCES dbo.empleados (id);
ALTER TABLE dbo.turnos_empleado ADD CONSTRAINT fk_c13_area FOREIGN KEY (area) REFERENCES dbo.areas_sucursal (id);
ALTER TABLE dbo.asistencias ADD CONSTRAINT fk_c14_turno FOREIGN KEY (turno) REFERENCES dbo.turnos_empleado (id);
ALTER TABLE dbo.ausencias ADD CONSTRAINT fk_c15_empleado FOREIGN KEY (empleado) REFERENCES dbo.empleados (id);
ALTER TABLE dbo.solicitudes_vacaciones ADD CONSTRAINT fk_c16_empleado FOREIGN KEY (empleado) REFERENCES dbo.empleados (id);
ALTER TABLE dbo.recibos_nomina ADD CONSTRAINT fk_c18_empleado FOREIGN KEY (empleado) REFERENCES dbo.empleados (id);
ALTER TABLE dbo.recibos_nomina ADD CONSTRAINT fk_c18_periodo FOREIGN KEY (periodo) REFERENCES dbo.periodos_nomina (id);
ALTER TABLE dbo.detalles_recibo_nomina ADD CONSTRAINT fk_c20_recibo FOREIGN KEY (recibo) REFERENCES dbo.recibos_nomina (id);
ALTER TABLE dbo.detalles_recibo_nomina ADD CONSTRAINT fk_c20_concepto FOREIGN KEY (concepto) REFERENCES dbo.conceptos_nomina (id);
ALTER TABLE dbo.cuentas_contables ADD CONSTRAINT fk_c21_padre FOREIGN KEY (padre) REFERENCES dbo.cuentas_contables (id);
ALTER TABLE dbo.polizas_contables ADD CONSTRAINT fk_c22_venta FOREIGN KEY (venta) REFERENCES dbo.ventas (id);
ALTER TABLE dbo.polizas_contables ADD CONSTRAINT fk_c22_factura FOREIGN KEY (factura) REFERENCES dbo.facturas_proveedor (id);
ALTER TABLE dbo.polizas_contables ADD CONSTRAINT fk_c22_poliza_original FOREIGN KEY (poliza_original) REFERENCES dbo.polizas_contables (id);
ALTER TABLE dbo.movimientos_poliza ADD CONSTRAINT fk_c23_poliza FOREIGN KEY (poliza) REFERENCES dbo.polizas_contables (id);
ALTER TABLE dbo.movimientos_poliza ADD CONSTRAINT fk_c23_cuenta FOREIGN KEY (cuenta) REFERENCES dbo.cuentas_contables (id);
ALTER TABLE dbo.movimientos_bancarios ADD CONSTRAINT fk_c26_cuenta FOREIGN KEY (cuenta) REFERENCES dbo.cuentas_bancarias_empresa (id);
ALTER TABLE dbo.movimientos_bancarios ADD CONSTRAINT fk_c26_por_pagar FOREIGN KEY (por_pagar) REFERENCES dbo.cuentas_por_pagar (id);
ALTER TABLE dbo.movimientos_bancarios ADD CONSTRAINT fk_c26_por_cobrar FOREIGN KEY (por_cobrar) REFERENCES dbo.cuentas_por_cobrar (id);
ALTER TABLE dbo.movimientos_bancarios ADD CONSTRAINT fk_c26_movimiento_original FOREIGN KEY (movimiento_original) REFERENCES dbo.movimientos_bancarios (id);
ALTER TABLE dbo.cuentas_por_pagar ADD CONSTRAINT fk_c27_factura FOREIGN KEY (factura) REFERENCES dbo.facturas_proveedor (id);
ALTER TABLE dbo.cuentas_por_cobrar ADD CONSTRAINT fk_c28_nota_credito FOREIGN KEY (nota_credito) REFERENCES dbo.facturas_proveedor (id);
ALTER TABLE dbo.presupuestos ADD CONSTRAINT fk_c29_periodo FOREIGN KEY (periodo) REFERENCES dbo.periodos_contables (id);
ALTER TABLE dbo.partidas_presupuesto ADD CONSTRAINT fk_c30_presupuesto FOREIGN KEY (presupuesto) REFERENCES dbo.presupuestos (id);
ALTER TABLE dbo.partidas_presupuesto ADD CONSTRAINT fk_c30_centro FOREIGN KEY (centro) REFERENCES dbo.centros_costo (id);
ALTER TABLE dbo.partidas_presupuesto ADD CONSTRAINT fk_c30_cuenta FOREIGN KEY (cuenta) REFERENCES dbo.cuentas_contables (id);
ALTER TABLE dbo.usuarios ADD CONSTRAINT fk_c31_cliente FOREIGN KEY (cliente) REFERENCES dbo.clientes (id);
ALTER TABLE dbo.usuarios ADD CONSTRAINT fk_c31_empleado FOREIGN KEY (empleado) REFERENCES dbo.empleados (id);
ALTER TABLE dbo.usuarios_roles ADD CONSTRAINT fk_c34_usuario FOREIGN KEY (usuario) REFERENCES dbo.usuarios (id);
ALTER TABLE dbo.usuarios_roles ADD CONSTRAINT fk_c34_rol FOREIGN KEY (rol) REFERENCES dbo.roles (id);
ALTER TABLE dbo.roles_permisos ADD CONSTRAINT fk_c35_rol FOREIGN KEY (rol) REFERENCES dbo.roles (id);
ALTER TABLE dbo.roles_permisos ADD CONSTRAINT fk_c35_permiso FOREIGN KEY (permiso) REFERENCES dbo.permisos (id);
ALTER TABLE dbo.sesiones_usuario ADD CONSTRAINT fk_c36_usuario FOREIGN KEY (usuario) REFERENCES dbo.usuarios (id);
ALTER TABLE dbo.intentos_acceso ADD CONSTRAINT fk_c37_usuario FOREIGN KEY (usuario) REFERENCES dbo.usuarios (id);
ALTER TABLE dbo.factores_autenticacion ADD CONSTRAINT fk_c38_usuario FOREIGN KEY (usuario) REFERENCES dbo.usuarios (id);
ALTER TABLE dbo.tokens_recuperacion ADD CONSTRAINT fk_c39_usuario FOREIGN KEY (usuario) REFERENCES dbo.usuarios (id);
ALTER TABLE dbo.bitacoras_acceso ADD CONSTRAINT fk_c40_usuario FOREIGN KEY (usuario) REFERENCES dbo.usuarios (id);
ALTER TABLE dbo.eventos_auditoria ADD CONSTRAINT fk_c41_actor FOREIGN KEY (actor) REFERENCES dbo.usuarios (id);
ALTER TABLE dbo.eventos_auditoria ADD CONSTRAINT fk_c41_incidente FOREIGN KEY (incidente) REFERENCES dbo.incidentes_seguridad (id);
ALTER TABLE dbo.eventos_auditoria ADD CONSTRAINT fk_c41_evidencia FOREIGN KEY (evidencia) REFERENCES dbo.eventos_auditoria (id);
ALTER TABLE dbo.eventos_auditoria ADD CONSTRAINT fk_c41_revision_compra FOREIGN KEY (revision_compra) REFERENCES dbo.ordenes_compra (id);
ALTER TABLE dbo.eventos_auditoria ADD CONSTRAINT fk_c41_movimiento_inventario FOREIGN KEY (movimiento_inventario) REFERENCES dbo.movimientos_inventario (id);
ALTER TABLE dbo.eventos_auditoria ADD CONSTRAINT fk_c41_poliza FOREIGN KEY (poliza) REFERENCES dbo.polizas_contables (id);
ALTER TABLE dbo.cambios_datos_auditados ADD CONSTRAINT fk_c42_evento FOREIGN KEY (evento) REFERENCES dbo.eventos_auditoria (id);
ALTER TABLE dbo.solicitudes_autorizacion ADD CONSTRAINT fk_c43_solicitante FOREIGN KEY (solicitante) REFERENCES dbo.usuarios (id);
ALTER TABLE dbo.solicitudes_autorizacion ADD CONSTRAINT fk_c43_posicion FOREIGN KEY (posicion) REFERENCES dbo.existencias_inventario (id);
ALTER TABLE dbo.solicitudes_autorizacion ADD CONSTRAINT fk_c43_detalle_conteo FOREIGN KEY (detalle_conteo) REFERENCES dbo.detalles_conteo_fisico (id);
ALTER TABLE dbo.solicitudes_autorizacion ADD CONSTRAINT fk_c43_tramo_salida FOREIGN KEY (tramo_salida) REFERENCES dbo.detalles_movimiento_inventario (id);
ALTER TABLE dbo.solicitudes_autorizacion ADD CONSTRAINT fk_c43_exito_entrega FOREIGN KEY (exito_entrega) REFERENCES dbo.seguimientos_envio (id);
ALTER TABLE dbo.aprobaciones_administrativas ADD CONSTRAINT fk_c44_solicitud FOREIGN KEY (solicitud) REFERENCES dbo.solicitudes_autorizacion (id);
ALTER TABLE dbo.aprobaciones_administrativas ADD CONSTRAINT fk_c44_aprobador FOREIGN KEY (aprobador) REFERENCES dbo.usuarios (id);
ALTER TABLE dbo.versiones_documento ADD CONSTRAINT fk_c46_documento FOREIGN KEY (documento) REFERENCES dbo.documentos_corporativos (id);
ALTER TABLE dbo.versiones_documento ADD CONSTRAINT fk_c46_publicador FOREIGN KEY (publicador) REFERENCES dbo.usuarios (id);
ALTER TABLE dbo.incidentes_seguridad ADD CONSTRAINT fk_c47_reportante FOREIGN KEY (reportante) REFERENCES dbo.usuarios (id);
ALTER TABLE dbo.acciones_correctivas ADD CONSTRAINT fk_c48_incidente FOREIGN KEY (incidente) REFERENCES dbo.incidentes_seguridad (id);
ALTER TABLE dbo.acciones_correctivas ADD CONSTRAINT fk_c48_responsable FOREIGN KEY (responsable) REFERENCES dbo.usuarios (id);
ALTER TABLE dbo.destinatarios_notificacion ADD CONSTRAINT fk_c50_notificacion FOREIGN KEY (notificacion) REFERENCES dbo.notificaciones_sistema (id);
ALTER TABLE dbo.destinatarios_notificacion ADD CONSTRAINT fk_c50_usuario FOREIGN KEY (usuario) REFERENCES dbo.usuarios (id);
-- Identidades tecnicas reservadas. Carecen de acceso interactivo.
SET IDENTITY_INSERT dbo.usuarios ON;
INSERT INTO dbo.usuarios (id, identificador, verificador, activa) VALUES
    (-1, 'siged-tecnico-base', 0x00, 0),
    (-2, 'siged-tecnico-registro', 0x00, 0),
    (-3, 'siged-tecnico-autenticacion', 0x00, 0),
    (-4, 'siged-tecnico-catalogo', 0x00, 0),
    (-5, 'siged-tecnico-replica-catalogo', 0x00, 0),
    (-6, 'siged-tecnico-replica-configuracion', 0x00, 0),
    (-7, 'siged-tecnico-historico', 0x00, 0),
    (-8, 'siged-tecnico-verificacion', 0x00, 0);
SET IDENTITY_INSERT dbo.usuarios OFF;

-- Auditoria transversal y baja logica.
IF (SELECT COUNT(*) FROM sys.tables WHERE schema_id = SCHEMA_ID('dbo')) <> 150
    THROW 51020, 'Se esperan las 150 tablas de SIGED', 1;

DECLARE @aud_tabla sysname;
DECLARE @aud_objeto nvarchar(260);
DECLARE @aud_sql nvarchar(max);
DECLARE aud_tablas CURSOR LOCAL FAST_FORWARD FOR
    SELECT name FROM sys.tables WHERE schema_id = SCHEMA_ID('dbo') ORDER BY name;
OPEN aud_tablas;
FETCH NEXT FROM aud_tablas INTO @aud_tabla;
WHILE @@FETCH_STATUS = 0
BEGIN
    SET @aud_objeto = N'[dbo].' + QUOTENAME(@aud_tabla);
    SET @aud_sql = N'ALTER TABLE ' + @aud_objeto + N' ADD
        aud_creado_por bigint NOT NULL CONSTRAINT ' + QUOTENAME(N'df_aud_creado_' + @aud_tabla) + N' DEFAULT (-1),
        aud_creado_en datetimeoffset(6) NOT NULL DEFAULT (TODATETIMEOFFSET(SYSUTCDATETIME(), ''+00:00'')),
        aud_modificado_por bigint NULL,
        aud_modificado_en datetimeoffset(6) NULL,
        aud_eliminado_por bigint NULL,
        aud_eliminado_en datetimeoffset(6) NULL,
        CONSTRAINT ' + QUOTENAME(N'ck_aud_' + @aud_tabla) + N' CHECK (
            ((aud_modificado_por IS NULL AND aud_modificado_en IS NULL)
                OR (aud_modificado_por IS NOT NULL
                    AND aud_modificado_en IS NOT NULL AND aud_modificado_en >= aud_creado_en))
            AND ((aud_eliminado_por IS NULL AND aud_eliminado_en IS NULL)
                OR (aud_eliminado_por IS NOT NULL
                    AND aud_eliminado_en IS NOT NULL AND aud_eliminado_en >= aud_creado_en))
        ),
        CONSTRAINT ' + QUOTENAME(N'fk_aud_creado_' + @aud_tabla) + N' FOREIGN KEY (aud_creado_por) REFERENCES dbo.usuarios(id),
        CONSTRAINT ' + QUOTENAME(N'fk_aud_modificado_' + @aud_tabla) + N' FOREIGN KEY (aud_modificado_por) REFERENCES dbo.usuarios(id),
        CONSTRAINT ' + QUOTENAME(N'fk_aud_eliminado_' + @aud_tabla) + N' FOREIGN KEY (aud_eliminado_por) REFERENCES dbo.usuarios(id);';
    EXEC sys.sp_executesql @aud_sql;
    SET @aud_sql = N'ALTER TABLE ' + @aud_objeto
        + N' ADD aud_activo AS CONVERT(bit, CASE WHEN aud_eliminado_en IS NULL THEN 1 ELSE 0 END);';
    EXEC sys.sp_executesql @aud_sql;
    SET @aud_sql = N'CREATE TRIGGER [dbo].' + QUOTENAME(N'tr_aud_no_delete_' + @aud_tabla)
        + N' ON ' + @aud_objeto + N' INSTEAD OF DELETE AS
        BEGIN
            SET NOCOUNT ON;
            IF EXISTS (SELECT 1 FROM deleted)
                THROW 51021, ''SIGED: use la baja logica'', 1;
        END;';
    EXEC sys.sp_executesql @aud_sql;
    FETCH NEXT FROM aud_tablas INTO @aud_tabla;
END;
CLOSE aud_tablas;
DEALLOCATE aud_tablas;
COMMIT;
