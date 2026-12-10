-- Ejecutar en SSMS sobre tienda_departamental, después de la carga completa y las cuentas web.
-- La baja de prueba se revierte. Los intentos de inserción o borrado se aíslan en transacciones.
use tienda_departamental
SET NOCOUNT ON;
SET XACT_ABORT ON;
SET ANSI_NULLS ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET ARITHABORT ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET QUOTED_IDENTIFIER ON;
SET NUMERIC_ROUNDABORT OFF;

IF DB_NAME() <> N'tienda_departamental'
    THROW 51060, 'Selecciona tienda_departamental en el selector de base de SSMS.', 1;

IF @@TRANCOUNT <> 0
    THROW 51061, 'Ejecuta el verificador en una pestaña nueva sin una transacción abierta.', 1;

DECLARE @esperado TABLE (
    id_tabla char(3) NOT NULL PRIMARY KEY,
    tabla sysname NOT NULL UNIQUE,
    filas_carga bigint NOT NULL
);

-- Cantidades previstas en 02_carga_completa_SIGED.sql, por ID del inventario.
INSERT INTO @esperado (id_tabla, tabla, filas_carga) VALUES
    ('A01', N'clientes', 5),
    ('A02', N'direcciones_cliente', 5),
    ('A03', N'contactos_cliente', 5),
    ('A04', N'segmentos_cliente', 5),
    ('A05', N'clientes_segmentos', 5),
    ('A06', N'cuentas_cliente', 5),
    ('A07', N'consentimientos_cliente', 5),
    ('A08', N'solicitudes_datos_personales', 5),
    ('A09', N'metodos_pago_cliente', 5),
    ('A10', N'preferencias_cliente', 5),
    ('A11', N'productos', 5),
    ('A12', N'variantes_producto', 5),
    ('A13', N'marcas', 5),
    ('A14', N'categorias_producto', 5),
    ('A15', N'atributos_producto', 5),
    ('A16', N'valores_atributo', 5),
    ('A17', N'variantes_atributos', 5),
    ('A18', N'imagenes_producto', 5),
    ('A19', N'listas_precio', 5),
    ('A20', N'precios_producto', 5),
    ('A21', N'terminales_venta', 5),
    ('A22', N'sesiones_caja', 5),
    ('A23', N'ventas', 10),
    ('A24', N'detalles_venta', 10),
    ('A25', N'pagos_venta', 10),
    ('A26', N'metodos_pago', 5),
    ('A27', N'movimientos_caja', 5),
    ('A28', N'cortes_caja', 5),
    ('A29', N'comprobantes_venta', 5),
    ('A30', N'historial_estado_venta', 20),
    ('A31', N'carritos_compra', 5),
    ('A32', N'articulos_carrito', 5),
    ('A33', N'pedidos_online', 5),
    ('A34', N'detalles_pedido', 5),
    ('A35', N'historial_estado_pedido', 25),
    ('A36', N'reservas_producto', 5),
    ('A37', N'detalles_reserva', 5),
    ('A38', N'transacciones_pago', 5),
    ('A39', N'resenas_producto', 5),
    ('A40', N'listas_deseos', 5),
    ('A41', N'promociones', 5),
    ('A42', N'reglas_promocion', 5),
    ('A43', N'productos_promocion', 5),
    ('A44', N'cupones', 5),
    ('A45', N'redenciones_cupon', 5),
    ('A46', N'devoluciones_venta', 5),
    ('A47', N'detalles_devolucion', 5),
    ('A48', N'reembolsos', 5),
    ('A49', N'programas_fidelizacion', 5),
    ('A50', N'movimientos_puntos', 5),
    ('B01', N'proveedores', 5),
    ('B02', N'contactos_proveedor', 5),
    ('B03', N'direcciones_proveedor', 5),
    ('B04', N'contratos_proveedor', 5),
    ('B05', N'productos_proveedor', 5),
    ('B06', N'cotizaciones_proveedor', 5),
    ('B07', N'detalles_cotizacion_proveedor', 5),
    ('B08', N'evaluaciones_proveedor', 5),
    ('B09', N'documentos_proveedor', 5),
    ('B10', N'condiciones_comerciales_proveedor', 5),
    ('B11', N'solicitudes_compra', 5),
    ('B12', N'detalles_solicitud_compra', 5),
    ('B13', N'ordenes_compra', 5),
    ('B14', N'detalles_orden_compra', 5),
    ('B15', N'aprobaciones_compra', 7),
    ('B16', N'recepciones_compra', 5),
    ('B17', N'detalles_recepcion', 5),
    ('B18', N'partidas_factura_proveedor', 10),
    ('B19', N'facturas_proveedor', 10),
    ('B20', N'conciliaciones_factura_compra', 15),
    ('B21', N'almacenes', 5),
    ('B22', N'zonas_almacen', 5),
    ('B23', N'ubicaciones_almacen', 5),
    ('B24', N'existencias_inventario', 10),
    ('B25', N'lotes_inventario', 5),
    ('B26', N'movimientos_inventario', 40),
    ('B27', N'detalles_movimiento_inventario', 40),
    ('B28', N'conteos_fisicos', 5),
    ('B29', N'detalles_conteo_fisico', 5),
    ('B30', N'ajustes_inventario', 5),
    ('B31', N'transferencias_inventario', 5),
    ('B32', N'detalles_transferencia', 5),
    ('B33', N'envios', 5),
    ('B34', N'paquetes_envio', 5),
    ('B35', N'rutas_distribucion', 5),
    ('B36', N'paradas_ruta', 5),
    ('B37', N'vehiculos', 5),
    ('B38', N'conductores', 5),
    ('B39', N'asignaciones_transporte', 5),
    ('B40', N'seguimientos_envio', 5),
    ('B41', N'inspecciones_calidad', 5),
    ('B42', N'detalles_inspeccion', 5),
    ('B43', N'incidencias_inventario', 5),
    ('B44', N'mermas_inventario', 5),
    ('B45', N'devoluciones_proveedor', 5),
    ('B46', N'detalles_devolucion_proveedor', 5),
    ('B47', N'ordenes_reposicion', 5),
    ('B48', N'detalles_reposicion', 5),
    ('B49', N'mantenimientos_almacen', 5),
    ('B50', N'partidas_paquete', 5),
    ('C01', N'sucursales', 5),
    ('C02', N'departamentos_organizacionales', 5),
    ('C03', N'areas_sucursal', 5),
    ('C04', N'puestos_trabajo', 5),
    ('C05', N'asignaciones_puesto', 5),
    ('C06', N'horarios_sucursal', 5),
    ('C07', N'calendarios_operativos', 5),
    ('C08', N'centros_costo', 5),
    ('C09', N'asignaciones_centro_costo', 5),
    ('C10', N'activos_sucursal', 5),
    ('C11', N'empleados', 5),
    ('C12', N'contratos_laborales', 5),
    ('C13', N'turnos_empleado', 5),
    ('C14', N'asistencias', 5),
    ('C15', N'ausencias', 5),
    ('C16', N'solicitudes_vacaciones', 5),
    ('C17', N'periodos_nomina', 5),
    ('C18', N'recibos_nomina', 5),
    ('C19', N'conceptos_nomina', 5),
    ('C20', N'detalles_recibo_nomina', 5),
    ('C21', N'cuentas_contables', 5),
    ('C22', N'polizas_contables', 5),
    ('C23', N'movimientos_poliza', 10),
    ('C24', N'periodos_contables', 5),
    ('C25', N'cuentas_bancarias_empresa', 5),
    ('C26', N'movimientos_bancarios', 10),
    ('C27', N'cuentas_por_pagar', 5),
    ('C28', N'cuentas_por_cobrar', 5),
    ('C29', N'presupuestos', 5),
    ('C30', N'partidas_presupuesto', 5),
    ('C31', N'usuarios', 5),
    ('C32', N'roles', 5),
    ('C33', N'permisos', 5),
    ('C34', N'usuarios_roles', 5),
    ('C35', N'roles_permisos', 5),
    ('C36', N'sesiones_usuario', 5),
    ('C37', N'intentos_acceso', 5),
    ('C38', N'factores_autenticacion', 5),
    ('C39', N'tokens_recuperacion', 5),
    ('C40', N'bitacoras_acceso', 5),
    ('C41', N'eventos_auditoria', 5),
    ('C42', N'cambios_datos_auditados', 5),
    ('C43', N'solicitudes_autorizacion', 5),
    ('C44', N'aprobaciones_administrativas', 5),
    ('C45', N'documentos_corporativos', 5),
    ('C46', N'versiones_documento', 5),
    ('C47', N'incidentes_seguridad', 5),
    ('C48', N'acciones_correctivas', 5),
    ('C49', N'notificaciones_sistema', 5),
    ('C50', N'destinatarios_notificacion', 5);

