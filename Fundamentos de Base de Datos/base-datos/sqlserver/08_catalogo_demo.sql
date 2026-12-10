-- Catálogo adicional de demostración. Requiere 02_carga_completa_SIGED.sql.
-- 16 artículos, 255 piezas de entrada. Prefijo DEMO-CAT, separado de la carga base.
SET NOCOUNT ON;
SET XACT_ABORT ON;
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;

DECLARE @grupos TABLE (
    codigo varchar(64) COLLATE Latin1_General_100_BIN2 PRIMARY KEY, categoria nvarchar(250) NOT NULL, marca nvarchar(250) NOT NULL
);
DECLARE @articulos TABLE (
    linea integer PRIMARY KEY, grupo varchar(64) COLLATE Latin1_General_100_BIN2 NOT NULL, sku varchar(64) COLLATE Latin1_General_100_BIN2 NOT NULL UNIQUE,
    nombre nvarchar(250) NOT NULL, descripcion nvarchar(250) NOT NULL,
    precio decimal(19,4) NOT NULL, costo decimal(19,4) NOT NULL,
    stock integer NOT NULL, por_lote bit NOT NULL
);

INSERT INTO @grupos (codigo, categoria, marca) VALUES
    ('DEMO-CAT-COC', 'Cocina y mesa', 'Casa Brava'),
    ('DEMO-CAT-OFI', N'Papelería y oficina', 'Punto Olivo'),
    ('DEMO-CAT-DEP', 'Deportes y aire libre', 'Ruta Clara'),
    ('DEMO-CAT-HOG', N'Organización del hogar', 'Espacio Nube');

INSERT INTO @articulos (linea, grupo, sku, nombre, descripcion, precio, costo, stock, por_lote) VALUES
    (1, 'DEMO-CAT-COC', 'DEMO-CAT-SARTEN', N'Sartén antiadherente de 24 cm', N'Mango ergonómico y base plana.', 379, 240, 24, 0),
    (2, 'DEMO-CAT-COC', 'DEMO-CAT-TERM750', 'Termo de acero inoxidable de 750 ml', 'Tapa de rosca con sello de silicona.', 329, 210, 18, 0),
    (3, 'DEMO-CAT-COC', 'DEMO-CAT-VASOS4', 'Juego de cuatro vasos de vidrio', 'Vasos transparentes de 350 ml.', 249, 150, 12, 1),
    (4, 'DEMO-CAT-COC', 'DEMO-CAT-BASC5', N'Báscula digital de cocina de 5 kg', N'Pantalla LCD y función de tara.', 299, 185, 7, 0),
    (5, 'DEMO-CAT-OFI', 'DEMO-CAT-CUAD100', 'Cuaderno profesional de 100 hojas', N'Papel rayado y espiral metálico.', 89, 49, 40, 1),
    (6, 'DEMO-CAT-OFI', 'DEMO-CAT-PLUMAS8', N'Paquete de ocho bolígrafos de gel', 'Punta de 0.7 mm, tinta surtida.', 109, 64, 25, 1),
    (7, 'DEMO-CAT-OFI', 'DEMO-CAT-CINTA302', 'Paquete de dos cintas adhesivas', 'Rollos transparentes de 30 m.', 59, 30, 32, 1),
    (8, 'DEMO-CAT-OFI', 'DEMO-CAT-CARPETA', N'Carpeta de tres argollas tamaño carta', N'Cubierta semirrígida y lomo de 2 pulgadas.', 129, 75, 10, 0),
    (9, 'DEMO-CAT-DEP', 'DEMO-CAT-BANDA3', 'Juego de tres bandas de resistencia', 'Tres niveles de resistencia para ejercicio.', 279, 165, 16, 0),
    (10, 'DEMO-CAT-DEP', 'DEMO-CAT-TAPETE', 'Tapete de yoga de 6 mm', 'Superficie antideslizante en color verde.', 449, 280, 9, 0),
    (11, 'DEMO-CAT-DEP', 'DEMO-CAT-CUERDA', 'Cuerda ajustable para saltar', 'Cable recubierto de 2.8 m.', 159, 96, 2, 0),
    (12, 'DEMO-CAT-DEP', 'DEMO-CAT-LINTERNA', 'Linterna frontal LED recargable', 'Correa ajustable y carga por USB-C.', 349, 220, 0, 0),
    (13, 'DEMO-CAT-HOG', 'DEMO-CAT-CAJA18', 'Caja organizadora transparente de 18 L', 'Tapa con broches laterales.', 239, 145, 20, 0),
    (14, 'DEMO-CAT-HOG', 'DEMO-CAT-PERCHAS6', 'Juego de seis perchas antideslizantes', 'Recubrimiento suave y gancho giratorio.', 149, 88, 14, 0),
    (15, 'DEMO-CAT-HOG', 'DEMO-CAT-CESTA32', 'Cesta plegable para ropa de 32 L', 'Dos asas y estructura plegable.', 319, 198, 11, 0),
    (16, 'DEMO-CAT-HOG', 'DEMO-CAT-SEP6', N'Juego de seis separadores para cajón', N'Piezas ajustables para accesorios pequeños.', 189, 113, 15, 0);

