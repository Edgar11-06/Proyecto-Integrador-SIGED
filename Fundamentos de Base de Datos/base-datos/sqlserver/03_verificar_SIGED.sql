-- Ejecutar en una base de prueba luego de 01 y 02.
SET ANSI_NULLS ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET ARITHABORT ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET QUOTED_IDENTIFIER ON;
SET NUMERIC_ROUNDABORT OFF;
IF (SELECT COUNT(*) FROM sys.tables WHERE schema_id = SCHEMA_ID('dbo')) <> 150
    THROW 51001, 'Se esperaban 150 tablas', 1;
IF (SELECT COUNT(*) FROM sys.foreign_keys WHERE schema_id = SCHEMA_ID('dbo')) <> 700
    THROW 51002, 'Se esperaban 700 FK', 1;
IF (SELECT COUNT(*) FROM dbo.variantes_producto WHERE sku LIKE 'DEMO-SKU-%') <> 5
    OR (SELECT COUNT(*) FROM dbo.existencias_inventario) <> 5
    THROW 51003, 'La carga ficticia no coincide', 1;

BEGIN TRY
    BEGIN TRANSACTION;
    INSERT INTO dbo.marcas (codigo, nombre) VALUES ('DEMO-M1', 'Duplicado de prueba');
    ROLLBACK;
    THROW 51004, 'Se acepto una marca duplicada', 1;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK;
    IF ERROR_NUMBER() NOT IN (2601, 2627) THROW;
END CATCH;

BEGIN TRY
    BEGIN TRANSACTION;
    INSERT INTO dbo.variantes_producto (producto, sku, control_por_lote, activo)
    VALUES (9223372036854775807, 'DEMO-FK-NEG', 0, 1);
    ROLLBACK;
    THROW 51005, 'Se acepto una FK que apunta a un producto inexistente', 1;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK;
    IF ERROR_NUMBER() <> 547 THROW;
END CATCH;

BEGIN TRY
    BEGIN TRANSACTION;
    INSERT INTO dbo.existencias_inventario (ubicacion)
    SELECT id FROM dbo.ubicaciones_almacen WHERE codigo = 'DEMO-U1';
    ROLLBACK;
    THROW 51006, 'Se acepto una posicion sin variante ni lote', 1;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK;
    IF ERROR_NUMBER() <> 547 THROW;
END CATCH;

IF (SELECT COUNT(*) FROM sys.columns c
    JOIN sys.tables t ON t.object_id = c.object_id
    WHERE t.schema_id = SCHEMA_ID('dbo') AND c.name IN (
        'aud_creado_por', 'aud_creado_en', 'aud_modificado_por', 'aud_modificado_en',
        'aud_eliminado_por', 'aud_eliminado_en', 'aud_activo')) <> 1050
    THROW 51007, 'Faltan columnas de auditoria', 1;
IF EXISTS (SELECT 1 FROM dbo.clientes WHERE codigo LIKE 'DEMO-C%'
    AND (aud_activo <> 1 OR aud_creado_en IS NULL OR aud_creado_por <> -1))
    THROW 51008, 'Los valores iniciales de auditoria son incorrectos', 1;

BEGIN TRY
    BEGIN TRANSACTION;
    DELETE FROM dbo.clientes WHERE codigo = 'DEMO-C1';
    ROLLBACK;
    THROW 51009, 'Se permitio el borrado fisico', 1;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK;
    IF ERROR_NUMBER() <> 51021 THROW;
END CATCH;

BEGIN TRY
    BEGIN TRANSACTION;
    UPDATE dbo.clientes SET aud_eliminado_en = aud_creado_en WHERE codigo = 'DEMO-C1';
    ROLLBACK;
    THROW 51010, 'Se permitio una baja sin auditoria', 1;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK;
    IF ERROR_NUMBER() <> 547 THROW;
END CATCH;

BEGIN TRY
    BEGIN TRANSACTION;
    DECLARE @ahora datetimeoffset(6) = TODATETIMEOFFSET(SYSUTCDATETIME(), '+00:00');
    UPDATE dbo.clientes
    SET aud_modificado_por = -8,
        aud_modificado_en = @ahora, aud_eliminado_por = -8,
        aud_eliminado_en = @ahora
    WHERE codigo = 'DEMO-C1' AND aud_activo = 1;
    IF @@ROWCOUNT <> 1 OR NOT EXISTS (SELECT 1 FROM dbo.clientes
        WHERE codigo = 'DEMO-C1' AND aud_activo = 0 AND aud_eliminado_por = -8)
        THROW 51011, 'No se conservo la fila dada de baja', 1;
    ROLLBACK;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK;
    THROW;
END CATCH;

PRINT 'SIGED: estructura, muestra e integridad de auditoria verificadas';
