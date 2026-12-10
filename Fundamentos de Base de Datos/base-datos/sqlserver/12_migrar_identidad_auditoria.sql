-- Ejecutar como propietario, en mantenimiento y con respaldo restaurable de la base anterior.
SET XACT_ABORT ON;
SET NOCOUNT ON;
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET ARITHABORT ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET NUMERIC_ROUNDABORT OFF;
IF EXISTS (SELECT 1 FROM sys.columns WHERE object_id=OBJECT_ID('dbo.usuarios')
    AND name='aud_creado_por' AND system_type_id=TYPE_ID('bigint'))
BEGIN
    IF NOT EXISTS(SELECT 1 FROM sys.columns WHERE object_id=OBJECT_ID('dbo.partidas_paquete')
        AND name='id' AND column_id=1)
        THROW 51101, 'La migración de B50 está incompleta.', 1;
    RETURN;
END;
IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id=OBJECT_ID('dbo.usuarios')
    AND name='aud_creado_por' AND system_type_id=TYPE_ID('nvarchar'))
    THROW 51102, 'Versión de origen de SIGED inesperada.', 1;

BEGIN TRANSACTION;
ALTER TABLE dbo.usuarios DROP CONSTRAINT ck_c31_1, ck_c31_4;
ALTER TABLE dbo.usuarios WITH CHECK ADD CONSTRAINT ck_c31_1 CHECK (id > 0 OR id BETWEEN -8 AND -1),
    CONSTRAINT ck_c31_4 CHECK (
        (id > 0 AND (CASE WHEN cliente IS NULL THEN 0 ELSE 1 END +
            CASE WHEN empleado IS NULL THEN 0 ELSE 1 END) = 1 AND identificador NOT LIKE 'siged-tecnico-%')
        OR (id BETWEEN -8 AND -1 AND cliente IS NULL AND empleado IS NULL
            AND activa=0 AND identificador LIKE 'siged-tecnico-%'));
SET IDENTITY_INSERT dbo.usuarios ON;
INSERT INTO dbo.usuarios(id, identificador, verificador, activa, aud_creado_por) VALUES
    (-1,'siged-tecnico-base',0x00,0,N'db:migracion'),
    (-2,'siged-tecnico-registro',0x00,0,N'db:migracion'),
    (-3,'siged-tecnico-autenticacion',0x00,0,N'db:migracion'),
    (-4,'siged-tecnico-catalogo',0x00,0,N'db:migracion'),
    (-5,'siged-tecnico-replica-catalogo',0x00,0,N'db:migracion'),
    (-6,'siged-tecnico-replica-configuracion',0x00,0,N'db:migracion'),
    (-7,'siged-tecnico-historico',0x00,0,N'db:migracion'),
    (-8,'siged-tecnico-verificacion',0x00,0,N'db:migracion');
SET IDENTITY_INSERT dbo.usuarios OFF;

DECLARE @tabla sysname, @objeto nvarchar(260), @default sysname, @sql nvarchar(max),
    @campo sysname, @valor nvarchar(260);
DECLARE tablas CURSOR LOCAL FAST_FORWARD FOR
    SELECT name FROM sys.tables WHERE schema_id=SCHEMA_ID('dbo') ORDER BY name;