BEGIN TRY
    BEGIN TRANSACTION;
    DECLARE @actor bigint = -4;
    DECLARE @ahora datetimeoffset(6) = SYSDATETIMEOFFSET();
    DECLARE @ubicacion bigint, @proveedor bigint, @preparador bigint, @orden bigint, @recepcion bigint;
    DECLARE @bloqueo int;
    EXEC @bloqueo = sys.sp_getapplock @Resource = 'SIGED:catalogo-demo', @LockMode = 'Exclusive',
        @LockOwner = 'Transaction', @LockTimeout = 10000;
    IF @bloqueo < 0
        THROW 51080, N'No se pudo bloquear la carga de catálogo.', 1;

    IF EXISTS (SELECT 1 FROM dbo.ordenes_compra WHERE folio = 'DEMO-CAT-OC-1' AND numero_revision = 1)
    BEGIN
        PRINT N'El catálogo de demostración ya se cargó.';
    END ELSE
    BEGIN
        SELECT @ubicacion = u.id
        FROM dbo.ubicaciones_almacen u
        JOIN dbo.zonas_almacen z ON z.id = u.zona AND z.aud_activo = 1
        JOIN dbo.almacenes a ON a.id = z.almacen AND a.aud_activo = 1
        WHERE u.codigo = 'CARGA-UBI-1' AND z.codigo = 'CARGA-ZONA-1' AND u.activa = 1 AND u.aud_activo = 1;
        SELECT @proveedor = o.proveedor, @preparador = o.preparador
        FROM dbo.ordenes_compra o
        JOIN dbo.proveedores p ON p.id = o.proveedor AND p.aud_activo = 1
        JOIN dbo.usuarios u ON u.id = o.preparador AND u.aud_activo = 1
        WHERE o.folio = 'CARGA-OC-1' AND o.numero_revision = 1 AND o.aud_activo = 1;

        IF @ubicacion IS NULL OR @proveedor IS NULL
            THROW 51081, N'Se requiere la carga académica con CARGA-OC-1 y CARGA-UBI-1 vigentes.', 1;

        INSERT INTO dbo.marcas (codigo, nombre, aud_creado_por)
        SELECT codigo, marca, @actor FROM @grupos;

        INSERT INTO dbo.categorias_producto (codigo, nombre, aud_creado_por)
        SELECT codigo, categoria, @actor FROM @grupos;

        INSERT INTO dbo.productos (marca, categoria, nombre, descripcion, activo, aud_creado_por)
        SELECT m.id, c.id, a.nombre, a.descripcion, 1, @actor
        FROM @articulos a
        JOIN dbo.marcas m ON m.codigo = a.grupo
        JOIN dbo.categorias_producto c ON c.codigo = a.grupo;

        INSERT INTO dbo.variantes_producto (producto, sku, control_por_lote, activo, aud_creado_por)
        SELECT p.id, a.sku, a.por_lote, 1, @actor
        FROM @articulos a
        JOIN dbo.categorias_producto c ON c.codigo = a.grupo
        JOIN dbo.productos p ON p.categoria = c.id AND p.nombre = a.nombre;

        INSERT INTO dbo.listas_precio (codigo, nombre, moneda, activa, aud_creado_por)
        VALUES ('DEMO-CAT-MXN', N'Precios de demostración', 'MXN', 1, @actor);

        INSERT INTO dbo.precios_producto (lista, variante, vigente_desde, importe, aud_creado_por)
        SELECT l.id, v.id, @ahora, a.precio, @actor
        FROM @articulos a
        JOIN dbo.variantes_producto v ON v.sku = a.sku
        JOIN dbo.listas_precio l ON l.codigo = 'DEMO-CAT-MXN';

        -- Recepción inicial de demostración con proveedor y ubicación de la carga académica.
        INSERT INTO dbo.ordenes_compra (folio, numero_revision, proveedor, preparador, presentada_en, estado, aud_creado_por)
        VALUES ('DEMO-CAT-OC-1', 1, @proveedor, @preparador, @ahora, 'EMITIDA', @actor);
        SELECT @orden = id
        FROM dbo.ordenes_compra WHERE folio = 'DEMO-CAT-OC-1' AND numero_revision = 1;

        INSERT INTO dbo.detalles_orden_compra (revision, numero_linea, variante_directa, cantidad_autorizada, costo_neto, aud_creado_por)
        SELECT @orden, a.linea, v.id, a.stock, a.costo, @actor
        FROM @articulos a JOIN dbo.variantes_producto v ON v.sku = a.sku
        WHERE a.stock > 0;

        INSERT INTO dbo.recepciones_compra (revision, referencia, recibida_en, confirmada_en, estado, aud_creado_por)
        VALUES (@orden, 'DEMO-CAT-REC-1', @ahora, @ahora, 'CONFIRMADA', @actor);
        SELECT @recepcion = id
        FROM dbo.recepciones_compra WHERE revision = @orden AND referencia = 'DEMO-CAT-REC-1';

        INSERT INTO dbo.detalles_recepcion (recepcion, partida_orden, aceptada, rechazada, aud_creado_por)
        SELECT @recepcion, d.id, d.cantidad_autorizada, 0, @actor
        FROM dbo.detalles_orden_compra d WHERE d.revision = @orden;

        INSERT INTO dbo.lotes_inventario (variante, codigo_lote, aud_creado_por)
        SELECT v.id, 'DEMO-ENTRADA-1', @actor
        FROM @articulos a JOIN dbo.variantes_producto v ON v.sku = a.sku
        WHERE a.stock > 0 AND a.por_lote = 1;

        INSERT INTO dbo.existencias_inventario (ubicacion, variante, lote, aud_creado_por)
        SELECT @ubicacion, CASE WHEN l.id IS NULL THEN v.id END, l.id, @actor
        FROM @articulos a
        JOIN dbo.variantes_producto v ON v.sku = a.sku
        LEFT JOIN dbo.lotes_inventario l ON l.variante = v.id AND l.codigo_lote = 'DEMO-ENTRADA-1'
        WHERE a.stock > 0;

        INSERT INTO dbo.movimientos_inventario (recepcion, contabilizado_en, aud_creado_por)
        VALUES (@recepcion, @ahora, @actor);

        INSERT INTO dbo.detalles_movimiento_inventario (detalle_recepcion, posicion, cantidad, aud_creado_por)
        SELECT r.id, e.id, r.aceptada, @actor
        FROM dbo.detalles_recepcion r
        JOIN dbo.detalles_orden_compra d ON d.id = r.partida_orden
        LEFT JOIN dbo.lotes_inventario l ON l.variante = d.variante_directa AND l.codigo_lote = 'DEMO-ENTRADA-1'
        JOIN dbo.existencias_inventario e ON e.ubicacion = @ubicacion
            AND (e.variante = d.variante_directa OR e.lote = l.id)
        WHERE r.recepcion = @recepcion;

        IF EXISTS (
            SELECT 1 FROM @articulos a
            LEFT JOIN dbo.variantes_producto v ON v.sku = a.sku
            LEFT JOIN dbo.listas_precio l ON l.codigo = 'DEMO-CAT-MXN'
            LEFT JOIN dbo.precios_producto p ON p.variante = v.id AND p.lista = l.id
            LEFT JOIN dbo.detalles_orden_compra d ON d.variante_directa = v.id AND d.revision = @orden
            LEFT JOIN dbo.detalles_recepcion r ON r.partida_orden = d.id AND r.recepcion = @recepcion
            LEFT JOIN dbo.detalles_movimiento_inventario m ON m.detalle_recepcion = r.id
            WHERE p.id IS NULL OR p.importe <> a.precio OR COALESCE(m.cantidad, 0) <> a.stock
        )
            THROW 51082, N'No coincide la carga de precios o inventario con los datos de demostración.', 1;
    END

    COMMIT TRANSACTION;
    -- El stock informado es la entrada original. La web calcula el saldo tras ventas y reservas.
    SELECT a.sku, a.nombre, a.precio AS precio_mxn, a.stock AS entrada_inicial
    FROM @articulos a ORDER BY a.linea;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;
