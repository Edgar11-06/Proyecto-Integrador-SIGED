-- Configuración faltante en el PostgreSQL local de la demostración.
BEGIN;

DO $politica$
DECLARE
    documento_id bigint;
    publicador_id bigint;
    origen constant timestamptz := TIMESTAMPTZ '2026-12-01 03:53:32.552170+00';
    actor constant bigint := -6;
BEGIN
    PERFORM pg_advisory_xact_lock(742378050);

    SELECT id INTO documento_id FROM siged.documentos_corporativos
    WHERE codigo = 'POL-APROB-COMPRAS' AND aud_activo AND clase = 'POLITICA';

    IF documento_id IS NULL THEN
        IF EXISTS (SELECT 1 FROM siged.documentos_corporativos WHERE codigo = 'POL-APROB-COMPRAS') THEN
            RAISE EXCEPTION 'El documento local tiene otra clase o está inactivo. Revísalo antes de replicar la política.';
        END IF;
        INSERT INTO siged.documentos_corporativos (codigo,titulo,clase,aud_creado_por)
        VALUES ('POL-APROB-COMPRAS','Política de aprobación de compras de demostración','POLITICA',actor)
        RETURNING id INTO documento_id;
    END IF;

    IF EXISTS (SELECT 1 FROM siged.versiones_documento
               WHERE documento = documento_id AND aud_activo AND publicada_en IS NOT NULL) THEN
        RAISE NOTICE 'La política de compras ya tiene una publicación local.';
        RETURN;
    END IF;

    IF EXISTS (SELECT 1 FROM siged.versiones_documento WHERE documento = documento_id AND numero_version = 1) THEN
        RAISE EXCEPTION 'Ya existe una versión 1 local sin publicar. Revisa ese borrador antes de replicar.';
    END IF;

    SELECT id INTO STRICT publicador_id FROM siged.usuarios
    WHERE identificador = 'admin.demo' AND empleado IS NOT NULL AND activa AND aud_activo;

    INSERT INTO siged.versiones_documento
        (documento,numero_version,publicador,publicada_en,vigente_desde,moneda_umbral,umbral,formula,aud_creado_por)
    VALUES (documento_id,1,publicador_id,origen,origen,'MXN',100000.00,'NETO_PARTIDAS',actor);
END
$politica$;

GRANT INSERT, UPDATE ON siged.listas_precio TO siged_web;
GRANT INSERT ON siged.precios_producto, siged.consentimientos_cliente,
    siged.transferencias_inventario, siged.detalles_transferencia TO siged_web;
GRANT UPDATE (vigente_hasta, aud_modificado_por, aud_modificado_en) ON siged.precios_producto TO siged_web;

COMMIT;