OPEN tablas;
FETCH NEXT FROM tablas INTO @tabla;
WHILE @@FETCH_STATUS=0
BEGIN
    SET @objeto=N'dbo.'+QUOTENAME(@tabla);
    SELECT @default=d.name FROM sys.default_constraints d JOIN sys.columns c
        ON c.object_id=d.parent_object_id AND c.column_id=d.parent_column_id
        WHERE d.parent_object_id=OBJECT_ID(@objeto) AND c.name='aud_creado_por';
    SET @sql=N'ALTER TABLE '+@objeto+N' DROP CONSTRAINT '+QUOTENAME(@default)+N', '
        +QUOTENAME(N'ck_aud_'+@tabla)+N';';
    EXEC sys.sp_executesql @sql;

    DECLARE campos CURSOR LOCAL FAST_FORWARD FOR
        SELECT nombre FROM (VALUES ('aud_creado_por'),('aud_modificado_por'),('aud_eliminado_por')) f(nombre);
    OPEN campos;
    FETCH NEXT FROM campos INTO @campo;
    WHILE @@FETCH_STATUS=0
    BEGIN
        SET @valor=N'x.'+QUOTENAME(@campo);
        SET @sql=N'UPDATE x SET '+QUOTENAME(@campo)+N'=CONVERT(nvarchar(160), CASE
            WHEN u.id IS NOT NULL THEN u.id
            WHEN '+@valor+N' LIKE ''db:%'' THEN -1
            WHEN '+@valor+N'=''sistema:registro-cliente'' THEN -2
            WHEN '+@valor+N'=''sistema:autenticacion'' THEN -3
            WHEN '+@valor+N'=''sistema:catalogo-demo'' THEN -4
            WHEN '+@valor+N'=''sistema:replica-catalogo'' THEN -5
            WHEN '+@valor+N'=''sistema:replica-configuracion'' THEN -6
            WHEN '+@valor+N' IN (''sistema:prueba'',''sistema:verificacion'') THEN -8
            ELSE -7 END)
            FROM '+@objeto+N' x LEFT JOIN dbo.usuarios u
                ON u.id>0 AND '+@valor+N' COLLATE Latin1_General_100_BIN2=CONCAT(''usuario:'',u.id)
            WHERE '+@valor+N' IS NOT NULL;
            ALTER TABLE '+@objeto+N' ALTER COLUMN '+QUOTENAME(@campo)+N' bigint '
            +CASE WHEN @campo='aud_creado_por' THEN N'NOT NULL;' ELSE N'NULL;' END;
        EXEC sys.sp_executesql @sql;
        FETCH NEXT FROM campos INTO @campo;
    END;
    CLOSE campos;
    DEALLOCATE campos;
    SET @sql=N'ALTER TABLE '+@objeto+N' WITH CHECK ADD
        CONSTRAINT '+QUOTENAME(N'df_aud_creado_'+@tabla)+N' DEFAULT (-1) FOR aud_creado_por,
        CONSTRAINT '+QUOTENAME(N'ck_aud_'+@tabla)+N' CHECK (
           ((aud_modificado_por IS NULL AND aud_modificado_en IS NULL)
             OR (aud_modificado_por IS NOT NULL AND aud_modificado_en IS NOT NULL AND aud_modificado_en>=aud_creado_en))
           AND ((aud_activo=1 AND aud_eliminado_por IS NULL AND aud_eliminado_en IS NULL)
             OR (aud_activo=0 AND aud_eliminado_por IS NOT NULL AND aud_eliminado_en IS NOT NULL
               AND aud_eliminado_en>=aud_creado_en))),
        CONSTRAINT '+QUOTENAME(N'fk_aud_creado_'+@tabla)+N' FOREIGN KEY (aud_creado_por) REFERENCES dbo.usuarios(id),
        CONSTRAINT '+QUOTENAME(N'fk_aud_modificado_'+@tabla)+N' FOREIGN KEY (aud_modificado_por) REFERENCES dbo.usuarios(id),
        CONSTRAINT '+QUOTENAME(N'fk_aud_eliminado_'+@tabla)+N' FOREIGN KEY (aud_eliminado_por) REFERENCES dbo.usuarios(id);';
    EXEC sys.sp_executesql @sql;
    FETCH NEXT FROM tablas INTO @tabla;
END;
CLOSE tablas;
DEALLOCATE tablas;

CREATE TABLE #siged_b50_datos (
    id_asignacion bigint NOT NULL, paquete bigint NOT NULL, partida bigint NOT NULL,
    cantidad_empacada integer NOT NULL, aud_creado_por bigint NOT NULL, aud_creado_en datetimeoffset(6) NOT NULL,
    aud_modificado_por bigint NULL, aud_modificado_en datetimeoffset(6) NULL,
    aud_eliminado_por bigint NULL, aud_eliminado_en datetimeoffset(6) NULL, aud_activo bit NOT NULL
);
EXEC sys.sp_executesql N'
    INSERT INTO #siged_b50_datos
    SELECT id_asignacion, paquete, partida, cantidad_empacada, aud_creado_por, aud_creado_en,
        aud_modificado_por, aud_modificado_en, aud_eliminado_por, aud_eliminado_en, aud_activo
    FROM dbo.partidas_paquete WITH (TABLOCKX,HOLDLOCK);';

SELECT p.permission_name COLLATE DATABASE_DEFAULT AS permission_name,
    p.state COLLATE DATABASE_DEFAULT AS state, c.name COLLATE DATABASE_DEFAULT AS columna,
    dp.name COLLATE DATABASE_DEFAULT AS principal
INTO #siged_b50_permisos
FROM sys.database_permissions p JOIN sys.database_principals dp ON dp.principal_id=p.grantee_principal_id
LEFT JOIN sys.columns c ON c.object_id=p.major_id AND c.column_id=p.minor_id
WHERE p.class=1 AND p.major_id=OBJECT_ID('dbo.partidas_paquete');

