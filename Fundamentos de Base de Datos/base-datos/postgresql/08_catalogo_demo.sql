-- Catálogo adicional de demostración. Requiere 02_carga_completa_SIGED.sql.
-- 16 artículos, 255 piezas de entrada. Prefijo DEMO-CAT, separado de la carga base.
BEGIN;

CREATE TEMP TABLE demo_catalogo_grupos (
    codigo varchar(64) PRIMARY KEY, categoria text NOT NULL, marca text NOT NULL
) ON COMMIT DROP;
CREATE TEMP TABLE demo_catalogo_articulos (
    linea integer PRIMARY KEY, grupo varchar(64) NOT NULL, sku varchar(64) NOT NULL UNIQUE,
    nombre text NOT NULL, descripcion text NOT NULL,
    precio decimal(19,4) NOT NULL, costo decimal(19,4) NOT NULL,
    stock integer NOT NULL, por_lote boolean NOT NULL
) ON COMMIT DROP;

INSERT INTO demo_catalogo_grupos (codigo, categoria, marca) VALUES
    ('DEMO-CAT-COC', 'Cocina y mesa', 'Casa Brava'),
    ('DEMO-CAT-OFI', 'Papelería y oficina', 'Punto Olivo'),
    ('DEMO-CAT-DEP', 'Deportes y aire libre', 'Ruta Clara'),
    ('DEMO-CAT-HOG', 'Organización del hogar', 'Espacio Nube');

INSERT INTO demo_catalogo_articulos (linea, grupo, sku, nombre, descripcion, precio, costo, stock, por_lote) VALUES
    (1, 'DEMO-CAT-COC', 'DEMO-CAT-SARTEN', 'Sartén antiadherente de 24 cm', 'Mango ergonómico y base plana.', 379, 240, 24, FALSE),
    (2, 'DEMO-CAT-COC', 'DEMO-CAT-TERM750', 'Termo de acero inoxidable de 750 ml', 'Tapa de rosca con sello de silicona.', 329, 210, 18, FALSE),
    (3, 'DEMO-CAT-COC', 'DEMO-CAT-VASOS4', 'Juego de cuatro vasos de vidrio', 'Vasos transparentes de 350 ml.', 249, 150, 12, TRUE),
    (4, 'DEMO-CAT-COC', 'DEMO-CAT-BASC5', 'Báscula digital de cocina de 5 kg', 'Pantalla LCD y función de tara.', 299, 185, 7, FALSE),
    (5, 'DEMO-CAT-OFI', 'DEMO-CAT-CUAD100', 'Cuaderno profesional de 100 hojas', 'Papel rayado y espiral metálico.', 89, 49, 40, TRUE),
    (6, 'DEMO-CAT-OFI', 'DEMO-CAT-PLUMAS8', 'Paquete de ocho bolígrafos de gel', 'Punta de 0.7 mm, tinta surtida.', 109, 64, 25, TRUE),
    (7, 'DEMO-CAT-OFI', 'DEMO-CAT-CINTA302', 'Paquete de dos cintas adhesivas', 'Rollos transparentes de 30 m.', 59, 30, 32, TRUE),
    (8, 'DEMO-CAT-OFI', 'DEMO-CAT-CARPETA', 'Carpeta de tres argollas tamaño carta', 'Cubierta semirrígida y lomo de 2 pulgadas.', 129, 75, 10, FALSE),
    (9, 'DEMO-CAT-DEP', 'DEMO-CAT-BANDA3', 'Juego de tres bandas de resistencia', 'Tres niveles de resistencia para ejercicio.', 279, 165, 16, FALSE),
    (10, 'DEMO-CAT-DEP', 'DEMO-CAT-TAPETE', 'Tapete de yoga de 6 mm', 'Superficie antideslizante en color verde.', 449, 280, 9, FALSE),
    (11, 'DEMO-CAT-DEP', 'DEMO-CAT-CUERDA', 'Cuerda ajustable para saltar', 'Cable recubierto de 2.8 m.', 159, 96, 2, FALSE),
    (12, 'DEMO-CAT-DEP', 'DEMO-CAT-LINTERNA', 'Linterna frontal LED recargable', 'Correa ajustable y carga por USB-C.', 349, 220, 0, FALSE),
    (13, 'DEMO-CAT-HOG', 'DEMO-CAT-CAJA18', 'Caja organizadora transparente de 18 L', 'Tapa con broches laterales.', 239, 145, 20, FALSE),
    (14, 'DEMO-CAT-HOG', 'DEMO-CAT-PERCHAS6', 'Juego de seis perchas antideslizantes', 'Recubrimiento suave y gancho giratorio.', 149, 88, 14, FALSE),
    (15, 'DEMO-CAT-HOG', 'DEMO-CAT-CESTA32', 'Cesta plegable para ropa de 32 L', 'Dos asas y estructura plegable.', 319, 198, 11, FALSE),
    (16, 'DEMO-CAT-HOG', 'DEMO-CAT-SEP6', 'Juego de seis separadores para cajón', 'Piezas ajustables para accesorios pequeños.', 189, 113, 15, FALSE);