DECLARE @faltantes int = (
    SELECT COUNT(*) FROM @esperado e
    WHERE OBJECT_ID(N'dbo.' + QUOTENAME(e.tabla), N'U') IS NULL
);
DECLARE @tablas_dbo int = (SELECT COUNT(*) FROM sys.tables WHERE schema_id = SCHEMA_ID('dbo'));
DECLARE @fk_habilitadas int = (
    SELECT COUNT(*) FROM sys.foreign_keys fk
    JOIN sys.tables t ON t.object_id = fk.parent_object_id
    JOIN @esperado e ON e.tabla = t.name COLLATE DATABASE_DEFAULT
    JOIN sys.tables d ON d.object_id = fk.referenced_object_id
    JOIN @esperado ed ON ed.tabla = d.name COLLATE DATABASE_DEFAULT
    WHERE t.schema_id = SCHEMA_ID('dbo') AND d.schema_id = SCHEMA_ID('dbo')
      AND fk.is_disabled = 0 AND fk.is_not_trusted = 0
);
DECLARE @auditoria_incompleta int = (
    SELECT COUNT(*) FROM @esperado e
    WHERE (SELECT COUNT(*) FROM sys.columns c
           WHERE c.object_id = OBJECT_ID(N'dbo.' + QUOTENAME(e.tabla), N'U')
             AND c.name IN ('aud_creado_por', 'aud_creado_en', 'aud_modificado_por',
                            'aud_modificado_en', 'aud_eliminado_por', 'aud_eliminado_en', 'aud_activo')) <> 7
);

