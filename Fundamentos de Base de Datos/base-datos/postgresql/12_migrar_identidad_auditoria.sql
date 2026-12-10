-- Ejecutar como propietario, en mantenimiento y con respaldo restaurable de la base anterior.
BEGIN;
LOCK TABLE siged.usuarios, siged.partidas_paquete, siged.detalles_movimiento_inventario IN ACCESS EXCLUSIVE MODE;

CREATE FUNCTION pg_temp.siged_actor_legado(valor text) RETURNS bigint
LANGUAGE sql STABLE STRICT AS $actor$
    SELECT CASE
        WHEN valor ~ '^usuario:[1-9][0-9]{0,18}$' THEN
            COALESCE((SELECT id FROM siged.usuarios WHERE 'usuario:' || id = valor AND id > 0), -7)
        WHEN valor LIKE 'db:%' THEN -1
        WHEN valor = 'sistema:registro-cliente' THEN -2
        WHEN valor = 'sistema:autenticacion' THEN -3
        WHEN valor = 'sistema:catalogo-demo' THEN -4
        WHEN valor = 'sistema:replica-catalogo' THEN -5
        WHEN valor = 'sistema:replica-configuracion' THEN -6
        WHEN valor IN ('sistema:prueba','sistema:verificacion') THEN -8
        ELSE -7 END;
$actor$;

DO $migracion$
DECLARE
    tabla text;
    permiso record;
    rol text;
    alcance text;
    anterior boolean;
