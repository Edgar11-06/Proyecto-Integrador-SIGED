-- Ejecutar sobre una copia de prueba cargada. Todos los intentos se revierten.
SET NOCOUNT ON;
SET XACT_ABORT OFF;
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET ARITHABORT ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET NUMERIC_ROUNDABORT OFF;
IF (SELECT COUNT(*) FROM sys.tables WHERE schema_id=SCHEMA_ID('dbo'))<>150
    THROW 51301, 'Número de tablas inesperado.', 1;
IF (SELECT COUNT(*) FROM sys.computed_columns WHERE name='aud_activo' AND is_persisted=0
        AND OBJECT_SCHEMA_NAME(object_id)='dbo')<>150
    THROW 51307, 'Se esperan 150 columnas de vigencia calculadas.', 1;
IF EXISTS (
    SELECT 1 FROM sys.tables t WHERE t.schema_id=SCHEMA_ID('dbo')
    AND (SELECT COUNT(*) FROM sys.key_constraints k JOIN sys.index_columns i
        ON i.object_id=k.parent_object_id AND i.index_id=k.unique_index_id AND i.key_ordinal>0
        WHERE k.parent_object_id=t.object_id AND k.type='PK')<>1
) OR EXISTS (
    SELECT 1 FROM sys.key_constraints k JOIN sys.index_columns i
        ON i.object_id=k.parent_object_id AND i.index_id=k.unique_index_id AND i.key_ordinal=1
    JOIN sys.columns c ON c.object_id=i.object_id AND c.column_id=i.column_id
    WHERE k.schema_id=SCHEMA_ID('dbo') AND k.type='PK'
       AND (c.name<>'id' OR c.column_id<>1 OR c.system_type_id<>TYPE_ID('bigint'))
)
    THROW 51302, 'Alguna PK no es la primera columna id BIGINT.', 1;
IF (SELECT COUNT(*) FROM sys.foreign_keys k JOIN sys.foreign_key_columns f ON f.constraint_object_id=k.object_id
    JOIN sys.columns c ON c.object_id=f.parent_object_id AND c.column_id=f.parent_column_id
    WHERE k.referenced_object_id=OBJECT_ID('dbo.usuarios') AND k.is_disabled=0 AND k.is_not_trusted=0
      AND c.name IN ('aud_creado_por','aud_modificado_por','aud_eliminado_por'))<>450
    THROW 51303, 'Faltan FK de auditoría activas y confiables.', 1;

BEGIN TRANSACTION;
DECLARE @creador bigint=(SELECT MIN(id) FROM dbo.usuarios WHERE id>0),
    @editor bigint=(SELECT MAX(id) FROM dbo.usuarios WHERE id>0), @marca bigint;
IF @creador IS NULL OR @editor=@creador
    THROW 51305, 'Se requieren dos cuentas humanas en la carga de prueba.', 1;
INSERT INTO dbo.marcas(codigo,nombre,aud_creado_por)
VALUES ('QA-AUD-' + REPLACE(CONVERT(varchar(36),NEWID()),'-',''),N'Auditoría de prueba',@creador);
SET @marca=SCOPE_IDENTITY();
UPDATE dbo.marcas SET nombre=N'Auditoría modificada', aud_modificado_por=@editor,
    aud_modificado_en=SYSDATETIMEOFFSET() WHERE id=@marca;
IF NOT EXISTS(SELECT 1 FROM dbo.marcas WHERE id=@marca
    AND aud_creado_por=@creador AND aud_modificado_por=@editor AND aud_activo=1)
    THROW 51306, 'La edición no conservó el creador y el editor.', 1;
UPDATE dbo.marcas SET aud_eliminado_por=@editor,aud_eliminado_en=aud_modificado_en WHERE id=@marca;
IF NOT EXISTS(SELECT 1 FROM dbo.marcas WHERE id=@marca AND aud_activo=0 AND aud_eliminado_por=@editor)
    THROW 51308, 'La baja no calculó la vigencia o no conservó la fila.', 1;
DECLARE @tabla sysname, @tipo sysname, @sentencia nvarchar(max), @fk sysname, @pruebas int=0;
DECLARE pruebas CURSOR LOCAL FAST_FORWARD FOR
    SELECT t.name, x.tipo FROM sys.tables t CROSS JOIN (VALUES ('creado'),('modificado'),('eliminado')) x(tipo)
    WHERE t.schema_id=SCHEMA_ID('dbo');
OPEN pruebas;
FETCH NEXT FROM pruebas INTO @tabla,@tipo;
WHILE @@FETCH_STATUS=0
BEGIN
    SET @fk=CONCAT('fk_aud_',@tipo,'_',@tabla);
    SET @sentencia=N'UPDATE TOP (1) dbo.'+QUOTENAME(@tabla)+N' SET '+QUOTENAME(CONCAT('aud_',@tipo,'_por'))
        +N'=9223372036854775807'+CASE @tipo WHEN 'modificado' THEN N',aud_modificado_en=aud_creado_en'
            WHEN 'eliminado' THEN N',aud_eliminado_en=aud_creado_en' ELSE N'' END;
    BEGIN TRY
        EXEC sys.sp_executesql @sentencia;
        THROW 51304, 'Un intento no produjo el rechazo de FK esperado.', 1;
    END TRY
    BEGIN CATCH
        IF ERROR_NUMBER()<>547 OR CHARINDEX(@fk,ERROR_MESSAGE())=0
        BEGIN
            ROLLBACK;
            THROW;
        END;
        SET @pruebas+=1;
    END CATCH;
    FETCH NEXT FROM pruebas INTO @tabla,@tipo;
END;
CLOSE pruebas;
DEALLOCATE pruebas;
ROLLBACK;
SELECT @pruebas AS referencias_rechazadas;
SELECT 'Alta y edición guardaron dos usuarios distintos' AS autores;
