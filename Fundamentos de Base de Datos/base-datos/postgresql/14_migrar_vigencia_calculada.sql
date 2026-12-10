-- Ejecutar con una copia restaurable y la web detenida. Requiere PostgreSQL 18 o posterior.
BEGIN;
DO $migracion$
DECLARE
    tabla record;
    incoherente boolean;
    cambios integer := 0;
BEGIN
    IF current_setting('server_version_num')::integer < 180000 THEN
        RAISE EXCEPTION 'La vigencia virtual requiere PostgreSQL 18 o posterior';
    END IF;
    IF (SELECT count(*) FROM pg_tables WHERE schemaname='siged')<>150 THEN
        RAISE EXCEPTION 'Se esperan las 150 tablas de SIGED en siged';
    END IF;
    IF (SELECT count(*) FROM pg_constraint WHERE connamespace='siged'::regnamespace AND contype='f'
        AND confrelid='siged.usuarios'::regclass AND convalidated
        AND conname IN ('fk_aud_creado','fk_aud_modificado','fk_aud_eliminado'))<>450 THEN
        RAISE EXCEPTION 'Se requiere completar la migración de identidades de auditoría';
    END IF;

    FOR tabla IN
        SELECT t.relname, c.attgenerated
        FROM pg_class t JOIN pg_attribute c ON c.attrelid=t.oid
        WHERE t.relnamespace='siged'::regnamespace AND t.relkind='r'
          AND c.attname='aud_activo' AND NOT c.attisdropped
        ORDER BY t.relname
    LOOP
        IF tabla.attgenerated='v' THEN CONTINUE; END IF;
        EXECUTE format('LOCK TABLE siged.%I IN ACCESS EXCLUSIVE MODE', tabla.relname);
        EXECUTE format('SELECT EXISTS (SELECT 1 FROM siged.%I WHERE aud_activo IS DISTINCT FROM (aud_eliminado_en IS NULL))',
            tabla.relname) INTO incoherente;
        IF incoherente THEN
            RAISE EXCEPTION 'La vigencia almacenada de % difiere de la fecha de baja', tabla.relname;
        END IF;
        EXECUTE format($ddl$
            ALTER TABLE siged.%I DROP CONSTRAINT ck_auditoria, DROP COLUMN aud_activo,
                ADD COLUMN aud_activo boolean GENERATED ALWAYS AS (aud_eliminado_en IS NULL) VIRTUAL NOT NULL,
                ADD CONSTRAINT ck_auditoria CHECK (
                    ((aud_modificado_por IS NULL AND aud_modificado_en IS NULL)
                        OR (aud_modificado_por IS NOT NULL AND aud_modificado_en IS NOT NULL
                            AND aud_modificado_en>=aud_creado_en))
                    AND ((aud_eliminado_por IS NULL AND aud_eliminado_en IS NULL)
                        OR (aud_eliminado_por IS NOT NULL AND aud_eliminado_en IS NOT NULL
                            AND aud_eliminado_en>=aud_creado_en)));
            $ddl$, tabla.relname);
        cambios := cambios+1;
    END LOOP;
    IF (SELECT count(*) FROM pg_attribute c JOIN pg_class t ON t.oid=c.attrelid
        WHERE t.relnamespace='siged'::regnamespace AND t.relkind='r'
          AND c.attname='aud_activo' AND NOT c.attisdropped AND c.attgenerated='v')<>150 THEN
        RAISE EXCEPTION 'Se esperan 150 columnas de vigencia virtuales';
    END IF;
    RAISE NOTICE 'Tablas convertidas: %', cambios;
END;
$migracion$;
COMMIT;
