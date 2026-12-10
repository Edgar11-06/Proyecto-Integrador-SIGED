-- Ejecutar sobre una copia de prueba cargada. Todos los intentos se revierten.
BEGIN;
DO $pruebas$
DECLARE
    caso record;
    detalle text;
    extra text;
    total integer := 0;
    creador bigint;
    editor bigint;
    marca bigint;
BEGIN
    IF (SELECT COUNT(*) FROM pg_tables WHERE schemaname='siged')<>150 OR EXISTS (
        SELECT 1 FROM pg_class t WHERE t.relnamespace='siged'::regnamespace AND t.relkind='r'
        AND NOT EXISTS (SELECT 1 FROM pg_constraint k JOIN pg_attribute c
            ON c.attrelid=k.conrelid AND c.attnum=k.conkey[1]
            WHERE k.conrelid=t.oid AND k.contype='p' AND cardinality(k.conkey)=1
                AND c.attname='id' AND c.attnum=1 AND c.atttypid='bigint'::regtype)
    ) THEN
        RAISE EXCEPTION 'Alguna PK no es la primera columna id BIGINT';
    END IF;
    IF (SELECT COUNT(*) FROM pg_constraint k JOIN pg_attribute c
        ON c.attrelid=k.conrelid AND c.attnum=k.conkey[1]
        WHERE k.contype='f' AND k.confrelid='siged.usuarios'::regclass AND k.convalidated
            AND c.attname IN ('aud_creado_por','aud_modificado_por','aud_eliminado_por'))<>450 THEN
        RAISE EXCEPTION 'Faltan FK de auditoría validadas';
    END IF;
    IF (SELECT count(*) FROM pg_attribute c JOIN pg_class t ON t.oid=c.attrelid
        WHERE t.relnamespace='siged'::regnamespace AND t.relkind='r'
            AND c.attname='aud_activo' AND c.attgenerated='v')<>150 THEN
        RAISE EXCEPTION 'Se esperan 150 columnas de vigencia virtuales';
    END IF;
    SELECT MIN(id), MAX(id) INTO creador, editor FROM siged.usuarios WHERE id>0;
    IF creador IS NULL OR editor=creador THEN
        RAISE EXCEPTION 'Se requieren dos cuentas humanas en la carga de prueba';
    END IF;
    INSERT INTO siged.marcas(codigo,nombre,aud_creado_por)
    VALUES ('QA-AUD-' || replace(gen_random_uuid()::text,'-',''), 'Auditoría de prueba', creador) RETURNING id INTO marca;
    UPDATE siged.marcas SET nombre='Auditoría modificada', aud_modificado_por=editor,
        aud_modificado_en=CURRENT_TIMESTAMP WHERE id=marca;
    IF NOT EXISTS(SELECT 1 FROM siged.marcas WHERE id=marca
        AND aud_creado_por=creador AND aud_modificado_por=editor AND aud_activo) THEN
        RAISE EXCEPTION 'La edición no conservó el creador y el editor';
    END IF;
    UPDATE siged.marcas SET aud_eliminado_por=editor,aud_eliminado_en=aud_modificado_en WHERE id=marca;
    IF NOT EXISTS(SELECT 1 FROM siged.marcas WHERE id=marca AND NOT aud_activo AND aud_eliminado_por=editor) THEN
        RAISE EXCEPTION 'La baja no calculó la vigencia o no conservó la fila';
    END IF;
    FOR caso IN SELECT tablename, tipo FROM pg_tables
        CROSS JOIN (VALUES ('creado'),('modificado'),('eliminado')) v(tipo) WHERE schemaname='siged'
    LOOP
        extra := CASE caso.tipo WHEN 'modificado' THEN ',aud_modificado_en=aud_creado_en'
            WHEN 'eliminado' THEN ',aud_eliminado_en=aud_creado_en' ELSE '' END;
        BEGIN
            EXECUTE format('UPDATE siged.%I SET %I=9223372036854775807%s WHERE id=(SELECT MIN(id) FROM siged.%I)',
                caso.tablename, 'aud_' || caso.tipo || '_por', extra, caso.tablename);
            RAISE EXCEPTION 'Un intento no produjo el rechazo de FK esperado en %', caso.tablename;
        EXCEPTION WHEN foreign_key_violation THEN
            GET STACKED DIAGNOSTICS detalle = CONSTRAINT_NAME;
            IF detalle <> 'fk_aud_' || caso.tipo THEN RAISE; END IF;
            total := total+1;
        END;
    END LOOP;
    RAISE NOTICE 'Referencias rechazadas: %', total;
    RAISE NOTICE 'Alta y edición guardaron dos usuarios distintos';
END
$pruebas$;
ROLLBACK;