SELECT DB_NAME() AS base_verificada, @tablas_dbo AS tablas_dbo, @faltantes AS tablas_faltantes,
       @fk_habilitadas AS fk_activas_y_confiables, @auditoria_incompleta AS tablas_sin_auditoria_completa;

IF @faltantes <> 0 OR @tablas_dbo <> 150 OR @fk_habilitadas <> 700 OR @auditoria_incompleta <> 0
BEGIN
    SELECT e.id_tabla, e.tabla
    FROM @esperado e
    WHERE OBJECT_ID(N'dbo.' + QUOTENAME(e.tabla), N'U') IS NULL;
    THROW 51062, 'La estructura o la auditoría no coinciden con el esquema esperado.', 1;
END;

DECLARE @filas TABLE (id_tabla char(3) NOT NULL PRIMARY KEY, filas_reales bigint NOT NULL);
DECLARE @id char(3), @tabla sysname, @cantidad bigint, @consulta nvarchar(max);
DECLARE tablas_carga CURSOR LOCAL FAST_FORWARD FOR
    SELECT id_tabla, tabla FROM @esperado ORDER BY id_tabla;
OPEN tablas_carga;
FETCH NEXT FROM tablas_carga INTO @id, @tabla;
WHILE @@FETCH_STATUS = 0
BEGIN
    SET @consulta = N'SELECT @cantidad = COUNT_BIG(*) FROM dbo.' + QUOTENAME(@tabla) + N';';
    EXEC sys.sp_executesql @consulta, N'@cantidad bigint OUTPUT', @cantidad OUTPUT;
    INSERT INTO @filas (id_tabla, filas_reales) VALUES (@id, @cantidad);
    FETCH NEXT FROM tablas_carga INTO @id, @tabla;
END;
CLOSE tablas_carga;
DEALLOCATE tablas_carga;

SELECT SUM(e.filas_carga) AS filas_previstas_en_la_carga,
       SUM(f.filas_reales) AS filas_totales_en_la_base,
       SUM(CASE WHEN f.filas_reales >= e.filas_carga THEN 1 ELSE 0 END) AS tablas_con_cobertura
FROM @esperado e JOIN @filas f ON f.id_tabla = e.id_tabla;

SELECT e.id_tabla, e.tabla, e.filas_carga, f.filas_reales,
       CASE WHEN f.filas_reales >= e.filas_carga THEN N'CUMPLE' ELSE N'FALTAN FILAS' END AS cobertura
FROM @esperado e JOIN @filas f ON f.id_tabla = e.id_tabla
ORDER BY e.id_tabla;

SELECT v.sku, m.nombre AS marca, p.nombre AS producto
FROM dbo.variantes_producto v
JOIN dbo.productos p ON p.id = v.producto
JOIN dbo.marcas m ON m.id = p.marca
WHERE v.sku IN ('CAT-IPHONE16-128-NEGRO', 'CAT-TAB-S10-ULTRA-256-GRIS',
                'CAT-WH-1000XM5-NEGRO', 'CAT-SWITCH-OLED-BLANCO', 'CAT-MX-MASTER-3S-GRAFITO')
ORDER BY v.sku;

