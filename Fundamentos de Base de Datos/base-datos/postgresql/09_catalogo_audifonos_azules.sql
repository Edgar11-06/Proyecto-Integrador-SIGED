-- Réplica de catálogo de CAT-SONY-600SONY-AZUL desde tienda_departamental en SQL Server.
-- Registra 15 piezas de apertura con una recepción de réplica identificable.
BEGIN;

DO $catalogo$
DECLARE
    actor constant bigint := -5;
    instante constant timestamptz := CURRENT_TIMESTAMP;
    marca_id bigint;
    categoria_id bigint;
    lista_id bigint;
    proveedor_id bigint;
    preparador_id bigint;
    ubicacion_id bigint;
    producto_id bigint;
    variante_id bigint;
    lote_id bigint;
    posicion_id bigint;
    orden_id bigint;
    partida_id bigint;
    recepcion_id bigint;
    detalle_id bigint;
BEGIN
    PERFORM pg_advisory_xact_lock(742378049);

    IF EXISTS (
        SELECT 1 FROM siged.recepciones_compra r JOIN siged.ordenes_compra o ON o.id = r.revision
        WHERE o.folio = 'REP-CAT-SONY-1' AND o.numero_revision = 1 AND r.referencia = 'REP-CAT-SONY-REC-1'
          AND r.aud_creado_por = actor
    ) THEN
        RAISE NOTICE 'La apertura de los audífonos ya se registró.';
        RETURN;
    END IF;
    IF EXISTS (SELECT 1 FROM siged.variantes_producto WHERE sku = 'CAT-SONY-600SONY-AZUL') THEN
        RAISE EXCEPTION 'El SKU ya existe en PostgreSQL. Revisa sus precios y movimientos antes de replicar.';
    END IF;

    SELECT id INTO STRICT marca_id FROM siged.marcas WHERE codigo = 'CAT-SONY' AND aud_activo;
    SELECT id INTO STRICT categoria_id FROM siged.categorias_producto WHERE codigo = 'CAT-DEP-5' AND aud_activo;
    SELECT id INTO STRICT lista_id FROM siged.listas_precio
    WHERE codigo = 'CARGA-PUBLICO-3' AND moneda = 'MXN' AND activa AND aud_activo;
    SELECT o.proveedor, o.preparador INTO STRICT proveedor_id, preparador_id
    FROM siged.ordenes_compra o
    JOIN siged.proveedores p ON p.id = o.proveedor AND p.aud_activo
    JOIN siged.usuarios u ON u.id = o.preparador AND u.aud_activo
    WHERE o.folio = 'CARGA-OC-1' AND o.numero_revision = 1 AND o.aud_activo;
    SELECT u.id INTO STRICT ubicacion_id
    FROM siged.ubicaciones_almacen u JOIN siged.zonas_almacen z ON z.id = u.zona
    JOIN siged.almacenes a ON a.id = z.almacen
    WHERE u.codigo = 'CARGA-UBI-2' AND z.codigo = 'CARGA-ZONA-2' AND a.codigo = 'CARGA-ALM-2'
      AND u.activa AND u.aud_activo AND z.aud_activo AND a.aud_activo;

    INSERT INTO siged.productos (marca, categoria, nombre, descripcion, activo, aud_creado_por)
    VALUES (marca_id, categoria_id, 'Audifonos bluetooth', 'Audifonos sony de gran calidad color azul', TRUE, actor)
    RETURNING id INTO producto_id;

    INSERT INTO siged.variantes_producto (producto, sku, control_por_lote, activo, aud_creado_por)
    VALUES (producto_id, 'CAT-SONY-600SONY-AZUL', TRUE, TRUE, actor)
    RETURNING id INTO variante_id;

    INSERT INTO siged.precios_producto (lista, variante, vigente_desde, importe, aud_creado_por)
    VALUES (lista_id, variante_id, instante, 999.00, actor);

    INSERT INTO siged.lotes_inventario (variante, codigo_lote, fabricado_el, aud_creado_por)
    VALUES (variante_id, '173459', DATE '2026-11-30', actor)
    RETURNING id INTO lote_id;

    INSERT INTO siged.existencias_inventario (ubicacion, lote, aud_creado_por)
    VALUES (ubicacion_id, lote_id, actor)
    RETURNING id INTO posicion_id;

    INSERT INTO siged.ordenes_compra (folio, numero_revision, proveedor, preparador, presentada_en, estado, aud_creado_por)
    VALUES ('REP-CAT-SONY-1', 1, proveedor_id, preparador_id, instante, 'EMITIDA', actor)
    RETURNING id INTO orden_id;

    INSERT INTO siged.detalles_orden_compra (revision, numero_linea, variante_directa, cantidad_autorizada, costo_neto, aud_creado_por)
    VALUES (orden_id, 1, variante_id, 15, 499.00, actor)
    RETURNING id INTO partida_id;

    INSERT INTO siged.recepciones_compra (revision, referencia, recibida_en, confirmada_en, estado, aud_creado_por)
    VALUES (orden_id, 'REP-CAT-SONY-REC-1', instante, instante, 'CONFIRMADA', actor)
    RETURNING id INTO recepcion_id;

    INSERT INTO siged.detalles_recepcion (recepcion, partida_orden, aceptada, rechazada, aud_creado_por)
    VALUES (recepcion_id, partida_id, 15, 0, actor)
    RETURNING id INTO detalle_id;

    INSERT INTO siged.movimientos_inventario (recepcion, contabilizado_en, aud_creado_por)
    VALUES (recepcion_id, instante, actor);

    INSERT INTO siged.detalles_movimiento_inventario (detalle_recepcion, posicion, cantidad, aud_creado_por)
    VALUES (detalle_id, posicion_id, 15, actor);
END
$catalogo$;

COMMIT;
