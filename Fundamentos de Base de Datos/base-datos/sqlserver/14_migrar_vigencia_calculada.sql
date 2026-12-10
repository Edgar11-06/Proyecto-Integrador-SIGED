-- Ejecutar con una copia restaurable y la web detenida. Requiere el esquema de auditoría relacional.
SET NOCOUNT ON;
SET XACT_ABORT ON;
IF (SELECT COUNT(*) FROM sys.tables WHERE schema_id=SCHEMA_ID('dbo'))<>150
    THROW 51401, 'Se esperan las 150 tablas de SIGED en dbo.', 1;
IF (SELECT COUNT(*) FROM sys.foreign_keys WHERE schema_id=SCHEMA_ID('dbo')
    AND referenced_object_id=OBJECT_ID('dbo.usuarios') AND name LIKE 'fk[_]aud[_]%'
    AND is_disabled=0 AND is_not_trusted=0)<>450
    THROW 51402, 'Se requiere completar la migración de identidades de auditoría.', 1;

BEGIN TRANSACTION;
DECLARE @tabla sysname, @id int, @objeto nvarchar(260), @auditoria sysname,
    @predeterminado sysname, @sql nvarchar(max), @cambios int=0;
DECLARE vigencia CURSOR LOCAL FAST_FORWARD FOR
    SELECT name, object_id FROM sys.tables WHERE schema_id=SCHEMA_ID('dbo') ORDER BY name;
OPEN vigencia;
FETCH NEXT FROM vigencia INTO @tabla,@id;
WHILE @@FETCH_STATUS=0
BEGIN
    IF NOT EXISTS (SELECT 1 FROM sys.computed_columns WHERE object_id=@id
        AND name='aud_activo' AND is_persisted=0)
    BEGIN
        SET @objeto=N'dbo.'+QUOTENAME(@tabla);
        SET @auditoria=CONCAT(N'ck_aud_',@tabla);
        SET @predeterminado=(SELECT d.name FROM sys.default_constraints d JOIN sys.columns c
            ON c.object_id=d.parent_object_id AND c.column_id=d.parent_column_id
            WHERE c.object_id=@id AND c.name='aud_activo');
        SET @sql=N'IF EXISTS (SELECT 1 FROM '+@objeto+N' WITH (TABLOCKX,HOLDLOCK)
            WHERE aud_activo IS NULL OR aud_activo<>CASE WHEN aud_eliminado_en IS NULL THEN 1 ELSE 0 END)
            THROW 51403, ''La vigencia almacenada difiere de la fecha de baja.'', 1;';
        EXEC sys.sp_executesql @sql;

        SET @sql=N'ALTER TABLE '+@objeto+N' DROP CONSTRAINT '+QUOTENAME(@auditoria)+
            CASE WHEN @predeterminado IS NULL THEN N'' ELSE N', '+QUOTENAME(@predeterminado) END+N';
            ALTER TABLE '+@objeto+N' DROP COLUMN aud_activo;
            ALTER TABLE '+@objeto+N' ADD aud_activo AS
                CONVERT(bit, CASE WHEN aud_eliminado_en IS NULL THEN 1 ELSE 0 END);
            ALTER TABLE '+@objeto+N' WITH CHECK ADD CONSTRAINT '+QUOTENAME(@auditoria)+N' CHECK (
                ((aud_modificado_por IS NULL AND aud_modificado_en IS NULL)
                    OR (aud_modificado_por IS NOT NULL AND aud_modificado_en IS NOT NULL
                        AND aud_modificado_en>=aud_creado_en))
                AND ((aud_eliminado_por IS NULL AND aud_eliminado_en IS NULL)
                    OR (aud_eliminado_por IS NOT NULL AND aud_eliminado_en IS NOT NULL
                        AND aud_eliminado_en>=aud_creado_en)));';
        EXEC sys.sp_executesql @sql;
        SET @cambios+=1;
    END;
    FETCH NEXT FROM vigencia INTO @tabla,@id;
END;
CLOSE vigencia;
DEALLOCATE vigencia;
COMMIT;
SELECT @cambios AS tablas_convertidas;