DECLARE @carga_ok bit = 1;
IF EXISTS (SELECT 1 FROM @esperado e JOIN @filas f ON f.id_tabla = e.id_tabla
           WHERE f.filas_reales < e.filas_carga)
    OR (SELECT COUNT(*) FROM dbo.clientes
        WHERE codigo IN ('CARGA-CLI-1','CARGA-CLI-2','CARGA-CLI-3','CARGA-CLI-4','CARGA-CLI-5')) <> 5
    OR (SELECT COUNT(*) FROM dbo.variantes_producto
        WHERE sku IN ('CAT-IPHONE16-128-NEGRO','CAT-TAB-S10-ULTRA-256-GRIS',
                      'CAT-WH-1000XM5-NEGRO','CAT-SWITCH-OLED-BLANCO','CAT-MX-MASTER-3S-GRAFITO')) <> 5
    SET @carga_ok = 0;

DECLARE @roles_efectivos TABLE (
    usuario varchar(64) COLLATE Latin1_General_100_BIN2 NOT NULL,
    rol varchar(40) COLLATE Latin1_General_100_BIN2 NOT NULL,
    permiso varchar(40) COLLATE Latin1_General_100_BIN2 NULL
);
DECLARE @instante datetimeoffset(6) = TODATETIMEOFFSET(SYSUTCDATETIME(), '+00:00');

INSERT INTO @roles_efectivos (usuario, rol, permiso)
SELECT u.identificador, r.codigo, p.codigo
FROM dbo.usuarios u
JOIN dbo.usuarios_roles ur ON ur.usuario = u.id AND ur.aud_activo = 1
    AND ur.desde <= @instante AND (ur.hasta IS NULL OR ur.hasta > @instante)
JOIN dbo.roles r ON r.id = ur.rol AND r.aud_activo = 1
LEFT JOIN dbo.roles_permisos rp ON rp.rol = r.id AND rp.aud_activo = 1
LEFT JOIN dbo.permisos p ON p.id = rp.permiso AND p.aud_activo = 1
WHERE u.identificador IN ('cliente.demo', 'admin.demo')
  AND u.activa = 1 AND u.aud_activo = 1
  AND ((u.identificador = 'cliente.demo' AND u.cliente IS NOT NULL AND u.empleado IS NULL)
    OR (u.identificador = 'admin.demo' AND u.empleado IS NOT NULL AND u.cliente IS NULL));

SELECT usuario, rol, permiso FROM @roles_efectivos ORDER BY usuario, rol, permiso;

DECLARE @permisos_esperados TABLE (
    usuario varchar(64) COLLATE Latin1_General_100_BIN2 NOT NULL,
    rol varchar(40) COLLATE Latin1_General_100_BIN2 NOT NULL,
    permiso varchar(40) COLLATE Latin1_General_100_BIN2 NOT NULL
);
INSERT INTO @permisos_esperados (usuario, rol, permiso) VALUES
    ('cliente.demo', 'WEB_CLIENTE', 'WEB_VER_CATALOGO'),
    ('cliente.demo', 'WEB_CLIENTE', 'WEB_GESTIONAR_CARRITO_PROPIO'),
    ('cliente.demo', 'WEB_CLIENTE', 'WEB_CREAR_PEDIDO_PROPIO'),
    ('cliente.demo', 'WEB_CLIENTE', 'WEB_VER_PEDIDOS_PROPIOS'),
    ('cliente.demo', 'WEB_CLIENTE', 'WEB_DEVOLVER_COMPRA_PROPIA'),
    ('admin.demo', 'WEB_ADMIN', 'WEB_GESTIONAR_CATALOGO'),
    ('admin.demo', 'WEB_ADMIN', 'WEB_GESTIONAR_INVENTARIO'),
    ('admin.demo', 'WEB_ADMIN', 'WEB_GESTIONAR_PEDIDOS'),
    ('admin.demo', 'WEB_ADMIN', 'WEB_GESTIONAR_DEVOLUCIONES'),
    ('admin.demo', 'WEB_ADMIN', 'WEB_GESTIONAR_CUENTAS');

DECLARE @roles_ok bit = 1;
IF (SELECT COUNT(*) FROM @roles_efectivos) <> 10
    OR EXISTS (SELECT usuario, rol, permiso FROM @permisos_esperados
               EXCEPT SELECT usuario, rol, permiso FROM @roles_efectivos)
    SET @roles_ok = 0;

IF @carga_ok = 0
    THROW 51063, 'Faltan datos de la carga completa. Revisa la cobertura y los productos listados.', 1;