ALTER TABLE dbo.detalles_movimiento_inventario DROP CONSTRAINT fk_b27_asignacion;
DROP TABLE dbo.partidas_paquete;
EXEC sys.sp_executesql N'
CREATE TABLE dbo.partidas_paquete (
    id bigint IDENTITY(1,1) NOT NULL CONSTRAINT pk_b50 PRIMARY KEY,
    paquete bigint NOT NULL CONSTRAINT fk_b50_paquete REFERENCES dbo.paquetes_envio(id),
    partida bigint NOT NULL CONSTRAINT fk_b50_partida REFERENCES dbo.detalles_pedido(id),
    cantidad_empacada integer NOT NULL,
    aud_creado_por bigint NOT NULL CONSTRAINT df_aud_creado_partidas_paquete DEFAULT (-1)
        CONSTRAINT fk_aud_creado_partidas_paquete REFERENCES dbo.usuarios(id),
    aud_creado_en datetimeoffset(6) NOT NULL DEFAULT (TODATETIMEOFFSET(SYSUTCDATETIME(), ''+00:00'')),
    aud_modificado_por bigint NULL CONSTRAINT fk_aud_modificado_partidas_paquete REFERENCES dbo.usuarios(id),
    aud_modificado_en datetimeoffset(6) NULL,
    aud_eliminado_por bigint NULL CONSTRAINT fk_aud_eliminado_partidas_paquete REFERENCES dbo.usuarios(id),
    aud_eliminado_en datetimeoffset(6) NULL,
    aud_activo bit NOT NULL DEFAULT (1),
    CONSTRAINT ck_b50_1 CHECK (paquete > 0),
    CONSTRAINT ck_b50_2 CHECK (partida > 0),
    CONSTRAINT ck_b50_3 CHECK (id > 0),
    CONSTRAINT ck_b50_4 CHECK (cantidad_empacada > 0),
    CONSTRAINT ck_aud_partidas_paquete CHECK (
        ((aud_modificado_por IS NULL AND aud_modificado_en IS NULL)
            OR (aud_modificado_por IS NOT NULL AND aud_modificado_en IS NOT NULL AND aud_modificado_en>=aud_creado_en))
        AND ((aud_activo=1 AND aud_eliminado_por IS NULL AND aud_eliminado_en IS NULL)
            OR (aud_activo=0 AND aud_eliminado_por IS NOT NULL AND aud_eliminado_en IS NOT NULL
                AND aud_eliminado_en>=aud_creado_en)))
);
CREATE UNIQUE INDEX uq_b50_1 ON dbo.partidas_paquete(paquete,partida);
SET IDENTITY_INSERT dbo.partidas_paquete ON;
INSERT INTO dbo.partidas_paquete(id,paquete,partida,cantidad_empacada,aud_creado_por,aud_creado_en,
    aud_modificado_por,aud_modificado_en,aud_eliminado_por,aud_eliminado_en,aud_activo)
SELECT id_asignacion,paquete,partida,cantidad_empacada,aud_creado_por,aud_creado_en,
    aud_modificado_por,aud_modificado_en,aud_eliminado_por,aud_eliminado_en,aud_activo FROM #siged_b50_datos;
SET IDENTITY_INSERT dbo.partidas_paquete OFF;
ALTER TABLE dbo.detalles_movimiento_inventario WITH CHECK ADD CONSTRAINT fk_b27_asignacion
    FOREIGN KEY (asignacion) REFERENCES dbo.partidas_paquete(id);';
EXEC sys.sp_executesql N'CREATE TRIGGER dbo.tr_aud_no_delete_partidas_paquete ON dbo.partidas_paquete
    INSTEAD OF DELETE AS
    BEGIN
        SET NOCOUNT ON;
        IF EXISTS (SELECT 1 FROM deleted) THROW 51021, ''SIGED: use la baja logica'', 1;
    END;';
SELECT @sql=STRING_AGG(CAST(
    CASE state WHEN 'D' THEN 'DENY ' WHEN 'R' THEN 'REVOKE ' ELSE 'GRANT ' END
    +permission_name+' ON OBJECT::dbo.partidas_paquete'
    +COALESCE(' ('+QUOTENAME(CASE WHEN columna='id_asignacion' THEN 'id' ELSE columna END)+')','')
    +CASE WHEN state='R' THEN ' FROM ' ELSE ' TO ' END+QUOTENAME(principal)
    +CASE WHEN state='W' THEN ' WITH GRANT OPTION;' ELSE ';' END AS nvarchar(max)),NCHAR(10))
FROM #siged_b50_permisos;
IF @sql IS NOT NULL EXEC sys.sp_executesql @sql;
COMMIT;