DO $catalogo$
DECLARE
    v_actor bigint := -4;
    v_ahora timestamptz := CURRENT_TIMESTAMP;
    v_ubicacion bigint;
    v_proveedor bigint;
    v_preparador bigint;
    v_orden bigint;
    v_recepcion bigint;
BEGIN
    PERFORM pg_advisory_xact_lock(742378049);

    IF EXISTS (SELECT 1 FROM siged.ordenes_compra WHERE folio = 'DEMO-CAT-OC-1' AND numero_revision = 1) THEN
        RAISE NOTICE 'El catálogo de demostración ya se cargó.';
    ELSE
        SELECT u.id INTO v_ubicacion
        FROM siged.ubicaciones_almacen u
        JOIN siged.zonas_almacen z ON z.id = u.zona AND z.aud_activo = TRUE
        JOIN siged.almacenes a ON a.id = z.almacen AND a.aud_activo = TRUE
        WHERE u.codigo = 'CARGA-UBI-1' AND z.codigo = 'CARGA-ZONA-1' AND u.activa = TRUE AND u.aud_activo = TRUE;
        SELECT o.proveedor, o.preparador INTO v_proveedor, v_preparador
        FROM siged.ordenes_compra o
        JOIN siged.proveedores p ON p.id = o.proveedor AND p.aud_activo = TRUE
        JOIN siged.usuarios u ON u.id = o.preparador AND u.aud_activo = TRUE
        WHERE o.folio = 'CARGA-OC-1' AND o.numero_revision = 1 AND o.aud_activo = TRUE;

        IF v_ubicacion IS NULL OR v_proveedor IS NULL THEN
            RAISE EXCEPTION 'Se requiere la carga académica con CARGA-OC-1 y CARGA-UBI-1 vigentes.';
        END IF;

        INSERT INTO siged.marcas (codigo, nombre, aud_creado_por)
        SELECT codigo, marca, v_actor FROM demo_catalogo_grupos;

        INSERT INTO siged.categorias_producto (codigo, nombre, aud_creado_por)
        SELECT codigo, categoria, v_actor FROM demo_catalogo_grupos;

        INSERT INTO siged.productos (marca, categoria, nombre, descripcion, activo, aud_creado_por)
        SELECT m.id, c.id, a.nombre, a.descripcion, TRUE, v_actor
        FROM demo_catalogo_articulos a
        JOIN siged.marcas m ON m.codigo = a.grupo
        JOIN siged.categorias_producto c ON c.codigo = a.grupo;

        INSERT INTO siged.variantes_producto (producto, sku, control_por_lote, activo, aud_creado_por)
        SELECT p.id, a.sku, a.por_lote, TRUE, v_actor
        FROM demo_catalogo_articulos a
        JOIN siged.categorias_producto c ON c.codigo = a.grupo
        JOIN siged.productos p ON p.categoria = c.id AND p.nombre = a.nombre;

        INSERT INTO siged.listas_precio (codigo, nombre, moneda, activa, aud_creado_por)
        VALUES ('DEMO-CAT-MXN', 'Precios de demostración', 'MXN', TRUE, v_actor);

        INSERT INTO siged.precios_producto (lista, variante, vigente_desde, importe, aud_creado_por)
        SELECT l.id, v.id, v_ahora, a.precio, v_actor
        FROM demo_catalogo_articulos a
        JOIN siged.variantes_producto v ON v.sku = a.sku
        JOIN siged.listas_precio l ON l.codigo = 'DEMO-CAT-MXN';

        -- Recepción inicial de demostración con proveedor y ubicación de la carga académica.
        INSERT INTO siged.ordenes_compra (folio, numero_revision, proveedor, preparador, presentada_en, estado, aud_creado_por)
        VALUES ('DEMO-CAT-OC-1', 1, v_proveedor, v_preparador, v_ahora, 'EMITIDA', v_actor);
        SELECT id INTO v_orden
        FROM siged.ordenes_compra WHERE folio = 'DEMO-CAT-OC-1' AND numero_revision = 1;

        INSERT INTO siged.detalles_orden_compra (revision, numero_linea, variante_directa, cantidad_autorizada, costo_neto, aud_creado_por)
        SELECT v_orden, a.linea, v.id, a.stock, a.costo, v_actor
        FROM demo_catalogo_articulos a JOIN siged.variantes_producto v ON v.sku = a.sku
        WHERE a.stock > 0;

        INSERT INTO siged.recepciones_compra (revision, referencia, recibida_en, confirmada_en, estado, aud_creado_por)
        VALUES (v_orden, 'DEMO-CAT-REC-1', v_ahora, v_ahora, 'CONFIRMADA', v_actor);
        SELECT id INTO v_recepcion
        FROM siged.recepciones_compra WHERE revision = v_orden AND referencia = 'DEMO-CAT-REC-1';

        INSERT INTO siged.detalles_recepcion (recepcion, partida_orden, aceptada, rechazada, aud_creado_por)
        SELECT v_recepcion, d.id, d.cantidad_autorizada, 0, v_actor
        FROM siged.detalles_orden_compra d WHERE d.revision = v_orden;

        INSERT INTO siged.lotes_inventario (variante, codigo_lote, aud_creado_por)
        SELECT v.id, 'DEMO-ENTRADA-1', v_actor
        FROM demo_catalogo_articulos a JOIN siged.variantes_producto v ON v.sku = a.sku
        WHERE a.stock > 0 AND a.por_lote = TRUE;

        INSERT INTO siged.existencias_inventario (ubicacion, variante, lote, aud_creado_por)
        SELECT v_ubicacion, CASE WHEN l.id IS NULL THEN v.id END, l.id, v_actor
        FROM demo_catalogo_articulos a
        JOIN siged.variantes_producto v ON v.sku = a.sku
        LEFT JOIN siged.lotes_inventario l ON l.variante = v.id AND l.codigo_lote = 'DEMO-ENTRADA-1'
        WHERE a.stock > 0;

        INSERT INTO siged.movimientos_inventario (recepcion, contabilizado_en, aud_creado_por)
        VALUES (v_recepcion, v_ahora, v_actor);

        INSERT INTO siged.detalles_movimiento_inventario (detalle_recepcion, posicion, cantidad, aud_creado_por)
        SELECT r.id, e.id, r.aceptada, v_actor
        FROM siged.detalles_recepcion r
        JOIN siged.detalles_orden_compra d ON d.id = r.partida_orden
        LEFT JOIN siged.lotes_inventario l ON l.variante = d.variante_directa AND l.codigo_lote = 'DEMO-ENTRADA-1'
        JOIN siged.existencias_inventario e ON e.ubicacion = v_ubicacion
            AND (e.variante = d.variante_directa OR e.lote = l.id)
        WHERE r.recepcion = v_recepcion;

        IF EXISTS (
            SELECT 1 FROM demo_catalogo_articulos a
            LEFT JOIN siged.variantes_producto v ON v.sku = a.sku
            LEFT JOIN siged.listas_precio l ON l.codigo = 'DEMO-CAT-MXN'
            LEFT JOIN siged.precios_producto p ON p.variante = v.id AND p.lista = l.id
            LEFT JOIN siged.detalles_orden_compra d ON d.variante_directa = v.id AND d.revision = v_orden
            LEFT JOIN siged.detalles_recepcion r ON r.partida_orden = d.id AND r.recepcion = v_recepcion
            LEFT JOIN siged.detalles_movimiento_inventario m ON m.detalle_recepcion = r.id
            WHERE p.id IS NULL OR p.importe <> a.precio OR COALESCE(m.cantidad, 0) <> a.stock
        ) THEN
            RAISE EXCEPTION 'No coincide la carga de precios o inventario con los datos de demostración.';
        END IF;
    END IF;
END
$catalogo$;

-- El stock informado es la entrada original. La web calcula el saldo tras ventas y reservas.
SELECT a.sku, a.nombre, a.precio AS precio_mxn, a.stock AS entrada_inicial
FROM demo_catalogo_articulos a ORDER BY a.linea;
COMMIT;