BEGIN
    SELECT data_type = 'character varying' INTO STRICT anterior FROM information_schema.columns
        WHERE table_schema='siged' AND table_name='usuarios' AND column_name='aud_creado_por';
    IF NOT anterior THEN
        IF (SELECT data_type FROM information_schema.columns WHERE table_schema='siged' AND table_name='usuarios'
            AND column_name='aud_creado_por') = 'bigint' AND EXISTS (
            SELECT 1 FROM information_schema.columns WHERE table_schema='siged'
            AND table_name='partidas_paquete' AND column_name='id' AND ordinal_position=1) THEN
            RETURN;
        END IF;
        RAISE EXCEPTION 'Versión de origen de SIGED inesperada';
    END IF;

    ALTER TABLE siged.usuarios DROP CONSTRAINT ck_c31_1;
    ALTER TABLE siged.usuarios ADD CONSTRAINT ck_c31_1 CHECK (id > 0 OR id BETWEEN -8 AND -1);
    ALTER TABLE siged.usuarios DROP CONSTRAINT ck_c31_5;
    ALTER TABLE siged.usuarios ADD CONSTRAINT ck_c31_5 CHECK (
        (id > 0 AND num_nonnulls(cliente, empleado) = 1 AND identificador NOT LIKE 'siged-tecnico-%')
        OR (id BETWEEN -8 AND -1 AND cliente IS NULL AND empleado IS NULL
            AND NOT activa AND identificador LIKE 'siged-tecnico-%'));
    INSERT INTO siged.usuarios (id, identificador, verificador, activa, aud_creado_por) VALUES
        (-1, 'siged-tecnico-base', decode('00','hex'), false, 'db:migracion'),
        (-2, 'siged-tecnico-registro', decode('00','hex'), false, 'db:migracion'),
        (-3, 'siged-tecnico-autenticacion', decode('00','hex'), false, 'db:migracion'),
        (-4, 'siged-tecnico-catalogo', decode('00','hex'), false, 'db:migracion'),
        (-5, 'siged-tecnico-replica-catalogo', decode('00','hex'), false, 'db:migracion'),
        (-6, 'siged-tecnico-replica-configuracion', decode('00','hex'), false, 'db:migracion'),
        (-7, 'siged-tecnico-historico', decode('00','hex'), false, 'db:migracion'),
        (-8, 'siged-tecnico-verificacion', decode('00','hex'), false, 'db:migracion');

    FOR tabla IN SELECT tablename FROM pg_tables WHERE schemaname='siged' ORDER BY tablename LOOP
        EXECUTE format($ddl$
            ALTER TABLE siged.%I
              DROP CONSTRAINT ck_auditoria,
              ALTER COLUMN aud_creado_por DROP DEFAULT,
              ALTER COLUMN aud_creado_por TYPE bigint USING pg_temp.siged_actor_legado(aud_creado_por),
              ALTER COLUMN aud_modificado_por TYPE bigint USING pg_temp.siged_actor_legado(aud_modificado_por),
              ALTER COLUMN aud_eliminado_por TYPE bigint USING pg_temp.siged_actor_legado(aud_eliminado_por),
              ALTER COLUMN aud_creado_por SET DEFAULT -1,
              ADD CONSTRAINT ck_auditoria CHECK (
                ((aud_modificado_por IS NULL AND aud_modificado_en IS NULL)
                  OR (aud_modificado_por IS NOT NULL AND aud_modificado_en IS NOT NULL AND aud_modificado_en >= aud_creado_en))
                AND ((aud_activo AND aud_eliminado_por IS NULL AND aud_eliminado_en IS NULL)
                  OR (NOT aud_activo AND aud_eliminado_por IS NOT NULL AND aud_eliminado_en IS NOT NULL
                    AND aud_eliminado_en >= aud_creado_en))),
              ADD CONSTRAINT fk_aud_creado FOREIGN KEY (aud_creado_por) REFERENCES siged.usuarios(id),
              ADD CONSTRAINT fk_aud_modificado FOREIGN KEY (aud_modificado_por) REFERENCES siged.usuarios(id),
              ADD CONSTRAINT fk_aud_eliminado FOREIGN KEY (aud_eliminado_por) REFERENCES siged.usuarios(id)
        $ddl$, tabla);
    END LOOP;

    CREATE TEMP TABLE siged_b50_datos ON COMMIT DROP AS SELECT * FROM siged.partidas_paquete;
    CREATE TEMP TABLE siged_b50_permisos ON COMMIT DROP AS
        SELECT a.grantee, a.privilege_type, a.is_grantable, NULL::text AS columna
        FROM pg_class c CROSS JOIN LATERAL aclexplode(c.relacl) a
        WHERE c.oid='siged.partidas_paquete'::regclass AND a.grantee<>c.relowner
        UNION ALL
        SELECT a.grantee, a.privilege_type, a.is_grantable, x.attname::text
        FROM pg_attribute x CROSS JOIN LATERAL aclexplode(x.attacl) a
        WHERE x.attrelid='siged.partidas_paquete'::regclass AND NOT x.attisdropped;
    ALTER TABLE siged.detalles_movimiento_inventario DROP CONSTRAINT fk_b27_asignacion;
    DROP TABLE siged.partidas_paquete;
    CREATE TABLE siged.partidas_paquete (
        id bigint GENERATED BY DEFAULT AS IDENTITY PRIMARY KEY,
        paquete bigint NOT NULL REFERENCES siged.paquetes_envio(id),
        partida bigint NOT NULL REFERENCES siged.detalles_pedido(id),
        cantidad_empacada integer NOT NULL,
        aud_creado_por bigint NOT NULL DEFAULT -1 REFERENCES siged.usuarios(id),
        aud_creado_en timestamp(6) with time zone NOT NULL DEFAULT CURRENT_TIMESTAMP,
        aud_modificado_por bigint REFERENCES siged.usuarios(id),
        aud_modificado_en timestamp(6) with time zone,
        aud_eliminado_por bigint REFERENCES siged.usuarios(id),
        aud_eliminado_en timestamp(6) with time zone,
        aud_activo boolean NOT NULL DEFAULT true,
        CONSTRAINT ck_b50_1 CHECK (paquete > 0),
        CONSTRAINT ck_b50_2 CHECK (partida > 0),
        CONSTRAINT ck_b50_3 CHECK (id > 0),
        CONSTRAINT ck_b50_4 CHECK (cantidad_empacada > 0),
        CONSTRAINT ck_auditoria CHECK (
            ((aud_modificado_por IS NULL AND aud_modificado_en IS NULL)
               OR (aud_modificado_por IS NOT NULL AND aud_modificado_en IS NOT NULL AND aud_modificado_en >= aud_creado_en))
            AND ((aud_activo AND aud_eliminado_por IS NULL AND aud_eliminado_en IS NULL)
               OR (NOT aud_activo AND aud_eliminado_por IS NOT NULL AND aud_eliminado_en IS NOT NULL
                   AND aud_eliminado_en >= aud_creado_en)))
    );
    CREATE UNIQUE INDEX uq_b50_1 ON siged.partidas_paquete (paquete, partida);
    ALTER TABLE siged.partidas_paquete RENAME CONSTRAINT partidas_paquete_pkey TO pk_b50;
    ALTER TABLE siged.partidas_paquete RENAME CONSTRAINT partidas_paquete_paquete_fkey TO fk_b50_paquete;
    ALTER TABLE siged.partidas_paquete RENAME CONSTRAINT partidas_paquete_partida_fkey TO fk_b50_partida;
    ALTER TABLE siged.partidas_paquete RENAME CONSTRAINT partidas_paquete_aud_creado_por_fkey TO fk_aud_creado;
    ALTER TABLE siged.partidas_paquete RENAME CONSTRAINT partidas_paquete_aud_modificado_por_fkey TO fk_aud_modificado;
    ALTER TABLE siged.partidas_paquete RENAME CONSTRAINT partidas_paquete_aud_eliminado_por_fkey TO fk_aud_eliminado;
    INSERT INTO siged.partidas_paquete
    SELECT id_asignacion, paquete, partida, cantidad_empacada, aud_creado_por, aud_creado_en,
        aud_modificado_por, aud_modificado_en, aud_eliminado_por, aud_eliminado_en, aud_activo
    FROM siged_b50_datos;
    PERFORM setval(pg_get_serial_sequence('siged.partidas_paquete','id'),
        COALESCE((SELECT MAX(id) FROM siged.partidas_paquete),1), EXISTS(SELECT 1 FROM siged.partidas_paquete));
    ALTER TABLE siged.detalles_movimiento_inventario ADD CONSTRAINT fk_b27_asignacion
        FOREIGN KEY (asignacion) REFERENCES siged.partidas_paquete(id);
    CREATE TRIGGER aud_no_delete BEFORE DELETE ON siged.partidas_paquete
        FOR EACH ROW EXECUTE FUNCTION siged.bloquear_borrado_fisico();
    CREATE TRIGGER aud_no_truncate BEFORE TRUNCATE ON siged.partidas_paquete
        FOR EACH STATEMENT EXECUTE FUNCTION siged.bloquear_borrado_fisico();
    FOR permiso IN SELECT * FROM siged_b50_permisos LOOP
        rol := CASE WHEN permiso.grantee=0 THEN 'PUBLIC' ELSE quote_ident(pg_get_userbyid(permiso.grantee)) END;
        alcance := CASE WHEN permiso.columna IS NULL THEN '' ELSE
            format(' (%I)', CASE WHEN permiso.columna='id_asignacion' THEN 'id' ELSE permiso.columna END) END;
        EXECUTE format('GRANT %s%s ON siged.partidas_paquete TO %s%s', permiso.privilege_type, alcance,
            rol, CASE WHEN permiso.is_grantable THEN ' WITH GRANT OPTION' ELSE '' END);
        IF permiso.privilege_type='INSERT' THEN
            EXECUTE format('GRANT USAGE ON SEQUENCE %s TO %s', pg_get_serial_sequence('siged.partidas_paquete','id'), rol);
        END IF;
    END LOOP;
END
$migracion$;
COMMIT;
