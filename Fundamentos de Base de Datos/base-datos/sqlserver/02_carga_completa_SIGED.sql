-- Carga académica completa: 907 filas en 150 tablas. Ejecutar una vez en una base de pruebas.
-- Catálogo real. Precios MXN, proveedores, identidades, fechas y operaciones simulados.
-- Ejecutar después de 01_esquema_SIGED.sql, o tras migrar la auditoría en el esquema indicado.
-- Esta carga es alternativa a 02_muestra_SIGED.sql. Verifica su propio resultado antes de confirmar.
SET NOCOUNT ON;
SET XACT_ABORT ON;
SET ANSI_NULLS ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET ARITHABORT ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET QUOTED_IDENTIFIER ON;
SET NUMERIC_ROUNDABORT OFF;

IF OBJECT_ID(N'dbo.clientes', N'U') IS NULL OR COL_LENGTH(N'dbo.clientes', N'aud_creado_por') IS NULL
    THROW 51040, 'Creá primero el esquema actualizado de SIGED en dbo', 1;

BEGIN TRY
    BEGIN TRANSACTION;

    IF EXISTS (SELECT 1 FROM dbo.clientes WHERE codigo LIKE 'CARGA-CLI-%')
        THROW 51041, 'Esta carga ya se aplicó en la base', 1;

    DECLARE @carga TABLE (
        tabla char(3) NOT NULL,
        escenario smallint NOT NULL,
        registro varchar(30) NOT NULL,
        id bigint NOT NULL,
        PRIMARY KEY (tabla, escenario, registro)
    );


    -- A01 clientes
    INSERT INTO dbo.clientes (codigo, nombre, registrado)
    OUTPUT 'A01', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-CLI-1', N'Nora Alcázar', N'2026-01-01T09:00:00+00:00');

    -- A02 direcciones_cliente
    INSERT INTO dbo.direcciones_cliente (cliente, alias, linea_1, localidad, codigo_postal, referencia)
    OUTPUT 'A02', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A01' AND escenario = 1 AND registro = 'main'), N'DOMICILIO', N'Calle de las Jacarandas 101 (simulada)', N'Monclova', N'25700', N'Dirección simulada para pruebas');

    -- A03 contactos_cliente
    INSERT INTO dbo.contactos_cliente (cliente, tipo, valor, verificado_en)
    OUTPUT 'A03', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A01' AND escenario = 1 AND registro = 'main'), N'CORREO', N'cliente.1@siged.example', N'2026-01-01T10:00:00+00:00');

    -- A04 segmentos_cliente
    INSERT INTO dbo.segmentos_cliente (codigo, descripcion)
    OUTPUT 'A04', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-SEG-1', N'Tecnología móvil');

    -- A05 clientes_segmentos
    INSERT INTO dbo.clientes_segmentos (cliente, segmento, desde)
    OUTPUT 'A05', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A01' AND escenario = 1 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'A04' AND escenario = 1 AND registro = 'main'), N'2026-01-01T11:00:00+00:00');

    -- A07 consentimientos_cliente
    INSERT INTO dbo.consentimientos_cliente (cliente, finalidad, decision, otorgado_en, version_aviso)
    OUTPUT 'A07', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A01' AND escenario = 1 AND registro = 'main'), N'AVISOS_PEDIDO', N'OTORGA', N'2026-01-01T10:00:00+00:00', N'AVISO-SIMULADO-V1');

    -- A08 solicitudes_datos_personales
    INSERT INTO dbo.solicitudes_datos_personales (cliente, folio, tipo, recibida_en, estado)
    OUTPUT 'A08', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A01' AND escenario = 1 AND registro = 'main'), N'CARGA-ARCO-1', N'ACCESO', N'2026-01-24T12:00:00+00:00', N'RECIBIDA');

    -- A10 preferencias_cliente
    INSERT INTO dbo.preferencias_cliente (cliente, ambito, habilitada, actualizada_en)
    OUTPUT 'A10', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A01' AND escenario = 1 AND registro = 'main'), N'AVISOS_PEDIDO', 1, N'2026-01-01T11:00:00+00:00');

    -- A13 marcas
    INSERT INTO dbo.marcas (codigo, nombre)
    OUTPUT 'A13', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CAT-APPLE', N'Apple');

    -- A14 categorias_producto
    INSERT INTO dbo.categorias_producto (codigo, nombre)
    OUTPUT 'A14', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CAT-DEP-1', N'Celulares');

    -- A15 atributos_producto
    INSERT INTO dbo.atributos_producto (codigo, nombre)
    OUTPUT 'A15', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CAT-COLOR-1', N'Color — Celulares');

    -- A16 valores_atributo
    INSERT INTO dbo.valores_atributo (atributo, codigo, etiqueta)
    OUTPUT 'A16', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A15' AND escenario = 1 AND registro = 'main'), N'NEGRO', N'Negro');

    -- A19 listas_precio
    INSERT INTO dbo.listas_precio (codigo, nombre, moneda, activa)
    OUTPUT 'A19', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-PUBLICO-1', N'Precio público Celulares', N'MXN', 1);

    -- A26 metodos_pago
    INSERT INTO dbo.metodos_pago (codigo, descripcion)
    OUTPUT 'A26', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-EFECTIVO', N'Efectivo');

    -- A33 pedidos_online
    INSERT INTO dbo.pedidos_online (cliente, folio, creado_en, destino_linea, destino_localidad, destino_cp)
    OUTPUT 'A33', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A01' AND escenario = 1 AND registro = 'main'), N'CARGA-PED-1', N'2026-01-11T10:00:00+00:00', N'Calle de las Jacarandas 101 (simulada)', N'Monclova', N'25700');

    -- A36 reservas_producto
    INSERT INTO dbo.reservas_producto (pedido, creada_en, vence_en)
    OUTPUT 'A36', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A33' AND escenario = 1 AND registro = 'main'), N'2026-01-11T10:00:00+00:00', N'2026-01-11T15:00:00+00:00');

    -- A41 promociones
    INSERT INTO dbo.promociones (codigo, nombre, vigente_desde, vigente_hasta)
    OUTPUT 'A41', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-PROMO-1', N'Promoción de Celulares', N'2026-01-08T12:00:00+00:00', N'2026-01-12T12:00:00+00:00');

    -- A42 reglas_promocion
    INSERT INTO dbo.reglas_promocion (promocion, numero_regla, tipo, umbral)
    OUTPUT 'A42', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A41' AND escenario = 1 AND registro = 'main'), 1, N'DESCUENTO_FIJO', 100);

    -- A44 cupones
    INSERT INTO dbo.cupones (promocion, codigo, limite_usos, emitido_en)
    OUTPUT 'A44', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A41' AND escenario = 1 AND registro = 'main'), N'CARGA-CUPON-1', 50, N'2026-01-08T09:00:00+00:00');

    -- A49 programas_fidelizacion
    INSERT INTO dbo.programas_fidelizacion (codigo, nombre, activo)
    OUTPUT 'A49', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-FID-1', N'Club Celulares', 1);

    -- A01 clientes
    INSERT INTO dbo.clientes (codigo, nombre, registrado)
    OUTPUT 'A01', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-CLI-2', N'Mateo Beltrán', N'2026-02-01T09:00:00+00:00');

    -- A02 direcciones_cliente
    INSERT INTO dbo.direcciones_cliente (cliente, alias, linea_1, localidad, codigo_postal, referencia)
    OUTPUT 'A02', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A01' AND escenario = 2 AND registro = 'main'), N'DOMICILIO', N'Calle de las Jacarandas 102 (simulada)', N'Saltillo', N'25000', N'Dirección simulada para pruebas');

    -- A03 contactos_cliente
    INSERT INTO dbo.contactos_cliente (cliente, tipo, valor, verificado_en)
    OUTPUT 'A03', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A01' AND escenario = 2 AND registro = 'main'), N'CORREO', N'cliente.2@siged.example', N'2026-02-01T10:00:00+00:00');

    -- A04 segmentos_cliente
    INSERT INTO dbo.segmentos_cliente (codigo, descripcion)
    OUTPUT 'A04', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-SEG-2', N'Productividad');

    -- A05 clientes_segmentos
    INSERT INTO dbo.clientes_segmentos (cliente, segmento, desde)
    OUTPUT 'A05', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A01' AND escenario = 2 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'A04' AND escenario = 2 AND registro = 'main'), N'2026-02-01T11:00:00+00:00');

    -- A07 consentimientos_cliente
    INSERT INTO dbo.consentimientos_cliente (cliente, finalidad, decision, otorgado_en, version_aviso)
    OUTPUT 'A07', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A01' AND escenario = 2 AND registro = 'main'), N'AVISOS_PEDIDO', N'OTORGA', N'2026-02-01T10:00:00+00:00', N'AVISO-SIMULADO-V1');

    -- A08 solicitudes_datos_personales
    INSERT INTO dbo.solicitudes_datos_personales (cliente, folio, tipo, recibida_en, estado)
    OUTPUT 'A08', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A01' AND escenario = 2 AND registro = 'main'), N'CARGA-ARCO-2', N'ACCESO', N'2026-02-24T12:00:00+00:00', N'RECIBIDA');

    -- A10 preferencias_cliente
    INSERT INTO dbo.preferencias_cliente (cliente, ambito, habilitada, actualizada_en)
    OUTPUT 'A10', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A01' AND escenario = 2 AND registro = 'main'), N'AVISOS_PEDIDO', 1, N'2026-02-01T11:00:00+00:00');

    -- A13 marcas
    INSERT INTO dbo.marcas (codigo, nombre)
    OUTPUT 'A13', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CAT-SAMSUNG', N'Samsung');

    -- A14 categorias_producto
    INSERT INTO dbo.categorias_producto (codigo, nombre)
    OUTPUT 'A14', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CAT-DEP-2', N'Tabletas');

    -- A15 atributos_producto
    INSERT INTO dbo.atributos_producto (codigo, nombre)
    OUTPUT 'A15', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CAT-COLOR-2', N'Color — Tabletas');

    -- A16 valores_atributo
    INSERT INTO dbo.valores_atributo (atributo, codigo, etiqueta)
    OUTPUT 'A16', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A15' AND escenario = 2 AND registro = 'main'), N'GRIS', N'Gris');

    -- A19 listas_precio
    INSERT INTO dbo.listas_precio (codigo, nombre, moneda, activa)
    OUTPUT 'A19', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-PUBLICO-2', N'Precio público Tabletas', N'MXN', 1);

    -- A26 metodos_pago
    INSERT INTO dbo.metodos_pago (codigo, descripcion)
    OUTPUT 'A26', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-TARJETA-SIM', N'Tarjeta simulada');

    -- A33 pedidos_online
    INSERT INTO dbo.pedidos_online (cliente, folio, creado_en, destino_linea, destino_localidad, destino_cp)
    OUTPUT 'A33', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A01' AND escenario = 2 AND registro = 'main'), N'CARGA-PED-2', N'2026-02-11T10:00:00+00:00', N'Calle de las Jacarandas 102 (simulada)', N'Saltillo', N'25000');

    -- A36 reservas_producto
    INSERT INTO dbo.reservas_producto (pedido, creada_en, vence_en)
    OUTPUT 'A36', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A33' AND escenario = 2 AND registro = 'main'), N'2026-02-11T10:00:00+00:00', N'2026-02-11T15:00:00+00:00');

    -- A38 transacciones_pago
    INSERT INTO dbo.transacciones_pago (pedido, metodo, origen, referencia, tipo, resultado, ocurrido_en, importe)
    OUTPUT 'A38', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A33' AND escenario = 2 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'A26' AND escenario = 2 AND registro = 'main'), N'PASARELA-SIMULADA', N'CARGA-CAPTURA-2', N'CAPTURA', N'APROBADA', N'2026-02-11T11:00:00+00:00', 45998);

    -- A41 promociones
    INSERT INTO dbo.promociones (codigo, nombre, vigente_desde, vigente_hasta)
    OUTPUT 'A41', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-PROMO-2', N'Promoción de Tabletas', N'2026-02-08T12:00:00+00:00', N'2026-02-12T12:00:00+00:00');

    -- A42 reglas_promocion
    INSERT INTO dbo.reglas_promocion (promocion, numero_regla, tipo, umbral)
    OUTPUT 'A42', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A41' AND escenario = 2 AND registro = 'main'), 1, N'DESCUENTO_FIJO', 100);

    -- A44 cupones
    INSERT INTO dbo.cupones (promocion, codigo, limite_usos, emitido_en)
    OUTPUT 'A44', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A41' AND escenario = 2 AND registro = 'main'), N'CARGA-CUPON-2', 50, N'2026-02-08T09:00:00+00:00');

    -- A49 programas_fidelizacion
    INSERT INTO dbo.programas_fidelizacion (codigo, nombre, activo)
    OUTPUT 'A49', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-FID-2', N'Club Tabletas', 1);

    -- A01 clientes
    INSERT INTO dbo.clientes (codigo, nombre, registrado)
    OUTPUT 'A01', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-CLI-3', N'Lucía Carranza', N'2026-03-01T09:00:00+00:00');

    -- A02 direcciones_cliente
    INSERT INTO dbo.direcciones_cliente (cliente, alias, linea_1, localidad, codigo_postal, referencia)
    OUTPUT 'A02', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A01' AND escenario = 3 AND registro = 'main'), N'DOMICILIO', N'Calle de las Jacarandas 103 (simulada)', N'Torreón', N'27000', N'Dirección simulada para pruebas');

    -- A03 contactos_cliente
    INSERT INTO dbo.contactos_cliente (cliente, tipo, valor, verificado_en)
    OUTPUT 'A03', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A01' AND escenario = 3 AND registro = 'main'), N'CORREO', N'cliente.3@siged.example', N'2026-03-01T10:00:00+00:00');

    -- A04 segmentos_cliente
    INSERT INTO dbo.segmentos_cliente (codigo, descripcion)
    OUTPUT 'A04', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-SEG-3', N'Audio personal');

    -- A05 clientes_segmentos
    INSERT INTO dbo.clientes_segmentos (cliente, segmento, desde)
    OUTPUT 'A05', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A01' AND escenario = 3 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'A04' AND escenario = 3 AND registro = 'main'), N'2026-03-01T11:00:00+00:00');

    -- A07 consentimientos_cliente
    INSERT INTO dbo.consentimientos_cliente (cliente, finalidad, decision, otorgado_en, version_aviso)
    OUTPUT 'A07', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A01' AND escenario = 3 AND registro = 'main'), N'AVISOS_PEDIDO', N'OTORGA', N'2026-03-01T10:00:00+00:00', N'AVISO-SIMULADO-V1');

    -- A08 solicitudes_datos_personales
    INSERT INTO dbo.solicitudes_datos_personales (cliente, folio, tipo, recibida_en, estado)
    OUTPUT 'A08', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A01' AND escenario = 3 AND registro = 'main'), N'CARGA-ARCO-3', N'ACCESO', N'2026-03-24T12:00:00+00:00', N'RECIBIDA');

    -- A09 metodos_pago_cliente
    INSERT INTO dbo.metodos_pago_cliente (cliente, metodo, emisor, token_protegido, registrado_en)
    OUTPUT 'A09', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A01' AND escenario = 3 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'A26' AND escenario = 2 AND registro = 'main'), N'PASARELA-SIMULADA', 0x44454D4F5F544F4B454E5F3030, N'2026-03-01T11:00:00+00:00');

    -- A10 preferencias_cliente
    INSERT INTO dbo.preferencias_cliente (cliente, ambito, habilitada, actualizada_en)
    OUTPUT 'A10', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A01' AND escenario = 3 AND registro = 'main'), N'AVISOS_PEDIDO', 1, N'2026-03-01T11:00:00+00:00');

    -- A13 marcas
    INSERT INTO dbo.marcas (codigo, nombre)
    OUTPUT 'A13', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CAT-SONY', N'Sony');

    -- A14 categorias_producto
    INSERT INTO dbo.categorias_producto (codigo, nombre)
    OUTPUT 'A14', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CAT-DEP-3', N'Audio');

    -- A15 atributos_producto
    INSERT INTO dbo.atributos_producto (codigo, nombre)
    OUTPUT 'A15', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CAT-COLOR-3', N'Color — Audio');

    -- A16 valores_atributo
    INSERT INTO dbo.valores_atributo (atributo, codigo, etiqueta)
    OUTPUT 'A16', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A15' AND escenario = 3 AND registro = 'main'), N'NEGRO', N'Negro');

    -- A19 listas_precio
    INSERT INTO dbo.listas_precio (codigo, nombre, moneda, activa)
    OUTPUT 'A19', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-PUBLICO-3', N'Precio público Audio', N'MXN', 1);

    -- A26 metodos_pago
    INSERT INTO dbo.metodos_pago (codigo, descripcion)
    OUTPUT 'A26', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-TRANSFERENCIA', N'Transferencia simulada');

    -- A33 pedidos_online
    INSERT INTO dbo.pedidos_online (cliente, folio, creado_en, destino_linea, destino_localidad, destino_cp)
    OUTPUT 'A33', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A01' AND escenario = 3 AND registro = 'main'), N'CARGA-PED-3', N'2026-03-11T10:00:00+00:00', N'Calle de las Jacarandas 103 (simulada)', N'Torreón', N'27000');

    -- A36 reservas_producto
    INSERT INTO dbo.reservas_producto (pedido, creada_en, vence_en)
    OUTPUT 'A36', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A33' AND escenario = 3 AND registro = 'main'), N'2026-03-11T10:00:00+00:00', N'2026-03-11T15:00:00+00:00');

    -- A38 transacciones_pago
    INSERT INTO dbo.transacciones_pago (pedido, metodo, origen, referencia, tipo, resultado, ocurrido_en, importe)
    OUTPUT 'A38', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A33' AND escenario = 3 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'A26' AND escenario = 2 AND registro = 'main'), N'PASARELA-SIMULADA', N'CARGA-CAPTURA-3', N'CAPTURA', N'APROBADA', N'2026-03-11T11:00:00+00:00', 10998);

    -- A41 promociones
    INSERT INTO dbo.promociones (codigo, nombre, vigente_desde, vigente_hasta)
    OUTPUT 'A41', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-PROMO-3', N'Promoción de Audio', N'2026-03-08T12:00:00+00:00', N'2026-03-12T12:00:00+00:00');

    -- A42 reglas_promocion
    INSERT INTO dbo.reglas_promocion (promocion, numero_regla, tipo, umbral)
    OUTPUT 'A42', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A41' AND escenario = 3 AND registro = 'main'), 1, N'DESCUENTO_FIJO', 100);

    -- A44 cupones
    INSERT INTO dbo.cupones (promocion, codigo, limite_usos, emitido_en)
    OUTPUT 'A44', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A41' AND escenario = 3 AND registro = 'main'), N'CARGA-CUPON-3', 50, N'2026-03-08T09:00:00+00:00');

    -- A49 programas_fidelizacion
    INSERT INTO dbo.programas_fidelizacion (codigo, nombre, activo)
    OUTPUT 'A49', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-FID-3', N'Club Audio', 1);

    -- A01 clientes
    INSERT INTO dbo.clientes (codigo, nombre, registrado)
    OUTPUT 'A01', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-CLI-4', N'Iván Duarte', N'2026-04-01T09:00:00+00:00');

    -- A02 direcciones_cliente
    INSERT INTO dbo.direcciones_cliente (cliente, alias, linea_1, localidad, codigo_postal, referencia)
    OUTPUT 'A02', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A01' AND escenario = 4 AND registro = 'main'), N'DOMICILIO', N'Calle de las Jacarandas 104 (simulada)', N'Piedras Negras', N'26000', N'Dirección simulada para pruebas');

    -- A03 contactos_cliente
    INSERT INTO dbo.contactos_cliente (cliente, tipo, valor, verificado_en)
    OUTPUT 'A03', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A01' AND escenario = 4 AND registro = 'main'), N'CORREO', N'cliente.4@siged.example', N'2026-04-01T10:00:00+00:00');

    -- A04 segmentos_cliente
    INSERT INTO dbo.segmentos_cliente (codigo, descripcion)
    OUTPUT 'A04', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-SEG-4', N'Videojuegos');

    -- A05 clientes_segmentos
    INSERT INTO dbo.clientes_segmentos (cliente, segmento, desde)
    OUTPUT 'A05', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A01' AND escenario = 4 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'A04' AND escenario = 4 AND registro = 'main'), N'2026-04-01T11:00:00+00:00');

    -- A07 consentimientos_cliente
    INSERT INTO dbo.consentimientos_cliente (cliente, finalidad, decision, otorgado_en, version_aviso)
    OUTPUT 'A07', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A01' AND escenario = 4 AND registro = 'main'), N'AVISOS_PEDIDO', N'OTORGA', N'2026-04-01T10:00:00+00:00', N'AVISO-SIMULADO-V1');

    -- A08 solicitudes_datos_personales
    INSERT INTO dbo.solicitudes_datos_personales (cliente, folio, tipo, recibida_en, estado)
    OUTPUT 'A08', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A01' AND escenario = 4 AND registro = 'main'), N'CARGA-ARCO-4', N'ACCESO', N'2026-04-24T12:00:00+00:00', N'RECIBIDA');

    -- A09 metodos_pago_cliente
    INSERT INTO dbo.metodos_pago_cliente (cliente, metodo, emisor, token_protegido, registrado_en)
    OUTPUT 'A09', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A01' AND escenario = 4 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'A26' AND escenario = 2 AND registro = 'main'), N'PASARELA-SIMULADA', 0x44454D4F5F544F4B454E5F3040, N'2026-04-01T11:00:00+00:00');

    -- A10 preferencias_cliente
    INSERT INTO dbo.preferencias_cliente (cliente, ambito, habilitada, actualizada_en)
    OUTPUT 'A10', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A01' AND escenario = 4 AND registro = 'main'), N'AVISOS_PEDIDO', 1, N'2026-04-01T11:00:00+00:00');

    -- A13 marcas
    INSERT INTO dbo.marcas (codigo, nombre)
    OUTPUT 'A13', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CAT-NINTENDO', N'Nintendo');

    -- A14 categorias_producto
    INSERT INTO dbo.categorias_producto (codigo, nombre)
    OUTPUT 'A14', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CAT-DEP-4', N'Videojuegos');

    -- A15 atributos_producto
    INSERT INTO dbo.atributos_producto (codigo, nombre)
    OUTPUT 'A15', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CAT-COLOR-4', N'Color — Videojuegos');

    -- A16 valores_atributo
    INSERT INTO dbo.valores_atributo (atributo, codigo, etiqueta)
    OUTPUT 'A16', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A15' AND escenario = 4 AND registro = 'main'), N'BLANCO', N'Blanco');

    -- A19 listas_precio
    INSERT INTO dbo.listas_precio (codigo, nombre, moneda, activa)
    OUTPUT 'A19', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-PUBLICO-4', N'Precio público Videojuegos', N'MXN', 1);

    -- A26 metodos_pago
    INSERT INTO dbo.metodos_pago (codigo, descripcion)
    OUTPUT 'A26', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-VALE', N'Vale de tienda');

    -- A33 pedidos_online
    INSERT INTO dbo.pedidos_online (cliente, folio, creado_en, destino_linea, destino_localidad, destino_cp)
    OUTPUT 'A33', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A01' AND escenario = 4 AND registro = 'main'), N'CARGA-PED-4', N'2026-04-11T10:00:00+00:00', N'Calle de las Jacarandas 104 (simulada)', N'Piedras Negras', N'26000');

    -- A36 reservas_producto
    INSERT INTO dbo.reservas_producto (pedido, creada_en, vence_en)
    OUTPUT 'A36', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A33' AND escenario = 4 AND registro = 'main'), N'2026-04-11T10:00:00+00:00', N'2026-04-11T15:00:00+00:00');

    -- A38 transacciones_pago
    INSERT INTO dbo.transacciones_pago (pedido, metodo, origen, referencia, tipo, resultado, ocurrido_en, importe)
    OUTPUT 'A38', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A33' AND escenario = 4 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'A26' AND escenario = 2 AND registro = 'main'), N'PASARELA-SIMULADA', N'CARGA-CAPTURA-4', N'CAPTURA', N'APROBADA', N'2026-04-11T11:00:00+00:00', 12598);

    -- A41 promociones
    INSERT INTO dbo.promociones (codigo, nombre, vigente_desde, vigente_hasta)
    OUTPUT 'A41', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-PROMO-4', N'Promoción de Videojuegos', N'2026-04-08T12:00:00+00:00', N'2026-04-12T12:00:00+00:00');

    -- A42 reglas_promocion
    INSERT INTO dbo.reglas_promocion (promocion, numero_regla, tipo, umbral)
    OUTPUT 'A42', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A41' AND escenario = 4 AND registro = 'main'), 1, N'DESCUENTO_FIJO', 100);

    -- A44 cupones
    INSERT INTO dbo.cupones (promocion, codigo, limite_usos, emitido_en)
    OUTPUT 'A44', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A41' AND escenario = 4 AND registro = 'main'), N'CARGA-CUPON-4', 50, N'2026-04-08T09:00:00+00:00');

    -- A49 programas_fidelizacion
    INSERT INTO dbo.programas_fidelizacion (codigo, nombre, activo)
    OUTPUT 'A49', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-FID-4', N'Club Videojuegos', 1);

    -- A01 clientes
    INSERT INTO dbo.clientes (codigo, nombre, registrado)
    OUTPUT 'A01', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-CLI-5', N'Sofía Escamilla', N'2026-05-01T09:00:00+00:00');

    -- A02 direcciones_cliente
    INSERT INTO dbo.direcciones_cliente (cliente, alias, linea_1, localidad, codigo_postal, referencia)
    OUTPUT 'A02', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A01' AND escenario = 5 AND registro = 'main'), N'DOMICILIO', N'Calle de las Jacarandas 105 (simulada)', N'Ramos Arizpe', N'25900', N'Dirección simulada para pruebas');

    -- A03 contactos_cliente
    INSERT INTO dbo.contactos_cliente (cliente, tipo, valor, verificado_en)
    OUTPUT 'A03', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A01' AND escenario = 5 AND registro = 'main'), N'CORREO', N'cliente.5@siged.example', N'2026-05-01T10:00:00+00:00');

    -- A04 segmentos_cliente
    INSERT INTO dbo.segmentos_cliente (codigo, descripcion)
    OUTPUT 'A04', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-SEG-5', N'Accesorios de oficina');

    -- A05 clientes_segmentos
    INSERT INTO dbo.clientes_segmentos (cliente, segmento, desde)
    OUTPUT 'A05', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A01' AND escenario = 5 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'A04' AND escenario = 5 AND registro = 'main'), N'2026-05-01T11:00:00+00:00');

    -- A07 consentimientos_cliente
    INSERT INTO dbo.consentimientos_cliente (cliente, finalidad, decision, otorgado_en, version_aviso)
    OUTPUT 'A07', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A01' AND escenario = 5 AND registro = 'main'), N'AVISOS_PEDIDO', N'OTORGA', N'2026-05-01T10:00:00+00:00', N'AVISO-SIMULADO-V1');

    -- A08 solicitudes_datos_personales
    INSERT INTO dbo.solicitudes_datos_personales (cliente, folio, tipo, recibida_en, estado)
    OUTPUT 'A08', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A01' AND escenario = 5 AND registro = 'main'), N'CARGA-ARCO-5', N'ACCESO', N'2026-05-24T12:00:00+00:00', N'RECIBIDA');

    -- A09 metodos_pago_cliente
    INSERT INTO dbo.metodos_pago_cliente (cliente, metodo, emisor, token_protegido, registrado_en)
    OUTPUT 'A09', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A01' AND escenario = 5 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'A26' AND escenario = 2 AND registro = 'main'), N'PASARELA-SIMULADA', 0x44454D4F5F544F4B454E5F3050, N'2026-05-01T11:00:00+00:00');

    -- A10 preferencias_cliente
    INSERT INTO dbo.preferencias_cliente (cliente, ambito, habilitada, actualizada_en)
    OUTPUT 'A10', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A01' AND escenario = 5 AND registro = 'main'), N'AVISOS_PEDIDO', 1, N'2026-05-01T11:00:00+00:00');

    -- A13 marcas
    INSERT INTO dbo.marcas (codigo, nombre)
    OUTPUT 'A13', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CAT-LOGITECH', N'Logitech');

    -- A14 categorias_producto
    INSERT INTO dbo.categorias_producto (codigo, nombre)
    OUTPUT 'A14', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CAT-DEP-5', N'Periféricos');

    -- A15 atributos_producto
    INSERT INTO dbo.atributos_producto (codigo, nombre)
    OUTPUT 'A15', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CAT-COLOR-5', N'Color — Periféricos');

    -- A16 valores_atributo
    INSERT INTO dbo.valores_atributo (atributo, codigo, etiqueta)
    OUTPUT 'A16', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A15' AND escenario = 5 AND registro = 'main'), N'GRAFITO', N'Grafito');

    -- A19 listas_precio
    INSERT INTO dbo.listas_precio (codigo, nombre, moneda, activa)
    OUTPUT 'A19', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-PUBLICO-5', N'Precio público Periféricos', N'MXN', 1);

    -- A26 metodos_pago
    INSERT INTO dbo.metodos_pago (codigo, descripcion)
    OUTPUT 'A26', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-PUNTOS', N'Puntos de fidelidad');

    -- A33 pedidos_online
    INSERT INTO dbo.pedidos_online (cliente, folio, creado_en, destino_linea, destino_localidad, destino_cp)
    OUTPUT 'A33', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A01' AND escenario = 5 AND registro = 'main'), N'CARGA-PED-5', N'2026-05-11T10:00:00+00:00', N'Calle de las Jacarandas 105 (simulada)', N'Ramos Arizpe', N'25900');

    -- A36 reservas_producto
    INSERT INTO dbo.reservas_producto (pedido, creada_en, vence_en)
    OUTPUT 'A36', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A33' AND escenario = 5 AND registro = 'main'), N'2026-05-11T10:00:00+00:00', N'2026-05-11T15:00:00+00:00');

    -- A38 transacciones_pago
    INSERT INTO dbo.transacciones_pago (pedido, metodo, origen, referencia, tipo, resultado, ocurrido_en, importe)
    OUTPUT 'A38', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A33' AND escenario = 5 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'A26' AND escenario = 2 AND registro = 'main'), N'PASARELA-SIMULADA', N'CARGA-CAPTURA-5', N'CAPTURA', N'APROBADA', N'2026-05-11T11:00:00+00:00', 3998);

    -- A41 promociones
    INSERT INTO dbo.promociones (codigo, nombre, vigente_desde, vigente_hasta)
    OUTPUT 'A41', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-PROMO-5', N'Promoción de Periféricos', N'2026-05-08T12:00:00+00:00', N'2026-05-12T12:00:00+00:00');

    -- A42 reglas_promocion
    INSERT INTO dbo.reglas_promocion (promocion, numero_regla, tipo, umbral)
    OUTPUT 'A42', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A41' AND escenario = 5 AND registro = 'main'), 1, N'DESCUENTO_FIJO', 100);

    -- A44 cupones
    INSERT INTO dbo.cupones (promocion, codigo, limite_usos, emitido_en)
    OUTPUT 'A44', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A41' AND escenario = 5 AND registro = 'main'), N'CARGA-CUPON-5', 50, N'2026-05-08T09:00:00+00:00');

    -- A49 programas_fidelizacion
    INSERT INTO dbo.programas_fidelizacion (codigo, nombre, activo)
    OUTPUT 'A49', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-FID-5', N'Club Periféricos', 1);

    -- B01 proveedores
    INSERT INTO dbo.proveedores (codigo, razon_social, activa)
    OUTPUT 'B01', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-PROV-1', N'Distribución Académica del Norte', 1);

    -- B02 contactos_proveedor
    INSERT INTO dbo.contactos_proveedor (proveedor, nombre, medio, valor)
    OUTPUT 'B02', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B01' AND escenario = 1 AND registro = 'main'), N'Mesa comercial de práctica', N'CORREO', N'proveedor.1@siged.example');

    -- B03 direcciones_proveedor
    INSERT INTO dbo.direcciones_proveedor (proveedor, alias, domicilio, localidad, codigo_postal)
    OUTPUT 'B03', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B01' AND escenario = 1 AND registro = 'main'), N'ALMACEN-ORIGEN', N'Avenida Industrial 201 (simulada)', N'Monclova', N'25700');

    -- B04 contratos_proveedor
    INSERT INTO dbo.contratos_proveedor (proveedor, folio, inicio, fin, estado)
    OUTPUT 'B04', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B01' AND escenario = 1 AND registro = 'main'), N'CARGA-SUMIN-1', N'2026-01-01', N'2026-01-28', N'VIGENTE');

    -- B06 cotizaciones_proveedor
    INSERT INTO dbo.cotizaciones_proveedor (proveedor, referencia, emitida_en, vence_en, moneda)
    OUTPUT 'B06', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B01' AND escenario = 1 AND registro = 'main'), N'CARGA-COT-1', N'2026-01-02T08:00:00+00:00', N'2026-01-07T12:00:00+00:00', N'MXN');

    -- B09 documentos_proveedor
    INSERT INTO dbo.documentos_proveedor (proveedor, referencia, tipo, emitido_el, recurso)
    OUTPUT 'B09', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B01' AND escenario = 1 AND registro = 'main'), N'CARGA-FICHA-PROV-1', N'FICHA_SIMULADA', N'2026-01-01', N'simulado://proveedor/1/ficha');

    -- B10 condiciones_comerciales_proveedor
    INSERT INTO dbo.condiciones_comerciales_proveedor (contrato, tipo, desde, hasta, valor)
    OUTPUT 'B10', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B04' AND escenario = 1 AND registro = 'main'), N'PLAZO_PAGO', N'2026-01-01', N'2026-01-28', N'30 días naturales (simulado)');

    -- B19 facturas_proveedor
    INSERT INTO dbo.facturas_proveedor (proveedor, referencia, tipo, moneda, emitido_el, vence_el, estado)
    OUTPUT 'B19', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B01' AND escenario = 1 AND registro = 'main'), N'CARGA-FAC-1', N'FACTURA', N'MXN', N'2026-01-06', N'2026-02-06', N'LIBERADA');
    INSERT INTO dbo.facturas_proveedor (referencia, tipo, emitido_el, factura_original, estado)
    OUTPUT 'B19', 1, 'nota', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-NC-1', N'NOTA_CREDITO', N'2026-01-18', (SELECT id FROM @carga WHERE tabla = 'B19' AND escenario = 1 AND registro = 'main'), N'APLICADA');

    -- B35 rutas_distribucion
    INSERT INTO dbo.rutas_distribucion (codigo, numero_edicion, nombre, activa)
    OUTPUT 'B35', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-RUTA-1', 1, N'Reparto urbano Monclova', 1);

    -- B37 vehiculos
    INSERT INTO dbo.vehiculos (codigo, referencia_unidad, activa)
    OUTPUT 'B37', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-UNI-1', N'VEHICULO-SIMULADO-1', 1);

    -- B45 devoluciones_proveedor
    INSERT INTO dbo.devoluciones_proveedor (proveedor, folio, confirmada_en, estado)
    OUTPUT 'B45', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B01' AND escenario = 1 AND registro = 'main'), N'CARGA-RET-PROV-1', N'2026-01-18T10:00:00+00:00', N'CONFIRMADA');

    -- B01 proveedores
    INSERT INTO dbo.proveedores (codigo, razon_social, activa)
    OUTPUT 'B01', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-PROV-2', N'Integración Electrónica de Aula', 1);

    -- B02 contactos_proveedor
    INSERT INTO dbo.contactos_proveedor (proveedor, nombre, medio, valor)
    OUTPUT 'B02', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B01' AND escenario = 2 AND registro = 'main'), N'Mesa comercial de práctica', N'CORREO', N'proveedor.2@siged.example');

    -- B03 direcciones_proveedor
    INSERT INTO dbo.direcciones_proveedor (proveedor, alias, domicilio, localidad, codigo_postal)
    OUTPUT 'B03', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B01' AND escenario = 2 AND registro = 'main'), N'ALMACEN-ORIGEN', N'Avenida Industrial 202 (simulada)', N'Saltillo', N'25000');

    -- B04 contratos_proveedor
    INSERT INTO dbo.contratos_proveedor (proveedor, folio, inicio, fin, estado)
    OUTPUT 'B04', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B01' AND escenario = 2 AND registro = 'main'), N'CARGA-SUMIN-2', N'2026-02-01', N'2026-02-28', N'VIGENTE');

    -- B06 cotizaciones_proveedor
    INSERT INTO dbo.cotizaciones_proveedor (proveedor, referencia, emitida_en, vence_en, moneda)
    OUTPUT 'B06', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B01' AND escenario = 2 AND registro = 'main'), N'CARGA-COT-2', N'2026-02-02T08:00:00+00:00', N'2026-02-07T12:00:00+00:00', N'MXN');

    -- B09 documentos_proveedor
    INSERT INTO dbo.documentos_proveedor (proveedor, referencia, tipo, emitido_el, recurso)
    OUTPUT 'B09', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B01' AND escenario = 2 AND registro = 'main'), N'CARGA-FICHA-PROV-2', N'FICHA_SIMULADA', N'2026-02-01', N'simulado://proveedor/2/ficha');

    -- B10 condiciones_comerciales_proveedor
    INSERT INTO dbo.condiciones_comerciales_proveedor (contrato, tipo, desde, hasta, valor)
    OUTPUT 'B10', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B04' AND escenario = 2 AND registro = 'main'), N'PLAZO_PAGO', N'2026-02-01', N'2026-02-28', N'30 días naturales (simulado)');

    -- B19 facturas_proveedor
    INSERT INTO dbo.facturas_proveedor (proveedor, referencia, tipo, moneda, emitido_el, vence_el, estado)
    OUTPUT 'B19', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B01' AND escenario = 2 AND registro = 'main'), N'CARGA-FAC-2', N'FACTURA', N'MXN', N'2026-02-06', N'2026-03-06', N'LIBERADA');
    INSERT INTO dbo.facturas_proveedor (referencia, tipo, emitido_el, factura_original, estado)
    OUTPUT 'B19', 2, 'nota', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-NC-2', N'NOTA_CREDITO', N'2026-02-18', (SELECT id FROM @carga WHERE tabla = 'B19' AND escenario = 2 AND registro = 'main'), N'APLICADA');

    -- B35 rutas_distribucion
    INSERT INTO dbo.rutas_distribucion (codigo, numero_edicion, nombre, activa)
    OUTPUT 'B35', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-RUTA-2', 1, N'Reparto urbano Saltillo', 1);

    -- B37 vehiculos
    INSERT INTO dbo.vehiculos (codigo, referencia_unidad, activa)
    OUTPUT 'B37', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-UNI-2', N'VEHICULO-SIMULADO-2', 1);

    -- B45 devoluciones_proveedor
    INSERT INTO dbo.devoluciones_proveedor (proveedor, folio, confirmada_en, estado)
    OUTPUT 'B45', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B01' AND escenario = 2 AND registro = 'main'), N'CARGA-RET-PROV-2', N'2026-02-18T10:00:00+00:00', N'CONFIRMADA');

    -- B01 proveedores
    INSERT INTO dbo.proveedores (codigo, razon_social, activa)
    OUTPUT 'B01', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-PROV-3', N'Suministros Sonoros de Práctica', 1);

    -- B02 contactos_proveedor
    INSERT INTO dbo.contactos_proveedor (proveedor, nombre, medio, valor)
    OUTPUT 'B02', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B01' AND escenario = 3 AND registro = 'main'), N'Mesa comercial de práctica', N'CORREO', N'proveedor.3@siged.example');

    -- B03 direcciones_proveedor
    INSERT INTO dbo.direcciones_proveedor (proveedor, alias, domicilio, localidad, codigo_postal)
    OUTPUT 'B03', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B01' AND escenario = 3 AND registro = 'main'), N'ALMACEN-ORIGEN', N'Avenida Industrial 203 (simulada)', N'Torreón', N'27000');

    -- B04 contratos_proveedor
    INSERT INTO dbo.contratos_proveedor (proveedor, folio, inicio, fin, estado)
    OUTPUT 'B04', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B01' AND escenario = 3 AND registro = 'main'), N'CARGA-SUMIN-3', N'2026-03-01', N'2026-03-28', N'VIGENTE');

    -- B06 cotizaciones_proveedor
    INSERT INTO dbo.cotizaciones_proveedor (proveedor, referencia, emitida_en, vence_en, moneda)
    OUTPUT 'B06', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B01' AND escenario = 3 AND registro = 'main'), N'CARGA-COT-3', N'2026-03-02T08:00:00+00:00', N'2026-03-07T12:00:00+00:00', N'MXN');

    -- B09 documentos_proveedor
    INSERT INTO dbo.documentos_proveedor (proveedor, referencia, tipo, emitido_el, recurso)
    OUTPUT 'B09', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B01' AND escenario = 3 AND registro = 'main'), N'CARGA-FICHA-PROV-3', N'FICHA_SIMULADA', N'2026-03-01', N'simulado://proveedor/3/ficha');

    -- B10 condiciones_comerciales_proveedor
    INSERT INTO dbo.condiciones_comerciales_proveedor (contrato, tipo, desde, hasta, valor)
    OUTPUT 'B10', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B04' AND escenario = 3 AND registro = 'main'), N'PLAZO_PAGO', N'2026-03-01', N'2026-03-28', N'30 días naturales (simulado)');

    -- B19 facturas_proveedor
    INSERT INTO dbo.facturas_proveedor (proveedor, referencia, tipo, moneda, emitido_el, vence_el, estado)
    OUTPUT 'B19', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B01' AND escenario = 3 AND registro = 'main'), N'CARGA-FAC-3', N'FACTURA', N'MXN', N'2026-03-06', N'2026-04-06', N'LIBERADA');
    INSERT INTO dbo.facturas_proveedor (referencia, tipo, emitido_el, factura_original, estado)
    OUTPUT 'B19', 3, 'nota', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-NC-3', N'NOTA_CREDITO', N'2026-03-18', (SELECT id FROM @carga WHERE tabla = 'B19' AND escenario = 3 AND registro = 'main'), N'APLICADA');

    -- B35 rutas_distribucion
    INSERT INTO dbo.rutas_distribucion (codigo, numero_edicion, nombre, activa)
    OUTPUT 'B35', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-RUTA-3', 1, N'Reparto urbano Torreón', 1);

    -- B37 vehiculos
    INSERT INTO dbo.vehiculos (codigo, referencia_unidad, activa)
    OUTPUT 'B37', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-UNI-3', N'VEHICULO-SIMULADO-3', 1);

    -- B45 devoluciones_proveedor
    INSERT INTO dbo.devoluciones_proveedor (proveedor, folio, confirmada_en, estado)
    OUTPUT 'B45', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B01' AND escenario = 3 AND registro = 'main'), N'CARGA-RET-PROV-3', N'2026-03-18T10:00:00+00:00', N'CONFIRMADA');

    -- B01 proveedores
    INSERT INTO dbo.proveedores (codigo, razon_social, activa)
    OUTPUT 'B01', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-PROV-4', N'Mayorista de Videojuegos Simulado', 1);

    -- B02 contactos_proveedor
    INSERT INTO dbo.contactos_proveedor (proveedor, nombre, medio, valor)
    OUTPUT 'B02', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B01' AND escenario = 4 AND registro = 'main'), N'Mesa comercial de práctica', N'CORREO', N'proveedor.4@siged.example');

    -- B03 direcciones_proveedor
    INSERT INTO dbo.direcciones_proveedor (proveedor, alias, domicilio, localidad, codigo_postal)
    OUTPUT 'B03', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B01' AND escenario = 4 AND registro = 'main'), N'ALMACEN-ORIGEN', N'Avenida Industrial 204 (simulada)', N'Piedras Negras', N'26000');

    -- B04 contratos_proveedor
    INSERT INTO dbo.contratos_proveedor (proveedor, folio, inicio, fin, estado)
    OUTPUT 'B04', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B01' AND escenario = 4 AND registro = 'main'), N'CARGA-SUMIN-4', N'2026-04-01', N'2026-04-28', N'VIGENTE');

    -- B06 cotizaciones_proveedor
    INSERT INTO dbo.cotizaciones_proveedor (proveedor, referencia, emitida_en, vence_en, moneda)
    OUTPUT 'B06', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B01' AND escenario = 4 AND registro = 'main'), N'CARGA-COT-4', N'2026-04-02T08:00:00+00:00', N'2026-04-07T12:00:00+00:00', N'MXN');

    -- B09 documentos_proveedor
    INSERT INTO dbo.documentos_proveedor (proveedor, referencia, tipo, emitido_el, recurso)
    OUTPUT 'B09', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B01' AND escenario = 4 AND registro = 'main'), N'CARGA-FICHA-PROV-4', N'FICHA_SIMULADA', N'2026-04-01', N'simulado://proveedor/4/ficha');

    -- B10 condiciones_comerciales_proveedor
    INSERT INTO dbo.condiciones_comerciales_proveedor (contrato, tipo, desde, hasta, valor)
    OUTPUT 'B10', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B04' AND escenario = 4 AND registro = 'main'), N'PLAZO_PAGO', N'2026-04-01', N'2026-04-28', N'30 días naturales (simulado)');

    -- B19 facturas_proveedor
    INSERT INTO dbo.facturas_proveedor (proveedor, referencia, tipo, moneda, emitido_el, vence_el, estado)
    OUTPUT 'B19', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B01' AND escenario = 4 AND registro = 'main'), N'CARGA-FAC-4', N'FACTURA', N'MXN', N'2026-04-06', N'2026-05-06', N'LIBERADA');
    INSERT INTO dbo.facturas_proveedor (referencia, tipo, emitido_el, factura_original, estado)
    OUTPUT 'B19', 4, 'nota', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-NC-4', N'NOTA_CREDITO', N'2026-04-18', (SELECT id FROM @carga WHERE tabla = 'B19' AND escenario = 4 AND registro = 'main'), N'APLICADA');

    -- B35 rutas_distribucion
    INSERT INTO dbo.rutas_distribucion (codigo, numero_edicion, nombre, activa)
    OUTPUT 'B35', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-RUTA-4', 1, N'Reparto urbano Piedras Negras', 1);

    -- B37 vehiculos
    INSERT INTO dbo.vehiculos (codigo, referencia_unidad, activa)
    OUTPUT 'B37', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-UNI-4', N'VEHICULO-SIMULADO-4', 1);

    -- B45 devoluciones_proveedor
    INSERT INTO dbo.devoluciones_proveedor (proveedor, folio, confirmada_en, estado)
    OUTPUT 'B45', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B01' AND escenario = 4 AND registro = 'main'), N'CARGA-RET-PROV-4', N'2026-04-18T10:00:00+00:00', N'CONFIRMADA');

    -- B01 proveedores
    INSERT INTO dbo.proveedores (codigo, razon_social, activa)
    OUTPUT 'B01', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-PROV-5', N'Periféricos Escolares del Centro', 1);

    -- B02 contactos_proveedor
    INSERT INTO dbo.contactos_proveedor (proveedor, nombre, medio, valor)
    OUTPUT 'B02', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B01' AND escenario = 5 AND registro = 'main'), N'Mesa comercial de práctica', N'CORREO', N'proveedor.5@siged.example');

    -- B03 direcciones_proveedor
    INSERT INTO dbo.direcciones_proveedor (proveedor, alias, domicilio, localidad, codigo_postal)
    OUTPUT 'B03', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B01' AND escenario = 5 AND registro = 'main'), N'ALMACEN-ORIGEN', N'Avenida Industrial 205 (simulada)', N'Ramos Arizpe', N'25900');

    -- B04 contratos_proveedor
    INSERT INTO dbo.contratos_proveedor (proveedor, folio, inicio, fin, estado)
    OUTPUT 'B04', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B01' AND escenario = 5 AND registro = 'main'), N'CARGA-SUMIN-5', N'2026-05-01', N'2026-05-28', N'VIGENTE');

    -- B06 cotizaciones_proveedor
    INSERT INTO dbo.cotizaciones_proveedor (proveedor, referencia, emitida_en, vence_en, moneda)
    OUTPUT 'B06', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B01' AND escenario = 5 AND registro = 'main'), N'CARGA-COT-5', N'2026-05-02T08:00:00+00:00', N'2026-05-07T12:00:00+00:00', N'MXN');

    -- B09 documentos_proveedor
    INSERT INTO dbo.documentos_proveedor (proveedor, referencia, tipo, emitido_el, recurso)
    OUTPUT 'B09', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B01' AND escenario = 5 AND registro = 'main'), N'CARGA-FICHA-PROV-5', N'FICHA_SIMULADA', N'2026-05-01', N'simulado://proveedor/5/ficha');

    -- B10 condiciones_comerciales_proveedor
    INSERT INTO dbo.condiciones_comerciales_proveedor (contrato, tipo, desde, hasta, valor)
    OUTPUT 'B10', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B04' AND escenario = 5 AND registro = 'main'), N'PLAZO_PAGO', N'2026-05-01', N'2026-05-28', N'30 días naturales (simulado)');

    -- B19 facturas_proveedor
    INSERT INTO dbo.facturas_proveedor (proveedor, referencia, tipo, moneda, emitido_el, vence_el, estado)
    OUTPUT 'B19', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B01' AND escenario = 5 AND registro = 'main'), N'CARGA-FAC-5', N'FACTURA', N'MXN', N'2026-05-06', N'2026-06-06', N'LIBERADA');
    INSERT INTO dbo.facturas_proveedor (referencia, tipo, emitido_el, factura_original, estado)
    OUTPUT 'B19', 5, 'nota', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-NC-5', N'NOTA_CREDITO', N'2026-05-18', (SELECT id FROM @carga WHERE tabla = 'B19' AND escenario = 5 AND registro = 'main'), N'APLICADA');

    -- B35 rutas_distribucion
    INSERT INTO dbo.rutas_distribucion (codigo, numero_edicion, nombre, activa)
    OUTPUT 'B35', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-RUTA-5', 1, N'Reparto urbano Ramos Arizpe', 1);

    -- B37 vehiculos
    INSERT INTO dbo.vehiculos (codigo, referencia_unidad, activa)
    OUTPUT 'B37', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-UNI-5', N'VEHICULO-SIMULADO-5', 1);

    -- B45 devoluciones_proveedor
    INSERT INTO dbo.devoluciones_proveedor (proveedor, folio, confirmada_en, estado)
    OUTPUT 'B45', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B01' AND escenario = 5 AND registro = 'main'), N'CARGA-RET-PROV-5', N'2026-05-18T10:00:00+00:00', N'CONFIRMADA');

    -- C01 sucursales
    INSERT INTO dbo.sucursales (codigo, nombre, tipo)
    OUTPUT 'C01', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-SUC-1', N'Sucursal Monclova', N'TIENDA');

    -- C02 departamentos_organizacionales
    INSERT INTO dbo.departamentos_organizacionales (codigo, nombre)
    OUTPUT 'C02', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-DEP-1', N'Ventas');

    -- C03 areas_sucursal
    INSERT INTO dbo.areas_sucursal (establecimiento, departamento, codigo, nombre)
    OUTPUT 'C03', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C01' AND escenario = 1 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'C02' AND escenario = 1 AND registro = 'main'), N'AREA-1', N'Área de Ventas');

    -- C04 puestos_trabajo
    INSERT INTO dbo.puestos_trabajo (codigo, nombre, descripcion)
    OUTPUT 'C04', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-PUE-1', N'Operador de tienda', N'Puesto de ventas');

    -- C06 horarios_sucursal
    INSERT INTO dbo.horarios_sucursal (establecimiento, dia_semana, ordinal, abre, cierra)
    OUTPUT 'C06', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C01' AND escenario = 1 AND registro = 'main'), 1, 1, N'09:00:00', N'20:00:00');

    -- C07 calendarios_operativos
    INSERT INTO dbo.calendarios_operativos (establecimiento, fecha, tipo, motivo)
    OUTPUT 'C07', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C01' AND escenario = 1 AND registro = 'main'), N'2026-01-26', N'CIERRE_PROGRAMADO', N'Inventario general de sucursal');

    -- C08 centros_costo
    INSERT INTO dbo.centros_costo (codigo, nombre, activo)
    OUTPUT 'C08', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-CC-1', N'Centro de costo Ventas', 1);

    -- C09 asignaciones_centro_costo
    INSERT INTO dbo.asignaciones_centro_costo (centro, area, desde)
    OUTPUT 'C09', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C08' AND escenario = 1 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'C03' AND escenario = 1 AND registro = 'main'), N'2025-01-02');

    -- C10 activos_sucursal
    INSERT INTO dbo.activos_sucursal (establecimiento, codigo, nombre, alta_el)
    OUTPUT 'C10', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C01' AND escenario = 1 AND registro = 'main'), N'CARGA-ACT-1', N'Terminal POS', N'2025-01-03');

    -- C11 empleados
    INSERT INTO dbo.empleados (numero_empleado, nombre, alta_el)
    OUTPUT 'C11', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-EMP-1', N'Elena Márquez', N'2025-01-02');

    -- C12 contratos_laborales
    INSERT INTO dbo.contratos_laborales (empleado, folio, tipo, inicio)
    OUTPUT 'C12', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C11' AND escenario = 1 AND registro = 'main'), N'CARGA-CONLAB-1', N'INDEFINIDO', N'2025-01-02');

    -- C13 turnos_empleado
    INSERT INTO dbo.turnos_empleado (empleado, area, inicio, fin)
    OUTPUT 'C13', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C11' AND escenario = 1 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'C03' AND escenario = 1 AND registro = 'main'), N'2026-01-10T09:00:00+00:00', N'2026-01-10T17:00:00+00:00');

    -- C14 asistencias
    INSERT INTO dbo.asistencias (turno, tipo, ocurrido_en, referencia)
    OUTPUT 'C14', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C13' AND escenario = 1 AND registro = 'main'), N'ENTRADA', N'2026-01-10T09:00:00+00:00', N'CARGA-ASIS-1');

    -- C15 ausencias
    INSERT INTO dbo.ausencias (empleado, desde, hasta_exclusiva, tipo)
    OUTPUT 'C15', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C11' AND escenario = 1 AND registro = 'main'), N'2026-01-20', N'2026-01-21', N'PERMISO');

    -- C16 solicitudes_vacaciones
    INSERT INTO dbo.solicitudes_vacaciones (empleado, folio, desde, hasta_exclusiva, estado)
    OUTPUT 'C16', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C11' AND escenario = 1 AND registro = 'main'), N'CARGA-VAC-1', N'2026-01-24', N'2026-01-25', N'SOLICITADA');

    -- C17 periodos_nomina
    INSERT INTO dbo.periodos_nomina (codigo, inicio, fin_exclusivo, estado)
    OUTPUT 'C17', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-NOM-1', N'2026-01-01', N'2026-02-01', N'CERRADO');

    -- C18 recibos_nomina
    INSERT INTO dbo.recibos_nomina (empleado, periodo, folio, emitido_en)
    OUTPUT 'C18', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C11' AND escenario = 1 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'C17' AND escenario = 1 AND registro = 'main'), N'CARGA-RECIBO-1', N'2026-01-28T12:00:00+00:00');

    -- C19 conceptos_nomina
    INSERT INTO dbo.conceptos_nomina (codigo, descripcion, tipo)
    OUTPUT 'C19', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-CONCEPTO-1', N'Sueldo base', N'PERCEPCION');

    -- C20 detalles_recibo_nomina
    INSERT INTO dbo.detalles_recibo_nomina (recibo, numero_linea, concepto, importe)
    OUTPUT 'C20', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C18' AND escenario = 1 AND registro = 'main'), 1, (SELECT id FROM @carga WHERE tabla = 'C19' AND escenario = 1 AND registro = 'main'), 10500);

    -- C21 cuentas_contables
    INSERT INTO dbo.cuentas_contables (codigo, nombre, activa)
    OUTPUT 'C21', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-BANCOS', N'Bancos', 1);

    -- C22 polizas_contables
    INSERT INTO dbo.polizas_contables (folio, fecha_contable, tipo, concepto, factura, estado)
    OUTPUT 'C22', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-POL-1', N'2026-01-06', N'FACTURA_PROVEEDOR', N'Reconocimiento simulado de compra de iPhone 16', (SELECT id FROM @carga WHERE tabla = 'B19' AND escenario = 1 AND registro = 'main'), N'CONTABILIZADA');

    -- C24 periodos_contables
    INSERT INTO dbo.periodos_contables (fecha_inicio, fecha_fin_exclusiva, estado)
    OUTPUT 'C24', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'2026-01-01', N'2026-02-01', N'A');

    -- C25 cuentas_bancarias_empresa
    INSERT INTO dbo.cuentas_bancarias_empresa (institucion, referencia_cuenta, moneda, activa)
    OUTPUT 'C25', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'TESORERIA-SIMULADA', N'CUENTA-FICTICIA-1', N'MXN', 1);

    -- C27 cuentas_por_pagar
    INSERT INTO dbo.cuentas_por_pagar (factura, reconocida_en)
    OUTPUT 'C27', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B19' AND escenario = 1 AND registro = 'main'), N'2026-01-06T15:00:00+00:00');

    -- C28 cuentas_por_cobrar
    INSERT INTO dbo.cuentas_por_cobrar (nota_credito, reconocido_en, importe_original)
    OUTPUT 'C28', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B19' AND escenario = 1 AND registro = 'nota'), N'2026-01-18T14:00:00+00:00', 11779);

    -- C29 presupuestos
    INSERT INTO dbo.presupuestos (codigo, periodo, moneda, estado)
    OUTPUT 'C29', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-PRES-1', (SELECT id FROM @carga WHERE tabla = 'C24' AND escenario = 1 AND registro = 'main'), N'MXN', N'APROBADO');

    -- C31 usuarios
    INSERT INTO dbo.usuarios (identificador, verificador, empleado, activa)
    OUTPUT 'C31', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'operador.1@siged.example', 0x44454D4F5F4355454E54415F444553484142494C4954414441, (SELECT id FROM @carga WHERE tabla = 'C11' AND escenario = 1 AND registro = 'main'), 0);

    -- C32 roles
    INSERT INTO dbo.roles (codigo, descripcion)
    OUTPUT 'C32', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-ROL-1', N'Rol de Ventas');

    -- C33 permisos
    INSERT INTO dbo.permisos (codigo, descripcion)
    OUTPUT 'C33', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-PERM-1', N'Consultar operaciones de Ventas');

    -- C34 usuarios_roles
    INSERT INTO dbo.usuarios_roles (usuario, rol, desde)
    OUTPUT 'C34', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 1 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'C32' AND escenario = 1 AND registro = 'main'), N'2026-01-01T12:00:00+00:00');

    -- C35 roles_permisos
    INSERT INTO dbo.roles_permisos (rol, permiso)
    OUTPUT 'C35', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C32' AND escenario = 1 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'C33' AND escenario = 1 AND registro = 'main'));

    -- C36 sesiones_usuario
    INSERT INTO dbo.sesiones_usuario (usuario, referencia_protegida, iniciada_en, vence_en, revocada_en)
    OUTPUT 'C36', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 1 AND registro = 'main'), 0x44454D4F5F4355454E54415F444553484142494C4954414441, N'2026-01-02T09:00:00+00:00', N'2026-01-02T10:00:00+00:00', N'2026-01-02T10:00:00+00:00');

    -- C37 intentos_acceso
    INSERT INTO dbo.intentos_acceso (usuario, referencia, ocurrido_en, resultado)
    OUTPUT 'C37', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 1 AND registro = 'main'), N'CARGA-INT-1', N'2026-01-03T12:00:00+00:00', N'CUENTA_INACTIVA');

    -- C38 factores_autenticacion
    INSERT INTO dbo.factores_autenticacion (usuario, tipo, referencia, registrado_en, revocado_en)
    OUTPUT 'C38', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 1 AND registro = 'main'), N'FACTOR_SIMULADO', N'CARGA-FACTOR-1', N'2026-01-01T09:00:00+00:00', N'2026-01-01T10:00:00+00:00');

    -- C39 tokens_recuperacion
    INSERT INTO dbo.tokens_recuperacion (usuario, referencia_protegida, emitida_en, vence_en)
    OUTPUT 'C39', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 1 AND registro = 'main'), 0x44454D4F5F4355454E54415F444553484142494C4954414441, N'2026-01-01T09:00:00+00:00', N'2026-01-01T10:00:00+00:00');

    -- C40 bitacoras_acceso
    INSERT INTO dbo.bitacoras_acceso (usuario, recurso, operacion, ocurrido_en, resultado)
    OUTPUT 'C40', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 1 AND registro = 'main'), N'CATALOGO_PRODUCTOS', N'CONSULTAR', N'2026-01-03T12:00:00+00:00', N'DENEGADO');

    -- C45 documentos_corporativos
    INSERT INTO dbo.documentos_corporativos (codigo, titulo, clase)
    OUTPUT 'C45', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-DOC-1', N'Política de aprobación de compras', N'POLITICA_COMPRAS');

    -- C47 incidentes_seguridad
    INSERT INTO dbo.incidentes_seguridad (referencia, reportante, abierto_en, estado)
    OUTPUT 'C47', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-INC-SEG-1', (SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 1 AND registro = 'main'), N'2026-01-03T13:00:00+00:00', N'EN_REVISION');

    -- C49 notificaciones_sistema
    INSERT INTO dbo.notificaciones_sistema (referencia, tipo, mensaje, creada_en)
    OUTPUT 'C49', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-AVISO-1', N'OPERACION', N'Se registró una recepción de iPhone 16.', N'2026-01-06T16:00:00+00:00');

    -- C50 destinatarios_notificacion
    INSERT INTO dbo.destinatarios_notificacion (notificacion, usuario)
    OUTPUT 'C50', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C49' AND escenario = 1 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 1 AND registro = 'main'));

    -- C01 sucursales
    INSERT INTO dbo.sucursales (codigo, nombre, tipo)
    OUTPUT 'C01', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-SUC-2', N'Sucursal Saltillo', N'TIENDA');

    -- C02 departamentos_organizacionales
    INSERT INTO dbo.departamentos_organizacionales (codigo, nombre)
    OUTPUT 'C02', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-DEP-2', N'Logística');

    -- C03 areas_sucursal
    INSERT INTO dbo.areas_sucursal (establecimiento, departamento, codigo, nombre)
    OUTPUT 'C03', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C01' AND escenario = 2 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'C02' AND escenario = 2 AND registro = 'main'), N'AREA-2', N'Área de Logística');

    -- C04 puestos_trabajo
    INSERT INTO dbo.puestos_trabajo (codigo, nombre, descripcion)
    OUTPUT 'C04', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-PUE-2', N'Coordinador logístico', N'Puesto de logística');

    -- C06 horarios_sucursal
    INSERT INTO dbo.horarios_sucursal (establecimiento, dia_semana, ordinal, abre, cierra)
    OUTPUT 'C06', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C01' AND escenario = 2 AND registro = 'main'), 2, 1, N'09:00:00', N'20:00:00');

    -- C07 calendarios_operativos
    INSERT INTO dbo.calendarios_operativos (establecimiento, fecha, tipo, motivo)
    OUTPUT 'C07', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C01' AND escenario = 2 AND registro = 'main'), N'2026-02-26', N'CIERRE_PROGRAMADO', N'Inventario general de sucursal');

    -- C08 centros_costo
    INSERT INTO dbo.centros_costo (codigo, nombre, activo)
    OUTPUT 'C08', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-CC-2', N'Centro de costo Logística', 1);

    -- C09 asignaciones_centro_costo
    INSERT INTO dbo.asignaciones_centro_costo (centro, area, desde)
    OUTPUT 'C09', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C08' AND escenario = 2 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'C03' AND escenario = 2 AND registro = 'main'), N'2025-01-02');

    -- C10 activos_sucursal
    INSERT INTO dbo.activos_sucursal (establecimiento, codigo, nombre, alta_el)
    OUTPUT 'C10', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C01' AND escenario = 2 AND registro = 'main'), N'CARGA-ACT-2', N'Escáner de códigos', N'2025-01-03');

    -- C11 empleados
    INSERT INTO dbo.empleados (numero_empleado, nombre, alta_el)
    OUTPUT 'C11', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-EMP-2', N'Diego Salas', N'2025-01-02');

    -- C12 contratos_laborales
    INSERT INTO dbo.contratos_laborales (empleado, folio, tipo, inicio)
    OUTPUT 'C12', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C11' AND escenario = 2 AND registro = 'main'), N'CARGA-CONLAB-2', N'INDEFINIDO', N'2025-01-02');

    -- C13 turnos_empleado
    INSERT INTO dbo.turnos_empleado (empleado, area, inicio, fin)
    OUTPUT 'C13', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C11' AND escenario = 2 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'C03' AND escenario = 2 AND registro = 'main'), N'2026-02-10T09:00:00+00:00', N'2026-02-10T17:00:00+00:00');

    -- C14 asistencias
    INSERT INTO dbo.asistencias (turno, tipo, ocurrido_en, referencia)
    OUTPUT 'C14', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C13' AND escenario = 2 AND registro = 'main'), N'ENTRADA', N'2026-02-10T09:00:00+00:00', N'CARGA-ASIS-2');

    -- C15 ausencias
    INSERT INTO dbo.ausencias (empleado, desde, hasta_exclusiva, tipo)
    OUTPUT 'C15', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C11' AND escenario = 2 AND registro = 'main'), N'2026-02-20', N'2026-02-21', N'PERMISO');

    -- C16 solicitudes_vacaciones
    INSERT INTO dbo.solicitudes_vacaciones (empleado, folio, desde, hasta_exclusiva, estado)
    OUTPUT 'C16', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C11' AND escenario = 2 AND registro = 'main'), N'CARGA-VAC-2', N'2026-02-24', N'2026-02-25', N'SOLICITADA');

    -- C17 periodos_nomina
    INSERT INTO dbo.periodos_nomina (codigo, inicio, fin_exclusivo, estado)
    OUTPUT 'C17', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-NOM-2', N'2026-02-01', N'2026-03-01', N'CERRADO');

    -- C18 recibos_nomina
    INSERT INTO dbo.recibos_nomina (empleado, periodo, folio, emitido_en)
    OUTPUT 'C18', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C11' AND escenario = 2 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'C17' AND escenario = 2 AND registro = 'main'), N'CARGA-RECIBO-2', N'2026-02-28T12:00:00+00:00');

    -- C19 conceptos_nomina
    INSERT INTO dbo.conceptos_nomina (codigo, descripcion, tipo)
    OUTPUT 'C19', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-CONCEPTO-2', N'Bono de puntualidad', N'PERCEPCION');

    -- C20 detalles_recibo_nomina
    INSERT INTO dbo.detalles_recibo_nomina (recibo, numero_linea, concepto, importe)
    OUTPUT 'C20', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C18' AND escenario = 2 AND registro = 'main'), 1, (SELECT id FROM @carga WHERE tabla = 'C19' AND escenario = 2 AND registro = 'main'), 950);

    -- C21 cuentas_contables
    INSERT INTO dbo.cuentas_contables (codigo, nombre, activa)
    OUTPUT 'C21', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-PROVEEDORES', N'Proveedores', 1);

    -- C22 polizas_contables
    INSERT INTO dbo.polizas_contables (folio, fecha_contable, tipo, concepto, factura, estado)
    OUTPUT 'C22', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-POL-2', N'2026-02-06', N'FACTURA_PROVEEDOR', N'Reconocimiento simulado de compra de Galaxy Tab S10 Ultra', (SELECT id FROM @carga WHERE tabla = 'B19' AND escenario = 2 AND registro = 'main'), N'CONTABILIZADA');

    -- C23 movimientos_poliza
    INSERT INTO dbo.movimientos_poliza (poliza, numero_linea, cuenta, lado, importe)
    OUTPUT 'C23', 2, 'abono', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C22' AND escenario = 2 AND registro = 'main'), 2, (SELECT id FROM @carga WHERE tabla = 'C21' AND escenario = 2 AND registro = 'main'), N'A', 303580);

    -- C24 periodos_contables
    INSERT INTO dbo.periodos_contables (fecha_inicio, fecha_fin_exclusiva, estado)
    OUTPUT 'C24', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'2026-02-01', N'2026-03-01', N'A');

    -- C25 cuentas_bancarias_empresa
    INSERT INTO dbo.cuentas_bancarias_empresa (institucion, referencia_cuenta, moneda, activa)
    OUTPUT 'C25', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'TESORERIA-SIMULADA', N'CUENTA-FICTICIA-2', N'MXN', 1);

    -- C27 cuentas_por_pagar
    INSERT INTO dbo.cuentas_por_pagar (factura, reconocida_en)
    OUTPUT 'C27', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B19' AND escenario = 2 AND registro = 'main'), N'2026-02-06T15:00:00+00:00');

    -- C28 cuentas_por_cobrar
    INSERT INTO dbo.cuentas_por_cobrar (nota_credito, reconocido_en, importe_original)
    OUTPUT 'C28', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B19' AND escenario = 2 AND registro = 'nota'), N'2026-02-18T14:00:00+00:00', 15079);

    -- C29 presupuestos
    INSERT INTO dbo.presupuestos (codigo, periodo, moneda, estado)
    OUTPUT 'C29', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-PRES-2', (SELECT id FROM @carga WHERE tabla = 'C24' AND escenario = 2 AND registro = 'main'), N'MXN', N'APROBADO');

    -- C31 usuarios
    INSERT INTO dbo.usuarios (identificador, verificador, empleado, activa)
    OUTPUT 'C31', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'operador.2@siged.example', 0x44454D4F5F4355454E54415F444553484142494C4954414441, (SELECT id FROM @carga WHERE tabla = 'C11' AND escenario = 2 AND registro = 'main'), 0);

    -- C32 roles
    INSERT INTO dbo.roles (codigo, descripcion)
    OUTPUT 'C32', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-ROL-2', N'Rol de Logística');

    -- C33 permisos
    INSERT INTO dbo.permisos (codigo, descripcion)
    OUTPUT 'C33', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-PERM-2', N'Consultar operaciones de Logística');

    -- C34 usuarios_roles
    INSERT INTO dbo.usuarios_roles (usuario, rol, desde)
    OUTPUT 'C34', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 2 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'C32' AND escenario = 2 AND registro = 'main'), N'2026-02-01T12:00:00+00:00');

    -- C35 roles_permisos
    INSERT INTO dbo.roles_permisos (rol, permiso)
    OUTPUT 'C35', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C32' AND escenario = 2 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'C33' AND escenario = 2 AND registro = 'main'));

    -- C36 sesiones_usuario
    INSERT INTO dbo.sesiones_usuario (usuario, referencia_protegida, iniciada_en, vence_en, revocada_en)
    OUTPUT 'C36', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 2 AND registro = 'main'), 0x44454D4F5F4355454E54415F444553484142494C4954414441, N'2026-02-02T09:00:00+00:00', N'2026-02-02T10:00:00+00:00', N'2026-02-02T10:00:00+00:00');

    -- C37 intentos_acceso
    INSERT INTO dbo.intentos_acceso (usuario, referencia, ocurrido_en, resultado)
    OUTPUT 'C37', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 2 AND registro = 'main'), N'CARGA-INT-2', N'2026-02-03T12:00:00+00:00', N'CUENTA_INACTIVA');

    -- C38 factores_autenticacion
    INSERT INTO dbo.factores_autenticacion (usuario, tipo, referencia, registrado_en, revocado_en)
    OUTPUT 'C38', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 2 AND registro = 'main'), N'FACTOR_SIMULADO', N'CARGA-FACTOR-2', N'2026-02-01T09:00:00+00:00', N'2026-02-01T10:00:00+00:00');

    -- C39 tokens_recuperacion
    INSERT INTO dbo.tokens_recuperacion (usuario, referencia_protegida, emitida_en, vence_en)
    OUTPUT 'C39', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 2 AND registro = 'main'), 0x44454D4F5F4355454E54415F444553484142494C4954414441, N'2026-02-01T09:00:00+00:00', N'2026-02-01T10:00:00+00:00');

    -- C40 bitacoras_acceso
    INSERT INTO dbo.bitacoras_acceso (usuario, recurso, operacion, ocurrido_en, resultado)
    OUTPUT 'C40', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 2 AND registro = 'main'), N'CATALOGO_PRODUCTOS', N'CONSULTAR', N'2026-02-03T12:00:00+00:00', N'DENEGADO');

    -- C45 documentos_corporativos
    INSERT INTO dbo.documentos_corporativos (codigo, titulo, clase)
    OUTPUT 'C45', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-DOC-2', N'Manual de recepción', N'MANUAL');

    -- C47 incidentes_seguridad
    INSERT INTO dbo.incidentes_seguridad (referencia, reportante, abierto_en, estado)
    OUTPUT 'C47', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-INC-SEG-2', (SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 2 AND registro = 'main'), N'2026-02-03T13:00:00+00:00', N'EN_REVISION');

    -- C49 notificaciones_sistema
    INSERT INTO dbo.notificaciones_sistema (referencia, tipo, mensaje, creada_en)
    OUTPUT 'C49', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-AVISO-2', N'OPERACION', N'Se registró una recepción de Galaxy Tab S10 Ultra.', N'2026-02-06T16:00:00+00:00');

    -- C50 destinatarios_notificacion
    INSERT INTO dbo.destinatarios_notificacion (notificacion, usuario)
    OUTPUT 'C50', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C49' AND escenario = 2 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 2 AND registro = 'main'));

    -- C01 sucursales
    INSERT INTO dbo.sucursales (codigo, nombre, tipo)
    OUTPUT 'C01', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-SUC-3', N'Sucursal Torreón', N'TIENDA');

    -- C02 departamentos_organizacionales
    INSERT INTO dbo.departamentos_organizacionales (codigo, nombre)
    OUTPUT 'C02', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-DEP-3', N'Compras');

    -- C03 areas_sucursal
    INSERT INTO dbo.areas_sucursal (establecimiento, departamento, codigo, nombre)
    OUTPUT 'C03', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C01' AND escenario = 3 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'C02' AND escenario = 3 AND registro = 'main'), N'AREA-3', N'Área de Compras');

    -- C04 puestos_trabajo
    INSERT INTO dbo.puestos_trabajo (codigo, nombre, descripcion)
    OUTPUT 'C04', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-PUE-3', N'Analista de compras', N'Puesto de compras');

    -- C06 horarios_sucursal
    INSERT INTO dbo.horarios_sucursal (establecimiento, dia_semana, ordinal, abre, cierra)
    OUTPUT 'C06', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C01' AND escenario = 3 AND registro = 'main'), 3, 1, N'09:00:00', N'20:00:00');

    -- C07 calendarios_operativos
    INSERT INTO dbo.calendarios_operativos (establecimiento, fecha, tipo, motivo)
    OUTPUT 'C07', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C01' AND escenario = 3 AND registro = 'main'), N'2026-03-26', N'CIERRE_PROGRAMADO', N'Inventario general de sucursal');

    -- C08 centros_costo
    INSERT INTO dbo.centros_costo (codigo, nombre, activo)
    OUTPUT 'C08', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-CC-3', N'Centro de costo Compras', 1);

    -- C09 asignaciones_centro_costo
    INSERT INTO dbo.asignaciones_centro_costo (centro, area, desde)
    OUTPUT 'C09', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C08' AND escenario = 3 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'C03' AND escenario = 3 AND registro = 'main'), N'2025-01-02');

    -- C10 activos_sucursal
    INSERT INTO dbo.activos_sucursal (establecimiento, codigo, nombre, alta_el)
    OUTPUT 'C10', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C01' AND escenario = 3 AND registro = 'main'), N'CARGA-ACT-3', N'Impresora de etiquetas', N'2025-01-03');

    -- C11 empleados
    INSERT INTO dbo.empleados (numero_empleado, nombre, alta_el)
    OUTPUT 'C11', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-EMP-3', N'Irene Paredes', N'2025-01-02');

    -- C12 contratos_laborales
    INSERT INTO dbo.contratos_laborales (empleado, folio, tipo, inicio)
    OUTPUT 'C12', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C11' AND escenario = 3 AND registro = 'main'), N'CARGA-CONLAB-3', N'INDEFINIDO', N'2025-01-02');

    -- C13 turnos_empleado
    INSERT INTO dbo.turnos_empleado (empleado, area, inicio, fin)
    OUTPUT 'C13', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C11' AND escenario = 3 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'C03' AND escenario = 3 AND registro = 'main'), N'2026-03-10T09:00:00+00:00', N'2026-03-10T17:00:00+00:00');

    -- C14 asistencias
    INSERT INTO dbo.asistencias (turno, tipo, ocurrido_en, referencia)
    OUTPUT 'C14', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C13' AND escenario = 3 AND registro = 'main'), N'ENTRADA', N'2026-03-10T09:00:00+00:00', N'CARGA-ASIS-3');

    -- C15 ausencias
    INSERT INTO dbo.ausencias (empleado, desde, hasta_exclusiva, tipo)
    OUTPUT 'C15', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C11' AND escenario = 3 AND registro = 'main'), N'2026-03-20', N'2026-03-21', N'PERMISO');

    -- C16 solicitudes_vacaciones
    INSERT INTO dbo.solicitudes_vacaciones (empleado, folio, desde, hasta_exclusiva, estado)
    OUTPUT 'C16', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C11' AND escenario = 3 AND registro = 'main'), N'CARGA-VAC-3', N'2026-03-24', N'2026-03-25', N'SOLICITADA');

    -- C17 periodos_nomina
    INSERT INTO dbo.periodos_nomina (codigo, inicio, fin_exclusivo, estado)
    OUTPUT 'C17', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-NOM-3', N'2026-03-01', N'2026-04-01', N'CERRADO');

    -- C18 recibos_nomina
    INSERT INTO dbo.recibos_nomina (empleado, periodo, folio, emitido_en)
    OUTPUT 'C18', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C11' AND escenario = 3 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'C17' AND escenario = 3 AND registro = 'main'), N'CARGA-RECIBO-3', N'2026-03-28T12:00:00+00:00');

    -- C19 conceptos_nomina
    INSERT INTO dbo.conceptos_nomina (codigo, descripcion, tipo)
    OUTPUT 'C19', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-CONCEPTO-3', N'Bono de productividad', N'PERCEPCION');

    -- C20 detalles_recibo_nomina
    INSERT INTO dbo.detalles_recibo_nomina (recibo, numero_linea, concepto, importe)
    OUTPUT 'C20', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C18' AND escenario = 3 AND registro = 'main'), 1, (SELECT id FROM @carga WHERE tabla = 'C19' AND escenario = 3 AND registro = 'main'), 1250);

    -- C21 cuentas_contables
    INSERT INTO dbo.cuentas_contables (codigo, nombre, activa)
    OUTPUT 'C21', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-INVENTARIO', N'Inventario de mercancías', 1);

    -- C22 polizas_contables
    INSERT INTO dbo.polizas_contables (folio, fecha_contable, tipo, concepto, factura, estado)
    OUTPUT 'C22', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-POL-3', N'2026-03-06', N'FACTURA_PROVEEDOR', N'Reconocimiento simulado de compra de WH-1000XM5', (SELECT id FROM @carga WHERE tabla = 'B19' AND escenario = 3 AND registro = 'main'), N'CONTABILIZADA');

    -- C23 movimientos_poliza
    INSERT INTO dbo.movimientos_poliza (poliza, numero_linea, cuenta, lado, importe)
    OUTPUT 'C23', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C22' AND escenario = 3 AND registro = 'main'), 1, (SELECT id FROM @carga WHERE tabla = 'C21' AND escenario = 3 AND registro = 'main'), N'C', 72580);
    INSERT INTO dbo.movimientos_poliza (poliza, numero_linea, cuenta, lado, importe)
    OUTPUT 'C23', 3, 'abono', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C22' AND escenario = 3 AND registro = 'main'), 2, (SELECT id FROM @carga WHERE tabla = 'C21' AND escenario = 2 AND registro = 'main'), N'A', 72580);

    -- C24 periodos_contables
    INSERT INTO dbo.periodos_contables (fecha_inicio, fecha_fin_exclusiva, estado)
    OUTPUT 'C24', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'2026-03-01', N'2026-04-01', N'A');

    -- C25 cuentas_bancarias_empresa
    INSERT INTO dbo.cuentas_bancarias_empresa (institucion, referencia_cuenta, moneda, activa)
    OUTPUT 'C25', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'TESORERIA-SIMULADA', N'CUENTA-FICTICIA-3', N'MXN', 1);

    -- C27 cuentas_por_pagar
    INSERT INTO dbo.cuentas_por_pagar (factura, reconocida_en)
    OUTPUT 'C27', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B19' AND escenario = 3 AND registro = 'main'), N'2026-03-06T15:00:00+00:00');

    -- C28 cuentas_por_cobrar
    INSERT INTO dbo.cuentas_por_cobrar (nota_credito, reconocido_en, importe_original)
    OUTPUT 'C28', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B19' AND escenario = 3 AND registro = 'nota'), N'2026-03-18T14:00:00+00:00', 3529);

    -- C29 presupuestos
    INSERT INTO dbo.presupuestos (codigo, periodo, moneda, estado)
    OUTPUT 'C29', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-PRES-3', (SELECT id FROM @carga WHERE tabla = 'C24' AND escenario = 3 AND registro = 'main'), N'MXN', N'APROBADO');

    -- C30 partidas_presupuesto
    INSERT INTO dbo.partidas_presupuesto (presupuesto, numero_linea, centro, cuenta, importe)
    OUTPUT 'C30', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C29' AND escenario = 3 AND registro = 'main'), 1, (SELECT id FROM @carga WHERE tabla = 'C08' AND escenario = 3 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'C21' AND escenario = 3 AND registro = 'main'), 108870);

    -- C31 usuarios
    INSERT INTO dbo.usuarios (identificador, verificador, empleado, activa)
    OUTPUT 'C31', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'operador.3@siged.example', 0x44454D4F5F4355454E54415F444553484142494C4954414441, (SELECT id FROM @carga WHERE tabla = 'C11' AND escenario = 3 AND registro = 'main'), 0);

    -- C32 roles
    INSERT INTO dbo.roles (codigo, descripcion)
    OUTPUT 'C32', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-ROL-3', N'Rol de Compras');

    -- C33 permisos
    INSERT INTO dbo.permisos (codigo, descripcion)
    OUTPUT 'C33', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-PERM-3', N'Consultar operaciones de Compras');

    -- C34 usuarios_roles
    INSERT INTO dbo.usuarios_roles (usuario, rol, desde)
    OUTPUT 'C34', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 3 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'C32' AND escenario = 3 AND registro = 'main'), N'2026-03-01T12:00:00+00:00');

    -- C35 roles_permisos
    INSERT INTO dbo.roles_permisos (rol, permiso)
    OUTPUT 'C35', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C32' AND escenario = 3 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'C33' AND escenario = 3 AND registro = 'main'));

    -- C36 sesiones_usuario
    INSERT INTO dbo.sesiones_usuario (usuario, referencia_protegida, iniciada_en, vence_en, revocada_en)
    OUTPUT 'C36', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 3 AND registro = 'main'), 0x44454D4F5F4355454E54415F444553484142494C4954414441, N'2026-03-02T09:00:00+00:00', N'2026-03-02T10:00:00+00:00', N'2026-03-02T10:00:00+00:00');

    -- C37 intentos_acceso
    INSERT INTO dbo.intentos_acceso (usuario, referencia, ocurrido_en, resultado)
    OUTPUT 'C37', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 3 AND registro = 'main'), N'CARGA-INT-3', N'2026-03-03T12:00:00+00:00', N'CUENTA_INACTIVA');

    -- C38 factores_autenticacion
    INSERT INTO dbo.factores_autenticacion (usuario, tipo, referencia, registrado_en, revocado_en)
    OUTPUT 'C38', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 3 AND registro = 'main'), N'FACTOR_SIMULADO', N'CARGA-FACTOR-3', N'2026-03-01T09:00:00+00:00', N'2026-03-01T10:00:00+00:00');

    -- C39 tokens_recuperacion
    INSERT INTO dbo.tokens_recuperacion (usuario, referencia_protegida, emitida_en, vence_en)
    OUTPUT 'C39', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 3 AND registro = 'main'), 0x44454D4F5F4355454E54415F444553484142494C4954414441, N'2026-03-01T09:00:00+00:00', N'2026-03-01T10:00:00+00:00');

    -- C40 bitacoras_acceso
    INSERT INTO dbo.bitacoras_acceso (usuario, recurso, operacion, ocurrido_en, resultado)
    OUTPUT 'C40', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 3 AND registro = 'main'), N'CATALOGO_PRODUCTOS', N'CONSULTAR', N'2026-03-03T12:00:00+00:00', N'DENEGADO');

    -- C45 documentos_corporativos
    INSERT INTO dbo.documentos_corporativos (codigo, titulo, clase)
    OUTPUT 'C45', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-DOC-3', N'Procedimiento de caja', N'MANUAL');

    -- C47 incidentes_seguridad
    INSERT INTO dbo.incidentes_seguridad (referencia, reportante, abierto_en, estado)
    OUTPUT 'C47', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-INC-SEG-3', (SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 3 AND registro = 'main'), N'2026-03-03T13:00:00+00:00', N'EN_REVISION');

    -- C49 notificaciones_sistema
    INSERT INTO dbo.notificaciones_sistema (referencia, tipo, mensaje, creada_en)
    OUTPUT 'C49', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-AVISO-3', N'OPERACION', N'Se registró una recepción de WH-1000XM5.', N'2026-03-06T16:00:00+00:00');

    -- C50 destinatarios_notificacion
    INSERT INTO dbo.destinatarios_notificacion (notificacion, usuario)
    OUTPUT 'C50', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C49' AND escenario = 3 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 3 AND registro = 'main'));

    -- C01 sucursales
    INSERT INTO dbo.sucursales (codigo, nombre, tipo)
    OUTPUT 'C01', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-SUC-4', N'Sucursal Piedras Negras', N'TIENDA');

    -- C02 departamentos_organizacionales
    INSERT INTO dbo.departamentos_organizacionales (codigo, nombre)
    OUTPUT 'C02', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-DEP-4', N'Finanzas');

    -- C03 areas_sucursal
    INSERT INTO dbo.areas_sucursal (establecimiento, departamento, codigo, nombre)
    OUTPUT 'C03', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C01' AND escenario = 4 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'C02' AND escenario = 4 AND registro = 'main'), N'AREA-4', N'Área de Finanzas');

    -- C04 puestos_trabajo
    INSERT INTO dbo.puestos_trabajo (codigo, nombre, descripcion)
    OUTPUT 'C04', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-PUE-4', N'Analista contable', N'Puesto de finanzas');

    -- C06 horarios_sucursal
    INSERT INTO dbo.horarios_sucursal (establecimiento, dia_semana, ordinal, abre, cierra)
    OUTPUT 'C06', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C01' AND escenario = 4 AND registro = 'main'), 4, 1, N'09:00:00', N'20:00:00');

    -- C07 calendarios_operativos
    INSERT INTO dbo.calendarios_operativos (establecimiento, fecha, tipo, motivo)
    OUTPUT 'C07', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C01' AND escenario = 4 AND registro = 'main'), N'2026-04-26', N'CIERRE_PROGRAMADO', N'Inventario general de sucursal');

    -- C08 centros_costo
    INSERT INTO dbo.centros_costo (codigo, nombre, activo)
    OUTPUT 'C08', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-CC-4', N'Centro de costo Finanzas', 1);

    -- C09 asignaciones_centro_costo
    INSERT INTO dbo.asignaciones_centro_costo (centro, area, desde)
    OUTPUT 'C09', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C08' AND escenario = 4 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'C03' AND escenario = 4 AND registro = 'main'), N'2025-01-02');

    -- C10 activos_sucursal
    INSERT INTO dbo.activos_sucursal (establecimiento, codigo, nombre, alta_el)
    OUTPUT 'C10', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C01' AND escenario = 4 AND registro = 'main'), N'CARGA-ACT-4', N'Gabinete de tesorería', N'2025-01-03');

    -- C11 empleados
    INSERT INTO dbo.empleados (numero_empleado, nombre, alta_el)
    OUTPUT 'C11', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-EMP-4', N'Rafael Olvera', N'2025-01-02');

    -- C12 contratos_laborales
    INSERT INTO dbo.contratos_laborales (empleado, folio, tipo, inicio)
    OUTPUT 'C12', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C11' AND escenario = 4 AND registro = 'main'), N'CARGA-CONLAB-4', N'INDEFINIDO', N'2025-01-02');

    -- C13 turnos_empleado
    INSERT INTO dbo.turnos_empleado (empleado, area, inicio, fin)
    OUTPUT 'C13', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C11' AND escenario = 4 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'C03' AND escenario = 4 AND registro = 'main'), N'2026-04-10T09:00:00+00:00', N'2026-04-10T17:00:00+00:00');

    -- C14 asistencias
    INSERT INTO dbo.asistencias (turno, tipo, ocurrido_en, referencia)
    OUTPUT 'C14', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C13' AND escenario = 4 AND registro = 'main'), N'ENTRADA', N'2026-04-10T09:00:00+00:00', N'CARGA-ASIS-4');

    -- C15 ausencias
    INSERT INTO dbo.ausencias (empleado, desde, hasta_exclusiva, tipo)
    OUTPUT 'C15', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C11' AND escenario = 4 AND registro = 'main'), N'2026-04-20', N'2026-04-21', N'PERMISO');

    -- C16 solicitudes_vacaciones
    INSERT INTO dbo.solicitudes_vacaciones (empleado, folio, desde, hasta_exclusiva, estado)
    OUTPUT 'C16', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C11' AND escenario = 4 AND registro = 'main'), N'CARGA-VAC-4', N'2026-04-24', N'2026-04-25', N'SOLICITADA');

    -- C17 periodos_nomina
    INSERT INTO dbo.periodos_nomina (codigo, inicio, fin_exclusivo, estado)
    OUTPUT 'C17', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-NOM-4', N'2026-04-01', N'2026-05-01', N'CERRADO');

    -- C18 recibos_nomina
    INSERT INTO dbo.recibos_nomina (empleado, periodo, folio, emitido_en)
    OUTPUT 'C18', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C11' AND escenario = 4 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'C17' AND escenario = 4 AND registro = 'main'), N'CARGA-RECIBO-4', N'2026-04-28T12:00:00+00:00');

    -- C19 conceptos_nomina
    INSERT INTO dbo.conceptos_nomina (codigo, descripcion, tipo)
    OUTPUT 'C19', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-CONCEPTO-4', N'Prima dominical', N'PERCEPCION');

    -- C20 detalles_recibo_nomina
    INSERT INTO dbo.detalles_recibo_nomina (recibo, numero_linea, concepto, importe)
    OUTPUT 'C20', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C18' AND escenario = 4 AND registro = 'main'), 1, (SELECT id FROM @carga WHERE tabla = 'C19' AND escenario = 4 AND registro = 'main'), 480);

    -- C21 cuentas_contables
    INSERT INTO dbo.cuentas_contables (codigo, nombre, activa)
    OUTPUT 'C21', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-VENTAS', N'Ventas de mercancías', 1);

    -- C22 polizas_contables
    INSERT INTO dbo.polizas_contables (folio, fecha_contable, tipo, concepto, factura, estado)
    OUTPUT 'C22', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-POL-4', N'2026-04-06', N'FACTURA_PROVEEDOR', N'Reconocimiento simulado de compra de Nintendo Switch – Modelo OLED', (SELECT id FROM @carga WHERE tabla = 'B19' AND escenario = 4 AND registro = 'main'), N'CONTABILIZADA');

    -- C23 movimientos_poliza
    INSERT INTO dbo.movimientos_poliza (poliza, numero_linea, cuenta, lado, importe)
    OUTPUT 'C23', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C22' AND escenario = 4 AND registro = 'main'), 1, (SELECT id FROM @carga WHERE tabla = 'C21' AND escenario = 3 AND registro = 'main'), N'C', 83140);
    INSERT INTO dbo.movimientos_poliza (poliza, numero_linea, cuenta, lado, importe)
    OUTPUT 'C23', 4, 'abono', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C22' AND escenario = 4 AND registro = 'main'), 2, (SELECT id FROM @carga WHERE tabla = 'C21' AND escenario = 2 AND registro = 'main'), N'A', 83140);

    -- C24 periodos_contables
    INSERT INTO dbo.periodos_contables (fecha_inicio, fecha_fin_exclusiva, estado)
    OUTPUT 'C24', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'2026-04-01', N'2026-05-01', N'A');

    -- C25 cuentas_bancarias_empresa
    INSERT INTO dbo.cuentas_bancarias_empresa (institucion, referencia_cuenta, moneda, activa)
    OUTPUT 'C25', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'TESORERIA-SIMULADA', N'CUENTA-FICTICIA-4', N'MXN', 1);

    -- C27 cuentas_por_pagar
    INSERT INTO dbo.cuentas_por_pagar (factura, reconocida_en)
    OUTPUT 'C27', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B19' AND escenario = 4 AND registro = 'main'), N'2026-04-06T15:00:00+00:00');

    -- C28 cuentas_por_cobrar
    INSERT INTO dbo.cuentas_por_cobrar (nota_credito, reconocido_en, importe_original)
    OUTPUT 'C28', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B19' AND escenario = 4 AND registro = 'nota'), N'2026-04-18T14:00:00+00:00', 4057);

    -- C29 presupuestos
    INSERT INTO dbo.presupuestos (codigo, periodo, moneda, estado)
    OUTPUT 'C29', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-PRES-4', (SELECT id FROM @carga WHERE tabla = 'C24' AND escenario = 4 AND registro = 'main'), N'MXN', N'APROBADO');

    -- C30 partidas_presupuesto
    INSERT INTO dbo.partidas_presupuesto (presupuesto, numero_linea, centro, cuenta, importe)
    OUTPUT 'C30', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C29' AND escenario = 4 AND registro = 'main'), 1, (SELECT id FROM @carga WHERE tabla = 'C08' AND escenario = 4 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'C21' AND escenario = 3 AND registro = 'main'), 124710);

    -- C31 usuarios
    INSERT INTO dbo.usuarios (identificador, verificador, empleado, activa)
    OUTPUT 'C31', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'operador.4@siged.example', 0x44454D4F5F4355454E54415F444553484142494C4954414441, (SELECT id FROM @carga WHERE tabla = 'C11' AND escenario = 4 AND registro = 'main'), 0);

    -- C32 roles
    INSERT INTO dbo.roles (codigo, descripcion)
    OUTPUT 'C32', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-ROL-4', N'Rol de Finanzas');

    -- C33 permisos
    INSERT INTO dbo.permisos (codigo, descripcion)
    OUTPUT 'C33', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-PERM-4', N'Consultar operaciones de Finanzas');

    -- C34 usuarios_roles
    INSERT INTO dbo.usuarios_roles (usuario, rol, desde)
    OUTPUT 'C34', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 4 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'C32' AND escenario = 4 AND registro = 'main'), N'2026-04-01T12:00:00+00:00');

    -- C35 roles_permisos
    INSERT INTO dbo.roles_permisos (rol, permiso)
    OUTPUT 'C35', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C32' AND escenario = 4 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'C33' AND escenario = 4 AND registro = 'main'));

    -- C36 sesiones_usuario
    INSERT INTO dbo.sesiones_usuario (usuario, referencia_protegida, iniciada_en, vence_en, revocada_en)
    OUTPUT 'C36', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 4 AND registro = 'main'), 0x44454D4F5F4355454E54415F444553484142494C4954414441, N'2026-04-02T09:00:00+00:00', N'2026-04-02T10:00:00+00:00', N'2026-04-02T10:00:00+00:00');

    -- C37 intentos_acceso
    INSERT INTO dbo.intentos_acceso (usuario, referencia, ocurrido_en, resultado)
    OUTPUT 'C37', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 4 AND registro = 'main'), N'CARGA-INT-4', N'2026-04-03T12:00:00+00:00', N'CUENTA_INACTIVA');

    -- C38 factores_autenticacion
    INSERT INTO dbo.factores_autenticacion (usuario, tipo, referencia, registrado_en, revocado_en)
    OUTPUT 'C38', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 4 AND registro = 'main'), N'FACTOR_SIMULADO', N'CARGA-FACTOR-4', N'2026-04-01T09:00:00+00:00', N'2026-04-01T10:00:00+00:00');

    -- C39 tokens_recuperacion
    INSERT INTO dbo.tokens_recuperacion (usuario, referencia_protegida, emitida_en, vence_en)
    OUTPUT 'C39', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 4 AND registro = 'main'), 0x44454D4F5F4355454E54415F444553484142494C4954414441, N'2026-04-01T09:00:00+00:00', N'2026-04-01T10:00:00+00:00');

    -- C40 bitacoras_acceso
    INSERT INTO dbo.bitacoras_acceso (usuario, recurso, operacion, ocurrido_en, resultado)
    OUTPUT 'C40', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 4 AND registro = 'main'), N'CATALOGO_PRODUCTOS', N'CONSULTAR', N'2026-04-03T12:00:00+00:00', N'DENEGADO');

    -- C45 documentos_corporativos
    INSERT INTO dbo.documentos_corporativos (codigo, titulo, clase)
    OUTPUT 'C45', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-DOC-4', N'Guía de tesorería', N'MANUAL');

    -- C47 incidentes_seguridad
    INSERT INTO dbo.incidentes_seguridad (referencia, reportante, abierto_en, estado)
    OUTPUT 'C47', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-INC-SEG-4', (SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 4 AND registro = 'main'), N'2026-04-03T13:00:00+00:00', N'EN_REVISION');

    -- C49 notificaciones_sistema
    INSERT INTO dbo.notificaciones_sistema (referencia, tipo, mensaje, creada_en)
    OUTPUT 'C49', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-AVISO-4', N'OPERACION', N'Se registró una recepción de Nintendo Switch – Modelo OLED.', N'2026-04-06T16:00:00+00:00');

    -- C50 destinatarios_notificacion
    INSERT INTO dbo.destinatarios_notificacion (notificacion, usuario)
    OUTPUT 'C50', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C49' AND escenario = 4 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 4 AND registro = 'main'));

    -- C01 sucursales
    INSERT INTO dbo.sucursales (codigo, nombre, tipo)
    OUTPUT 'C01', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-SUC-5', N'Sucursal Ramos Arizpe', N'TIENDA');

    -- C02 departamentos_organizacionales
    INSERT INTO dbo.departamentos_organizacionales (codigo, nombre)
    OUTPUT 'C02', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-DEP-5', N'Calidad');

    -- C03 areas_sucursal
    INSERT INTO dbo.areas_sucursal (establecimiento, departamento, codigo, nombre)
    OUTPUT 'C03', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C01' AND escenario = 5 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'C02' AND escenario = 5 AND registro = 'main'), N'AREA-5', N'Área de Calidad');

    -- C04 puestos_trabajo
    INSERT INTO dbo.puestos_trabajo (codigo, nombre, descripcion)
    OUTPUT 'C04', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-PUE-5', N'Inspector de calidad', N'Puesto de calidad');

    -- C06 horarios_sucursal
    INSERT INTO dbo.horarios_sucursal (establecimiento, dia_semana, ordinal, abre, cierra)
    OUTPUT 'C06', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C01' AND escenario = 5 AND registro = 'main'), 5, 1, N'09:00:00', N'20:00:00');

    -- C07 calendarios_operativos
    INSERT INTO dbo.calendarios_operativos (establecimiento, fecha, tipo, motivo)
    OUTPUT 'C07', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C01' AND escenario = 5 AND registro = 'main'), N'2026-05-26', N'CIERRE_PROGRAMADO', N'Inventario general de sucursal');

    -- C08 centros_costo
    INSERT INTO dbo.centros_costo (codigo, nombre, activo)
    OUTPUT 'C08', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-CC-5', N'Centro de costo Calidad', 1);

    -- C09 asignaciones_centro_costo
    INSERT INTO dbo.asignaciones_centro_costo (centro, area, desde)
    OUTPUT 'C09', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C08' AND escenario = 5 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'C03' AND escenario = 5 AND registro = 'main'), N'2025-01-02');

    -- C10 activos_sucursal
    INSERT INTO dbo.activos_sucursal (establecimiento, codigo, nombre, alta_el)
    OUTPUT 'C10', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C01' AND escenario = 5 AND registro = 'main'), N'CARGA-ACT-5', N'Mesa de inspección', N'2025-01-03');

    -- C11 empleados
    INSERT INTO dbo.empleados (numero_empleado, nombre, alta_el)
    OUTPUT 'C11', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-EMP-5', N'Valeria Ríos', N'2025-01-02');

    -- C12 contratos_laborales
    INSERT INTO dbo.contratos_laborales (empleado, folio, tipo, inicio)
    OUTPUT 'C12', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C11' AND escenario = 5 AND registro = 'main'), N'CARGA-CONLAB-5', N'INDEFINIDO', N'2025-01-02');

    -- C13 turnos_empleado
    INSERT INTO dbo.turnos_empleado (empleado, area, inicio, fin)
    OUTPUT 'C13', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C11' AND escenario = 5 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'C03' AND escenario = 5 AND registro = 'main'), N'2026-05-10T09:00:00+00:00', N'2026-05-10T17:00:00+00:00');

    -- C14 asistencias
    INSERT INTO dbo.asistencias (turno, tipo, ocurrido_en, referencia)
    OUTPUT 'C14', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C13' AND escenario = 5 AND registro = 'main'), N'ENTRADA', N'2026-05-10T09:00:00+00:00', N'CARGA-ASIS-5');

    -- C15 ausencias
    INSERT INTO dbo.ausencias (empleado, desde, hasta_exclusiva, tipo)
    OUTPUT 'C15', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C11' AND escenario = 5 AND registro = 'main'), N'2026-05-20', N'2026-05-21', N'PERMISO');

    -- C16 solicitudes_vacaciones
    INSERT INTO dbo.solicitudes_vacaciones (empleado, folio, desde, hasta_exclusiva, estado)
    OUTPUT 'C16', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C11' AND escenario = 5 AND registro = 'main'), N'CARGA-VAC-5', N'2026-05-24', N'2026-05-25', N'SOLICITADA');

    -- C17 periodos_nomina
    INSERT INTO dbo.periodos_nomina (codigo, inicio, fin_exclusivo, estado)
    OUTPUT 'C17', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-NOM-5', N'2026-05-01', N'2026-06-01', N'CERRADO');

    -- C18 recibos_nomina
    INSERT INTO dbo.recibos_nomina (empleado, periodo, folio, emitido_en)
    OUTPUT 'C18', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C11' AND escenario = 5 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'C17' AND escenario = 5 AND registro = 'main'), N'CARGA-RECIBO-5', N'2026-05-28T12:00:00+00:00');

    -- C19 conceptos_nomina
    INSERT INTO dbo.conceptos_nomina (codigo, descripcion, tipo)
    OUTPUT 'C19', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-CONCEPTO-5', N'Bono de calidad', N'PERCEPCION');

    -- C20 detalles_recibo_nomina
    INSERT INTO dbo.detalles_recibo_nomina (recibo, numero_linea, concepto, importe)
    OUTPUT 'C20', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C18' AND escenario = 5 AND registro = 'main'), 1, (SELECT id FROM @carga WHERE tabla = 'C19' AND escenario = 5 AND registro = 'main'), 700);

    -- C21 cuentas_contables
    INSERT INTO dbo.cuentas_contables (codigo, nombre, activa)
    OUTPUT 'C21', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-CLIENTES', N'Cuentas por cobrar', 1);

    -- C22 polizas_contables
    INSERT INTO dbo.polizas_contables (folio, fecha_contable, tipo, concepto, factura, estado)
    OUTPUT 'C22', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-POL-5', N'2026-05-06', N'FACTURA_PROVEEDOR', N'Reconocimiento simulado de compra de MX Master 3S', (SELECT id FROM @carga WHERE tabla = 'B19' AND escenario = 5 AND registro = 'main'), N'CONTABILIZADA');

    -- C23 movimientos_poliza
    INSERT INTO dbo.movimientos_poliza (poliza, numero_linea, cuenta, lado, importe)
    OUTPUT 'C23', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C22' AND escenario = 5 AND registro = 'main'), 1, (SELECT id FROM @carga WHERE tabla = 'C21' AND escenario = 3 AND registro = 'main'), N'C', 26380);
    INSERT INTO dbo.movimientos_poliza (poliza, numero_linea, cuenta, lado, importe)
    OUTPUT 'C23', 5, 'abono', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C22' AND escenario = 5 AND registro = 'main'), 2, (SELECT id FROM @carga WHERE tabla = 'C21' AND escenario = 2 AND registro = 'main'), N'A', 26380);

    -- C24 periodos_contables
    INSERT INTO dbo.periodos_contables (fecha_inicio, fecha_fin_exclusiva, estado)
    OUTPUT 'C24', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'2026-05-01', N'2026-06-01', N'A');

    -- C25 cuentas_bancarias_empresa
    INSERT INTO dbo.cuentas_bancarias_empresa (institucion, referencia_cuenta, moneda, activa)
    OUTPUT 'C25', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'TESORERIA-SIMULADA', N'CUENTA-FICTICIA-5', N'MXN', 1);

    -- C27 cuentas_por_pagar
    INSERT INTO dbo.cuentas_por_pagar (factura, reconocida_en)
    OUTPUT 'C27', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B19' AND escenario = 5 AND registro = 'main'), N'2026-05-06T15:00:00+00:00');

    -- C28 cuentas_por_cobrar
    INSERT INTO dbo.cuentas_por_cobrar (nota_credito, reconocido_en, importe_original)
    OUTPUT 'C28', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B19' AND escenario = 5 AND registro = 'nota'), N'2026-05-18T14:00:00+00:00', 1219);

    -- C29 presupuestos
    INSERT INTO dbo.presupuestos (codigo, periodo, moneda, estado)
    OUTPUT 'C29', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-PRES-5', (SELECT id FROM @carga WHERE tabla = 'C24' AND escenario = 5 AND registro = 'main'), N'MXN', N'APROBADO');

    -- C30 partidas_presupuesto
    INSERT INTO dbo.partidas_presupuesto (presupuesto, numero_linea, centro, cuenta, importe)
    OUTPUT 'C30', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C29' AND escenario = 5 AND registro = 'main'), 1, (SELECT id FROM @carga WHERE tabla = 'C08' AND escenario = 5 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'C21' AND escenario = 3 AND registro = 'main'), 39570);

    -- C31 usuarios
    INSERT INTO dbo.usuarios (identificador, verificador, empleado, activa)
    OUTPUT 'C31', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'operador.5@siged.example', 0x44454D4F5F4355454E54415F444553484142494C4954414441, (SELECT id FROM @carga WHERE tabla = 'C11' AND escenario = 5 AND registro = 'main'), 0);

    -- C32 roles
    INSERT INTO dbo.roles (codigo, descripcion)
    OUTPUT 'C32', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-ROL-5', N'Rol de Calidad');

    -- C33 permisos
    INSERT INTO dbo.permisos (codigo, descripcion)
    OUTPUT 'C33', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-PERM-5', N'Consultar operaciones de Calidad');

    -- C34 usuarios_roles
    INSERT INTO dbo.usuarios_roles (usuario, rol, desde)
    OUTPUT 'C34', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 5 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'C32' AND escenario = 5 AND registro = 'main'), N'2026-05-01T12:00:00+00:00');

    -- C35 roles_permisos
    INSERT INTO dbo.roles_permisos (rol, permiso)
    OUTPUT 'C35', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C32' AND escenario = 5 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'C33' AND escenario = 5 AND registro = 'main'));

    -- C36 sesiones_usuario
    INSERT INTO dbo.sesiones_usuario (usuario, referencia_protegida, iniciada_en, vence_en, revocada_en)
    OUTPUT 'C36', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 5 AND registro = 'main'), 0x44454D4F5F4355454E54415F444553484142494C4954414441, N'2026-05-02T09:00:00+00:00', N'2026-05-02T10:00:00+00:00', N'2026-05-02T10:00:00+00:00');

    -- C37 intentos_acceso
    INSERT INTO dbo.intentos_acceso (usuario, referencia, ocurrido_en, resultado)
    OUTPUT 'C37', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 5 AND registro = 'main'), N'CARGA-INT-5', N'2026-05-03T12:00:00+00:00', N'CUENTA_INACTIVA');

    -- C38 factores_autenticacion
    INSERT INTO dbo.factores_autenticacion (usuario, tipo, referencia, registrado_en, revocado_en)
    OUTPUT 'C38', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 5 AND registro = 'main'), N'FACTOR_SIMULADO', N'CARGA-FACTOR-5', N'2026-05-01T09:00:00+00:00', N'2026-05-01T10:00:00+00:00');

    -- C39 tokens_recuperacion
    INSERT INTO dbo.tokens_recuperacion (usuario, referencia_protegida, emitida_en, vence_en)
    OUTPUT 'C39', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 5 AND registro = 'main'), 0x44454D4F5F4355454E54415F444553484142494C4954414441, N'2026-05-01T09:00:00+00:00', N'2026-05-01T10:00:00+00:00');

    -- C40 bitacoras_acceso
    INSERT INTO dbo.bitacoras_acceso (usuario, recurso, operacion, ocurrido_en, resultado)
    OUTPUT 'C40', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 5 AND registro = 'main'), N'CATALOGO_PRODUCTOS', N'CONSULTAR', N'2026-05-03T12:00:00+00:00', N'DENEGADO');

    -- C45 documentos_corporativos
    INSERT INTO dbo.documentos_corporativos (codigo, titulo, clase)
    OUTPUT 'C45', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-DOC-5', N'Manual de calidad', N'MANUAL');

    -- C46 versiones_documento
    INSERT INTO dbo.versiones_documento (documento, numero_version, publicador, publicada_en)
    OUTPUT 'C46', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C45' AND escenario = 5 AND registro = 'main'), 1, (SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 1 AND registro = 'main'), N'2026-05-01T08:00:00+00:00');

    -- C47 incidentes_seguridad
    INSERT INTO dbo.incidentes_seguridad (referencia, reportante, abierto_en, estado)
    OUTPUT 'C47', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-INC-SEG-5', (SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 5 AND registro = 'main'), N'2026-05-03T13:00:00+00:00', N'EN_REVISION');

    -- C48 acciones_correctivas
    INSERT INTO dbo.acciones_correctivas (incidente, numero_accion, responsable, descripcion, registrada_en)
    OUTPUT 'C48', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C47' AND escenario = 5 AND registro = 'main'), 1, (SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 1 AND registro = 'main'), N'Revisar el intento sobre la cuenta deshabilitada', N'2026-05-04T12:00:00+00:00');

    -- C49 notificaciones_sistema
    INSERT INTO dbo.notificaciones_sistema (referencia, tipo, mensaje, creada_en)
    OUTPUT 'C49', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-AVISO-5', N'OPERACION', N'Se registró una recepción de MX Master 3S.', N'2026-05-06T16:00:00+00:00');

    -- C50 destinatarios_notificacion
    INSERT INTO dbo.destinatarios_notificacion (notificacion, usuario)
    OUTPUT 'C50', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C49' AND escenario = 5 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 5 AND registro = 'main'));

    -- A06 cuentas_cliente
    INSERT INTO dbo.cuentas_cliente (cliente, programa, afiliada_en)
    OUTPUT 'A06', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A01' AND escenario = 1 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'A49' AND escenario = 1 AND registro = 'main'), N'2026-01-01T11:00:00+00:00');

    -- A09 metodos_pago_cliente
    INSERT INTO dbo.metodos_pago_cliente (cliente, metodo, emisor, token_protegido, registrado_en)
    OUTPUT 'A09', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A01' AND escenario = 1 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'A26' AND escenario = 2 AND registro = 'main'), N'PASARELA-SIMULADA', 0x44454D4F5F544F4B454E5F3010, N'2026-01-01T11:00:00+00:00');

    -- A11 productos
    INSERT INTO dbo.productos (marca, categoria, nombre, descripcion, activo)
    OUTPUT 'A11', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A13' AND escenario = 1 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'A14' AND escenario = 1 AND registro = 'main'), N'iPhone 16', N'128 GB de almacenamiento', 1);

    -- A12 variantes_producto
    INSERT INTO dbo.variantes_producto (producto, sku, control_por_lote, activo)
    OUTPUT 'A12', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A11' AND escenario = 1 AND registro = 'main'), N'CAT-IPHONE16-128-NEGRO', 1, 1);

    -- A17 variantes_atributos
    INSERT INTO dbo.variantes_atributos (variante, valor)
    OUTPUT 'A17', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A12' AND escenario = 1 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'A16' AND escenario = 1 AND registro = 'main'));

    -- A18 imagenes_producto
    INSERT INTO dbo.imagenes_producto (producto, ordinal, referencia_recurso, texto_alternativo)
    OUTPUT 'A18', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A11' AND escenario = 1 AND registro = 'main'), 1, N'https://support.apple.com/es-mx/121029', N'Ficha oficial de Apple iPhone 16');

    -- A20 precios_producto
    INSERT INTO dbo.precios_producto (lista, variante, vigente_desde, importe)
    OUTPUT 'A20', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A19' AND escenario = 1 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'A12' AND escenario = 1 AND registro = 'main'), N'2026-01-01T09:00:00+00:00', 17999);

    -- A21 terminales_venta
    INSERT INTO dbo.terminales_venta (establecimiento, codigo, activa)
    OUTPUT 'A21', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C01' AND escenario = 1 AND registro = 'main'), N'CARGA-CAJA-1', 1);

    -- A22 sesiones_caja
    INSERT INTO dbo.sesiones_caja (terminal, operador, abierta_en, cerrada_en, fondo_inicial)
    OUTPUT 'A22', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A21' AND escenario = 1 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 1 AND registro = 'main'), N'2026-01-10T09:00:00+00:00', N'2026-01-10T18:00:00+00:00', 1500);

    -- A23 ventas
    INSERT INTO dbo.ventas (folio, cliente_pos, sesion_caja)
    OUTPUT 'A23', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-POS-1', (SELECT id FROM @carga WHERE tabla = 'A01' AND escenario = 1 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'A22' AND escenario = 1 AND registro = 'main'));
    INSERT INTO dbo.ventas (folio, pedido)
    OUTPUT 'A23', 1, 'web', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-WEB-1', (SELECT id FROM @carga WHERE tabla = 'A33' AND escenario = 1 AND registro = 'main'));

    -- A24 detalles_venta
    INSERT INTO dbo.detalles_venta (venta, numero_linea, variante_pos, cantidad, precio_pos, descuento_pos, impuesto_pos)
    OUTPUT 'A24', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A23' AND escenario = 1 AND registro = 'main'), 1, (SELECT id FROM @carga WHERE tabla = 'A12' AND escenario = 1 AND registro = 'main'), 2, 17999, 100, 0);

    -- A25 pagos_venta
    INSERT INTO dbo.pagos_venta (venta_pos, metodo_pos, referencia_acto, importe_pos, aplicado_en)
    OUTPUT 'A25', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A23' AND escenario = 1 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'A26' AND escenario = 1 AND registro = 'main'), N'CARGA-POS-PAGO-1', 35898, N'2026-01-10T11:00:00+00:00');

    -- A27 movimientos_caja
    INSERT INTO dbo.movimientos_caja (sesion, referencia, tipo, importe, ocurrido_en, motivo)
    OUTPUT 'A27', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A22' AND escenario = 1 AND registro = 'main'), N'CARGA-RETIRO-1', N'RETIRO', 1000, N'2026-01-10T17:00:00+00:00', N'Retiro de efectivo a caja fuerte');

    -- A28 cortes_caja
    INSERT INTO dbo.cortes_caja (sesion, numero_corte, contado_en, efectivo_contado)
    OUTPUT 'A28', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A22' AND escenario = 1 AND registro = 'main'), 1, N'2026-01-10T18:00:00+00:00', 36398);

    -- A29 comprobantes_venta
    INSERT INTO dbo.comprobantes_venta (venta, folio, emitido_en, tipo)
    OUTPUT 'A29', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A23' AND escenario = 1 AND registro = 'main'), N'CARGA-TICKET-1', N'2026-01-10T11:00:00+00:00', N'TICKET_SIMULADO');

    -- A30 historial_estado_venta
    INSERT INTO dbo.historial_estado_venta (venta, numero_evento, estado_destino, ocurrido_en, referencia_acto, actor)
    OUTPUT 'A30', 1, 'main-inicio', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A23' AND escenario = 1 AND registro = 'main'), 1, N'PREPARACION', N'2026-01-10T10:00:00+00:00', N'CARGA-VTA-POS-INI-1', (SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 1 AND registro = 'main'));
    INSERT INTO dbo.historial_estado_venta (venta, numero_evento, estado_destino, ocurrido_en, referencia_acto, actor)
    OUTPUT 'A30', 1, 'main-fin', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A23' AND escenario = 1 AND registro = 'main'), 2, N'CONFIRMADA', N'2026-01-10T11:00:00+00:00', N'CARGA-VTA-POS-FIN-1', (SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 1 AND registro = 'main'));
    INSERT INTO dbo.historial_estado_venta (venta, numero_evento, estado_destino, ocurrido_en, referencia_acto, actor)
    OUTPUT 'A30', 1, 'web-inicio', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A23' AND escenario = 1 AND registro = 'web'), 1, N'PREPARACION', N'2026-01-11T10:00:00+00:00', N'CARGA-VTA-WEB-INI-1', (SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 1 AND registro = 'main'));

    -- A31 carritos_compra
    INSERT INTO dbo.carritos_compra (cuenta, creado_en, cerrado_en)
    OUTPUT 'A31', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A06' AND escenario = 1 AND registro = 'main'), N'2026-01-11T09:00:00+00:00', N'2026-01-11T10:00:00+00:00');

    -- A32 articulos_carrito
    INSERT INTO dbo.articulos_carrito (carrito, variante, cantidad)
    OUTPUT 'A32', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A31' AND escenario = 1 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'A12' AND escenario = 1 AND registro = 'main'), 2);

    -- A34 detalles_pedido
    INSERT INTO dbo.detalles_pedido (pedido, numero_linea, variante, cantidad_pedida, precio_unitario, descuento_linea, impuesto_linea)
    OUTPUT 'A34', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A33' AND escenario = 1 AND registro = 'main'), 1, (SELECT id FROM @carga WHERE tabla = 'A12' AND escenario = 1 AND registro = 'main'), 2, 17999, 0, 0);

    -- A35 historial_estado_pedido
    INSERT INTO dbo.historial_estado_pedido (pedido, numero_evento, estado_destino, ocurrido_en, referencia_acto, actor)
    OUTPUT 'A35', 1, 'evt1', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A33' AND escenario = 1 AND registro = 'main'), 1, N'PENDIENTE', N'2026-01-11T10:00:00+00:00', N'CARGA-ESTPED-1-1', (SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 1 AND registro = 'main'));
    INSERT INTO dbo.historial_estado_pedido (pedido, numero_evento, estado_destino, ocurrido_en, referencia_acto, actor)
    OUTPUT 'A35', 1, 'evt3', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A33' AND escenario = 1 AND registro = 'main'), 3, N'EN_PREPARACION', N'2026-01-11T12:00:00+00:00', N'CARGA-ESTPED-3-1', (SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 1 AND registro = 'main'));

    -- A38 transacciones_pago
    INSERT INTO dbo.transacciones_pago (pedido, metodo, origen, referencia, tipo, resultado, ocurrido_en, importe)
    OUTPUT 'A38', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A33' AND escenario = 1 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'A26' AND escenario = 2 AND registro = 'main'), N'PASARELA-SIMULADA', N'CARGA-CAPTURA-1', N'CAPTURA', N'APROBADA', N'2026-01-11T11:00:00+00:00', 35998);

    -- A39 resenas_producto
    INSERT INTO dbo.resenas_producto (cliente, producto, calificacion, comentario, publicada_en)
    OUTPUT 'A39', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A01' AND escenario = 1 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'A11' AND escenario = 1 AND registro = 'main'), 5, N'Reseña ficticia para probar el catálogo', N'2026-01-13T12:00:00+00:00');

    -- A40 listas_deseos
    INSERT INTO dbo.listas_deseos (cliente, producto, guardado_en)
    OUTPUT 'A40', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A01' AND escenario = 1 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'A11' AND escenario = 1 AND registro = 'main'), N'2026-01-09T12:00:00+00:00');

    -- A43 productos_promocion
    INSERT INTO dbo.productos_promocion (promocion, variante)
    OUTPUT 'A43', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A41' AND escenario = 1 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'A12' AND escenario = 1 AND registro = 'main'));

    -- A45 redenciones_cupon
    INSERT INTO dbo.redenciones_cupon (cupon, venta, registrado_en)
    OUTPUT 'A45', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A44' AND escenario = 1 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'A23' AND escenario = 1 AND registro = 'main'), N'2026-01-10T11:00:00+00:00');

    -- A46 devoluciones_venta
    INSERT INTO dbo.devoluciones_venta (venta, folio, solicitada_en, estado)
    OUTPUT 'A46', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A23' AND escenario = 1 AND registro = 'main'), N'CARGA-DEVCLI-1', N'2026-01-14T09:00:00+00:00', N'ACEPTADA');

    -- A47 detalles_devolucion
    INSERT INTO dbo.detalles_devolucion (devolucion, partida_venta, cantidad_solicitada, cantidad_aceptada, inicio_asignacion)
    OUTPUT 'A47', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A46' AND escenario = 1 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'A24' AND escenario = 1 AND registro = 'main'), 1, 1, 1);

    -- A48 reembolsos
    INSERT INTO dbo.reembolsos (pago, devolucion, referencia, importe, registrada_en, estado)
    OUTPUT 'A48', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A25' AND escenario = 1 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'A46' AND escenario = 1 AND registro = 'main'), N'CARGA-REEMB-1', 17949, N'2026-01-14T12:00:00+00:00', N'CONFIRMADO');

    -- A50 movimientos_puntos
    INSERT INTO dbo.movimientos_puntos (cuenta, tipo, variacion, referencia, confirmado_en)
    OUTPUT 'A50', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A06' AND escenario = 1 AND registro = 'main'), N'ACUMULACION', 359, N'CARGA-PUNTOS-MOV-1', N'2026-01-12T13:00:00+00:00');

    -- A06 cuentas_cliente
    INSERT INTO dbo.cuentas_cliente (cliente, programa, afiliada_en)
    OUTPUT 'A06', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A01' AND escenario = 2 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'A49' AND escenario = 2 AND registro = 'main'), N'2026-02-01T11:00:00+00:00');

    -- A09 metodos_pago_cliente
    INSERT INTO dbo.metodos_pago_cliente (cliente, metodo, emisor, token_protegido, registrado_en)
    OUTPUT 'A09', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A01' AND escenario = 2 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'A26' AND escenario = 2 AND registro = 'main'), N'PASARELA-SIMULADA', 0x44454D4F5F544F4B454E5F3020, N'2026-02-01T11:00:00+00:00');

    -- A11 productos
    INSERT INTO dbo.productos (marca, categoria, nombre, descripcion, activo)
    OUTPUT 'A11', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A13' AND escenario = 2 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'A14' AND escenario = 2 AND registro = 'main'), N'Galaxy Tab S10 Ultra', N'Wi-Fi, pantalla de 14.6 pulgadas, 256 GB', 1);

    -- A12 variantes_producto
    INSERT INTO dbo.variantes_producto (producto, sku, control_por_lote, activo)
    OUTPUT 'A12', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A11' AND escenario = 2 AND registro = 'main'), N'CAT-TAB-S10-ULTRA-256-GRIS', 1, 1);

    -- A17 variantes_atributos
    INSERT INTO dbo.variantes_atributos (variante, valor)
    OUTPUT 'A17', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A12' AND escenario = 2 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'A16' AND escenario = 2 AND registro = 'main'));

    -- A18 imagenes_producto
    INSERT INTO dbo.imagenes_producto (producto, ordinal, referencia_recurso, texto_alternativo)
    OUTPUT 'A18', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A11' AND escenario = 2 AND registro = 'main'), 1, N'https://www.samsung.com/mx/tablets/galaxy-tab-s/galaxy-tab-s10-ultra-gray-256gb-sm-x920nzaamxo/buy/', N'Ficha oficial de Samsung Galaxy Tab S10 Ultra');

    -- A20 precios_producto
    INSERT INTO dbo.precios_producto (lista, variante, vigente_desde, importe)
    OUTPUT 'A20', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A19' AND escenario = 2 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'A12' AND escenario = 2 AND registro = 'main'), N'2026-02-01T09:00:00+00:00', 22999);

    -- A21 terminales_venta
    INSERT INTO dbo.terminales_venta (establecimiento, codigo, activa)
    OUTPUT 'A21', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C01' AND escenario = 2 AND registro = 'main'), N'CARGA-CAJA-2', 1);

    -- A22 sesiones_caja
    INSERT INTO dbo.sesiones_caja (terminal, operador, abierta_en, cerrada_en, fondo_inicial)
    OUTPUT 'A22', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A21' AND escenario = 2 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 2 AND registro = 'main'), N'2026-02-10T09:00:00+00:00', N'2026-02-10T18:00:00+00:00', 1500);

    -- A23 ventas
    INSERT INTO dbo.ventas (folio, cliente_pos, sesion_caja)
    OUTPUT 'A23', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-POS-2', (SELECT id FROM @carga WHERE tabla = 'A01' AND escenario = 2 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'A22' AND escenario = 2 AND registro = 'main'));
    INSERT INTO dbo.ventas (folio, pedido)
    OUTPUT 'A23', 2, 'web', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-WEB-2', (SELECT id FROM @carga WHERE tabla = 'A33' AND escenario = 2 AND registro = 'main'));

    -- A24 detalles_venta
    INSERT INTO dbo.detalles_venta (venta, numero_linea, variante_pos, cantidad, precio_pos, descuento_pos, impuesto_pos)
    OUTPUT 'A24', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A23' AND escenario = 2 AND registro = 'main'), 1, (SELECT id FROM @carga WHERE tabla = 'A12' AND escenario = 2 AND registro = 'main'), 2, 22999, 100, 0);

    -- A25 pagos_venta
    INSERT INTO dbo.pagos_venta (venta_pos, metodo_pos, referencia_acto, importe_pos, aplicado_en)
    OUTPUT 'A25', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A23' AND escenario = 2 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'A26' AND escenario = 1 AND registro = 'main'), N'CARGA-POS-PAGO-2', 45898, N'2026-02-10T11:00:00+00:00');
    INSERT INTO dbo.pagos_venta (referencia_acto, captura, aplicado_en)
    OUTPUT 'A25', 2, 'web', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-WEB-PAGO-2', (SELECT id FROM @carga WHERE tabla = 'A38' AND escenario = 2 AND registro = 'main'), N'2026-02-11T11:00:00+00:00');

    -- A27 movimientos_caja
    INSERT INTO dbo.movimientos_caja (sesion, referencia, tipo, importe, ocurrido_en, motivo)
    OUTPUT 'A27', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A22' AND escenario = 2 AND registro = 'main'), N'CARGA-RETIRO-2', N'RETIRO', 1000, N'2026-02-10T17:00:00+00:00', N'Retiro de efectivo a caja fuerte');

    -- A28 cortes_caja
    INSERT INTO dbo.cortes_caja (sesion, numero_corte, contado_en, efectivo_contado)
    OUTPUT 'A28', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A22' AND escenario = 2 AND registro = 'main'), 1, N'2026-02-10T18:00:00+00:00', 46398);

    -- A29 comprobantes_venta
    INSERT INTO dbo.comprobantes_venta (venta, folio, emitido_en, tipo)
    OUTPUT 'A29', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A23' AND escenario = 2 AND registro = 'main'), N'CARGA-TICKET-2', N'2026-02-10T11:00:00+00:00', N'TICKET_SIMULADO');

    -- A30 historial_estado_venta
    INSERT INTO dbo.historial_estado_venta (venta, numero_evento, estado_destino, ocurrido_en, referencia_acto, actor)
    OUTPUT 'A30', 2, 'main-inicio', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A23' AND escenario = 2 AND registro = 'main'), 1, N'PREPARACION', N'2026-02-10T10:00:00+00:00', N'CARGA-VTA-POS-INI-2', (SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 2 AND registro = 'main'));
    INSERT INTO dbo.historial_estado_venta (venta, numero_evento, estado_destino, ocurrido_en, referencia_acto, actor)
    OUTPUT 'A30', 2, 'main-fin', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A23' AND escenario = 2 AND registro = 'main'), 2, N'CONFIRMADA', N'2026-02-10T11:00:00+00:00', N'CARGA-VTA-POS-FIN-2', (SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 2 AND registro = 'main'));
    INSERT INTO dbo.historial_estado_venta (venta, numero_evento, estado_destino, ocurrido_en, referencia_acto, actor)
    OUTPUT 'A30', 2, 'web-inicio', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A23' AND escenario = 2 AND registro = 'web'), 1, N'PREPARACION', N'2026-02-11T10:00:00+00:00', N'CARGA-VTA-WEB-INI-2', (SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 2 AND registro = 'main'));
    INSERT INTO dbo.historial_estado_venta (venta, numero_evento, estado_destino, ocurrido_en, referencia_acto, actor, captura)
    OUTPUT 'A30', 2, 'web-fin', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A23' AND escenario = 2 AND registro = 'web'), 2, N'CONFIRMADA', N'2026-02-11T11:00:00+00:00', N'CARGA-VTA-WEB-FIN-2', (SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 2 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'A38' AND escenario = 2 AND registro = 'main'));

    -- A31 carritos_compra
    INSERT INTO dbo.carritos_compra (cuenta, creado_en, cerrado_en)
    OUTPUT 'A31', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A06' AND escenario = 2 AND registro = 'main'), N'2026-02-11T09:00:00+00:00', N'2026-02-11T10:00:00+00:00');

    -- A32 articulos_carrito
    INSERT INTO dbo.articulos_carrito (carrito, variante, cantidad)
    OUTPUT 'A32', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A31' AND escenario = 2 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'A12' AND escenario = 2 AND registro = 'main'), 2);

    -- A34 detalles_pedido
    INSERT INTO dbo.detalles_pedido (pedido, numero_linea, variante, cantidad_pedida, precio_unitario, descuento_linea, impuesto_linea)
    OUTPUT 'A34', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A33' AND escenario = 2 AND registro = 'main'), 1, (SELECT id FROM @carga WHERE tabla = 'A12' AND escenario = 2 AND registro = 'main'), 2, 22999, 0, 0);

    -- A35 historial_estado_pedido
    INSERT INTO dbo.historial_estado_pedido (pedido, numero_evento, estado_destino, ocurrido_en, referencia_acto, actor)
    OUTPUT 'A35', 2, 'evt1', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A33' AND escenario = 2 AND registro = 'main'), 1, N'PENDIENTE', N'2026-02-11T10:00:00+00:00', N'CARGA-ESTPED-1-2', (SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 2 AND registro = 'main'));
    INSERT INTO dbo.historial_estado_pedido (pedido, numero_evento, estado_destino, ocurrido_en, referencia_acto, actor, captura)
    OUTPUT 'A35', 2, 'evt2', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A33' AND escenario = 2 AND registro = 'main'), 2, N'CONFIRMADO', N'2026-02-11T11:00:00+00:00', N'CARGA-ESTPED-2-2', (SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 2 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'A38' AND escenario = 2 AND registro = 'main'));
    INSERT INTO dbo.historial_estado_pedido (pedido, numero_evento, estado_destino, ocurrido_en, referencia_acto, actor)
    OUTPUT 'A35', 2, 'evt3', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A33' AND escenario = 2 AND registro = 'main'), 3, N'EN_PREPARACION', N'2026-02-11T12:00:00+00:00', N'CARGA-ESTPED-3-2', (SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 2 AND registro = 'main'));

    -- A39 resenas_producto
    INSERT INTO dbo.resenas_producto (cliente, producto, calificacion, comentario, publicada_en)
    OUTPUT 'A39', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A01' AND escenario = 2 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'A11' AND escenario = 2 AND registro = 'main'), 4, N'Reseña ficticia para probar el catálogo', N'2026-02-13T12:00:00+00:00');

    -- A40 listas_deseos
    INSERT INTO dbo.listas_deseos (cliente, producto, guardado_en)
    OUTPUT 'A40', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A01' AND escenario = 2 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'A11' AND escenario = 2 AND registro = 'main'), N'2026-02-09T12:00:00+00:00');

    -- A43 productos_promocion
    INSERT INTO dbo.productos_promocion (promocion, variante)
    OUTPUT 'A43', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A41' AND escenario = 2 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'A12' AND escenario = 2 AND registro = 'main'));

    -- A45 redenciones_cupon
    INSERT INTO dbo.redenciones_cupon (cupon, venta, registrado_en)
    OUTPUT 'A45', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A44' AND escenario = 2 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'A23' AND escenario = 2 AND registro = 'main'), N'2026-02-10T11:00:00+00:00');

    -- A46 devoluciones_venta
    INSERT INTO dbo.devoluciones_venta (venta, folio, solicitada_en, estado)
    OUTPUT 'A46', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A23' AND escenario = 2 AND registro = 'main'), N'CARGA-DEVCLI-2', N'2026-02-14T09:00:00+00:00', N'ACEPTADA');

    -- A47 detalles_devolucion
    INSERT INTO dbo.detalles_devolucion (devolucion, partida_venta, cantidad_solicitada, cantidad_aceptada, inicio_asignacion)
    OUTPUT 'A47', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A46' AND escenario = 2 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'A24' AND escenario = 2 AND registro = 'main'), 1, 1, 1);

    -- A48 reembolsos
    INSERT INTO dbo.reembolsos (pago, devolucion, referencia, importe, registrada_en, estado)
    OUTPUT 'A48', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A25' AND escenario = 2 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'A46' AND escenario = 2 AND registro = 'main'), N'CARGA-REEMB-2', 22949, N'2026-02-14T12:00:00+00:00', N'CONFIRMADO');

    -- A50 movimientos_puntos
    INSERT INTO dbo.movimientos_puntos (cuenta, tipo, variacion, referencia, confirmado_en)
    OUTPUT 'A50', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A06' AND escenario = 2 AND registro = 'main'), N'ACUMULACION', 459, N'CARGA-PUNTOS-MOV-2', N'2026-02-12T13:00:00+00:00');

    -- A06 cuentas_cliente
    INSERT INTO dbo.cuentas_cliente (cliente, programa, afiliada_en)
    OUTPUT 'A06', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A01' AND escenario = 3 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'A49' AND escenario = 3 AND registro = 'main'), N'2026-03-01T11:00:00+00:00');

    -- A11 productos
    INSERT INTO dbo.productos (marca, categoria, nombre, descripcion, activo)
    OUTPUT 'A11', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A13' AND escenario = 3 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'A14' AND escenario = 3 AND registro = 'main'), N'WH-1000XM5', N'Audífonos inalámbricos con cancelación de ruido', 1);

    -- A12 variantes_producto
    INSERT INTO dbo.variantes_producto (producto, sku, control_por_lote, activo)
    OUTPUT 'A12', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A11' AND escenario = 3 AND registro = 'main'), N'CAT-WH-1000XM5-NEGRO', 1, 1);

    -- A17 variantes_atributos
    INSERT INTO dbo.variantes_atributos (variante, valor)
    OUTPUT 'A17', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A12' AND escenario = 3 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'A16' AND escenario = 3 AND registro = 'main'));

    -- A18 imagenes_producto
    INSERT INTO dbo.imagenes_producto (producto, ordinal, referencia_recurso, texto_alternativo)
    OUTPUT 'A18', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A11' AND escenario = 3 AND registro = 'main'), 1, N'https://www.sony.com.mx/electronics/diadema-auriculares/wh-1000xm5/specifications', N'Ficha oficial de Sony WH-1000XM5');

    -- A20 precios_producto
    INSERT INTO dbo.precios_producto (lista, variante, vigente_desde, importe)
    OUTPUT 'A20', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A19' AND escenario = 3 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'A12' AND escenario = 3 AND registro = 'main'), N'2026-03-01T09:00:00+00:00', 5499);

    -- A21 terminales_venta
    INSERT INTO dbo.terminales_venta (establecimiento, codigo, activa)
    OUTPUT 'A21', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C01' AND escenario = 3 AND registro = 'main'), N'CARGA-CAJA-3', 1);

    -- A22 sesiones_caja
    INSERT INTO dbo.sesiones_caja (terminal, operador, abierta_en, cerrada_en, fondo_inicial)
    OUTPUT 'A22', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A21' AND escenario = 3 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 3 AND registro = 'main'), N'2026-03-10T09:00:00+00:00', N'2026-03-10T18:00:00+00:00', 1500);

    -- A23 ventas
    INSERT INTO dbo.ventas (folio, cliente_pos, sesion_caja)
    OUTPUT 'A23', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-POS-3', (SELECT id FROM @carga WHERE tabla = 'A01' AND escenario = 3 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'A22' AND escenario = 3 AND registro = 'main'));
    INSERT INTO dbo.ventas (folio, pedido)
    OUTPUT 'A23', 3, 'web', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-WEB-3', (SELECT id FROM @carga WHERE tabla = 'A33' AND escenario = 3 AND registro = 'main'));

    -- A24 detalles_venta
    INSERT INTO dbo.detalles_venta (venta, numero_linea, variante_pos, cantidad, precio_pos, descuento_pos, impuesto_pos)
    OUTPUT 'A24', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A23' AND escenario = 3 AND registro = 'main'), 1, (SELECT id FROM @carga WHERE tabla = 'A12' AND escenario = 3 AND registro = 'main'), 2, 5499, 100, 0);

    -- A25 pagos_venta
    INSERT INTO dbo.pagos_venta (venta_pos, metodo_pos, referencia_acto, importe_pos, aplicado_en)
    OUTPUT 'A25', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A23' AND escenario = 3 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'A26' AND escenario = 1 AND registro = 'main'), N'CARGA-POS-PAGO-3', 10898, N'2026-03-10T11:00:00+00:00');
    INSERT INTO dbo.pagos_venta (referencia_acto, captura, aplicado_en)
    OUTPUT 'A25', 3, 'web', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-WEB-PAGO-3', (SELECT id FROM @carga WHERE tabla = 'A38' AND escenario = 3 AND registro = 'main'), N'2026-03-11T11:00:00+00:00');

    -- A27 movimientos_caja
    INSERT INTO dbo.movimientos_caja (sesion, referencia, tipo, importe, ocurrido_en, motivo)
    OUTPUT 'A27', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A22' AND escenario = 3 AND registro = 'main'), N'CARGA-RETIRO-3', N'RETIRO', 1000, N'2026-03-10T17:00:00+00:00', N'Retiro de efectivo a caja fuerte');

    -- A28 cortes_caja
    INSERT INTO dbo.cortes_caja (sesion, numero_corte, contado_en, efectivo_contado)
    OUTPUT 'A28', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A22' AND escenario = 3 AND registro = 'main'), 1, N'2026-03-10T18:00:00+00:00', 11398);

    -- A29 comprobantes_venta
    INSERT INTO dbo.comprobantes_venta (venta, folio, emitido_en, tipo)
    OUTPUT 'A29', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A23' AND escenario = 3 AND registro = 'main'), N'CARGA-TICKET-3', N'2026-03-10T11:00:00+00:00', N'TICKET_SIMULADO');

    -- A30 historial_estado_venta
    INSERT INTO dbo.historial_estado_venta (venta, numero_evento, estado_destino, ocurrido_en, referencia_acto, actor)
    OUTPUT 'A30', 3, 'main-inicio', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A23' AND escenario = 3 AND registro = 'main'), 1, N'PREPARACION', N'2026-03-10T10:00:00+00:00', N'CARGA-VTA-POS-INI-3', (SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 3 AND registro = 'main'));
    INSERT INTO dbo.historial_estado_venta (venta, numero_evento, estado_destino, ocurrido_en, referencia_acto, actor)
    OUTPUT 'A30', 3, 'main-fin', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A23' AND escenario = 3 AND registro = 'main'), 2, N'CONFIRMADA', N'2026-03-10T11:00:00+00:00', N'CARGA-VTA-POS-FIN-3', (SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 3 AND registro = 'main'));
    INSERT INTO dbo.historial_estado_venta (venta, numero_evento, estado_destino, ocurrido_en, referencia_acto, actor)
    OUTPUT 'A30', 3, 'web-inicio', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A23' AND escenario = 3 AND registro = 'web'), 1, N'PREPARACION', N'2026-03-11T10:00:00+00:00', N'CARGA-VTA-WEB-INI-3', (SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 3 AND registro = 'main'));
    INSERT INTO dbo.historial_estado_venta (venta, numero_evento, estado_destino, ocurrido_en, referencia_acto, actor, captura)
    OUTPUT 'A30', 3, 'web-fin', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A23' AND escenario = 3 AND registro = 'web'), 2, N'CONFIRMADA', N'2026-03-11T11:00:00+00:00', N'CARGA-VTA-WEB-FIN-3', (SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 3 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'A38' AND escenario = 3 AND registro = 'main'));

    -- A31 carritos_compra
    INSERT INTO dbo.carritos_compra (cuenta, creado_en, cerrado_en)
    OUTPUT 'A31', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A06' AND escenario = 3 AND registro = 'main'), N'2026-03-11T09:00:00+00:00', N'2026-03-11T10:00:00+00:00');

    -- A32 articulos_carrito
    INSERT INTO dbo.articulos_carrito (carrito, variante, cantidad)
    OUTPUT 'A32', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A31' AND escenario = 3 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'A12' AND escenario = 3 AND registro = 'main'), 2);

    -- A34 detalles_pedido
    INSERT INTO dbo.detalles_pedido (pedido, numero_linea, variante, cantidad_pedida, precio_unitario, descuento_linea, impuesto_linea)
    OUTPUT 'A34', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A33' AND escenario = 3 AND registro = 'main'), 1, (SELECT id FROM @carga WHERE tabla = 'A12' AND escenario = 3 AND registro = 'main'), 2, 5499, 0, 0);

    -- A35 historial_estado_pedido
    INSERT INTO dbo.historial_estado_pedido (pedido, numero_evento, estado_destino, ocurrido_en, referencia_acto, actor)
    OUTPUT 'A35', 3, 'evt1', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A33' AND escenario = 3 AND registro = 'main'), 1, N'PENDIENTE', N'2026-03-11T10:00:00+00:00', N'CARGA-ESTPED-1-3', (SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 3 AND registro = 'main'));
    INSERT INTO dbo.historial_estado_pedido (pedido, numero_evento, estado_destino, ocurrido_en, referencia_acto, actor, captura)
    OUTPUT 'A35', 3, 'evt2', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A33' AND escenario = 3 AND registro = 'main'), 2, N'CONFIRMADO', N'2026-03-11T11:00:00+00:00', N'CARGA-ESTPED-2-3', (SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 3 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'A38' AND escenario = 3 AND registro = 'main'));
    INSERT INTO dbo.historial_estado_pedido (pedido, numero_evento, estado_destino, ocurrido_en, referencia_acto, actor)
    OUTPUT 'A35', 3, 'evt3', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A33' AND escenario = 3 AND registro = 'main'), 3, N'EN_PREPARACION', N'2026-03-11T12:00:00+00:00', N'CARGA-ESTPED-3-3', (SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 3 AND registro = 'main'));

    -- A39 resenas_producto
    INSERT INTO dbo.resenas_producto (cliente, producto, calificacion, comentario, publicada_en)
    OUTPUT 'A39', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A01' AND escenario = 3 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'A11' AND escenario = 3 AND registro = 'main'), 5, N'Reseña ficticia para probar el catálogo', N'2026-03-13T12:00:00+00:00');

    -- A40 listas_deseos
    INSERT INTO dbo.listas_deseos (cliente, producto, guardado_en)
    OUTPUT 'A40', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A01' AND escenario = 3 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'A11' AND escenario = 3 AND registro = 'main'), N'2026-03-09T12:00:00+00:00');

    -- A43 productos_promocion
    INSERT INTO dbo.productos_promocion (promocion, variante)
    OUTPUT 'A43', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A41' AND escenario = 3 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'A12' AND escenario = 3 AND registro = 'main'));

    -- A45 redenciones_cupon
    INSERT INTO dbo.redenciones_cupon (cupon, venta, registrado_en)
    OUTPUT 'A45', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A44' AND escenario = 3 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'A23' AND escenario = 3 AND registro = 'main'), N'2026-03-10T11:00:00+00:00');

    -- A46 devoluciones_venta
    INSERT INTO dbo.devoluciones_venta (venta, folio, solicitada_en, estado)
    OUTPUT 'A46', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A23' AND escenario = 3 AND registro = 'main'), N'CARGA-DEVCLI-3', N'2026-03-14T09:00:00+00:00', N'ACEPTADA');

    -- A47 detalles_devolucion
    INSERT INTO dbo.detalles_devolucion (devolucion, partida_venta, cantidad_solicitada, cantidad_aceptada, inicio_asignacion)
    OUTPUT 'A47', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A46' AND escenario = 3 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'A24' AND escenario = 3 AND registro = 'main'), 1, 1, 1);

    -- A48 reembolsos
    INSERT INTO dbo.reembolsos (pago, devolucion, referencia, importe, registrada_en, estado)
    OUTPUT 'A48', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A25' AND escenario = 3 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'A46' AND escenario = 3 AND registro = 'main'), N'CARGA-REEMB-3', 5449, N'2026-03-14T12:00:00+00:00', N'CONFIRMADO');

    -- A50 movimientos_puntos
    INSERT INTO dbo.movimientos_puntos (cuenta, tipo, variacion, referencia, confirmado_en)
    OUTPUT 'A50', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A06' AND escenario = 3 AND registro = 'main'), N'ACUMULACION', 109, N'CARGA-PUNTOS-MOV-3', N'2026-03-12T13:00:00+00:00');

    -- A06 cuentas_cliente
    INSERT INTO dbo.cuentas_cliente (cliente, programa, afiliada_en)
    OUTPUT 'A06', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A01' AND escenario = 4 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'A49' AND escenario = 4 AND registro = 'main'), N'2026-04-01T11:00:00+00:00');

    -- A11 productos
    INSERT INTO dbo.productos (marca, categoria, nombre, descripcion, activo)
    OUTPUT 'A11', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A13' AND escenario = 4 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'A14' AND escenario = 4 AND registro = 'main'), N'Nintendo Switch – Modelo OLED', N'Consola OLED de 7 pulgadas con 64 GB', 1);

    -- A12 variantes_producto
    INSERT INTO dbo.variantes_producto (producto, sku, control_por_lote, activo)
    OUTPUT 'A12', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A11' AND escenario = 4 AND registro = 'main'), N'CAT-SWITCH-OLED-BLANCO', 1, 1);

    -- A17 variantes_atributos
    INSERT INTO dbo.variantes_atributos (variante, valor)
    OUTPUT 'A17', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A12' AND escenario = 4 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'A16' AND escenario = 4 AND registro = 'main'));

    -- A18 imagenes_producto
    INSERT INTO dbo.imagenes_producto (producto, ordinal, referencia_recurso, texto_alternativo)
    OUTPUT 'A18', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A11' AND escenario = 4 AND registro = 'main'), 1, N'https://www.nintendo.com/es-mx/store/products/nintendo-switch-oled-model-white-set/', N'Ficha oficial de Nintendo Nintendo Switch – Modelo OLED');

    -- A20 precios_producto
    INSERT INTO dbo.precios_producto (lista, variante, vigente_desde, importe)
    OUTPUT 'A20', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A19' AND escenario = 4 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'A12' AND escenario = 4 AND registro = 'main'), N'2026-04-01T09:00:00+00:00', 6299);

    -- A21 terminales_venta
    INSERT INTO dbo.terminales_venta (establecimiento, codigo, activa)
    OUTPUT 'A21', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C01' AND escenario = 4 AND registro = 'main'), N'CARGA-CAJA-4', 1);

    -- A22 sesiones_caja
    INSERT INTO dbo.sesiones_caja (terminal, operador, abierta_en, cerrada_en, fondo_inicial)
    OUTPUT 'A22', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A21' AND escenario = 4 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 4 AND registro = 'main'), N'2026-04-10T09:00:00+00:00', N'2026-04-10T18:00:00+00:00', 1500);

    -- A23 ventas
    INSERT INTO dbo.ventas (folio, cliente_pos, sesion_caja)
    OUTPUT 'A23', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-POS-4', (SELECT id FROM @carga WHERE tabla = 'A01' AND escenario = 4 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'A22' AND escenario = 4 AND registro = 'main'));
    INSERT INTO dbo.ventas (folio, pedido)
    OUTPUT 'A23', 4, 'web', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-WEB-4', (SELECT id FROM @carga WHERE tabla = 'A33' AND escenario = 4 AND registro = 'main'));

    -- A24 detalles_venta
    INSERT INTO dbo.detalles_venta (venta, numero_linea, variante_pos, cantidad, precio_pos, descuento_pos, impuesto_pos)
    OUTPUT 'A24', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A23' AND escenario = 4 AND registro = 'main'), 1, (SELECT id FROM @carga WHERE tabla = 'A12' AND escenario = 4 AND registro = 'main'), 2, 6299, 100, 0);

    -- A25 pagos_venta
    INSERT INTO dbo.pagos_venta (venta_pos, metodo_pos, referencia_acto, importe_pos, aplicado_en)
    OUTPUT 'A25', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A23' AND escenario = 4 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'A26' AND escenario = 1 AND registro = 'main'), N'CARGA-POS-PAGO-4', 12498, N'2026-04-10T11:00:00+00:00');
    INSERT INTO dbo.pagos_venta (referencia_acto, captura, aplicado_en)
    OUTPUT 'A25', 4, 'web', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-WEB-PAGO-4', (SELECT id FROM @carga WHERE tabla = 'A38' AND escenario = 4 AND registro = 'main'), N'2026-04-11T11:00:00+00:00');

    -- A27 movimientos_caja
    INSERT INTO dbo.movimientos_caja (sesion, referencia, tipo, importe, ocurrido_en, motivo)
    OUTPUT 'A27', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A22' AND escenario = 4 AND registro = 'main'), N'CARGA-RETIRO-4', N'RETIRO', 1000, N'2026-04-10T17:00:00+00:00', N'Retiro de efectivo a caja fuerte');

    -- A28 cortes_caja
    INSERT INTO dbo.cortes_caja (sesion, numero_corte, contado_en, efectivo_contado)
    OUTPUT 'A28', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A22' AND escenario = 4 AND registro = 'main'), 1, N'2026-04-10T18:00:00+00:00', 12998);

    -- A29 comprobantes_venta
    INSERT INTO dbo.comprobantes_venta (venta, folio, emitido_en, tipo)
    OUTPUT 'A29', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A23' AND escenario = 4 AND registro = 'main'), N'CARGA-TICKET-4', N'2026-04-10T11:00:00+00:00', N'TICKET_SIMULADO');

    -- A30 historial_estado_venta
    INSERT INTO dbo.historial_estado_venta (venta, numero_evento, estado_destino, ocurrido_en, referencia_acto, actor)
    OUTPUT 'A30', 4, 'main-inicio', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A23' AND escenario = 4 AND registro = 'main'), 1, N'PREPARACION', N'2026-04-10T10:00:00+00:00', N'CARGA-VTA-POS-INI-4', (SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 4 AND registro = 'main'));
    INSERT INTO dbo.historial_estado_venta (venta, numero_evento, estado_destino, ocurrido_en, referencia_acto, actor)
    OUTPUT 'A30', 4, 'main-fin', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A23' AND escenario = 4 AND registro = 'main'), 2, N'CONFIRMADA', N'2026-04-10T11:00:00+00:00', N'CARGA-VTA-POS-FIN-4', (SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 4 AND registro = 'main'));
    INSERT INTO dbo.historial_estado_venta (venta, numero_evento, estado_destino, ocurrido_en, referencia_acto, actor)
    OUTPUT 'A30', 4, 'web-inicio', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A23' AND escenario = 4 AND registro = 'web'), 1, N'PREPARACION', N'2026-04-11T10:00:00+00:00', N'CARGA-VTA-WEB-INI-4', (SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 4 AND registro = 'main'));
    INSERT INTO dbo.historial_estado_venta (venta, numero_evento, estado_destino, ocurrido_en, referencia_acto, actor, captura)
    OUTPUT 'A30', 4, 'web-fin', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A23' AND escenario = 4 AND registro = 'web'), 2, N'CONFIRMADA', N'2026-04-11T11:00:00+00:00', N'CARGA-VTA-WEB-FIN-4', (SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 4 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'A38' AND escenario = 4 AND registro = 'main'));

    -- A31 carritos_compra
    INSERT INTO dbo.carritos_compra (cuenta, creado_en, cerrado_en)
    OUTPUT 'A31', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A06' AND escenario = 4 AND registro = 'main'), N'2026-04-11T09:00:00+00:00', N'2026-04-11T10:00:00+00:00');

    -- A32 articulos_carrito
    INSERT INTO dbo.articulos_carrito (carrito, variante, cantidad)
    OUTPUT 'A32', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A31' AND escenario = 4 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'A12' AND escenario = 4 AND registro = 'main'), 2);

    -- A34 detalles_pedido
    INSERT INTO dbo.detalles_pedido (pedido, numero_linea, variante, cantidad_pedida, precio_unitario, descuento_linea, impuesto_linea)
    OUTPUT 'A34', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A33' AND escenario = 4 AND registro = 'main'), 1, (SELECT id FROM @carga WHERE tabla = 'A12' AND escenario = 4 AND registro = 'main'), 2, 6299, 0, 0);

    -- A35 historial_estado_pedido
    INSERT INTO dbo.historial_estado_pedido (pedido, numero_evento, estado_destino, ocurrido_en, referencia_acto, actor)
    OUTPUT 'A35', 4, 'evt1', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A33' AND escenario = 4 AND registro = 'main'), 1, N'PENDIENTE', N'2026-04-11T10:00:00+00:00', N'CARGA-ESTPED-1-4', (SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 4 AND registro = 'main'));
    INSERT INTO dbo.historial_estado_pedido (pedido, numero_evento, estado_destino, ocurrido_en, referencia_acto, actor, captura)
    OUTPUT 'A35', 4, 'evt2', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A33' AND escenario = 4 AND registro = 'main'), 2, N'CONFIRMADO', N'2026-04-11T11:00:00+00:00', N'CARGA-ESTPED-2-4', (SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 4 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'A38' AND escenario = 4 AND registro = 'main'));
    INSERT INTO dbo.historial_estado_pedido (pedido, numero_evento, estado_destino, ocurrido_en, referencia_acto, actor)
    OUTPUT 'A35', 4, 'evt3', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A33' AND escenario = 4 AND registro = 'main'), 3, N'EN_PREPARACION', N'2026-04-11T12:00:00+00:00', N'CARGA-ESTPED-3-4', (SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 4 AND registro = 'main'));

    -- A39 resenas_producto
    INSERT INTO dbo.resenas_producto (cliente, producto, calificacion, comentario, publicada_en)
    OUTPUT 'A39', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A01' AND escenario = 4 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'A11' AND escenario = 4 AND registro = 'main'), 4, N'Reseña ficticia para probar el catálogo', N'2026-04-13T12:00:00+00:00');

    -- A40 listas_deseos
    INSERT INTO dbo.listas_deseos (cliente, producto, guardado_en)
    OUTPUT 'A40', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A01' AND escenario = 4 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'A11' AND escenario = 4 AND registro = 'main'), N'2026-04-09T12:00:00+00:00');

    -- A43 productos_promocion
    INSERT INTO dbo.productos_promocion (promocion, variante)
    OUTPUT 'A43', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A41' AND escenario = 4 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'A12' AND escenario = 4 AND registro = 'main'));

    -- A45 redenciones_cupon
    INSERT INTO dbo.redenciones_cupon (cupon, venta, registrado_en)
    OUTPUT 'A45', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A44' AND escenario = 4 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'A23' AND escenario = 4 AND registro = 'main'), N'2026-04-10T11:00:00+00:00');

    -- A46 devoluciones_venta
    INSERT INTO dbo.devoluciones_venta (venta, folio, solicitada_en, estado)
    OUTPUT 'A46', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A23' AND escenario = 4 AND registro = 'main'), N'CARGA-DEVCLI-4', N'2026-04-14T09:00:00+00:00', N'ACEPTADA');

    -- A47 detalles_devolucion
    INSERT INTO dbo.detalles_devolucion (devolucion, partida_venta, cantidad_solicitada, cantidad_aceptada, inicio_asignacion)
    OUTPUT 'A47', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A46' AND escenario = 4 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'A24' AND escenario = 4 AND registro = 'main'), 1, 1, 1);

    -- A48 reembolsos
    INSERT INTO dbo.reembolsos (pago, devolucion, referencia, importe, registrada_en, estado)
    OUTPUT 'A48', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A25' AND escenario = 4 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'A46' AND escenario = 4 AND registro = 'main'), N'CARGA-REEMB-4', 6249, N'2026-04-14T12:00:00+00:00', N'CONFIRMADO');

    -- A50 movimientos_puntos
    INSERT INTO dbo.movimientos_puntos (cuenta, tipo, variacion, referencia, confirmado_en)
    OUTPUT 'A50', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A06' AND escenario = 4 AND registro = 'main'), N'ACUMULACION', 125, N'CARGA-PUNTOS-MOV-4', N'2026-04-12T13:00:00+00:00');

    -- A06 cuentas_cliente
    INSERT INTO dbo.cuentas_cliente (cliente, programa, afiliada_en)
    OUTPUT 'A06', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A01' AND escenario = 5 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'A49' AND escenario = 5 AND registro = 'main'), N'2026-05-01T11:00:00+00:00');

    -- A11 productos
    INSERT INTO dbo.productos (marca, categoria, nombre, descripcion, activo)
    OUTPUT 'A11', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A13' AND escenario = 5 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'A14' AND escenario = 5 AND registro = 'main'), N'MX Master 3S', N'Mouse inalámbrico para productividad', 1);

    -- A12 variantes_producto
    INSERT INTO dbo.variantes_producto (producto, sku, control_por_lote, activo)
    OUTPUT 'A12', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A11' AND escenario = 5 AND registro = 'main'), N'CAT-MX-MASTER-3S-GRAFITO', 1, 1);

    -- A17 variantes_atributos
    INSERT INTO dbo.variantes_atributos (variante, valor)
    OUTPUT 'A17', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A12' AND escenario = 5 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'A16' AND escenario = 5 AND registro = 'main'));

    -- A18 imagenes_producto
    INSERT INTO dbo.imagenes_producto (producto, ordinal, referencia_recurso, texto_alternativo)
    OUTPUT 'A18', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A11' AND escenario = 5 AND registro = 'main'), 1, N'https://www.logitech.com/es-mx/shop/p/mx-master-3s.910-006561', N'Ficha oficial de Logitech MX Master 3S');

    -- A20 precios_producto
    INSERT INTO dbo.precios_producto (lista, variante, vigente_desde, importe)
    OUTPUT 'A20', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A19' AND escenario = 5 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'A12' AND escenario = 5 AND registro = 'main'), N'2026-05-01T09:00:00+00:00', 1999);

    -- A21 terminales_venta
    INSERT INTO dbo.terminales_venta (establecimiento, codigo, activa)
    OUTPUT 'A21', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C01' AND escenario = 5 AND registro = 'main'), N'CARGA-CAJA-5', 1);

    -- A22 sesiones_caja
    INSERT INTO dbo.sesiones_caja (terminal, operador, abierta_en, cerrada_en, fondo_inicial)
    OUTPUT 'A22', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A21' AND escenario = 5 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 5 AND registro = 'main'), N'2026-05-10T09:00:00+00:00', N'2026-05-10T18:00:00+00:00', 1500);

    -- A23 ventas
    INSERT INTO dbo.ventas (folio, cliente_pos, sesion_caja)
    OUTPUT 'A23', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-POS-5', (SELECT id FROM @carga WHERE tabla = 'A01' AND escenario = 5 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'A22' AND escenario = 5 AND registro = 'main'));
    INSERT INTO dbo.ventas (folio, pedido)
    OUTPUT 'A23', 5, 'web', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-WEB-5', (SELECT id FROM @carga WHERE tabla = 'A33' AND escenario = 5 AND registro = 'main'));

    -- A24 detalles_venta
    INSERT INTO dbo.detalles_venta (venta, numero_linea, variante_pos, cantidad, precio_pos, descuento_pos, impuesto_pos)
    OUTPUT 'A24', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A23' AND escenario = 5 AND registro = 'main'), 1, (SELECT id FROM @carga WHERE tabla = 'A12' AND escenario = 5 AND registro = 'main'), 2, 1999, 100, 0);

    -- A25 pagos_venta
    INSERT INTO dbo.pagos_venta (venta_pos, metodo_pos, referencia_acto, importe_pos, aplicado_en)
    OUTPUT 'A25', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A23' AND escenario = 5 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'A26' AND escenario = 1 AND registro = 'main'), N'CARGA-POS-PAGO-5', 3898, N'2026-05-10T11:00:00+00:00');
    INSERT INTO dbo.pagos_venta (referencia_acto, captura, aplicado_en)
    OUTPUT 'A25', 5, 'web', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-WEB-PAGO-5', (SELECT id FROM @carga WHERE tabla = 'A38' AND escenario = 5 AND registro = 'main'), N'2026-05-11T11:00:00+00:00');

    -- A27 movimientos_caja
    INSERT INTO dbo.movimientos_caja (sesion, referencia, tipo, importe, ocurrido_en, motivo)
    OUTPUT 'A27', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A22' AND escenario = 5 AND registro = 'main'), N'CARGA-RETIRO-5', N'RETIRO', 1000, N'2026-05-10T17:00:00+00:00', N'Retiro de efectivo a caja fuerte');

    -- A28 cortes_caja
    INSERT INTO dbo.cortes_caja (sesion, numero_corte, contado_en, efectivo_contado)
    OUTPUT 'A28', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A22' AND escenario = 5 AND registro = 'main'), 1, N'2026-05-10T18:00:00+00:00', 4398);

    -- A29 comprobantes_venta
    INSERT INTO dbo.comprobantes_venta (venta, folio, emitido_en, tipo)
    OUTPUT 'A29', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A23' AND escenario = 5 AND registro = 'main'), N'CARGA-TICKET-5', N'2026-05-10T11:00:00+00:00', N'TICKET_SIMULADO');

    -- A30 historial_estado_venta
    INSERT INTO dbo.historial_estado_venta (venta, numero_evento, estado_destino, ocurrido_en, referencia_acto, actor)
    OUTPUT 'A30', 5, 'main-inicio', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A23' AND escenario = 5 AND registro = 'main'), 1, N'PREPARACION', N'2026-05-10T10:00:00+00:00', N'CARGA-VTA-POS-INI-5', (SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 5 AND registro = 'main'));
    INSERT INTO dbo.historial_estado_venta (venta, numero_evento, estado_destino, ocurrido_en, referencia_acto, actor)
    OUTPUT 'A30', 5, 'main-fin', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A23' AND escenario = 5 AND registro = 'main'), 2, N'CONFIRMADA', N'2026-05-10T11:00:00+00:00', N'CARGA-VTA-POS-FIN-5', (SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 5 AND registro = 'main'));
    INSERT INTO dbo.historial_estado_venta (venta, numero_evento, estado_destino, ocurrido_en, referencia_acto, actor)
    OUTPUT 'A30', 5, 'web-inicio', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A23' AND escenario = 5 AND registro = 'web'), 1, N'PREPARACION', N'2026-05-11T10:00:00+00:00', N'CARGA-VTA-WEB-INI-5', (SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 5 AND registro = 'main'));
    INSERT INTO dbo.historial_estado_venta (venta, numero_evento, estado_destino, ocurrido_en, referencia_acto, actor, captura)
    OUTPUT 'A30', 5, 'web-fin', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A23' AND escenario = 5 AND registro = 'web'), 2, N'CONFIRMADA', N'2026-05-11T11:00:00+00:00', N'CARGA-VTA-WEB-FIN-5', (SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 5 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'A38' AND escenario = 5 AND registro = 'main'));

    -- A31 carritos_compra
    INSERT INTO dbo.carritos_compra (cuenta, creado_en, cerrado_en)
    OUTPUT 'A31', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A06' AND escenario = 5 AND registro = 'main'), N'2026-05-11T09:00:00+00:00', N'2026-05-11T10:00:00+00:00');

    -- A32 articulos_carrito
    INSERT INTO dbo.articulos_carrito (carrito, variante, cantidad)
    OUTPUT 'A32', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A31' AND escenario = 5 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'A12' AND escenario = 5 AND registro = 'main'), 2);

    -- A34 detalles_pedido
    INSERT INTO dbo.detalles_pedido (pedido, numero_linea, variante, cantidad_pedida, precio_unitario, descuento_linea, impuesto_linea)
    OUTPUT 'A34', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A33' AND escenario = 5 AND registro = 'main'), 1, (SELECT id FROM @carga WHERE tabla = 'A12' AND escenario = 5 AND registro = 'main'), 2, 1999, 0, 0);

    -- A35 historial_estado_pedido
    INSERT INTO dbo.historial_estado_pedido (pedido, numero_evento, estado_destino, ocurrido_en, referencia_acto, actor)
    OUTPUT 'A35', 5, 'evt1', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A33' AND escenario = 5 AND registro = 'main'), 1, N'PENDIENTE', N'2026-05-11T10:00:00+00:00', N'CARGA-ESTPED-1-5', (SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 5 AND registro = 'main'));
    INSERT INTO dbo.historial_estado_pedido (pedido, numero_evento, estado_destino, ocurrido_en, referencia_acto, actor, captura)
    OUTPUT 'A35', 5, 'evt2', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A33' AND escenario = 5 AND registro = 'main'), 2, N'CONFIRMADO', N'2026-05-11T11:00:00+00:00', N'CARGA-ESTPED-2-5', (SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 5 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'A38' AND escenario = 5 AND registro = 'main'));
    INSERT INTO dbo.historial_estado_pedido (pedido, numero_evento, estado_destino, ocurrido_en, referencia_acto, actor)
    OUTPUT 'A35', 5, 'evt3', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A33' AND escenario = 5 AND registro = 'main'), 3, N'EN_PREPARACION', N'2026-05-11T12:00:00+00:00', N'CARGA-ESTPED-3-5', (SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 5 AND registro = 'main'));

    -- A39 resenas_producto
    INSERT INTO dbo.resenas_producto (cliente, producto, calificacion, comentario, publicada_en)
    OUTPUT 'A39', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A01' AND escenario = 5 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'A11' AND escenario = 5 AND registro = 'main'), 5, N'Reseña ficticia para probar el catálogo', N'2026-05-13T12:00:00+00:00');

    -- A40 listas_deseos
    INSERT INTO dbo.listas_deseos (cliente, producto, guardado_en)
    OUTPUT 'A40', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A01' AND escenario = 5 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'A11' AND escenario = 5 AND registro = 'main'), N'2026-05-09T12:00:00+00:00');

    -- A43 productos_promocion
    INSERT INTO dbo.productos_promocion (promocion, variante)
    OUTPUT 'A43', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A41' AND escenario = 5 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'A12' AND escenario = 5 AND registro = 'main'));

    -- A45 redenciones_cupon
    INSERT INTO dbo.redenciones_cupon (cupon, venta, registrado_en)
    OUTPUT 'A45', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A44' AND escenario = 5 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'A23' AND escenario = 5 AND registro = 'main'), N'2026-05-10T11:00:00+00:00');

    -- A46 devoluciones_venta
    INSERT INTO dbo.devoluciones_venta (venta, folio, solicitada_en, estado)
    OUTPUT 'A46', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A23' AND escenario = 5 AND registro = 'main'), N'CARGA-DEVCLI-5', N'2026-05-14T09:00:00+00:00', N'ACEPTADA');

    -- A47 detalles_devolucion
    INSERT INTO dbo.detalles_devolucion (devolucion, partida_venta, cantidad_solicitada, cantidad_aceptada, inicio_asignacion)
    OUTPUT 'A47', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A46' AND escenario = 5 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'A24' AND escenario = 5 AND registro = 'main'), 1, 1, 1);

    -- A48 reembolsos
    INSERT INTO dbo.reembolsos (pago, devolucion, referencia, importe, registrada_en, estado)
    OUTPUT 'A48', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A25' AND escenario = 5 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'A46' AND escenario = 5 AND registro = 'main'), N'CARGA-REEMB-5', 1949, N'2026-05-14T12:00:00+00:00', N'CONFIRMADO');

    -- A50 movimientos_puntos
    INSERT INTO dbo.movimientos_puntos (cuenta, tipo, variacion, referencia, confirmado_en)
    OUTPUT 'A50', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A06' AND escenario = 5 AND registro = 'main'), N'ACUMULACION', 39, N'CARGA-PUNTOS-MOV-5', N'2026-05-12T13:00:00+00:00');

    -- B05 productos_proveedor
    INSERT INTO dbo.productos_proveedor (proveedor, variante, sku_proveedor)
    OUTPUT 'B05', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B01' AND escenario = 1 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'A12' AND escenario = 1 AND registro = 'main'), N'SIM-IPHONE16-128-NEGRO');

    -- B07 detalles_cotizacion_proveedor
    INSERT INTO dbo.detalles_cotizacion_proveedor (cotizacion, numero_linea, variante, cantidad, costo_unitario)
    OUTPUT 'B07', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B06' AND escenario = 1 AND registro = 'main'), 1, (SELECT id FROM @carga WHERE tabla = 'A12' AND escenario = 1 AND registro = 'main'), 22, 11879);

    -- B08 evaluaciones_proveedor
    INSERT INTO dbo.evaluaciones_proveedor (proveedor, evaluador, realizada_en, puntuacion, observacion)
    OUTPUT 'B08', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B01' AND escenario = 1 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 2 AND registro = 'main'), N'2026-01-22T12:00:00+00:00', 4, N'Recepción parcial con una unidad rechazada');

    -- B11 solicitudes_compra
    INSERT INTO dbo.solicitudes_compra (folio, solicitante, presentada_en, estado)
    OUTPUT 'B11', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-SOLCOMP-1', (SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 1 AND registro = 'main'), N'2026-01-02T09:00:00+00:00', N'AUTORIZADA');

    -- B12 detalles_solicitud_compra
    INSERT INTO dbo.detalles_solicitud_compra (solicitud, numero_linea, variante, cantidad_solicitada)
    OUTPUT 'B12', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B11' AND escenario = 1 AND registro = 'main'), 1, (SELECT id FROM @carga WHERE tabla = 'A12' AND escenario = 1 AND registro = 'main'), 22);

    -- B13 ordenes_compra
    INSERT INTO dbo.ordenes_compra (folio, numero_revision, proveedor, preparador, presentada_en, estado)
    OUTPUT 'B13', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-OC-1', 1, (SELECT id FROM @carga WHERE tabla = 'B01' AND escenario = 1 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 1 AND registro = 'main'), N'2026-01-04T09:00:00+00:00', N'EMITIDA');

    -- B14 detalles_orden_compra
    INSERT INTO dbo.detalles_orden_compra (revision, numero_linea, solicitud, cantidad_autorizada, costo_neto)
    OUTPUT 'B14', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B13' AND escenario = 1 AND registro = 'main'), 1, (SELECT id FROM @carga WHERE tabla = 'B12' AND escenario = 1 AND registro = 'main'), 22, 11879);

    -- B15 aprobaciones_compra
    INSERT INTO dbo.aprobaciones_compra (revision, nivel, aprobador, decision, decidida_en)
    OUTPUT 'B15', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B13' AND escenario = 1 AND registro = 'main'), 1, (SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 2 AND registro = 'main'), N'A', N'2026-01-04T10:00:00+00:00');
    INSERT INTO dbo.aprobaciones_compra (revision, nivel, aprobador, decision, decidida_en)
    OUTPUT 'B15', 1, 'segundo', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B13' AND escenario = 1 AND registro = 'main'), 2, (SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 3 AND registro = 'main'), N'A', N'2026-01-04T11:00:00+00:00');

    -- B16 recepciones_compra
    INSERT INTO dbo.recepciones_compra (revision, referencia, recibida_en, confirmada_en, estado)
    OUTPUT 'B16', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B13' AND escenario = 1 AND registro = 'main'), N'CARGA-REC-1', N'2026-01-06T09:00:00+00:00', N'2026-01-06T12:00:00+00:00', N'CONFIRMADA');

    -- B17 detalles_recepcion
    INSERT INTO dbo.detalles_recepcion (recepcion, partida_orden, aceptada, rechazada)
    OUTPUT 'B17', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B16' AND escenario = 1 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'B14' AND escenario = 1 AND registro = 'main'), 20, 1);

    -- B18 partidas_factura_proveedor
    INSERT INTO dbo.partidas_factura_proveedor (documento, numero_linea, cantidad, precio_unitario_neto, impuesto_informado)
    OUTPUT 'B18', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B19' AND escenario = 1 AND registro = 'main'), 1, 20, 11879, 0);

    -- B20 conciliaciones_factura_compra
    INSERT INTO dbo.conciliaciones_factura_compra (referencia, tipo, autor, confirmado_en, partida_factura, detalle_recepcion, cantidad)
    OUTPUT 'B20', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-CONC-1', N'APLICACION', (SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 1 AND registro = 'main'), N'2026-01-06T14:00:00+00:00', (SELECT id FROM @carga WHERE tabla = 'B18' AND escenario = 1 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'B17' AND escenario = 1 AND registro = 'main'), 20);

    -- B21 almacenes
    INSERT INTO dbo.almacenes (establecimiento, codigo, nombre)
    OUTPUT 'B21', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C01' AND escenario = 1 AND registro = 'main'), N'CARGA-ALM-1', N'Almacén de Monclova');

    -- B22 zonas_almacen
    INSERT INTO dbo.zonas_almacen (almacen, codigo, nombre)
    OUTPUT 'B22', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B21' AND escenario = 1 AND registro = 'main'), N'CARGA-ZONA-1', N'Resguardo de electrónicos');

    -- B23 ubicaciones_almacen
    INSERT INTO dbo.ubicaciones_almacen (zona, codigo, activa)
    OUTPUT 'B23', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B22' AND escenario = 1 AND registro = 'main'), N'CARGA-UBI-1', 1);

    -- B25 lotes_inventario
    INSERT INTO dbo.lotes_inventario (variante, codigo_lote)
    OUTPUT 'B25', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A12' AND escenario = 1 AND registro = 'main'), N'LOTE-FICTICIO-1');

    -- B26 movimientos_inventario
    INSERT INTO dbo.movimientos_inventario (contabilizado_en, recepcion)
    OUTPUT 'B26', 1, 'compra', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'2026-01-06T12:00:00+00:00', (SELECT id FROM @carga WHERE tabla = 'B16' AND escenario = 1 AND registro = 'main'));
    INSERT INTO dbo.movimientos_inventario (contabilizado_en, venta_pos)
    OUTPUT 'B26', 1, 'pos', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'2026-01-10T11:00:00+00:00', (SELECT id FROM @carga WHERE tabla = 'A23' AND escenario = 1 AND registro = 'main'));
    INSERT INTO dbo.movimientos_inventario (contabilizado_en, devolucion_cliente, referencia_confirmacion)
    OUTPUT 'B26', 1, 'devcli', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'2026-01-14T11:00:00+00:00', (SELECT id FROM @carga WHERE tabla = 'A46' AND escenario = 1 AND registro = 'main'), N'CARGA-IN-CLI-1');
    INSERT INTO dbo.movimientos_inventario (contabilizado_en, devolucion_proveedor, referencia_confirmacion)
    OUTPUT 'B26', 1, 'devprov', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'2026-01-18T10:00:00+00:00', (SELECT id FROM @carga WHERE tabla = 'B45' AND escenario = 1 AND registro = 'main'), N'CARGA-DEV-P-1');

    -- B28 conteos_fisicos
    INSERT INTO dbo.conteos_fisicos (almacen, referencia, iniciada_en, cerrada_en)
    OUTPUT 'B28', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B21' AND escenario = 1 AND registro = 'main'), N'CARGA-CONTEO-1', N'2026-01-22T09:00:00+00:00', N'2026-01-22T10:00:00+00:00');

    -- B36 paradas_ruta
    INSERT INTO dbo.paradas_ruta (ruta, ordinal, establecimiento)
    OUTPUT 'B36', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B35' AND escenario = 1 AND registro = 'main'), 1, (SELECT id FROM @carga WHERE tabla = 'C01' AND escenario = 1 AND registro = 'main'));

    -- B38 conductores
    INSERT INTO dbo.conductores (empleado, identificador_habilitacion, vence_el)
    OUTPUT 'B38', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C11' AND escenario = 1 AND registro = 'main'), N'LICENCIA-SIMULADA-1', N'2027-01-01');

    -- B39 asignaciones_transporte
    INSERT INTO dbo.asignaciones_transporte (ruta, vehiculo, conductor, desde, hasta)
    OUTPUT 'B39', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B35' AND escenario = 1 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'B37' AND escenario = 1 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'B38' AND escenario = 1 AND registro = 'main'), N'2026-01-11T12:00:00+00:00', N'2026-01-12T18:00:00+00:00');

    -- B41 inspecciones_calidad
    INSERT INTO dbo.inspecciones_calidad (inspector, iniciada_en, cerrada_en, referencia, recepcion)
    OUTPUT 'B41', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 2 AND registro = 'main'), N'2026-01-06T10:00:00+00:00', N'2026-01-06T11:00:00+00:00', N'CARGA-CAL-1', (SELECT id FROM @carga WHERE tabla = 'B16' AND escenario = 1 AND registro = 'main'));

    -- B42 detalles_inspeccion
    INSERT INTO dbo.detalles_inspeccion (inspeccion, numero_linea, detalle_recepcion, cantidad_revisada, resultado)
    OUTPUT 'B42', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B41' AND escenario = 1 AND registro = 'main'), 1, (SELECT id FROM @carga WHERE tabla = 'B17' AND escenario = 1 AND registro = 'main'), 21, N'ACEPTACION_PARCIAL');

    -- B43 incidencias_inventario
    INSERT INTO dbo.incidencias_inventario (autor, tipo, estado, reportada_en, descripcion, detalle_recepcion)
    OUTPUT 'B43', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 2 AND registro = 'main'), N'DANO_RECEPCION', N'CERRADA', N'2026-01-06T11:00:00+00:00', N'Una caja llegó dañada y su unidad se rechazó', (SELECT id FROM @carga WHERE tabla = 'B17' AND escenario = 1 AND registro = 'main'));

    -- B46 detalles_devolucion_proveedor
    INSERT INTO dbo.detalles_devolucion_proveedor (devolucion, numero_linea, recepcion, cantidad_devuelta)
    OUTPUT 'B46', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B45' AND escenario = 1 AND registro = 'main'), 1, (SELECT id FROM @carga WHERE tabla = 'B17' AND escenario = 1 AND registro = 'main'), 1);

    -- B47 ordenes_reposicion
    INSERT INTO dbo.ordenes_reposicion (almacen_destino, folio, solicitada_en, estado)
    OUTPUT 'B47', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B21' AND escenario = 1 AND registro = 'main'), N'CARGA-REP-1', N'2026-01-23T12:00:00+00:00', N'SOLICITADA');

    -- B48 detalles_reposicion
    INSERT INTO dbo.detalles_reposicion (reposicion, numero_linea, variante, cantidad)
    OUTPUT 'B48', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B47' AND escenario = 1 AND registro = 'main'), 1, (SELECT id FROM @carga WHERE tabla = 'A12' AND escenario = 1 AND registro = 'main'), 10);

    -- B49 mantenimientos_almacen
    INSERT INTO dbo.mantenimientos_almacen (almacen, referencia, programado_en, descripcion)
    OUTPUT 'B49', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B21' AND escenario = 1 AND registro = 'main'), N'CARGA-MANT-1', N'2026-01-25T12:00:00+00:00', N'Revisión preventiva de estantes y señalización');

    -- B05 productos_proveedor
    INSERT INTO dbo.productos_proveedor (proveedor, variante, sku_proveedor)
    OUTPUT 'B05', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B01' AND escenario = 2 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'A12' AND escenario = 2 AND registro = 'main'), N'SIM-TAB-S10-ULTRA-256-GRIS');

    -- B07 detalles_cotizacion_proveedor
    INSERT INTO dbo.detalles_cotizacion_proveedor (cotizacion, numero_linea, variante, cantidad, costo_unitario)
    OUTPUT 'B07', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B06' AND escenario = 2 AND registro = 'main'), 1, (SELECT id FROM @carga WHERE tabla = 'A12' AND escenario = 2 AND registro = 'main'), 22, 15179);

    -- B08 evaluaciones_proveedor
    INSERT INTO dbo.evaluaciones_proveedor (proveedor, evaluador, realizada_en, puntuacion, observacion)
    OUTPUT 'B08', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B01' AND escenario = 2 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 3 AND registro = 'main'), N'2026-02-22T12:00:00+00:00', 4, N'Recepción parcial con una unidad rechazada');

    -- B11 solicitudes_compra
    INSERT INTO dbo.solicitudes_compra (folio, solicitante, presentada_en, estado)
    OUTPUT 'B11', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-SOLCOMP-2', (SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 2 AND registro = 'main'), N'2026-02-02T09:00:00+00:00', N'AUTORIZADA');

    -- B12 detalles_solicitud_compra
    INSERT INTO dbo.detalles_solicitud_compra (solicitud, numero_linea, variante, cantidad_solicitada)
    OUTPUT 'B12', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B11' AND escenario = 2 AND registro = 'main'), 1, (SELECT id FROM @carga WHERE tabla = 'A12' AND escenario = 2 AND registro = 'main'), 22);

    -- B13 ordenes_compra
    INSERT INTO dbo.ordenes_compra (folio, numero_revision, proveedor, preparador, presentada_en, estado)
    OUTPUT 'B13', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-OC-2', 1, (SELECT id FROM @carga WHERE tabla = 'B01' AND escenario = 2 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 2 AND registro = 'main'), N'2026-02-04T09:00:00+00:00', N'EMITIDA');

    -- B14 detalles_orden_compra
    INSERT INTO dbo.detalles_orden_compra (revision, numero_linea, solicitud, cantidad_autorizada, costo_neto)
    OUTPUT 'B14', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B13' AND escenario = 2 AND registro = 'main'), 1, (SELECT id FROM @carga WHERE tabla = 'B12' AND escenario = 2 AND registro = 'main'), 22, 15179);

    -- B15 aprobaciones_compra
    INSERT INTO dbo.aprobaciones_compra (revision, nivel, aprobador, decision, decidida_en)
    OUTPUT 'B15', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B13' AND escenario = 2 AND registro = 'main'), 1, (SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 3 AND registro = 'main'), N'A', N'2026-02-04T10:00:00+00:00');
    INSERT INTO dbo.aprobaciones_compra (revision, nivel, aprobador, decision, decidida_en)
    OUTPUT 'B15', 2, 'segundo', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B13' AND escenario = 2 AND registro = 'main'), 2, (SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 4 AND registro = 'main'), N'A', N'2026-02-04T11:00:00+00:00');

    -- B16 recepciones_compra
    INSERT INTO dbo.recepciones_compra (revision, referencia, recibida_en, confirmada_en, estado)
    OUTPUT 'B16', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B13' AND escenario = 2 AND registro = 'main'), N'CARGA-REC-2', N'2026-02-06T09:00:00+00:00', N'2026-02-06T12:00:00+00:00', N'CONFIRMADA');

    -- B17 detalles_recepcion
    INSERT INTO dbo.detalles_recepcion (recepcion, partida_orden, aceptada, rechazada)
    OUTPUT 'B17', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B16' AND escenario = 2 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'B14' AND escenario = 2 AND registro = 'main'), 20, 1);

    -- B18 partidas_factura_proveedor
    INSERT INTO dbo.partidas_factura_proveedor (documento, numero_linea, cantidad, precio_unitario_neto, impuesto_informado)
    OUTPUT 'B18', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B19' AND escenario = 2 AND registro = 'main'), 1, 20, 15179, 0);

    -- B20 conciliaciones_factura_compra
    INSERT INTO dbo.conciliaciones_factura_compra (referencia, tipo, autor, confirmado_en, partida_factura, detalle_recepcion, cantidad)
    OUTPUT 'B20', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-CONC-2', N'APLICACION', (SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 2 AND registro = 'main'), N'2026-02-06T14:00:00+00:00', (SELECT id FROM @carga WHERE tabla = 'B18' AND escenario = 2 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'B17' AND escenario = 2 AND registro = 'main'), 20);

    -- B21 almacenes
    INSERT INTO dbo.almacenes (establecimiento, codigo, nombre)
    OUTPUT 'B21', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C01' AND escenario = 2 AND registro = 'main'), N'CARGA-ALM-2', N'Almacén de Saltillo');

    -- B22 zonas_almacen
    INSERT INTO dbo.zonas_almacen (almacen, codigo, nombre)
    OUTPUT 'B22', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B21' AND escenario = 2 AND registro = 'main'), N'CARGA-ZONA-2', N'Resguardo de electrónicos');

    -- B23 ubicaciones_almacen
    INSERT INTO dbo.ubicaciones_almacen (zona, codigo, activa)
    OUTPUT 'B23', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B22' AND escenario = 2 AND registro = 'main'), N'CARGA-UBI-2', 1);

    -- B25 lotes_inventario
    INSERT INTO dbo.lotes_inventario (variante, codigo_lote)
    OUTPUT 'B25', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A12' AND escenario = 2 AND registro = 'main'), N'LOTE-FICTICIO-2');

    -- B26 movimientos_inventario
    INSERT INTO dbo.movimientos_inventario (contabilizado_en, recepcion)
    OUTPUT 'B26', 2, 'compra', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'2026-02-06T12:00:00+00:00', (SELECT id FROM @carga WHERE tabla = 'B16' AND escenario = 2 AND registro = 'main'));
    INSERT INTO dbo.movimientos_inventario (contabilizado_en, venta_pos)
    OUTPUT 'B26', 2, 'pos', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'2026-02-10T11:00:00+00:00', (SELECT id FROM @carga WHERE tabla = 'A23' AND escenario = 2 AND registro = 'main'));
    INSERT INTO dbo.movimientos_inventario (contabilizado_en, devolucion_cliente, referencia_confirmacion)
    OUTPUT 'B26', 2, 'devcli', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'2026-02-14T11:00:00+00:00', (SELECT id FROM @carga WHERE tabla = 'A46' AND escenario = 2 AND registro = 'main'), N'CARGA-IN-CLI-2');
    INSERT INTO dbo.movimientos_inventario (contabilizado_en, devolucion_proveedor, referencia_confirmacion)
    OUTPUT 'B26', 2, 'devprov', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'2026-02-18T10:00:00+00:00', (SELECT id FROM @carga WHERE tabla = 'B45' AND escenario = 2 AND registro = 'main'), N'CARGA-DEV-P-2');

    -- B28 conteos_fisicos
    INSERT INTO dbo.conteos_fisicos (almacen, referencia, iniciada_en, cerrada_en)
    OUTPUT 'B28', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B21' AND escenario = 2 AND registro = 'main'), N'CARGA-CONTEO-2', N'2026-02-22T09:00:00+00:00', N'2026-02-22T10:00:00+00:00');

    -- B36 paradas_ruta
    INSERT INTO dbo.paradas_ruta (ruta, ordinal, establecimiento)
    OUTPUT 'B36', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B35' AND escenario = 2 AND registro = 'main'), 1, (SELECT id FROM @carga WHERE tabla = 'C01' AND escenario = 2 AND registro = 'main'));

    -- B38 conductores
    INSERT INTO dbo.conductores (empleado, identificador_habilitacion, vence_el)
    OUTPUT 'B38', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C11' AND escenario = 2 AND registro = 'main'), N'LICENCIA-SIMULADA-2', N'2027-01-01');

    -- B39 asignaciones_transporte
    INSERT INTO dbo.asignaciones_transporte (ruta, vehiculo, conductor, desde, hasta)
    OUTPUT 'B39', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B35' AND escenario = 2 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'B37' AND escenario = 2 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'B38' AND escenario = 2 AND registro = 'main'), N'2026-02-11T12:00:00+00:00', N'2026-02-12T18:00:00+00:00');

    -- B41 inspecciones_calidad
    INSERT INTO dbo.inspecciones_calidad (inspector, iniciada_en, cerrada_en, referencia, recepcion)
    OUTPUT 'B41', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 3 AND registro = 'main'), N'2026-02-06T10:00:00+00:00', N'2026-02-06T11:00:00+00:00', N'CARGA-CAL-2', (SELECT id FROM @carga WHERE tabla = 'B16' AND escenario = 2 AND registro = 'main'));

    -- B42 detalles_inspeccion
    INSERT INTO dbo.detalles_inspeccion (inspeccion, numero_linea, detalle_recepcion, cantidad_revisada, resultado)
    OUTPUT 'B42', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B41' AND escenario = 2 AND registro = 'main'), 1, (SELECT id FROM @carga WHERE tabla = 'B17' AND escenario = 2 AND registro = 'main'), 21, N'ACEPTACION_PARCIAL');

    -- B43 incidencias_inventario
    INSERT INTO dbo.incidencias_inventario (autor, tipo, estado, reportada_en, descripcion, detalle_recepcion)
    OUTPUT 'B43', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 3 AND registro = 'main'), N'DANO_RECEPCION', N'CERRADA', N'2026-02-06T11:00:00+00:00', N'Una caja llegó dañada y su unidad se rechazó', (SELECT id FROM @carga WHERE tabla = 'B17' AND escenario = 2 AND registro = 'main'));

    -- B46 detalles_devolucion_proveedor
    INSERT INTO dbo.detalles_devolucion_proveedor (devolucion, numero_linea, recepcion, cantidad_devuelta)
    OUTPUT 'B46', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B45' AND escenario = 2 AND registro = 'main'), 1, (SELECT id FROM @carga WHERE tabla = 'B17' AND escenario = 2 AND registro = 'main'), 1);

    -- B47 ordenes_reposicion
    INSERT INTO dbo.ordenes_reposicion (almacen_destino, folio, solicitada_en, estado)
    OUTPUT 'B47', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B21' AND escenario = 2 AND registro = 'main'), N'CARGA-REP-2', N'2026-02-23T12:00:00+00:00', N'SOLICITADA');

    -- B48 detalles_reposicion
    INSERT INTO dbo.detalles_reposicion (reposicion, numero_linea, variante, cantidad)
    OUTPUT 'B48', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B47' AND escenario = 2 AND registro = 'main'), 1, (SELECT id FROM @carga WHERE tabla = 'A12' AND escenario = 2 AND registro = 'main'), 10);

    -- B49 mantenimientos_almacen
    INSERT INTO dbo.mantenimientos_almacen (almacen, referencia, programado_en, descripcion)
    OUTPUT 'B49', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B21' AND escenario = 2 AND registro = 'main'), N'CARGA-MANT-2', N'2026-02-25T12:00:00+00:00', N'Revisión preventiva de estantes y señalización');

    -- B05 productos_proveedor
    INSERT INTO dbo.productos_proveedor (proveedor, variante, sku_proveedor)
    OUTPUT 'B05', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B01' AND escenario = 3 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'A12' AND escenario = 3 AND registro = 'main'), N'SIM-WH-1000XM5-NEGRO');

    -- B07 detalles_cotizacion_proveedor
    INSERT INTO dbo.detalles_cotizacion_proveedor (cotizacion, numero_linea, variante, cantidad, costo_unitario)
    OUTPUT 'B07', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B06' AND escenario = 3 AND registro = 'main'), 1, (SELECT id FROM @carga WHERE tabla = 'A12' AND escenario = 3 AND registro = 'main'), 22, 3629);

    -- B08 evaluaciones_proveedor
    INSERT INTO dbo.evaluaciones_proveedor (proveedor, evaluador, realizada_en, puntuacion, observacion)
    OUTPUT 'B08', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B01' AND escenario = 3 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 4 AND registro = 'main'), N'2026-03-22T12:00:00+00:00', 4, N'Recepción parcial con una unidad rechazada');

    -- B11 solicitudes_compra
    INSERT INTO dbo.solicitudes_compra (folio, solicitante, presentada_en, estado)
    OUTPUT 'B11', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-SOLCOMP-3', (SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 3 AND registro = 'main'), N'2026-03-02T09:00:00+00:00', N'AUTORIZADA');

    -- B12 detalles_solicitud_compra
    INSERT INTO dbo.detalles_solicitud_compra (solicitud, numero_linea, variante, cantidad_solicitada)
    OUTPUT 'B12', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B11' AND escenario = 3 AND registro = 'main'), 1, (SELECT id FROM @carga WHERE tabla = 'A12' AND escenario = 3 AND registro = 'main'), 22);

    -- B13 ordenes_compra
    INSERT INTO dbo.ordenes_compra (folio, numero_revision, proveedor, preparador, presentada_en, estado)
    OUTPUT 'B13', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-OC-3', 1, (SELECT id FROM @carga WHERE tabla = 'B01' AND escenario = 3 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 3 AND registro = 'main'), N'2026-03-04T09:00:00+00:00', N'EMITIDA');

    -- B14 detalles_orden_compra
    INSERT INTO dbo.detalles_orden_compra (revision, numero_linea, solicitud, cantidad_autorizada, costo_neto)
    OUTPUT 'B14', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B13' AND escenario = 3 AND registro = 'main'), 1, (SELECT id FROM @carga WHERE tabla = 'B12' AND escenario = 3 AND registro = 'main'), 22, 3629);

    -- B15 aprobaciones_compra
    INSERT INTO dbo.aprobaciones_compra (revision, nivel, aprobador, decision, decidida_en)
    OUTPUT 'B15', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B13' AND escenario = 3 AND registro = 'main'), 1, (SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 4 AND registro = 'main'), N'A', N'2026-03-04T10:00:00+00:00');

    -- B16 recepciones_compra
    INSERT INTO dbo.recepciones_compra (revision, referencia, recibida_en, confirmada_en, estado)
    OUTPUT 'B16', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B13' AND escenario = 3 AND registro = 'main'), N'CARGA-REC-3', N'2026-03-06T09:00:00+00:00', N'2026-03-06T12:00:00+00:00', N'CONFIRMADA');

    -- B17 detalles_recepcion
    INSERT INTO dbo.detalles_recepcion (recepcion, partida_orden, aceptada, rechazada)
    OUTPUT 'B17', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B16' AND escenario = 3 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'B14' AND escenario = 3 AND registro = 'main'), 20, 1);

    -- B18 partidas_factura_proveedor
    INSERT INTO dbo.partidas_factura_proveedor (documento, numero_linea, cantidad, precio_unitario_neto, impuesto_informado)
    OUTPUT 'B18', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B19' AND escenario = 3 AND registro = 'main'), 1, 20, 3629, 0);

    -- B20 conciliaciones_factura_compra
    INSERT INTO dbo.conciliaciones_factura_compra (referencia, tipo, autor, confirmado_en, partida_factura, detalle_recepcion, cantidad)
    OUTPUT 'B20', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-CONC-3', N'APLICACION', (SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 3 AND registro = 'main'), N'2026-03-06T14:00:00+00:00', (SELECT id FROM @carga WHERE tabla = 'B18' AND escenario = 3 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'B17' AND escenario = 3 AND registro = 'main'), 20);

    -- B21 almacenes
    INSERT INTO dbo.almacenes (establecimiento, codigo, nombre)
    OUTPUT 'B21', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C01' AND escenario = 3 AND registro = 'main'), N'CARGA-ALM-3', N'Almacén de Torreón');

    -- B22 zonas_almacen
    INSERT INTO dbo.zonas_almacen (almacen, codigo, nombre)
    OUTPUT 'B22', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B21' AND escenario = 3 AND registro = 'main'), N'CARGA-ZONA-3', N'Resguardo de electrónicos');

    -- B23 ubicaciones_almacen
    INSERT INTO dbo.ubicaciones_almacen (zona, codigo, activa)
    OUTPUT 'B23', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B22' AND escenario = 3 AND registro = 'main'), N'CARGA-UBI-3', 1);

    -- B25 lotes_inventario
    INSERT INTO dbo.lotes_inventario (variante, codigo_lote)
    OUTPUT 'B25', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A12' AND escenario = 3 AND registro = 'main'), N'LOTE-FICTICIO-3');

    -- B26 movimientos_inventario
    INSERT INTO dbo.movimientos_inventario (contabilizado_en, recepcion)
    OUTPUT 'B26', 3, 'compra', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'2026-03-06T12:00:00+00:00', (SELECT id FROM @carga WHERE tabla = 'B16' AND escenario = 3 AND registro = 'main'));
    INSERT INTO dbo.movimientos_inventario (contabilizado_en, venta_pos)
    OUTPUT 'B26', 3, 'pos', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'2026-03-10T11:00:00+00:00', (SELECT id FROM @carga WHERE tabla = 'A23' AND escenario = 3 AND registro = 'main'));
    INSERT INTO dbo.movimientos_inventario (contabilizado_en, devolucion_cliente, referencia_confirmacion)
    OUTPUT 'B26', 3, 'devcli', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'2026-03-14T11:00:00+00:00', (SELECT id FROM @carga WHERE tabla = 'A46' AND escenario = 3 AND registro = 'main'), N'CARGA-IN-CLI-3');
    INSERT INTO dbo.movimientos_inventario (contabilizado_en, devolucion_proveedor, referencia_confirmacion)
    OUTPUT 'B26', 3, 'devprov', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'2026-03-18T10:00:00+00:00', (SELECT id FROM @carga WHERE tabla = 'B45' AND escenario = 3 AND registro = 'main'), N'CARGA-DEV-P-3');

    -- B28 conteos_fisicos
    INSERT INTO dbo.conteos_fisicos (almacen, referencia, iniciada_en, cerrada_en)
    OUTPUT 'B28', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B21' AND escenario = 3 AND registro = 'main'), N'CARGA-CONTEO-3', N'2026-03-22T09:00:00+00:00', N'2026-03-22T10:00:00+00:00');

    -- B36 paradas_ruta
    INSERT INTO dbo.paradas_ruta (ruta, ordinal, establecimiento)
    OUTPUT 'B36', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B35' AND escenario = 3 AND registro = 'main'), 1, (SELECT id FROM @carga WHERE tabla = 'C01' AND escenario = 3 AND registro = 'main'));

    -- B38 conductores
    INSERT INTO dbo.conductores (empleado, identificador_habilitacion, vence_el)
    OUTPUT 'B38', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C11' AND escenario = 3 AND registro = 'main'), N'LICENCIA-SIMULADA-3', N'2027-01-01');

    -- B39 asignaciones_transporte
    INSERT INTO dbo.asignaciones_transporte (ruta, vehiculo, conductor, desde, hasta)
    OUTPUT 'B39', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B35' AND escenario = 3 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'B37' AND escenario = 3 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'B38' AND escenario = 3 AND registro = 'main'), N'2026-03-11T12:00:00+00:00', N'2026-03-12T18:00:00+00:00');

    -- B41 inspecciones_calidad
    INSERT INTO dbo.inspecciones_calidad (inspector, iniciada_en, cerrada_en, referencia, recepcion)
    OUTPUT 'B41', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 4 AND registro = 'main'), N'2026-03-06T10:00:00+00:00', N'2026-03-06T11:00:00+00:00', N'CARGA-CAL-3', (SELECT id FROM @carga WHERE tabla = 'B16' AND escenario = 3 AND registro = 'main'));

    -- B42 detalles_inspeccion
    INSERT INTO dbo.detalles_inspeccion (inspeccion, numero_linea, detalle_recepcion, cantidad_revisada, resultado)
    OUTPUT 'B42', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B41' AND escenario = 3 AND registro = 'main'), 1, (SELECT id FROM @carga WHERE tabla = 'B17' AND escenario = 3 AND registro = 'main'), 21, N'ACEPTACION_PARCIAL');

    -- B43 incidencias_inventario
    INSERT INTO dbo.incidencias_inventario (autor, tipo, estado, reportada_en, descripcion, detalle_recepcion)
    OUTPUT 'B43', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 4 AND registro = 'main'), N'DANO_RECEPCION', N'CERRADA', N'2026-03-06T11:00:00+00:00', N'Una caja llegó dañada y su unidad se rechazó', (SELECT id FROM @carga WHERE tabla = 'B17' AND escenario = 3 AND registro = 'main'));

    -- B46 detalles_devolucion_proveedor
    INSERT INTO dbo.detalles_devolucion_proveedor (devolucion, numero_linea, recepcion, cantidad_devuelta)
    OUTPUT 'B46', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B45' AND escenario = 3 AND registro = 'main'), 1, (SELECT id FROM @carga WHERE tabla = 'B17' AND escenario = 3 AND registro = 'main'), 1);

    -- B47 ordenes_reposicion
    INSERT INTO dbo.ordenes_reposicion (almacen_destino, folio, solicitada_en, estado)
    OUTPUT 'B47', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B21' AND escenario = 3 AND registro = 'main'), N'CARGA-REP-3', N'2026-03-23T12:00:00+00:00', N'SOLICITADA');

    -- B48 detalles_reposicion
    INSERT INTO dbo.detalles_reposicion (reposicion, numero_linea, variante, cantidad)
    OUTPUT 'B48', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B47' AND escenario = 3 AND registro = 'main'), 1, (SELECT id FROM @carga WHERE tabla = 'A12' AND escenario = 3 AND registro = 'main'), 10);

    -- B49 mantenimientos_almacen
    INSERT INTO dbo.mantenimientos_almacen (almacen, referencia, programado_en, descripcion)
    OUTPUT 'B49', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B21' AND escenario = 3 AND registro = 'main'), N'CARGA-MANT-3', N'2026-03-25T12:00:00+00:00', N'Revisión preventiva de estantes y señalización');

    -- B05 productos_proveedor
    INSERT INTO dbo.productos_proveedor (proveedor, variante, sku_proveedor)
    OUTPUT 'B05', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B01' AND escenario = 4 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'A12' AND escenario = 4 AND registro = 'main'), N'SIM-SWITCH-OLED-BLANCO');

    -- B07 detalles_cotizacion_proveedor
    INSERT INTO dbo.detalles_cotizacion_proveedor (cotizacion, numero_linea, variante, cantidad, costo_unitario)
    OUTPUT 'B07', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B06' AND escenario = 4 AND registro = 'main'), 1, (SELECT id FROM @carga WHERE tabla = 'A12' AND escenario = 4 AND registro = 'main'), 22, 4157);

    -- B08 evaluaciones_proveedor
    INSERT INTO dbo.evaluaciones_proveedor (proveedor, evaluador, realizada_en, puntuacion, observacion)
    OUTPUT 'B08', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B01' AND escenario = 4 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 5 AND registro = 'main'), N'2026-04-22T12:00:00+00:00', 4, N'Recepción parcial con una unidad rechazada');

    -- B11 solicitudes_compra
    INSERT INTO dbo.solicitudes_compra (folio, solicitante, presentada_en, estado)
    OUTPUT 'B11', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-SOLCOMP-4', (SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 4 AND registro = 'main'), N'2026-04-02T09:00:00+00:00', N'AUTORIZADA');

    -- B12 detalles_solicitud_compra
    INSERT INTO dbo.detalles_solicitud_compra (solicitud, numero_linea, variante, cantidad_solicitada)
    OUTPUT 'B12', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B11' AND escenario = 4 AND registro = 'main'), 1, (SELECT id FROM @carga WHERE tabla = 'A12' AND escenario = 4 AND registro = 'main'), 22);

    -- B13 ordenes_compra
    INSERT INTO dbo.ordenes_compra (folio, numero_revision, proveedor, preparador, presentada_en, estado)
    OUTPUT 'B13', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-OC-4', 1, (SELECT id FROM @carga WHERE tabla = 'B01' AND escenario = 4 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 4 AND registro = 'main'), N'2026-04-04T09:00:00+00:00', N'EMITIDA');

    -- B14 detalles_orden_compra
    INSERT INTO dbo.detalles_orden_compra (revision, numero_linea, solicitud, cantidad_autorizada, costo_neto)
    OUTPUT 'B14', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B13' AND escenario = 4 AND registro = 'main'), 1, (SELECT id FROM @carga WHERE tabla = 'B12' AND escenario = 4 AND registro = 'main'), 22, 4157);

    -- B15 aprobaciones_compra
    INSERT INTO dbo.aprobaciones_compra (revision, nivel, aprobador, decision, decidida_en)
    OUTPUT 'B15', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B13' AND escenario = 4 AND registro = 'main'), 1, (SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 5 AND registro = 'main'), N'A', N'2026-04-04T10:00:00+00:00');

    -- B16 recepciones_compra
    INSERT INTO dbo.recepciones_compra (revision, referencia, recibida_en, confirmada_en, estado)
    OUTPUT 'B16', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B13' AND escenario = 4 AND registro = 'main'), N'CARGA-REC-4', N'2026-04-06T09:00:00+00:00', N'2026-04-06T12:00:00+00:00', N'CONFIRMADA');

    -- B17 detalles_recepcion
    INSERT INTO dbo.detalles_recepcion (recepcion, partida_orden, aceptada, rechazada)
    OUTPUT 'B17', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B16' AND escenario = 4 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'B14' AND escenario = 4 AND registro = 'main'), 20, 1);

    -- B18 partidas_factura_proveedor
    INSERT INTO dbo.partidas_factura_proveedor (documento, numero_linea, cantidad, precio_unitario_neto, impuesto_informado)
    OUTPUT 'B18', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B19' AND escenario = 4 AND registro = 'main'), 1, 20, 4157, 0);

    -- B20 conciliaciones_factura_compra
    INSERT INTO dbo.conciliaciones_factura_compra (referencia, tipo, autor, confirmado_en, partida_factura, detalle_recepcion, cantidad)
    OUTPUT 'B20', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-CONC-4', N'APLICACION', (SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 4 AND registro = 'main'), N'2026-04-06T14:00:00+00:00', (SELECT id FROM @carga WHERE tabla = 'B18' AND escenario = 4 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'B17' AND escenario = 4 AND registro = 'main'), 20);

    -- B21 almacenes
    INSERT INTO dbo.almacenes (establecimiento, codigo, nombre)
    OUTPUT 'B21', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C01' AND escenario = 4 AND registro = 'main'), N'CARGA-ALM-4', N'Almacén de Piedras Negras');

    -- B22 zonas_almacen
    INSERT INTO dbo.zonas_almacen (almacen, codigo, nombre)
    OUTPUT 'B22', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B21' AND escenario = 4 AND registro = 'main'), N'CARGA-ZONA-4', N'Resguardo de electrónicos');

    -- B23 ubicaciones_almacen
    INSERT INTO dbo.ubicaciones_almacen (zona, codigo, activa)
    OUTPUT 'B23', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B22' AND escenario = 4 AND registro = 'main'), N'CARGA-UBI-4', 1);

    -- B25 lotes_inventario
    INSERT INTO dbo.lotes_inventario (variante, codigo_lote)
    OUTPUT 'B25', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A12' AND escenario = 4 AND registro = 'main'), N'LOTE-FICTICIO-4');

    -- B26 movimientos_inventario
    INSERT INTO dbo.movimientos_inventario (contabilizado_en, recepcion)
    OUTPUT 'B26', 4, 'compra', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'2026-04-06T12:00:00+00:00', (SELECT id FROM @carga WHERE tabla = 'B16' AND escenario = 4 AND registro = 'main'));
    INSERT INTO dbo.movimientos_inventario (contabilizado_en, venta_pos)
    OUTPUT 'B26', 4, 'pos', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'2026-04-10T11:00:00+00:00', (SELECT id FROM @carga WHERE tabla = 'A23' AND escenario = 4 AND registro = 'main'));
    INSERT INTO dbo.movimientos_inventario (contabilizado_en, devolucion_cliente, referencia_confirmacion)
    OUTPUT 'B26', 4, 'devcli', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'2026-04-14T11:00:00+00:00', (SELECT id FROM @carga WHERE tabla = 'A46' AND escenario = 4 AND registro = 'main'), N'CARGA-IN-CLI-4');
    INSERT INTO dbo.movimientos_inventario (contabilizado_en, devolucion_proveedor, referencia_confirmacion)
    OUTPUT 'B26', 4, 'devprov', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'2026-04-18T10:00:00+00:00', (SELECT id FROM @carga WHERE tabla = 'B45' AND escenario = 4 AND registro = 'main'), N'CARGA-DEV-P-4');

    -- B28 conteos_fisicos
    INSERT INTO dbo.conteos_fisicos (almacen, referencia, iniciada_en, cerrada_en)
    OUTPUT 'B28', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B21' AND escenario = 4 AND registro = 'main'), N'CARGA-CONTEO-4', N'2026-04-22T09:00:00+00:00', N'2026-04-22T10:00:00+00:00');

    -- B36 paradas_ruta
    INSERT INTO dbo.paradas_ruta (ruta, ordinal, establecimiento)
    OUTPUT 'B36', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B35' AND escenario = 4 AND registro = 'main'), 1, (SELECT id FROM @carga WHERE tabla = 'C01' AND escenario = 4 AND registro = 'main'));

    -- B38 conductores
    INSERT INTO dbo.conductores (empleado, identificador_habilitacion, vence_el)
    OUTPUT 'B38', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C11' AND escenario = 4 AND registro = 'main'), N'LICENCIA-SIMULADA-4', N'2027-01-01');

    -- B39 asignaciones_transporte
    INSERT INTO dbo.asignaciones_transporte (ruta, vehiculo, conductor, desde, hasta)
    OUTPUT 'B39', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B35' AND escenario = 4 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'B37' AND escenario = 4 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'B38' AND escenario = 4 AND registro = 'main'), N'2026-04-11T12:00:00+00:00', N'2026-04-12T18:00:00+00:00');

    -- B41 inspecciones_calidad
    INSERT INTO dbo.inspecciones_calidad (inspector, iniciada_en, cerrada_en, referencia, recepcion)
    OUTPUT 'B41', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 5 AND registro = 'main'), N'2026-04-06T10:00:00+00:00', N'2026-04-06T11:00:00+00:00', N'CARGA-CAL-4', (SELECT id FROM @carga WHERE tabla = 'B16' AND escenario = 4 AND registro = 'main'));

    -- B42 detalles_inspeccion
    INSERT INTO dbo.detalles_inspeccion (inspeccion, numero_linea, detalle_recepcion, cantidad_revisada, resultado)
    OUTPUT 'B42', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B41' AND escenario = 4 AND registro = 'main'), 1, (SELECT id FROM @carga WHERE tabla = 'B17' AND escenario = 4 AND registro = 'main'), 21, N'ACEPTACION_PARCIAL');

    -- B43 incidencias_inventario
    INSERT INTO dbo.incidencias_inventario (autor, tipo, estado, reportada_en, descripcion, detalle_recepcion)
    OUTPUT 'B43', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 5 AND registro = 'main'), N'DANO_RECEPCION', N'CERRADA', N'2026-04-06T11:00:00+00:00', N'Una caja llegó dañada y su unidad se rechazó', (SELECT id FROM @carga WHERE tabla = 'B17' AND escenario = 4 AND registro = 'main'));

    -- B46 detalles_devolucion_proveedor
    INSERT INTO dbo.detalles_devolucion_proveedor (devolucion, numero_linea, recepcion, cantidad_devuelta)
    OUTPUT 'B46', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B45' AND escenario = 4 AND registro = 'main'), 1, (SELECT id FROM @carga WHERE tabla = 'B17' AND escenario = 4 AND registro = 'main'), 1);

    -- B47 ordenes_reposicion
    INSERT INTO dbo.ordenes_reposicion (almacen_destino, folio, solicitada_en, estado)
    OUTPUT 'B47', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B21' AND escenario = 4 AND registro = 'main'), N'CARGA-REP-4', N'2026-04-23T12:00:00+00:00', N'SOLICITADA');

    -- B48 detalles_reposicion
    INSERT INTO dbo.detalles_reposicion (reposicion, numero_linea, variante, cantidad)
    OUTPUT 'B48', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B47' AND escenario = 4 AND registro = 'main'), 1, (SELECT id FROM @carga WHERE tabla = 'A12' AND escenario = 4 AND registro = 'main'), 10);

    -- B49 mantenimientos_almacen
    INSERT INTO dbo.mantenimientos_almacen (almacen, referencia, programado_en, descripcion)
    OUTPUT 'B49', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B21' AND escenario = 4 AND registro = 'main'), N'CARGA-MANT-4', N'2026-04-25T12:00:00+00:00', N'Revisión preventiva de estantes y señalización');

    -- B05 productos_proveedor
    INSERT INTO dbo.productos_proveedor (proveedor, variante, sku_proveedor)
    OUTPUT 'B05', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B01' AND escenario = 5 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'A12' AND escenario = 5 AND registro = 'main'), N'SIM-MX-MASTER-3S-GRAFITO');

    -- B07 detalles_cotizacion_proveedor
    INSERT INTO dbo.detalles_cotizacion_proveedor (cotizacion, numero_linea, variante, cantidad, costo_unitario)
    OUTPUT 'B07', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B06' AND escenario = 5 AND registro = 'main'), 1, (SELECT id FROM @carga WHERE tabla = 'A12' AND escenario = 5 AND registro = 'main'), 22, 1319);

    -- B08 evaluaciones_proveedor
    INSERT INTO dbo.evaluaciones_proveedor (proveedor, evaluador, realizada_en, puntuacion, observacion)
    OUTPUT 'B08', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B01' AND escenario = 5 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 1 AND registro = 'main'), N'2026-05-22T12:00:00+00:00', 4, N'Recepción parcial con una unidad rechazada');

    -- B11 solicitudes_compra
    INSERT INTO dbo.solicitudes_compra (folio, solicitante, presentada_en, estado)
    OUTPUT 'B11', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-SOLCOMP-5', (SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 5 AND registro = 'main'), N'2026-05-02T09:00:00+00:00', N'AUTORIZADA');

    -- B12 detalles_solicitud_compra
    INSERT INTO dbo.detalles_solicitud_compra (solicitud, numero_linea, variante, cantidad_solicitada)
    OUTPUT 'B12', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B11' AND escenario = 5 AND registro = 'main'), 1, (SELECT id FROM @carga WHERE tabla = 'A12' AND escenario = 5 AND registro = 'main'), 22);

    -- B13 ordenes_compra
    INSERT INTO dbo.ordenes_compra (folio, numero_revision, proveedor, preparador, presentada_en, estado)
    OUTPUT 'B13', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-OC-5', 1, (SELECT id FROM @carga WHERE tabla = 'B01' AND escenario = 5 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 5 AND registro = 'main'), N'2026-05-04T09:00:00+00:00', N'EMITIDA');

    -- B14 detalles_orden_compra
    INSERT INTO dbo.detalles_orden_compra (revision, numero_linea, solicitud, cantidad_autorizada, costo_neto)
    OUTPUT 'B14', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B13' AND escenario = 5 AND registro = 'main'), 1, (SELECT id FROM @carga WHERE tabla = 'B12' AND escenario = 5 AND registro = 'main'), 22, 1319);

    -- B15 aprobaciones_compra
    INSERT INTO dbo.aprobaciones_compra (revision, nivel, aprobador, decision, decidida_en)
    OUTPUT 'B15', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B13' AND escenario = 5 AND registro = 'main'), 1, (SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 1 AND registro = 'main'), N'A', N'2026-05-04T10:00:00+00:00');

    -- B16 recepciones_compra
    INSERT INTO dbo.recepciones_compra (revision, referencia, recibida_en, confirmada_en, estado)
    OUTPUT 'B16', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B13' AND escenario = 5 AND registro = 'main'), N'CARGA-REC-5', N'2026-05-06T09:00:00+00:00', N'2026-05-06T12:00:00+00:00', N'CONFIRMADA');

    -- B17 detalles_recepcion
    INSERT INTO dbo.detalles_recepcion (recepcion, partida_orden, aceptada, rechazada)
    OUTPUT 'B17', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B16' AND escenario = 5 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'B14' AND escenario = 5 AND registro = 'main'), 20, 1);

    -- B18 partidas_factura_proveedor
    INSERT INTO dbo.partidas_factura_proveedor (documento, numero_linea, cantidad, precio_unitario_neto, impuesto_informado)
    OUTPUT 'B18', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B19' AND escenario = 5 AND registro = 'main'), 1, 20, 1319, 0);

    -- B20 conciliaciones_factura_compra
    INSERT INTO dbo.conciliaciones_factura_compra (referencia, tipo, autor, confirmado_en, partida_factura, detalle_recepcion, cantidad)
    OUTPUT 'B20', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-CONC-5', N'APLICACION', (SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 5 AND registro = 'main'), N'2026-05-06T14:00:00+00:00', (SELECT id FROM @carga WHERE tabla = 'B18' AND escenario = 5 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'B17' AND escenario = 5 AND registro = 'main'), 20);

    -- B21 almacenes
    INSERT INTO dbo.almacenes (establecimiento, codigo, nombre)
    OUTPUT 'B21', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C01' AND escenario = 5 AND registro = 'main'), N'CARGA-ALM-5', N'Almacén de Ramos Arizpe');

    -- B22 zonas_almacen
    INSERT INTO dbo.zonas_almacen (almacen, codigo, nombre)
    OUTPUT 'B22', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B21' AND escenario = 5 AND registro = 'main'), N'CARGA-ZONA-5', N'Resguardo de electrónicos');

    -- B23 ubicaciones_almacen
    INSERT INTO dbo.ubicaciones_almacen (zona, codigo, activa)
    OUTPUT 'B23', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B22' AND escenario = 5 AND registro = 'main'), N'CARGA-UBI-5', 1);

    -- B25 lotes_inventario
    INSERT INTO dbo.lotes_inventario (variante, codigo_lote)
    OUTPUT 'B25', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A12' AND escenario = 5 AND registro = 'main'), N'LOTE-FICTICIO-5');

    -- B26 movimientos_inventario
    INSERT INTO dbo.movimientos_inventario (contabilizado_en, recepcion)
    OUTPUT 'B26', 5, 'compra', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'2026-05-06T12:00:00+00:00', (SELECT id FROM @carga WHERE tabla = 'B16' AND escenario = 5 AND registro = 'main'));
    INSERT INTO dbo.movimientos_inventario (contabilizado_en, venta_pos)
    OUTPUT 'B26', 5, 'pos', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'2026-05-10T11:00:00+00:00', (SELECT id FROM @carga WHERE tabla = 'A23' AND escenario = 5 AND registro = 'main'));
    INSERT INTO dbo.movimientos_inventario (contabilizado_en, devolucion_cliente, referencia_confirmacion)
    OUTPUT 'B26', 5, 'devcli', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'2026-05-14T11:00:00+00:00', (SELECT id FROM @carga WHERE tabla = 'A46' AND escenario = 5 AND registro = 'main'), N'CARGA-IN-CLI-5');
    INSERT INTO dbo.movimientos_inventario (contabilizado_en, devolucion_proveedor, referencia_confirmacion)
    OUTPUT 'B26', 5, 'devprov', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'2026-05-18T10:00:00+00:00', (SELECT id FROM @carga WHERE tabla = 'B45' AND escenario = 5 AND registro = 'main'), N'CARGA-DEV-P-5');

    -- B28 conteos_fisicos
    INSERT INTO dbo.conteos_fisicos (almacen, referencia, iniciada_en, cerrada_en)
    OUTPUT 'B28', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B21' AND escenario = 5 AND registro = 'main'), N'CARGA-CONTEO-5', N'2026-05-22T09:00:00+00:00', N'2026-05-22T10:00:00+00:00');

    -- B31 transferencias_inventario
    INSERT INTO dbo.transferencias_inventario (almacen_origen, almacen_destino, solicitada_en)
    OUTPUT 'B31', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B21' AND escenario = 5 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'B21' AND escenario = 1 AND registro = 'main'), N'2026-05-15T09:00:00+00:00');

    -- B32 detalles_transferencia
    INSERT INTO dbo.detalles_transferencia (transferencia, numero_linea, variante, cantidad_solicitada)
    OUTPUT 'B32', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B31' AND escenario = 5 AND registro = 'main'), 1, (SELECT id FROM @carga WHERE tabla = 'A12' AND escenario = 5 AND registro = 'main'), 2);

    -- B36 paradas_ruta
    INSERT INTO dbo.paradas_ruta (ruta, ordinal, establecimiento)
    OUTPUT 'B36', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B35' AND escenario = 5 AND registro = 'main'), 1, (SELECT id FROM @carga WHERE tabla = 'C01' AND escenario = 5 AND registro = 'main'));

    -- B38 conductores
    INSERT INTO dbo.conductores (empleado, identificador_habilitacion, vence_el)
    OUTPUT 'B38', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C11' AND escenario = 5 AND registro = 'main'), N'LICENCIA-SIMULADA-5', N'2027-01-01');

    -- B39 asignaciones_transporte
    INSERT INTO dbo.asignaciones_transporte (ruta, vehiculo, conductor, desde, hasta)
    OUTPUT 'B39', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B35' AND escenario = 5 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'B37' AND escenario = 5 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'B38' AND escenario = 5 AND registro = 'main'), N'2026-05-11T12:00:00+00:00', N'2026-05-12T18:00:00+00:00');

    -- B41 inspecciones_calidad
    INSERT INTO dbo.inspecciones_calidad (inspector, iniciada_en, cerrada_en, referencia, recepcion)
    OUTPUT 'B41', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 1 AND registro = 'main'), N'2026-05-06T10:00:00+00:00', N'2026-05-06T11:00:00+00:00', N'CARGA-CAL-5', (SELECT id FROM @carga WHERE tabla = 'B16' AND escenario = 5 AND registro = 'main'));

    -- B42 detalles_inspeccion
    INSERT INTO dbo.detalles_inspeccion (inspeccion, numero_linea, detalle_recepcion, cantidad_revisada, resultado)
    OUTPUT 'B42', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B41' AND escenario = 5 AND registro = 'main'), 1, (SELECT id FROM @carga WHERE tabla = 'B17' AND escenario = 5 AND registro = 'main'), 21, N'ACEPTACION_PARCIAL');

    -- B43 incidencias_inventario
    INSERT INTO dbo.incidencias_inventario (autor, tipo, estado, reportada_en, descripcion, detalle_recepcion)
    OUTPUT 'B43', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 1 AND registro = 'main'), N'DANO_RECEPCION', N'CERRADA', N'2026-05-06T11:00:00+00:00', N'Una caja llegó dañada y su unidad se rechazó', (SELECT id FROM @carga WHERE tabla = 'B17' AND escenario = 5 AND registro = 'main'));

    -- B46 detalles_devolucion_proveedor
    INSERT INTO dbo.detalles_devolucion_proveedor (devolucion, numero_linea, recepcion, cantidad_devuelta)
    OUTPUT 'B46', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B45' AND escenario = 5 AND registro = 'main'), 1, (SELECT id FROM @carga WHERE tabla = 'B17' AND escenario = 5 AND registro = 'main'), 1);

    -- B47 ordenes_reposicion
    INSERT INTO dbo.ordenes_reposicion (almacen_destino, folio, solicitada_en, estado)
    OUTPUT 'B47', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B21' AND escenario = 5 AND registro = 'main'), N'CARGA-REP-5', N'2026-05-23T12:00:00+00:00', N'SOLICITADA');

    -- B48 detalles_reposicion
    INSERT INTO dbo.detalles_reposicion (reposicion, numero_linea, variante, cantidad)
    OUTPUT 'B48', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B47' AND escenario = 5 AND registro = 'main'), 1, (SELECT id FROM @carga WHERE tabla = 'A12' AND escenario = 5 AND registro = 'main'), 10);

    -- B49 mantenimientos_almacen
    INSERT INTO dbo.mantenimientos_almacen (almacen, referencia, programado_en, descripcion)
    OUTPUT 'B49', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B21' AND escenario = 5 AND registro = 'main'), N'CARGA-MANT-5', N'2026-05-25T12:00:00+00:00', N'Revisión preventiva de estantes y señalización');

    -- C05 asignaciones_puesto
    INSERT INTO dbo.asignaciones_puesto (empleado, puesto, area, desde)
    OUTPUT 'C05', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C11' AND escenario = 1 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'C04' AND escenario = 1 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'C03' AND escenario = 1 AND registro = 'main'), N'2025-01-02');

    -- C23 movimientos_poliza
    INSERT INTO dbo.movimientos_poliza (poliza, numero_linea, cuenta, lado, importe)
    OUTPUT 'C23', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C22' AND escenario = 1 AND registro = 'main'), 1, (SELECT id FROM @carga WHERE tabla = 'C21' AND escenario = 3 AND registro = 'main'), N'C', 237580);
    INSERT INTO dbo.movimientos_poliza (poliza, numero_linea, cuenta, lado, importe)
    OUTPUT 'C23', 1, 'abono', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C22' AND escenario = 1 AND registro = 'main'), 2, (SELECT id FROM @carga WHERE tabla = 'C21' AND escenario = 2 AND registro = 'main'), N'A', 237580);

    -- C26 movimientos_bancarios
    INSERT INTO dbo.movimientos_bancarios (cuenta, referencia_acto, tipo, importe, estado, por_pagar)
    OUTPUT 'C26', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C25' AND escenario = 1 AND registro = 'main'), N'CARGA-PAGO-PROV-1', N'PAGO', 237480, N'CONFIRMADO', (SELECT id FROM @carga WHERE tabla = 'C27' AND escenario = 1 AND registro = 'main'));
    INSERT INTO dbo.movimientos_bancarios (cuenta, referencia_acto, tipo, importe, estado, por_cobrar)
    OUTPUT 'C26', 1, 'cobro', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C25' AND escenario = 1 AND registro = 'main'), N'CARGA-COBRO-CRED-1', N'COBRO', 5889, N'CONFIRMADO', (SELECT id FROM @carga WHERE tabla = 'C28' AND escenario = 1 AND registro = 'main'));

    -- C30 partidas_presupuesto
    INSERT INTO dbo.partidas_presupuesto (presupuesto, numero_linea, centro, cuenta, importe)
    OUTPUT 'C30', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C29' AND escenario = 1 AND registro = 'main'), 1, (SELECT id FROM @carga WHERE tabla = 'C08' AND escenario = 1 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'C21' AND escenario = 3 AND registro = 'main'), 356370);

    -- C41 eventos_auditoria
    INSERT INTO dbo.eventos_auditoria (referencia_acto, actor, tipo, ocurrido_en, revision_compra)
    OUTPUT 'C41', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-AUD-1', (SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 1 AND registro = 'main'), N'EMISION_COMPRA', N'2026-01-04T14:00:00+00:00', (SELECT id FROM @carga WHERE tabla = 'B13' AND escenario = 1 AND registro = 'main'));

    -- C42 cambios_datos_auditados
    INSERT INTO dbo.cambios_datos_auditados (evento, numero_cambio, campo, valor_anterior, valor_nuevo)
    OUTPUT 'C42', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C41' AND escenario = 1 AND registro = 'main'), 1, N'estado', N'APROBADA', N'EMITIDA');

    -- C46 versiones_documento
    INSERT INTO dbo.versiones_documento (documento, numero_version, publicador, publicada_en, vigente_desde, moneda_umbral, umbral, formula)
    OUTPUT 'C46', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C45' AND escenario = 1 AND registro = 'main'), 1, (SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 2 AND registro = 'main'), N'2026-01-01T08:00:00+00:00', N'2026-01-01T09:00:00+00:00', N'MXN', 100000, N'NETO_LINEA_V1');

    -- C48 acciones_correctivas
    INSERT INTO dbo.acciones_correctivas (incidente, numero_accion, responsable, descripcion, registrada_en)
    OUTPUT 'C48', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C47' AND escenario = 1 AND registro = 'main'), 1, (SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 2 AND registro = 'main'), N'Revisar el intento sobre la cuenta deshabilitada', N'2026-01-04T12:00:00+00:00');

    -- C05 asignaciones_puesto
    INSERT INTO dbo.asignaciones_puesto (empleado, puesto, area, desde)
    OUTPUT 'C05', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C11' AND escenario = 2 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'C04' AND escenario = 2 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'C03' AND escenario = 2 AND registro = 'main'), N'2025-01-02');

    -- C23 movimientos_poliza
    INSERT INTO dbo.movimientos_poliza (poliza, numero_linea, cuenta, lado, importe)
    OUTPUT 'C23', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C22' AND escenario = 2 AND registro = 'main'), 1, (SELECT id FROM @carga WHERE tabla = 'C21' AND escenario = 3 AND registro = 'main'), N'C', 303580);

    -- C26 movimientos_bancarios
    INSERT INTO dbo.movimientos_bancarios (cuenta, referencia_acto, tipo, importe, estado, por_pagar)
    OUTPUT 'C26', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C25' AND escenario = 2 AND registro = 'main'), N'CARGA-PAGO-PROV-2', N'PAGO', 303480, N'CONFIRMADO', (SELECT id FROM @carga WHERE tabla = 'C27' AND escenario = 2 AND registro = 'main'));
    INSERT INTO dbo.movimientos_bancarios (cuenta, referencia_acto, tipo, importe, estado, por_cobrar)
    OUTPUT 'C26', 2, 'cobro', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C25' AND escenario = 2 AND registro = 'main'), N'CARGA-COBRO-CRED-2', N'COBRO', 7539, N'CONFIRMADO', (SELECT id FROM @carga WHERE tabla = 'C28' AND escenario = 2 AND registro = 'main'));

    -- C30 partidas_presupuesto
    INSERT INTO dbo.partidas_presupuesto (presupuesto, numero_linea, centro, cuenta, importe)
    OUTPUT 'C30', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C29' AND escenario = 2 AND registro = 'main'), 1, (SELECT id FROM @carga WHERE tabla = 'C08' AND escenario = 2 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'C21' AND escenario = 3 AND registro = 'main'), 455370);

    -- C41 eventos_auditoria
    INSERT INTO dbo.eventos_auditoria (referencia_acto, actor, tipo, ocurrido_en, revision_compra)
    OUTPUT 'C41', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-AUD-2', (SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 2 AND registro = 'main'), N'EMISION_COMPRA', N'2026-02-04T14:00:00+00:00', (SELECT id FROM @carga WHERE tabla = 'B13' AND escenario = 2 AND registro = 'main'));

    -- C42 cambios_datos_auditados
    INSERT INTO dbo.cambios_datos_auditados (evento, numero_cambio, campo, valor_anterior, valor_nuevo)
    OUTPUT 'C42', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C41' AND escenario = 2 AND registro = 'main'), 1, N'estado', N'APROBADA', N'EMITIDA');

    -- C46 versiones_documento
    INSERT INTO dbo.versiones_documento (documento, numero_version, publicador, publicada_en)
    OUTPUT 'C46', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C45' AND escenario = 2 AND registro = 'main'), 1, (SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 3 AND registro = 'main'), N'2026-02-01T08:00:00+00:00');

    -- C48 acciones_correctivas
    INSERT INTO dbo.acciones_correctivas (incidente, numero_accion, responsable, descripcion, registrada_en)
    OUTPUT 'C48', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C47' AND escenario = 2 AND registro = 'main'), 1, (SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 3 AND registro = 'main'), N'Revisar el intento sobre la cuenta deshabilitada', N'2026-02-04T12:00:00+00:00');

    -- C05 asignaciones_puesto
    INSERT INTO dbo.asignaciones_puesto (empleado, puesto, area, desde)
    OUTPUT 'C05', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C11' AND escenario = 3 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'C04' AND escenario = 3 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'C03' AND escenario = 3 AND registro = 'main'), N'2025-01-02');

    -- C26 movimientos_bancarios
    INSERT INTO dbo.movimientos_bancarios (cuenta, referencia_acto, tipo, importe, estado, por_pagar)
    OUTPUT 'C26', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C25' AND escenario = 3 AND registro = 'main'), N'CARGA-PAGO-PROV-3', N'PAGO', 72480, N'CONFIRMADO', (SELECT id FROM @carga WHERE tabla = 'C27' AND escenario = 3 AND registro = 'main'));
    INSERT INTO dbo.movimientos_bancarios (cuenta, referencia_acto, tipo, importe, estado, por_cobrar)
    OUTPUT 'C26', 3, 'cobro', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C25' AND escenario = 3 AND registro = 'main'), N'CARGA-COBRO-CRED-3', N'COBRO', 1764, N'CONFIRMADO', (SELECT id FROM @carga WHERE tabla = 'C28' AND escenario = 3 AND registro = 'main'));

    -- C41 eventos_auditoria
    INSERT INTO dbo.eventos_auditoria (referencia_acto, actor, tipo, ocurrido_en, revision_compra)
    OUTPUT 'C41', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-AUD-3', (SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 3 AND registro = 'main'), N'EMISION_COMPRA', N'2026-03-04T14:00:00+00:00', (SELECT id FROM @carga WHERE tabla = 'B13' AND escenario = 3 AND registro = 'main'));

    -- C42 cambios_datos_auditados
    INSERT INTO dbo.cambios_datos_auditados (evento, numero_cambio, campo, valor_anterior, valor_nuevo)
    OUTPUT 'C42', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C41' AND escenario = 3 AND registro = 'main'), 1, N'estado', N'APROBADA', N'EMITIDA');

    -- C46 versiones_documento
    INSERT INTO dbo.versiones_documento (documento, numero_version, publicador, publicada_en)
    OUTPUT 'C46', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C45' AND escenario = 3 AND registro = 'main'), 1, (SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 4 AND registro = 'main'), N'2026-03-01T08:00:00+00:00');

    -- C48 acciones_correctivas
    INSERT INTO dbo.acciones_correctivas (incidente, numero_accion, responsable, descripcion, registrada_en)
    OUTPUT 'C48', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C47' AND escenario = 3 AND registro = 'main'), 1, (SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 4 AND registro = 'main'), N'Revisar el intento sobre la cuenta deshabilitada', N'2026-03-04T12:00:00+00:00');

    -- C05 asignaciones_puesto
    INSERT INTO dbo.asignaciones_puesto (empleado, puesto, area, desde)
    OUTPUT 'C05', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C11' AND escenario = 4 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'C04' AND escenario = 4 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'C03' AND escenario = 4 AND registro = 'main'), N'2025-01-02');

    -- C26 movimientos_bancarios
    INSERT INTO dbo.movimientos_bancarios (cuenta, referencia_acto, tipo, importe, estado, por_pagar)
    OUTPUT 'C26', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C25' AND escenario = 4 AND registro = 'main'), N'CARGA-PAGO-PROV-4', N'PAGO', 83040, N'CONFIRMADO', (SELECT id FROM @carga WHERE tabla = 'C27' AND escenario = 4 AND registro = 'main'));
    INSERT INTO dbo.movimientos_bancarios (cuenta, referencia_acto, tipo, importe, estado, por_cobrar)
    OUTPUT 'C26', 4, 'cobro', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C25' AND escenario = 4 AND registro = 'main'), N'CARGA-COBRO-CRED-4', N'COBRO', 2028, N'CONFIRMADO', (SELECT id FROM @carga WHERE tabla = 'C28' AND escenario = 4 AND registro = 'main'));

    -- C41 eventos_auditoria
    INSERT INTO dbo.eventos_auditoria (referencia_acto, actor, tipo, ocurrido_en, revision_compra)
    OUTPUT 'C41', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-AUD-4', (SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 4 AND registro = 'main'), N'EMISION_COMPRA', N'2026-04-04T14:00:00+00:00', (SELECT id FROM @carga WHERE tabla = 'B13' AND escenario = 4 AND registro = 'main'));

    -- C42 cambios_datos_auditados
    INSERT INTO dbo.cambios_datos_auditados (evento, numero_cambio, campo, valor_anterior, valor_nuevo)
    OUTPUT 'C42', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C41' AND escenario = 4 AND registro = 'main'), 1, N'estado', N'APROBADA', N'EMITIDA');

    -- C46 versiones_documento
    INSERT INTO dbo.versiones_documento (documento, numero_version, publicador, publicada_en)
    OUTPUT 'C46', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C45' AND escenario = 4 AND registro = 'main'), 1, (SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 5 AND registro = 'main'), N'2026-04-01T08:00:00+00:00');

    -- C48 acciones_correctivas
    INSERT INTO dbo.acciones_correctivas (incidente, numero_accion, responsable, descripcion, registrada_en)
    OUTPUT 'C48', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C47' AND escenario = 4 AND registro = 'main'), 1, (SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 5 AND registro = 'main'), N'Revisar el intento sobre la cuenta deshabilitada', N'2026-04-04T12:00:00+00:00');

    -- C05 asignaciones_puesto
    INSERT INTO dbo.asignaciones_puesto (empleado, puesto, area, desde)
    OUTPUT 'C05', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C11' AND escenario = 5 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'C04' AND escenario = 5 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'C03' AND escenario = 5 AND registro = 'main'), N'2025-01-02');

    -- C26 movimientos_bancarios
    INSERT INTO dbo.movimientos_bancarios (cuenta, referencia_acto, tipo, importe, estado, por_pagar)
    OUTPUT 'C26', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C25' AND escenario = 5 AND registro = 'main'), N'CARGA-PAGO-PROV-5', N'PAGO', 26280, N'CONFIRMADO', (SELECT id FROM @carga WHERE tabla = 'C27' AND escenario = 5 AND registro = 'main'));
    INSERT INTO dbo.movimientos_bancarios (cuenta, referencia_acto, tipo, importe, estado, por_cobrar)
    OUTPUT 'C26', 5, 'cobro', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C25' AND escenario = 5 AND registro = 'main'), N'CARGA-COBRO-CRED-5', N'COBRO', 609, N'CONFIRMADO', (SELECT id FROM @carga WHERE tabla = 'C28' AND escenario = 5 AND registro = 'main'));

    -- C41 eventos_auditoria
    INSERT INTO dbo.eventos_auditoria (referencia_acto, actor, tipo, ocurrido_en, revision_compra)
    OUTPUT 'C41', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-AUD-5', (SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 5 AND registro = 'main'), N'EMISION_COMPRA', N'2026-05-04T14:00:00+00:00', (SELECT id FROM @carga WHERE tabla = 'B13' AND escenario = 5 AND registro = 'main'));

    -- C42 cambios_datos_auditados
    INSERT INTO dbo.cambios_datos_auditados (evento, numero_cambio, campo, valor_anterior, valor_nuevo)
    OUTPUT 'C42', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C41' AND escenario = 5 AND registro = 'main'), 1, N'estado', N'APROBADA', N'EMITIDA');

    -- A24 detalles_venta
    INSERT INTO dbo.detalles_venta (venta, numero_linea, partida_pedido, cantidad)
    OUTPUT 'A24', 1, 'web', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A23' AND escenario = 1 AND registro = 'web'), 1, (SELECT id FROM @carga WHERE tabla = 'A34' AND escenario = 1 AND registro = 'main'), 2);

    -- A25 pagos_venta
    INSERT INTO dbo.pagos_venta (referencia_acto, captura, aplicado_en)
    OUTPUT 'A25', 1, 'web', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-WEB-PAGO-1', (SELECT id FROM @carga WHERE tabla = 'A38' AND escenario = 1 AND registro = 'main'), N'2026-01-11T11:00:00+00:00');

    -- A30 historial_estado_venta
    INSERT INTO dbo.historial_estado_venta (venta, numero_evento, estado_destino, ocurrido_en, referencia_acto, actor, captura)
    OUTPUT 'A30', 1, 'web-fin', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A23' AND escenario = 1 AND registro = 'web'), 2, N'CONFIRMADA', N'2026-01-11T11:00:00+00:00', N'CARGA-VTA-WEB-FIN-1', (SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 1 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'A38' AND escenario = 1 AND registro = 'main'));

    -- A35 historial_estado_pedido
    INSERT INTO dbo.historial_estado_pedido (pedido, numero_evento, estado_destino, ocurrido_en, referencia_acto, actor, captura)
    OUTPUT 'A35', 1, 'evt2', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A33' AND escenario = 1 AND registro = 'main'), 2, N'CONFIRMADO', N'2026-01-11T11:00:00+00:00', N'CARGA-ESTPED-2-1', (SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 1 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'A38' AND escenario = 1 AND registro = 'main'));

    -- A24 detalles_venta
    INSERT INTO dbo.detalles_venta (venta, numero_linea, partida_pedido, cantidad)
    OUTPUT 'A24', 2, 'web', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A23' AND escenario = 2 AND registro = 'web'), 1, (SELECT id FROM @carga WHERE tabla = 'A34' AND escenario = 2 AND registro = 'main'), 2);
    INSERT INTO dbo.detalles_venta (venta, numero_linea, partida_pedido, cantidad)
    OUTPUT 'A24', 3, 'web', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A23' AND escenario = 3 AND registro = 'web'), 1, (SELECT id FROM @carga WHERE tabla = 'A34' AND escenario = 3 AND registro = 'main'), 2);
    INSERT INTO dbo.detalles_venta (venta, numero_linea, partida_pedido, cantidad)
    OUTPUT 'A24', 4, 'web', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A23' AND escenario = 4 AND registro = 'web'), 1, (SELECT id FROM @carga WHERE tabla = 'A34' AND escenario = 4 AND registro = 'main'), 2);
    INSERT INTO dbo.detalles_venta (venta, numero_linea, partida_pedido, cantidad)
    OUTPUT 'A24', 5, 'web', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A23' AND escenario = 5 AND registro = 'web'), 1, (SELECT id FROM @carga WHERE tabla = 'A34' AND escenario = 5 AND registro = 'main'), 2);

    -- B18 partidas_factura_proveedor
    INSERT INTO dbo.partidas_factura_proveedor (documento, numero_linea, cantidad, precio_unitario_neto, impuesto_informado, linea_original, detalle_devuelto)
    OUTPUT 'B18', 1, 'nota', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B19' AND escenario = 1 AND registro = 'nota'), 1, 1, 11879, 0, (SELECT id FROM @carga WHERE tabla = 'B18' AND escenario = 1 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'B46' AND escenario = 1 AND registro = 'main'));

    -- B20 conciliaciones_factura_compra
    INSERT INTO dbo.conciliaciones_factura_compra (referencia, tipo, autor, confirmado_en, aplicacion_original, motivo, linea_correctiva)
    OUTPUT 'B20', 1, 'reversa', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-CONC-REV-1', N'REVERSION', (SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 2 AND registro = 'main'), N'2026-01-18T14:00:00+00:00', (SELECT id FROM @carga WHERE tabla = 'B20' AND escenario = 1 AND registro = 'main'), N'Nota de crédito por una unidad devuelta', (SELECT id FROM @carga WHERE tabla = 'B18' AND escenario = 1 AND registro = 'nota'));
    INSERT INTO dbo.conciliaciones_factura_compra (referencia, tipo, autor, confirmado_en, partida_factura, detalle_recepcion, cantidad, linea_correctiva)
    OUTPUT 'B20', 1, 'neta', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-CONC-NETA-1', N'APLICACION', (SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 2 AND registro = 'main'), N'2026-01-18T14:00:00+00:00', (SELECT id FROM @carga WHERE tabla = 'B18' AND escenario = 1 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'B17' AND escenario = 1 AND registro = 'main'), 19, (SELECT id FROM @carga WHERE tabla = 'B18' AND escenario = 1 AND registro = 'nota'));

    -- B24 existencias_inventario
    INSERT INTO dbo.existencias_inventario (ubicacion, lote)
    OUTPUT 'B24', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B23' AND escenario = 1 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'B25' AND escenario = 1 AND registro = 'main'));
    INSERT INTO dbo.existencias_inventario (ubicacion, lote)
    OUTPUT 'B24', 1, 'destino', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B23' AND escenario = 2 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'B25' AND escenario = 1 AND registro = 'main'));

    -- B27 detalles_movimiento_inventario
    INSERT INTO dbo.detalles_movimiento_inventario (cantidad, posicion, detalle_recepcion)
    OUTPUT 'B27', 1, 'compra', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (20, (SELECT id FROM @carga WHERE tabla = 'B24' AND escenario = 1 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'B17' AND escenario = 1 AND registro = 'main'));
    INSERT INTO dbo.detalles_movimiento_inventario (cantidad, posicion, partida_venta)
    OUTPUT 'B27', 1, 'pos', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (2, (SELECT id FROM @carga WHERE tabla = 'B24' AND escenario = 1 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'A24' AND escenario = 1 AND registro = 'main'));
    INSERT INTO dbo.detalles_movimiento_inventario (cantidad, movimiento, posicion, detalle_devolucion_cliente)
    OUTPUT 'B27', 1, 'devcli', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (1, (SELECT id FROM @carga WHERE tabla = 'B26' AND escenario = 1 AND registro = 'devcli'), (SELECT id FROM @carga WHERE tabla = 'B24' AND escenario = 1 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'A47' AND escenario = 1 AND registro = 'main'));
    INSERT INTO dbo.detalles_movimiento_inventario (cantidad, movimiento, posicion, detalle_devolucion_proveedor)
    OUTPUT 'B27', 1, 'devprov', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (1, (SELECT id FROM @carga WHERE tabla = 'B26' AND escenario = 1 AND registro = 'devprov'), (SELECT id FROM @carga WHERE tabla = 'B24' AND escenario = 1 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'B46' AND escenario = 1 AND registro = 'main'));

    -- B29 detalles_conteo_fisico
    INSERT INTO dbo.detalles_conteo_fisico (conteo, posicion, cantidad_contada, medida_en)
    OUTPUT 'B29', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B28' AND escenario = 1 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'B24' AND escenario = 1 AND registro = 'main'), 13, N'2026-01-22T09:00:00+00:00');

    -- B31 transferencias_inventario
    INSERT INTO dbo.transferencias_inventario (almacen_origen, almacen_destino, solicitada_en)
    OUTPUT 'B31', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B21' AND escenario = 1 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'B21' AND escenario = 2 AND registro = 'main'), N'2026-01-15T09:00:00+00:00');

    -- B32 detalles_transferencia
    INSERT INTO dbo.detalles_transferencia (transferencia, numero_linea, variante, cantidad_solicitada)
    OUTPUT 'B32', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B31' AND escenario = 1 AND registro = 'main'), 1, (SELECT id FROM @carga WHERE tabla = 'A12' AND escenario = 1 AND registro = 'main'), 2);

    -- B33 envios
    INSERT INTO dbo.envios (pedido, asignacion_transporte, referencia, estado, despachado_en)
    OUTPUT 'B33', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A33' AND escenario = 1 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'B39' AND escenario = 1 AND registro = 'main'), N'CARGA-ENVIO-1', N'ENTREGADO', N'2026-01-11T13:00:00+00:00');

    -- B34 paquetes_envio
    INSERT INTO dbo.paquetes_envio (envio, numero_paquete)
    OUTPUT 'B34', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B33' AND escenario = 1 AND registro = 'main'), 1);

    -- B40 seguimientos_envio
    INSERT INTO dbo.seguimientos_envio (paquete, tipo, ocurrido_en, origen, referencia_evento)
    OUTPUT 'B40', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B34' AND escenario = 1 AND registro = 'main'), N'ENTREGA_EXITOSA', N'2026-01-12T12:00:00+00:00', N'REPARTO-SIMULADO', N'CARGA-ENTREGA-1');

    -- B50 partidas_paquete
    INSERT INTO dbo.partidas_paquete (paquete, partida, cantidad_empacada)
    OUTPUT 'B50', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B34' AND escenario = 1 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'A34' AND escenario = 1 AND registro = 'main'), 2);

    -- B18 partidas_factura_proveedor
    INSERT INTO dbo.partidas_factura_proveedor (documento, numero_linea, cantidad, precio_unitario_neto, impuesto_informado, linea_original, detalle_devuelto)
    OUTPUT 'B18', 2, 'nota', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B19' AND escenario = 2 AND registro = 'nota'), 1, 1, 15179, 0, (SELECT id FROM @carga WHERE tabla = 'B18' AND escenario = 2 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'B46' AND escenario = 2 AND registro = 'main'));

    -- B20 conciliaciones_factura_compra
    INSERT INTO dbo.conciliaciones_factura_compra (referencia, tipo, autor, confirmado_en, aplicacion_original, motivo, linea_correctiva)
    OUTPUT 'B20', 2, 'reversa', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-CONC-REV-2', N'REVERSION', (SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 3 AND registro = 'main'), N'2026-02-18T14:00:00+00:00', (SELECT id FROM @carga WHERE tabla = 'B20' AND escenario = 2 AND registro = 'main'), N'Nota de crédito por una unidad devuelta', (SELECT id FROM @carga WHERE tabla = 'B18' AND escenario = 2 AND registro = 'nota'));
    INSERT INTO dbo.conciliaciones_factura_compra (referencia, tipo, autor, confirmado_en, partida_factura, detalle_recepcion, cantidad, linea_correctiva)
    OUTPUT 'B20', 2, 'neta', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-CONC-NETA-2', N'APLICACION', (SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 3 AND registro = 'main'), N'2026-02-18T14:00:00+00:00', (SELECT id FROM @carga WHERE tabla = 'B18' AND escenario = 2 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'B17' AND escenario = 2 AND registro = 'main'), 19, (SELECT id FROM @carga WHERE tabla = 'B18' AND escenario = 2 AND registro = 'nota'));

    -- B24 existencias_inventario
    INSERT INTO dbo.existencias_inventario (ubicacion, lote)
    OUTPUT 'B24', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B23' AND escenario = 2 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'B25' AND escenario = 2 AND registro = 'main'));
    INSERT INTO dbo.existencias_inventario (ubicacion, lote)
    OUTPUT 'B24', 2, 'destino', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B23' AND escenario = 3 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'B25' AND escenario = 2 AND registro = 'main'));

    -- B27 detalles_movimiento_inventario
    INSERT INTO dbo.detalles_movimiento_inventario (cantidad, posicion, detalle_recepcion)
    OUTPUT 'B27', 2, 'compra', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (20, (SELECT id FROM @carga WHERE tabla = 'B24' AND escenario = 2 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'B17' AND escenario = 2 AND registro = 'main'));
    INSERT INTO dbo.detalles_movimiento_inventario (cantidad, posicion, partida_venta)
    OUTPUT 'B27', 2, 'pos', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (2, (SELECT id FROM @carga WHERE tabla = 'B24' AND escenario = 2 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'A24' AND escenario = 2 AND registro = 'main'));
    INSERT INTO dbo.detalles_movimiento_inventario (cantidad, movimiento, posicion, detalle_devolucion_cliente)
    OUTPUT 'B27', 2, 'devcli', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (1, (SELECT id FROM @carga WHERE tabla = 'B26' AND escenario = 2 AND registro = 'devcli'), (SELECT id FROM @carga WHERE tabla = 'B24' AND escenario = 2 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'A47' AND escenario = 2 AND registro = 'main'));
    INSERT INTO dbo.detalles_movimiento_inventario (cantidad, movimiento, posicion, detalle_devolucion_proveedor)
    OUTPUT 'B27', 2, 'devprov', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (1, (SELECT id FROM @carga WHERE tabla = 'B26' AND escenario = 2 AND registro = 'devprov'), (SELECT id FROM @carga WHERE tabla = 'B24' AND escenario = 2 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'B46' AND escenario = 2 AND registro = 'main'));

    -- B29 detalles_conteo_fisico
    INSERT INTO dbo.detalles_conteo_fisico (conteo, posicion, cantidad_contada, medida_en)
    OUTPUT 'B29', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B28' AND escenario = 2 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'B24' AND escenario = 2 AND registro = 'main'), 13, N'2026-02-22T09:00:00+00:00');

    -- B31 transferencias_inventario
    INSERT INTO dbo.transferencias_inventario (almacen_origen, almacen_destino, solicitada_en)
    OUTPUT 'B31', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B21' AND escenario = 2 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'B21' AND escenario = 3 AND registro = 'main'), N'2026-02-15T09:00:00+00:00');

    -- B32 detalles_transferencia
    INSERT INTO dbo.detalles_transferencia (transferencia, numero_linea, variante, cantidad_solicitada)
    OUTPUT 'B32', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B31' AND escenario = 2 AND registro = 'main'), 1, (SELECT id FROM @carga WHERE tabla = 'A12' AND escenario = 2 AND registro = 'main'), 2);

    -- B33 envios
    INSERT INTO dbo.envios (pedido, asignacion_transporte, referencia, estado, despachado_en)
    OUTPUT 'B33', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A33' AND escenario = 2 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'B39' AND escenario = 2 AND registro = 'main'), N'CARGA-ENVIO-2', N'ENTREGADO', N'2026-02-11T13:00:00+00:00');

    -- B34 paquetes_envio
    INSERT INTO dbo.paquetes_envio (envio, numero_paquete)
    OUTPUT 'B34', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B33' AND escenario = 2 AND registro = 'main'), 1);

    -- B40 seguimientos_envio
    INSERT INTO dbo.seguimientos_envio (paquete, tipo, ocurrido_en, origen, referencia_evento)
    OUTPUT 'B40', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B34' AND escenario = 2 AND registro = 'main'), N'ENTREGA_EXITOSA', N'2026-02-12T12:00:00+00:00', N'REPARTO-SIMULADO', N'CARGA-ENTREGA-2');

    -- B50 partidas_paquete
    INSERT INTO dbo.partidas_paquete (paquete, partida, cantidad_empacada)
    OUTPUT 'B50', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B34' AND escenario = 2 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'A34' AND escenario = 2 AND registro = 'main'), 2);

    -- B18 partidas_factura_proveedor
    INSERT INTO dbo.partidas_factura_proveedor (documento, numero_linea, cantidad, precio_unitario_neto, impuesto_informado, linea_original, detalle_devuelto)
    OUTPUT 'B18', 3, 'nota', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B19' AND escenario = 3 AND registro = 'nota'), 1, 1, 3629, 0, (SELECT id FROM @carga WHERE tabla = 'B18' AND escenario = 3 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'B46' AND escenario = 3 AND registro = 'main'));

    -- B20 conciliaciones_factura_compra
    INSERT INTO dbo.conciliaciones_factura_compra (referencia, tipo, autor, confirmado_en, aplicacion_original, motivo, linea_correctiva)
    OUTPUT 'B20', 3, 'reversa', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-CONC-REV-3', N'REVERSION', (SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 4 AND registro = 'main'), N'2026-03-18T14:00:00+00:00', (SELECT id FROM @carga WHERE tabla = 'B20' AND escenario = 3 AND registro = 'main'), N'Nota de crédito por una unidad devuelta', (SELECT id FROM @carga WHERE tabla = 'B18' AND escenario = 3 AND registro = 'nota'));
    INSERT INTO dbo.conciliaciones_factura_compra (referencia, tipo, autor, confirmado_en, partida_factura, detalle_recepcion, cantidad, linea_correctiva)
    OUTPUT 'B20', 3, 'neta', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-CONC-NETA-3', N'APLICACION', (SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 4 AND registro = 'main'), N'2026-03-18T14:00:00+00:00', (SELECT id FROM @carga WHERE tabla = 'B18' AND escenario = 3 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'B17' AND escenario = 3 AND registro = 'main'), 19, (SELECT id FROM @carga WHERE tabla = 'B18' AND escenario = 3 AND registro = 'nota'));

    -- B24 existencias_inventario
    INSERT INTO dbo.existencias_inventario (ubicacion, lote)
    OUTPUT 'B24', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B23' AND escenario = 3 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'B25' AND escenario = 3 AND registro = 'main'));
    INSERT INTO dbo.existencias_inventario (ubicacion, lote)
    OUTPUT 'B24', 3, 'destino', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B23' AND escenario = 4 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'B25' AND escenario = 3 AND registro = 'main'));

    -- B27 detalles_movimiento_inventario
    INSERT INTO dbo.detalles_movimiento_inventario (cantidad, posicion, detalle_recepcion)
    OUTPUT 'B27', 3, 'compra', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (20, (SELECT id FROM @carga WHERE tabla = 'B24' AND escenario = 3 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'B17' AND escenario = 3 AND registro = 'main'));
    INSERT INTO dbo.detalles_movimiento_inventario (cantidad, posicion, partida_venta)
    OUTPUT 'B27', 3, 'pos', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (2, (SELECT id FROM @carga WHERE tabla = 'B24' AND escenario = 3 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'A24' AND escenario = 3 AND registro = 'main'));
    INSERT INTO dbo.detalles_movimiento_inventario (cantidad, movimiento, posicion, detalle_devolucion_cliente)
    OUTPUT 'B27', 3, 'devcli', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (1, (SELECT id FROM @carga WHERE tabla = 'B26' AND escenario = 3 AND registro = 'devcli'), (SELECT id FROM @carga WHERE tabla = 'B24' AND escenario = 3 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'A47' AND escenario = 3 AND registro = 'main'));
    INSERT INTO dbo.detalles_movimiento_inventario (cantidad, movimiento, posicion, detalle_devolucion_proveedor)
    OUTPUT 'B27', 3, 'devprov', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (1, (SELECT id FROM @carga WHERE tabla = 'B26' AND escenario = 3 AND registro = 'devprov'), (SELECT id FROM @carga WHERE tabla = 'B24' AND escenario = 3 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'B46' AND escenario = 3 AND registro = 'main'));

    -- B29 detalles_conteo_fisico
    INSERT INTO dbo.detalles_conteo_fisico (conteo, posicion, cantidad_contada, medida_en)
    OUTPUT 'B29', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B28' AND escenario = 3 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'B24' AND escenario = 3 AND registro = 'main'), 13, N'2026-03-22T09:00:00+00:00');

    -- B31 transferencias_inventario
    INSERT INTO dbo.transferencias_inventario (almacen_origen, almacen_destino, solicitada_en)
    OUTPUT 'B31', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B21' AND escenario = 3 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'B21' AND escenario = 4 AND registro = 'main'), N'2026-03-15T09:00:00+00:00');

    -- B32 detalles_transferencia
    INSERT INTO dbo.detalles_transferencia (transferencia, numero_linea, variante, cantidad_solicitada)
    OUTPUT 'B32', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B31' AND escenario = 3 AND registro = 'main'), 1, (SELECT id FROM @carga WHERE tabla = 'A12' AND escenario = 3 AND registro = 'main'), 2);

    -- B33 envios
    INSERT INTO dbo.envios (pedido, asignacion_transporte, referencia, estado, despachado_en)
    OUTPUT 'B33', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A33' AND escenario = 3 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'B39' AND escenario = 3 AND registro = 'main'), N'CARGA-ENVIO-3', N'ENTREGADO', N'2026-03-11T13:00:00+00:00');

    -- B34 paquetes_envio
    INSERT INTO dbo.paquetes_envio (envio, numero_paquete)
    OUTPUT 'B34', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B33' AND escenario = 3 AND registro = 'main'), 1);

    -- B40 seguimientos_envio
    INSERT INTO dbo.seguimientos_envio (paquete, tipo, ocurrido_en, origen, referencia_evento)
    OUTPUT 'B40', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B34' AND escenario = 3 AND registro = 'main'), N'ENTREGA_EXITOSA', N'2026-03-12T12:00:00+00:00', N'REPARTO-SIMULADO', N'CARGA-ENTREGA-3');

    -- B50 partidas_paquete
    INSERT INTO dbo.partidas_paquete (paquete, partida, cantidad_empacada)
    OUTPUT 'B50', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B34' AND escenario = 3 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'A34' AND escenario = 3 AND registro = 'main'), 2);

    -- B18 partidas_factura_proveedor
    INSERT INTO dbo.partidas_factura_proveedor (documento, numero_linea, cantidad, precio_unitario_neto, impuesto_informado, linea_original, detalle_devuelto)
    OUTPUT 'B18', 4, 'nota', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B19' AND escenario = 4 AND registro = 'nota'), 1, 1, 4157, 0, (SELECT id FROM @carga WHERE tabla = 'B18' AND escenario = 4 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'B46' AND escenario = 4 AND registro = 'main'));

    -- B20 conciliaciones_factura_compra
    INSERT INTO dbo.conciliaciones_factura_compra (referencia, tipo, autor, confirmado_en, aplicacion_original, motivo, linea_correctiva)
    OUTPUT 'B20', 4, 'reversa', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-CONC-REV-4', N'REVERSION', (SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 5 AND registro = 'main'), N'2026-04-18T14:00:00+00:00', (SELECT id FROM @carga WHERE tabla = 'B20' AND escenario = 4 AND registro = 'main'), N'Nota de crédito por una unidad devuelta', (SELECT id FROM @carga WHERE tabla = 'B18' AND escenario = 4 AND registro = 'nota'));
    INSERT INTO dbo.conciliaciones_factura_compra (referencia, tipo, autor, confirmado_en, partida_factura, detalle_recepcion, cantidad, linea_correctiva)
    OUTPUT 'B20', 4, 'neta', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-CONC-NETA-4', N'APLICACION', (SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 5 AND registro = 'main'), N'2026-04-18T14:00:00+00:00', (SELECT id FROM @carga WHERE tabla = 'B18' AND escenario = 4 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'B17' AND escenario = 4 AND registro = 'main'), 19, (SELECT id FROM @carga WHERE tabla = 'B18' AND escenario = 4 AND registro = 'nota'));

    -- B24 existencias_inventario
    INSERT INTO dbo.existencias_inventario (ubicacion, lote)
    OUTPUT 'B24', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B23' AND escenario = 4 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'B25' AND escenario = 4 AND registro = 'main'));
    INSERT INTO dbo.existencias_inventario (ubicacion, lote)
    OUTPUT 'B24', 4, 'destino', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B23' AND escenario = 5 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'B25' AND escenario = 4 AND registro = 'main'));

    -- B27 detalles_movimiento_inventario
    INSERT INTO dbo.detalles_movimiento_inventario (cantidad, posicion, detalle_recepcion)
    OUTPUT 'B27', 4, 'compra', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (20, (SELECT id FROM @carga WHERE tabla = 'B24' AND escenario = 4 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'B17' AND escenario = 4 AND registro = 'main'));
    INSERT INTO dbo.detalles_movimiento_inventario (cantidad, posicion, partida_venta)
    OUTPUT 'B27', 4, 'pos', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (2, (SELECT id FROM @carga WHERE tabla = 'B24' AND escenario = 4 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'A24' AND escenario = 4 AND registro = 'main'));
    INSERT INTO dbo.detalles_movimiento_inventario (cantidad, movimiento, posicion, detalle_devolucion_cliente)
    OUTPUT 'B27', 4, 'devcli', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (1, (SELECT id FROM @carga WHERE tabla = 'B26' AND escenario = 4 AND registro = 'devcli'), (SELECT id FROM @carga WHERE tabla = 'B24' AND escenario = 4 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'A47' AND escenario = 4 AND registro = 'main'));
    INSERT INTO dbo.detalles_movimiento_inventario (cantidad, movimiento, posicion, detalle_devolucion_proveedor)
    OUTPUT 'B27', 4, 'devprov', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (1, (SELECT id FROM @carga WHERE tabla = 'B26' AND escenario = 4 AND registro = 'devprov'), (SELECT id FROM @carga WHERE tabla = 'B24' AND escenario = 4 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'B46' AND escenario = 4 AND registro = 'main'));

    -- B29 detalles_conteo_fisico
    INSERT INTO dbo.detalles_conteo_fisico (conteo, posicion, cantidad_contada, medida_en)
    OUTPUT 'B29', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B28' AND escenario = 4 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'B24' AND escenario = 4 AND registro = 'main'), 13, N'2026-04-22T09:00:00+00:00');

    -- B31 transferencias_inventario
    INSERT INTO dbo.transferencias_inventario (almacen_origen, almacen_destino, solicitada_en)
    OUTPUT 'B31', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B21' AND escenario = 4 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'B21' AND escenario = 5 AND registro = 'main'), N'2026-04-15T09:00:00+00:00');

    -- B32 detalles_transferencia
    INSERT INTO dbo.detalles_transferencia (transferencia, numero_linea, variante, cantidad_solicitada)
    OUTPUT 'B32', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B31' AND escenario = 4 AND registro = 'main'), 1, (SELECT id FROM @carga WHERE tabla = 'A12' AND escenario = 4 AND registro = 'main'), 2);

    -- B33 envios
    INSERT INTO dbo.envios (pedido, asignacion_transporte, referencia, estado, despachado_en)
    OUTPUT 'B33', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A33' AND escenario = 4 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'B39' AND escenario = 4 AND registro = 'main'), N'CARGA-ENVIO-4', N'ENTREGADO', N'2026-04-11T13:00:00+00:00');

    -- B34 paquetes_envio
    INSERT INTO dbo.paquetes_envio (envio, numero_paquete)
    OUTPUT 'B34', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B33' AND escenario = 4 AND registro = 'main'), 1);

    -- B40 seguimientos_envio
    INSERT INTO dbo.seguimientos_envio (paquete, tipo, ocurrido_en, origen, referencia_evento)
    OUTPUT 'B40', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B34' AND escenario = 4 AND registro = 'main'), N'ENTREGA_EXITOSA', N'2026-04-12T12:00:00+00:00', N'REPARTO-SIMULADO', N'CARGA-ENTREGA-4');

    -- B50 partidas_paquete
    INSERT INTO dbo.partidas_paquete (paquete, partida, cantidad_empacada)
    OUTPUT 'B50', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B34' AND escenario = 4 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'A34' AND escenario = 4 AND registro = 'main'), 2);

    -- B18 partidas_factura_proveedor
    INSERT INTO dbo.partidas_factura_proveedor (documento, numero_linea, cantidad, precio_unitario_neto, impuesto_informado, linea_original, detalle_devuelto)
    OUTPUT 'B18', 5, 'nota', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B19' AND escenario = 5 AND registro = 'nota'), 1, 1, 1319, 0, (SELECT id FROM @carga WHERE tabla = 'B18' AND escenario = 5 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'B46' AND escenario = 5 AND registro = 'main'));

    -- B20 conciliaciones_factura_compra
    INSERT INTO dbo.conciliaciones_factura_compra (referencia, tipo, autor, confirmado_en, aplicacion_original, motivo, linea_correctiva)
    OUTPUT 'B20', 5, 'reversa', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-CONC-REV-5', N'REVERSION', (SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 1 AND registro = 'main'), N'2026-05-18T14:00:00+00:00', (SELECT id FROM @carga WHERE tabla = 'B20' AND escenario = 5 AND registro = 'main'), N'Nota de crédito por una unidad devuelta', (SELECT id FROM @carga WHERE tabla = 'B18' AND escenario = 5 AND registro = 'nota'));
    INSERT INTO dbo.conciliaciones_factura_compra (referencia, tipo, autor, confirmado_en, partida_factura, detalle_recepcion, cantidad, linea_correctiva)
    OUTPUT 'B20', 5, 'neta', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'CARGA-CONC-NETA-5', N'APLICACION', (SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 1 AND registro = 'main'), N'2026-05-18T14:00:00+00:00', (SELECT id FROM @carga WHERE tabla = 'B18' AND escenario = 5 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'B17' AND escenario = 5 AND registro = 'main'), 19, (SELECT id FROM @carga WHERE tabla = 'B18' AND escenario = 5 AND registro = 'nota'));

    -- B24 existencias_inventario
    INSERT INTO dbo.existencias_inventario (ubicacion, lote)
    OUTPUT 'B24', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B23' AND escenario = 5 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'B25' AND escenario = 5 AND registro = 'main'));
    INSERT INTO dbo.existencias_inventario (ubicacion, lote)
    OUTPUT 'B24', 5, 'destino', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B23' AND escenario = 1 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'B25' AND escenario = 5 AND registro = 'main'));

    -- B27 detalles_movimiento_inventario
    INSERT INTO dbo.detalles_movimiento_inventario (cantidad, posicion, detalle_recepcion)
    OUTPUT 'B27', 5, 'compra', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (20, (SELECT id FROM @carga WHERE tabla = 'B24' AND escenario = 5 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'B17' AND escenario = 5 AND registro = 'main'));
    INSERT INTO dbo.detalles_movimiento_inventario (cantidad, posicion, partida_venta)
    OUTPUT 'B27', 5, 'pos', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (2, (SELECT id FROM @carga WHERE tabla = 'B24' AND escenario = 5 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'A24' AND escenario = 5 AND registro = 'main'));
    INSERT INTO dbo.detalles_movimiento_inventario (cantidad, movimiento, posicion, detalle_devolucion_cliente)
    OUTPUT 'B27', 5, 'devcli', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (1, (SELECT id FROM @carga WHERE tabla = 'B26' AND escenario = 5 AND registro = 'devcli'), (SELECT id FROM @carga WHERE tabla = 'B24' AND escenario = 5 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'A47' AND escenario = 5 AND registro = 'main'));

    -- B26 movimientos_inventario
    INSERT INTO dbo.movimientos_inventario (contabilizado_en, transferencia, etapa_transferencia, referencia_confirmacion)
    OUTPUT 'B26', 5, 'trSalida', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'2026-05-15T10:00:00+00:00', (SELECT id FROM @carga WHERE tabla = 'B31' AND escenario = 5 AND registro = 'main'), N'DESPACHO', N'CARGA-TR-S-5');

    -- B27 detalles_movimiento_inventario
    INSERT INTO dbo.detalles_movimiento_inventario (cantidad, movimiento, posicion, partida_transferencia)
    OUTPUT 'B27', 5, 'trSalida', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (2, (SELECT id FROM @carga WHERE tabla = 'B26' AND escenario = 5 AND registro = 'trSalida'), (SELECT id FROM @carga WHERE tabla = 'B24' AND escenario = 5 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'B32' AND escenario = 5 AND registro = 'main'));

    -- B26 movimientos_inventario
    INSERT INTO dbo.movimientos_inventario (contabilizado_en, transferencia, etapa_transferencia, referencia_confirmacion)
    OUTPUT 'B26', 5, 'trEntrada', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'2026-05-16T11:00:00+00:00', (SELECT id FROM @carga WHERE tabla = 'B31' AND escenario = 5 AND registro = 'main'), N'RECEPCION', N'CARGA-TR-R-5');

    -- B27 detalles_movimiento_inventario
    INSERT INTO dbo.detalles_movimiento_inventario (cantidad, movimiento, posicion, tramo_salida)
    OUTPUT 'B27', 5, 'trEntrada', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (2, (SELECT id FROM @carga WHERE tabla = 'B26' AND escenario = 5 AND registro = 'trEntrada'), (SELECT id FROM @carga WHERE tabla = 'B24' AND escenario = 5 AND registro = 'destino'), (SELECT id FROM @carga WHERE tabla = 'B27' AND escenario = 5 AND registro = 'trSalida'));
    INSERT INTO dbo.detalles_movimiento_inventario (cantidad, movimiento, posicion, detalle_devolucion_proveedor)
    OUTPUT 'B27', 5, 'devprov', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (1, (SELECT id FROM @carga WHERE tabla = 'B26' AND escenario = 5 AND registro = 'devprov'), (SELECT id FROM @carga WHERE tabla = 'B24' AND escenario = 5 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'B46' AND escenario = 5 AND registro = 'main'));

    -- B29 detalles_conteo_fisico
    INSERT INTO dbo.detalles_conteo_fisico (conteo, posicion, cantidad_contada, medida_en)
    OUTPUT 'B29', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B28' AND escenario = 5 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'B24' AND escenario = 5 AND registro = 'main'), 13, N'2026-05-22T09:00:00+00:00');

    -- B33 envios
    INSERT INTO dbo.envios (pedido, asignacion_transporte, referencia, estado, despachado_en)
    OUTPUT 'B33', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A33' AND escenario = 5 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'B39' AND escenario = 5 AND registro = 'main'), N'CARGA-ENVIO-5', N'ENTREGADO', N'2026-05-11T13:00:00+00:00');

    -- B34 paquetes_envio
    INSERT INTO dbo.paquetes_envio (envio, numero_paquete)
    OUTPUT 'B34', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B33' AND escenario = 5 AND registro = 'main'), 1);

    -- B40 seguimientos_envio
    INSERT INTO dbo.seguimientos_envio (paquete, tipo, ocurrido_en, origen, referencia_evento)
    OUTPUT 'B40', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B34' AND escenario = 5 AND registro = 'main'), N'ENTREGA_EXITOSA', N'2026-05-12T12:00:00+00:00', N'REPARTO-SIMULADO', N'CARGA-ENTREGA-5');

    -- B50 partidas_paquete
    INSERT INTO dbo.partidas_paquete (paquete, partida, cantidad_empacada)
    OUTPUT 'B50', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B34' AND escenario = 5 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'A34' AND escenario = 5 AND registro = 'main'), 2);

    -- C43 solicitudes_autorizacion
    INSERT INTO dbo.solicitudes_autorizacion (solicitante, tipo, presentada_en, posicion, cantidad, motivo)
    OUTPUT 'C43', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 1 AND registro = 'main'), N'MERMA_FISICA', N'2026-01-21T10:00:00+00:00', (SELECT id FROM @carga WHERE tabla = 'B24' AND escenario = 1 AND registro = 'main'), 1, N'Unidad dañada en almacén');

    -- C44 aprobaciones_administrativas
    INSERT INTO dbo.aprobaciones_administrativas (solicitud, aprobador, decision, decidida_en, observacion)
    OUTPUT 'C44', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C43' AND escenario = 1 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 2 AND registro = 'main'), N'A', N'2026-01-21T11:00:00+00:00', N'Inspección simulada revisada');

    -- C43 solicitudes_autorizacion
    INSERT INTO dbo.solicitudes_autorizacion (solicitante, tipo, presentada_en, posicion, cantidad, motivo)
    OUTPUT 'C43', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 2 AND registro = 'main'), N'MERMA_FISICA', N'2026-02-21T10:00:00+00:00', (SELECT id FROM @carga WHERE tabla = 'B24' AND escenario = 2 AND registro = 'main'), 1, N'Unidad dañada en almacén');

    -- C44 aprobaciones_administrativas
    INSERT INTO dbo.aprobaciones_administrativas (solicitud, aprobador, decision, decidida_en, observacion)
    OUTPUT 'C44', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C43' AND escenario = 2 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 3 AND registro = 'main'), N'A', N'2026-02-21T11:00:00+00:00', N'Inspección simulada revisada');

    -- C43 solicitudes_autorizacion
    INSERT INTO dbo.solicitudes_autorizacion (solicitante, tipo, presentada_en, posicion, cantidad, motivo)
    OUTPUT 'C43', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 3 AND registro = 'main'), N'MERMA_FISICA', N'2026-03-21T10:00:00+00:00', (SELECT id FROM @carga WHERE tabla = 'B24' AND escenario = 3 AND registro = 'main'), 1, N'Unidad dañada en almacén');

    -- C44 aprobaciones_administrativas
    INSERT INTO dbo.aprobaciones_administrativas (solicitud, aprobador, decision, decidida_en, observacion)
    OUTPUT 'C44', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C43' AND escenario = 3 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 4 AND registro = 'main'), N'A', N'2026-03-21T11:00:00+00:00', N'Inspección simulada revisada');

    -- C43 solicitudes_autorizacion
    INSERT INTO dbo.solicitudes_autorizacion (solicitante, tipo, presentada_en, posicion, cantidad, motivo)
    OUTPUT 'C43', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 4 AND registro = 'main'), N'MERMA_FISICA', N'2026-04-21T10:00:00+00:00', (SELECT id FROM @carga WHERE tabla = 'B24' AND escenario = 4 AND registro = 'main'), 1, N'Unidad dañada en almacén');

    -- C44 aprobaciones_administrativas
    INSERT INTO dbo.aprobaciones_administrativas (solicitud, aprobador, decision, decidida_en, observacion)
    OUTPUT 'C44', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C43' AND escenario = 4 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 5 AND registro = 'main'), N'A', N'2026-04-21T11:00:00+00:00', N'Inspección simulada revisada');

    -- C43 solicitudes_autorizacion
    INSERT INTO dbo.solicitudes_autorizacion (solicitante, tipo, presentada_en, posicion, cantidad, motivo)
    OUTPUT 'C43', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 5 AND registro = 'main'), N'MERMA_FISICA', N'2026-05-21T10:00:00+00:00', (SELECT id FROM @carga WHERE tabla = 'B24' AND escenario = 5 AND registro = 'main'), 1, N'Unidad dañada en almacén');

    -- C44 aprobaciones_administrativas
    INSERT INTO dbo.aprobaciones_administrativas (solicitud, aprobador, decision, decidida_en, observacion)
    OUTPUT 'C44', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C43' AND escenario = 5 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 1 AND registro = 'main'), N'A', N'2026-05-21T11:00:00+00:00', N'Inspección simulada revisada');

    -- A35 historial_estado_pedido
    INSERT INTO dbo.historial_estado_pedido (pedido, numero_evento, estado_destino, ocurrido_en, referencia_acto, actor, envio)
    OUTPUT 'A35', 1, 'evt4', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A33' AND escenario = 1 AND registro = 'main'), 4, N'DESPACHADO', N'2026-01-11T13:00:00+00:00', N'CARGA-ESTPED-4-1', (SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 1 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'B33' AND escenario = 1 AND registro = 'main'));
    INSERT INTO dbo.historial_estado_pedido (pedido, numero_evento, estado_destino, ocurrido_en, referencia_acto, actor, evento_entrega)
    OUTPUT 'A35', 1, 'evt5', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A33' AND escenario = 1 AND registro = 'main'), 5, N'COMPLETADO', N'2026-01-12T12:00:00+00:00', N'CARGA-ESTPED-5-1', (SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 1 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'B40' AND escenario = 1 AND registro = 'main'));

    -- A37 detalles_reserva
    INSERT INTO dbo.detalles_reserva (reserva, partida, posicion, cantidad_reservada)
    OUTPUT 'A37', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A36' AND escenario = 1 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'A34' AND escenario = 1 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'B24' AND escenario = 1 AND registro = 'main'), 2);

    -- A35 historial_estado_pedido
    INSERT INTO dbo.historial_estado_pedido (pedido, numero_evento, estado_destino, ocurrido_en, referencia_acto, actor, envio)
    OUTPUT 'A35', 2, 'evt4', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A33' AND escenario = 2 AND registro = 'main'), 4, N'DESPACHADO', N'2026-02-11T13:00:00+00:00', N'CARGA-ESTPED-4-2', (SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 2 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'B33' AND escenario = 2 AND registro = 'main'));
    INSERT INTO dbo.historial_estado_pedido (pedido, numero_evento, estado_destino, ocurrido_en, referencia_acto, actor, evento_entrega)
    OUTPUT 'A35', 2, 'evt5', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A33' AND escenario = 2 AND registro = 'main'), 5, N'COMPLETADO', N'2026-02-12T12:00:00+00:00', N'CARGA-ESTPED-5-2', (SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 2 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'B40' AND escenario = 2 AND registro = 'main'));

    -- A37 detalles_reserva
    INSERT INTO dbo.detalles_reserva (reserva, partida, posicion, cantidad_reservada)
    OUTPUT 'A37', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A36' AND escenario = 2 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'A34' AND escenario = 2 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'B24' AND escenario = 2 AND registro = 'main'), 2);

    -- A35 historial_estado_pedido
    INSERT INTO dbo.historial_estado_pedido (pedido, numero_evento, estado_destino, ocurrido_en, referencia_acto, actor, envio)
    OUTPUT 'A35', 3, 'evt4', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A33' AND escenario = 3 AND registro = 'main'), 4, N'DESPACHADO', N'2026-03-11T13:00:00+00:00', N'CARGA-ESTPED-4-3', (SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 3 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'B33' AND escenario = 3 AND registro = 'main'));
    INSERT INTO dbo.historial_estado_pedido (pedido, numero_evento, estado_destino, ocurrido_en, referencia_acto, actor, evento_entrega)
    OUTPUT 'A35', 3, 'evt5', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A33' AND escenario = 3 AND registro = 'main'), 5, N'COMPLETADO', N'2026-03-12T12:00:00+00:00', N'CARGA-ESTPED-5-3', (SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 3 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'B40' AND escenario = 3 AND registro = 'main'));

    -- A37 detalles_reserva
    INSERT INTO dbo.detalles_reserva (reserva, partida, posicion, cantidad_reservada)
    OUTPUT 'A37', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A36' AND escenario = 3 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'A34' AND escenario = 3 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'B24' AND escenario = 3 AND registro = 'main'), 2);

    -- A35 historial_estado_pedido
    INSERT INTO dbo.historial_estado_pedido (pedido, numero_evento, estado_destino, ocurrido_en, referencia_acto, actor, envio)
    OUTPUT 'A35', 4, 'evt4', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A33' AND escenario = 4 AND registro = 'main'), 4, N'DESPACHADO', N'2026-04-11T13:00:00+00:00', N'CARGA-ESTPED-4-4', (SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 4 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'B33' AND escenario = 4 AND registro = 'main'));
    INSERT INTO dbo.historial_estado_pedido (pedido, numero_evento, estado_destino, ocurrido_en, referencia_acto, actor, evento_entrega)
    OUTPUT 'A35', 4, 'evt5', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A33' AND escenario = 4 AND registro = 'main'), 5, N'COMPLETADO', N'2026-04-12T12:00:00+00:00', N'CARGA-ESTPED-5-4', (SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 4 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'B40' AND escenario = 4 AND registro = 'main'));

    -- A37 detalles_reserva
    INSERT INTO dbo.detalles_reserva (reserva, partida, posicion, cantidad_reservada)
    OUTPUT 'A37', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A36' AND escenario = 4 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'A34' AND escenario = 4 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'B24' AND escenario = 4 AND registro = 'main'), 2);

    -- A35 historial_estado_pedido
    INSERT INTO dbo.historial_estado_pedido (pedido, numero_evento, estado_destino, ocurrido_en, referencia_acto, actor, envio)
    OUTPUT 'A35', 5, 'evt4', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A33' AND escenario = 5 AND registro = 'main'), 4, N'DESPACHADO', N'2026-05-11T13:00:00+00:00', N'CARGA-ESTPED-4-5', (SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 5 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'B33' AND escenario = 5 AND registro = 'main'));
    INSERT INTO dbo.historial_estado_pedido (pedido, numero_evento, estado_destino, ocurrido_en, referencia_acto, actor, evento_entrega)
    OUTPUT 'A35', 5, 'evt5', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A33' AND escenario = 5 AND registro = 'main'), 5, N'COMPLETADO', N'2026-05-12T12:00:00+00:00', N'CARGA-ESTPED-5-5', (SELECT id FROM @carga WHERE tabla = 'C31' AND escenario = 5 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'B40' AND escenario = 5 AND registro = 'main'));

    -- A37 detalles_reserva
    INSERT INTO dbo.detalles_reserva (reserva, partida, posicion, cantidad_reservada)
    OUTPUT 'A37', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'A36' AND escenario = 5 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'A34' AND escenario = 5 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'B24' AND escenario = 5 AND registro = 'main'), 2);

    -- B26 movimientos_inventario
    INSERT INTO dbo.movimientos_inventario (contabilizado_en, envio)
    OUTPUT 'B26', 1, 'web', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'2026-01-11T13:00:00+00:00', (SELECT id FROM @carga WHERE tabla = 'B33' AND escenario = 1 AND registro = 'main'));

    -- B27 detalles_movimiento_inventario
    INSERT INTO dbo.detalles_movimiento_inventario (cantidad, asignacion, detalle_reserva)
    OUTPUT 'B27', 1, 'web', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (2, (SELECT id FROM @carga WHERE tabla = 'B50' AND escenario = 1 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'A37' AND escenario = 1 AND registro = 'main'));

    -- B26 movimientos_inventario
    INSERT INTO dbo.movimientos_inventario (contabilizado_en, transferencia, etapa_transferencia, referencia_confirmacion)
    OUTPUT 'B26', 1, 'trSalida', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'2026-01-15T10:00:00+00:00', (SELECT id FROM @carga WHERE tabla = 'B31' AND escenario = 1 AND registro = 'main'), N'DESPACHO', N'CARGA-TR-S-1');

    -- B27 detalles_movimiento_inventario
    INSERT INTO dbo.detalles_movimiento_inventario (cantidad, movimiento, posicion, partida_transferencia)
    OUTPUT 'B27', 1, 'trSalida', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (2, (SELECT id FROM @carga WHERE tabla = 'B26' AND escenario = 1 AND registro = 'trSalida'), (SELECT id FROM @carga WHERE tabla = 'B24' AND escenario = 1 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'B32' AND escenario = 1 AND registro = 'main'));

    -- B26 movimientos_inventario
    INSERT INTO dbo.movimientos_inventario (contabilizado_en, transferencia, etapa_transferencia, referencia_confirmacion)
    OUTPUT 'B26', 1, 'trEntrada', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'2026-01-16T11:00:00+00:00', (SELECT id FROM @carga WHERE tabla = 'B31' AND escenario = 1 AND registro = 'main'), N'RECEPCION', N'CARGA-TR-R-1');

    -- B27 detalles_movimiento_inventario
    INSERT INTO dbo.detalles_movimiento_inventario (cantidad, movimiento, posicion, tramo_salida)
    OUTPUT 'B27', 1, 'trEntrada', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (2, (SELECT id FROM @carga WHERE tabla = 'B26' AND escenario = 1 AND registro = 'trEntrada'), (SELECT id FROM @carga WHERE tabla = 'B24' AND escenario = 1 AND registro = 'destino'), (SELECT id FROM @carga WHERE tabla = 'B27' AND escenario = 1 AND registro = 'trSalida'));

    -- B44 mermas_inventario
    INSERT INTO dbo.mermas_inventario (aprobacion, confirmada_en)
    OUTPUT 'B44', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C44' AND escenario = 1 AND registro = 'main'), N'2026-01-21T12:00:00+00:00');

    -- B26 movimientos_inventario
    INSERT INTO dbo.movimientos_inventario (contabilizado_en, envio)
    OUTPUT 'B26', 2, 'web', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'2026-02-11T13:00:00+00:00', (SELECT id FROM @carga WHERE tabla = 'B33' AND escenario = 2 AND registro = 'main'));

    -- B27 detalles_movimiento_inventario
    INSERT INTO dbo.detalles_movimiento_inventario (cantidad, asignacion, detalle_reserva)
    OUTPUT 'B27', 2, 'web', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (2, (SELECT id FROM @carga WHERE tabla = 'B50' AND escenario = 2 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'A37' AND escenario = 2 AND registro = 'main'));

    -- B26 movimientos_inventario
    INSERT INTO dbo.movimientos_inventario (contabilizado_en, transferencia, etapa_transferencia, referencia_confirmacion)
    OUTPUT 'B26', 2, 'trSalida', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'2026-02-15T10:00:00+00:00', (SELECT id FROM @carga WHERE tabla = 'B31' AND escenario = 2 AND registro = 'main'), N'DESPACHO', N'CARGA-TR-S-2');

    -- B27 detalles_movimiento_inventario
    INSERT INTO dbo.detalles_movimiento_inventario (cantidad, movimiento, posicion, partida_transferencia)
    OUTPUT 'B27', 2, 'trSalida', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (2, (SELECT id FROM @carga WHERE tabla = 'B26' AND escenario = 2 AND registro = 'trSalida'), (SELECT id FROM @carga WHERE tabla = 'B24' AND escenario = 2 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'B32' AND escenario = 2 AND registro = 'main'));

    -- B26 movimientos_inventario
    INSERT INTO dbo.movimientos_inventario (contabilizado_en, transferencia, etapa_transferencia, referencia_confirmacion)
    OUTPUT 'B26', 2, 'trEntrada', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'2026-02-16T11:00:00+00:00', (SELECT id FROM @carga WHERE tabla = 'B31' AND escenario = 2 AND registro = 'main'), N'RECEPCION', N'CARGA-TR-R-2');

    -- B27 detalles_movimiento_inventario
    INSERT INTO dbo.detalles_movimiento_inventario (cantidad, movimiento, posicion, tramo_salida)
    OUTPUT 'B27', 2, 'trEntrada', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (2, (SELECT id FROM @carga WHERE tabla = 'B26' AND escenario = 2 AND registro = 'trEntrada'), (SELECT id FROM @carga WHERE tabla = 'B24' AND escenario = 2 AND registro = 'destino'), (SELECT id FROM @carga WHERE tabla = 'B27' AND escenario = 2 AND registro = 'trSalida'));

    -- B44 mermas_inventario
    INSERT INTO dbo.mermas_inventario (aprobacion, confirmada_en)
    OUTPUT 'B44', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C44' AND escenario = 2 AND registro = 'main'), N'2026-02-21T12:00:00+00:00');

    -- B26 movimientos_inventario
    INSERT INTO dbo.movimientos_inventario (contabilizado_en, envio)
    OUTPUT 'B26', 3, 'web', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'2026-03-11T13:00:00+00:00', (SELECT id FROM @carga WHERE tabla = 'B33' AND escenario = 3 AND registro = 'main'));

    -- B27 detalles_movimiento_inventario
    INSERT INTO dbo.detalles_movimiento_inventario (cantidad, asignacion, detalle_reserva)
    OUTPUT 'B27', 3, 'web', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (2, (SELECT id FROM @carga WHERE tabla = 'B50' AND escenario = 3 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'A37' AND escenario = 3 AND registro = 'main'));

    -- B26 movimientos_inventario
    INSERT INTO dbo.movimientos_inventario (contabilizado_en, transferencia, etapa_transferencia, referencia_confirmacion)
    OUTPUT 'B26', 3, 'trSalida', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'2026-03-15T10:00:00+00:00', (SELECT id FROM @carga WHERE tabla = 'B31' AND escenario = 3 AND registro = 'main'), N'DESPACHO', N'CARGA-TR-S-3');

    -- B27 detalles_movimiento_inventario
    INSERT INTO dbo.detalles_movimiento_inventario (cantidad, movimiento, posicion, partida_transferencia)
    OUTPUT 'B27', 3, 'trSalida', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (2, (SELECT id FROM @carga WHERE tabla = 'B26' AND escenario = 3 AND registro = 'trSalida'), (SELECT id FROM @carga WHERE tabla = 'B24' AND escenario = 3 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'B32' AND escenario = 3 AND registro = 'main'));

    -- B26 movimientos_inventario
    INSERT INTO dbo.movimientos_inventario (contabilizado_en, transferencia, etapa_transferencia, referencia_confirmacion)
    OUTPUT 'B26', 3, 'trEntrada', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'2026-03-16T11:00:00+00:00', (SELECT id FROM @carga WHERE tabla = 'B31' AND escenario = 3 AND registro = 'main'), N'RECEPCION', N'CARGA-TR-R-3');

    -- B27 detalles_movimiento_inventario
    INSERT INTO dbo.detalles_movimiento_inventario (cantidad, movimiento, posicion, tramo_salida)
    OUTPUT 'B27', 3, 'trEntrada', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (2, (SELECT id FROM @carga WHERE tabla = 'B26' AND escenario = 3 AND registro = 'trEntrada'), (SELECT id FROM @carga WHERE tabla = 'B24' AND escenario = 3 AND registro = 'destino'), (SELECT id FROM @carga WHERE tabla = 'B27' AND escenario = 3 AND registro = 'trSalida'));

    -- B44 mermas_inventario
    INSERT INTO dbo.mermas_inventario (aprobacion, confirmada_en)
    OUTPUT 'B44', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C44' AND escenario = 3 AND registro = 'main'), N'2026-03-21T12:00:00+00:00');

    -- B26 movimientos_inventario
    INSERT INTO dbo.movimientos_inventario (contabilizado_en, envio)
    OUTPUT 'B26', 4, 'web', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'2026-04-11T13:00:00+00:00', (SELECT id FROM @carga WHERE tabla = 'B33' AND escenario = 4 AND registro = 'main'));

    -- B27 detalles_movimiento_inventario
    INSERT INTO dbo.detalles_movimiento_inventario (cantidad, asignacion, detalle_reserva)
    OUTPUT 'B27', 4, 'web', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (2, (SELECT id FROM @carga WHERE tabla = 'B50' AND escenario = 4 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'A37' AND escenario = 4 AND registro = 'main'));

    -- B26 movimientos_inventario
    INSERT INTO dbo.movimientos_inventario (contabilizado_en, transferencia, etapa_transferencia, referencia_confirmacion)
    OUTPUT 'B26', 4, 'trSalida', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'2026-04-15T10:00:00+00:00', (SELECT id FROM @carga WHERE tabla = 'B31' AND escenario = 4 AND registro = 'main'), N'DESPACHO', N'CARGA-TR-S-4');

    -- B27 detalles_movimiento_inventario
    INSERT INTO dbo.detalles_movimiento_inventario (cantidad, movimiento, posicion, partida_transferencia)
    OUTPUT 'B27', 4, 'trSalida', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (2, (SELECT id FROM @carga WHERE tabla = 'B26' AND escenario = 4 AND registro = 'trSalida'), (SELECT id FROM @carga WHERE tabla = 'B24' AND escenario = 4 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'B32' AND escenario = 4 AND registro = 'main'));

    -- B26 movimientos_inventario
    INSERT INTO dbo.movimientos_inventario (contabilizado_en, transferencia, etapa_transferencia, referencia_confirmacion)
    OUTPUT 'B26', 4, 'trEntrada', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'2026-04-16T11:00:00+00:00', (SELECT id FROM @carga WHERE tabla = 'B31' AND escenario = 4 AND registro = 'main'), N'RECEPCION', N'CARGA-TR-R-4');

    -- B27 detalles_movimiento_inventario
    INSERT INTO dbo.detalles_movimiento_inventario (cantidad, movimiento, posicion, tramo_salida)
    OUTPUT 'B27', 4, 'trEntrada', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (2, (SELECT id FROM @carga WHERE tabla = 'B26' AND escenario = 4 AND registro = 'trEntrada'), (SELECT id FROM @carga WHERE tabla = 'B24' AND escenario = 4 AND registro = 'destino'), (SELECT id FROM @carga WHERE tabla = 'B27' AND escenario = 4 AND registro = 'trSalida'));

    -- B44 mermas_inventario
    INSERT INTO dbo.mermas_inventario (aprobacion, confirmada_en)
    OUTPUT 'B44', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C44' AND escenario = 4 AND registro = 'main'), N'2026-04-21T12:00:00+00:00');

    -- B26 movimientos_inventario
    INSERT INTO dbo.movimientos_inventario (contabilizado_en, envio)
    OUTPUT 'B26', 5, 'web', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'2026-05-11T13:00:00+00:00', (SELECT id FROM @carga WHERE tabla = 'B33' AND escenario = 5 AND registro = 'main'));

    -- B27 detalles_movimiento_inventario
    INSERT INTO dbo.detalles_movimiento_inventario (cantidad, asignacion, detalle_reserva)
    OUTPUT 'B27', 5, 'web', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (2, (SELECT id FROM @carga WHERE tabla = 'B50' AND escenario = 5 AND registro = 'main'), (SELECT id FROM @carga WHERE tabla = 'A37' AND escenario = 5 AND registro = 'main'));

    -- B44 mermas_inventario
    INSERT INTO dbo.mermas_inventario (aprobacion, confirmada_en)
    OUTPUT 'B44', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'C44' AND escenario = 5 AND registro = 'main'), N'2026-05-21T12:00:00+00:00');

    -- B30 ajustes_inventario
    INSERT INTO dbo.ajustes_inventario (merma, confirmada_en)
    OUTPUT 'B30', 1, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B44' AND escenario = 1 AND registro = 'main'), N'2026-01-21T12:00:00+00:00');
    INSERT INTO dbo.ajustes_inventario (merma, confirmada_en)
    OUTPUT 'B30', 2, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B44' AND escenario = 2 AND registro = 'main'), N'2026-02-21T12:00:00+00:00');
    INSERT INTO dbo.ajustes_inventario (merma, confirmada_en)
    OUTPUT 'B30', 3, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B44' AND escenario = 3 AND registro = 'main'), N'2026-03-21T12:00:00+00:00');
    INSERT INTO dbo.ajustes_inventario (merma, confirmada_en)
    OUTPUT 'B30', 4, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B44' AND escenario = 4 AND registro = 'main'), N'2026-04-21T12:00:00+00:00');
    INSERT INTO dbo.ajustes_inventario (merma, confirmada_en)
    OUTPUT 'B30', 5, 'main', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B44' AND escenario = 5 AND registro = 'main'), N'2026-05-21T12:00:00+00:00');

    -- B26 movimientos_inventario
    INSERT INTO dbo.movimientos_inventario (contabilizado_en, ajuste)
    OUTPUT 'B26', 1, 'merma', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'2026-01-21T12:00:00+00:00', (SELECT id FROM @carga WHERE tabla = 'B30' AND escenario = 1 AND registro = 'main'));

    -- B27 detalles_movimiento_inventario
    INSERT INTO dbo.detalles_movimiento_inventario (movimiento)
    OUTPUT 'B27', 1, 'merma', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B26' AND escenario = 1 AND registro = 'merma'));

    -- B26 movimientos_inventario
    INSERT INTO dbo.movimientos_inventario (contabilizado_en, ajuste)
    OUTPUT 'B26', 2, 'merma', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'2026-02-21T12:00:00+00:00', (SELECT id FROM @carga WHERE tabla = 'B30' AND escenario = 2 AND registro = 'main'));

    -- B27 detalles_movimiento_inventario
    INSERT INTO dbo.detalles_movimiento_inventario (movimiento)
    OUTPUT 'B27', 2, 'merma', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B26' AND escenario = 2 AND registro = 'merma'));

    -- B26 movimientos_inventario
    INSERT INTO dbo.movimientos_inventario (contabilizado_en, ajuste)
    OUTPUT 'B26', 3, 'merma', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'2026-03-21T12:00:00+00:00', (SELECT id FROM @carga WHERE tabla = 'B30' AND escenario = 3 AND registro = 'main'));

    -- B27 detalles_movimiento_inventario
    INSERT INTO dbo.detalles_movimiento_inventario (movimiento)
    OUTPUT 'B27', 3, 'merma', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B26' AND escenario = 3 AND registro = 'merma'));

    -- B26 movimientos_inventario
    INSERT INTO dbo.movimientos_inventario (contabilizado_en, ajuste)
    OUTPUT 'B26', 4, 'merma', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'2026-04-21T12:00:00+00:00', (SELECT id FROM @carga WHERE tabla = 'B30' AND escenario = 4 AND registro = 'main'));

    -- B27 detalles_movimiento_inventario
    INSERT INTO dbo.detalles_movimiento_inventario (movimiento)
    OUTPUT 'B27', 4, 'merma', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B26' AND escenario = 4 AND registro = 'merma'));

    -- B26 movimientos_inventario
    INSERT INTO dbo.movimientos_inventario (contabilizado_en, ajuste)
    OUTPUT 'B26', 5, 'merma', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES (N'2026-05-21T12:00:00+00:00', (SELECT id FROM @carga WHERE tabla = 'B30' AND escenario = 5 AND registro = 'main'));

    -- B27 detalles_movimiento_inventario
    INSERT INTO dbo.detalles_movimiento_inventario (movimiento)
    OUTPUT 'B27', 5, 'merma', inserted.id INTO @carga (tabla, escenario, registro, id)
    VALUES ((SELECT id FROM @carga WHERE tabla = 'B26' AND escenario = 5 AND registro = 'merma'));

    IF (SELECT COUNT(DISTINCT tabla) FROM @carga) <> 150
        OR (SELECT COUNT(*) FROM @carga) <> 907
        OR EXISTS (SELECT 1 FROM @carga GROUP BY tabla HAVING COUNT(*) < 5)
        THROW 51042, 'La carga no cubre las 150 tablas', 1;

    COMMIT TRANSACTION;
    SELECT tabla AS id_tabla, COUNT(*) AS filas_insertadas FROM @carga GROUP BY tabla ORDER BY tabla;
    PRINT 'Carga completa: 907 filas distribuidas en 150 tablas';
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;