IF @roles_ok = 0
    THROW 51064, 'Las cuentas de demostración o sus permisos no coinciden. Revisa la lista de permisos.', 1;

DECLARE @pruebas TABLE (orden int NOT NULL PRIMARY KEY, prueba nvarchar(100) NOT NULL);
DECLARE @codigo varchar(40) = 'CARGA-CLI-1';
DECLARE @activo bit;
DECLARE @modificado_por bigint;
DECLARE @modificado_en datetimeoffset(6);
DECLARE @producto_inexistente bigint = 9223372036854775807;
IF EXISTS (SELECT 1 FROM dbo.productos WHERE id = @producto_inexistente)
    THROW 51065, 'El identificador reservado para la prueba de FK ya existe.', 1;

SELECT @activo = aud_activo, @modificado_por = aud_modificado_por, @modificado_en = aud_modificado_en
FROM dbo.clientes WHERE codigo = @codigo;
IF @activo IS NULL OR @activo <> 1
    THROW 51066, 'Se necesita que el cliente ficticio CARGA-CLI-1 esté activo para probar la baja.', 1;

BEGIN TRY
    BEGIN TRANSACTION;
    INSERT INTO dbo.clientes (codigo, nombre, registrado)
    VALUES (@codigo, N'Verificación temporal', @instante);
    ROLLBACK TRANSACTION;
    THROW 51067, 'Se permitió un código de cliente duplicado.', 1;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    IF ERROR_NUMBER() NOT IN (2601, 2627) THROW;
    INSERT INTO @pruebas VALUES (1, N'UNIQUE: código de cliente duplicado rechazado');
END CATCH;

BEGIN TRY
    BEGIN TRANSACTION;
    INSERT INTO dbo.variantes_producto (producto, sku, control_por_lote, activo)
    VALUES (@producto_inexistente, CONCAT('VERIF-', NEWID()), 0, 1);
    ROLLBACK TRANSACTION;
    THROW 51068, 'Se permitió una variante con un producto inexistente.', 1;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    IF ERROR_NUMBER() <> 547 OR CHARINDEX('fk_a12_producto', ERROR_MESSAGE()) = 0 THROW;
    INSERT INTO @pruebas VALUES (2, N'FK: variante con producto inexistente rechazada');
END CATCH;

BEGIN TRY
    BEGIN TRANSACTION;
    DELETE FROM dbo.clientes WHERE codigo = @codigo;
    ROLLBACK TRANSACTION;
    THROW 51069, 'El disparador no rechazó el borrado físico.', 1;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    IF ERROR_NUMBER() <> 51021 THROW;
    INSERT INTO @pruebas VALUES (3, N'DELETE físico rechazado por el disparador');
END CATCH;

BEGIN TRY
    BEGIN TRANSACTION;
    SET @instante = TODATETIMEOFFSET(SYSUTCDATETIME(), '+00:00');
    UPDATE dbo.clientes
    SET aud_modificado_por = -8,
        aud_modificado_en = @instante, aud_eliminado_por = -8, aud_eliminado_en = @instante
    WHERE codigo = @codigo AND aud_activo = 1;

    IF @@ROWCOUNT <> 1
        THROW 51070, 'No se registró la baja lógica de prueba.', 1;

    SELECT codigo, aud_activo, aud_modificado_por, aud_modificado_en, aud_eliminado_por, aud_eliminado_en
    FROM dbo.clientes
    WHERE codigo = @codigo AND aud_activo = 0 AND aud_eliminado_por = -8
      AND aud_eliminado_en = @instante;
    IF @@ROWCOUNT <> 1
        THROW 51071, 'No se encontró la fila con sus datos de baja.', 1;

    ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;

IF NOT EXISTS (SELECT 1 FROM dbo.clientes WHERE codigo = @codigo AND aud_activo = @activo
    AND aud_eliminado_por IS NULL AND aud_eliminado_en IS NULL
    AND (aud_modificado_por = @modificado_por OR (aud_modificado_por IS NULL AND @modificado_por IS NULL))
    AND (aud_modificado_en = @modificado_en OR (aud_modificado_en IS NULL AND @modificado_en IS NULL)))
    THROW 51072, 'No se comprobó la restauración del estado original.', 1;

INSERT INTO @pruebas VALUES (4, N'Baja lógica: conservó la fila y se revirtió al terminar');
SELECT prueba, N'CORRECTO' AS resultado FROM @pruebas ORDER BY orden;
PRINT N'Verificación completa: estructura, cobertura de la carga, permisos e integridad.';
