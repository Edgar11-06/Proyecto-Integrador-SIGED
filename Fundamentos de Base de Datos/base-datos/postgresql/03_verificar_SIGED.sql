-- Ejecutar en una base de prueba luego de 01 y 02.
DO $$
BEGIN
    IF (SELECT count(*) FROM information_schema.tables
        WHERE table_schema = 'siged' AND table_type = 'BASE TABLE') <> 150 THEN
        RAISE EXCEPTION 'Se esperaban 150 tablas';
    END IF;
    IF (SELECT count(*) FROM information_schema.table_constraints
        WHERE table_schema = 'siged' AND constraint_type = 'FOREIGN KEY') <> 700 THEN
        RAISE EXCEPTION 'Se esperaban 700 FK';
    END IF;
    IF (SELECT count(*) FROM siged.variantes_producto WHERE sku LIKE 'DEMO-SKU-%') <> 5
        OR (SELECT count(*) FROM siged.existencias_inventario) <> 5 THEN
        RAISE EXCEPTION 'La carga ficticia no coincide';
    END IF;
    IF (SELECT count(*) FROM information_schema.columns
        WHERE table_schema = 'siged' AND column_name IN (
            'aud_creado_por', 'aud_creado_en', 'aud_modificado_por', 'aud_modificado_en',
            'aud_eliminado_por', 'aud_eliminado_en', 'aud_activo')) <> 1050 THEN
        RAISE EXCEPTION 'Faltan columnas de auditoria';
    END IF;
    IF EXISTS (SELECT 1 FROM siged.clientes WHERE codigo LIKE 'DEMO-C%'
        AND (NOT aud_activo OR aud_creado_en IS NULL OR aud_creado_por <> -1)) THEN
        RAISE EXCEPTION 'Los valores iniciales de auditoria son incorrectos';
    END IF;
    BEGIN
        INSERT INTO siged.marcas (codigo, nombre) VALUES ('DEMO-M1', 'Duplicado de prueba');
        RAISE EXCEPTION 'Se aceptó una marca duplicada';
    EXCEPTION WHEN unique_violation THEN
        NULL;
    END;
    BEGIN
        INSERT INTO siged.variantes_producto (producto, sku, control_por_lote, activo)
        VALUES (9223372036854775807, 'DEMO-FK-NEG', false, true);
        RAISE EXCEPTION 'Se aceptó una FK que apunta a un producto inexistente';
    EXCEPTION WHEN foreign_key_violation THEN
        NULL;
    END;
    BEGIN
        INSERT INTO siged.existencias_inventario (ubicacion)
        SELECT id FROM siged.ubicaciones_almacen WHERE codigo = 'DEMO-U1';
        RAISE EXCEPTION 'Se aceptó una posición sin variante ni lote';
    EXCEPTION WHEN check_violation THEN
        NULL;
    END;
    BEGIN
        DELETE FROM siged.clientes WHERE codigo = 'DEMO-C1';
        RAISE EXCEPTION 'Se permitio el borrado fisico';
    EXCEPTION WHEN SQLSTATE '23000' THEN
        NULL;
    END;
    BEGIN
        TRUNCATE TABLE siged.preferencias_cliente;
        RAISE EXCEPTION 'Se permitio TRUNCATE';
    EXCEPTION WHEN SQLSTATE '23000' THEN
        NULL;
    END;
    BEGIN
        UPDATE siged.clientes SET aud_eliminado_en = aud_creado_en WHERE codigo = 'DEMO-C1';
        RAISE EXCEPTION 'Se permitio una baja sin auditoria';
    EXCEPTION WHEN check_violation THEN
        NULL;
    END;
    BEGIN
        UPDATE siged.clientes
        SET aud_modificado_por = -8,
            aud_modificado_en = CURRENT_TIMESTAMP, aud_eliminado_por = -8,
            aud_eliminado_en = CURRENT_TIMESTAMP
        WHERE codigo = 'DEMO-C1' AND aud_activo;
        IF NOT FOUND OR NOT EXISTS (SELECT 1 FROM siged.clientes
            WHERE codigo = 'DEMO-C1' AND NOT aud_activo AND aud_eliminado_por = -8) THEN
            RAISE EXCEPTION 'No se conservo la fila dada de baja';
        END IF;
        RAISE SQLSTATE 'P0010' USING MESSAGE = 'Revertir la baja de prueba';
    EXCEPTION WHEN SQLSTATE 'P0010' THEN
        NULL;
    END;
    RAISE NOTICE 'SIGED: estructura, muestra e integridad de auditoria verificadas';
END
$$;
