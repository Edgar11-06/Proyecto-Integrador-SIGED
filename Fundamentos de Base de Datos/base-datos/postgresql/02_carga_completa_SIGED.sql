-- Carga académica completa: 907 filas en 150 tablas. Ejecutar una vez en una base de pruebas.
-- Catálogo real. Precios MXN, proveedores, identidades, fechas y operaciones simulados.
-- Ejecutar después de 01_esquema_SIGED.sql, o tras migrar la auditoría en el esquema indicado.
-- Esta carga es alternativa a 02_muestra_SIGED.sql. Verifica su propio resultado antes de confirmar.
BEGIN;
DO $inicio$
BEGIN
    IF EXISTS (SELECT 1 FROM siged.clientes WHERE codigo LIKE 'CARGA-CLI-%') THEN
        RAISE EXCEPTION 'Esta carga ya se aplicó en la base';
    END IF;
END;
$inicio$;
CREATE TEMP TABLE carga_ids (
    tabla char(3) NOT NULL,
    escenario smallint NOT NULL,
    registro varchar(30) NOT NULL,
    id bigint NOT NULL,
    PRIMARY KEY (tabla, escenario, registro)
) ON COMMIT DROP;


-- A01 clientes
WITH fila AS (
    INSERT INTO siged.clientes (codigo, nombre, registrado) VALUES ('CARGA-CLI-1', 'Nora Alcázar', '2026-01-01T09:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A01', 1, 'main', id FROM fila;

-- A02 direcciones_cliente
WITH fila AS (
    INSERT INTO siged.direcciones_cliente (cliente, alias, linea_1, localidad, codigo_postal, referencia) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A01' AND escenario = 1 AND registro = 'main'), 'DOMICILIO', 'Calle de las Jacarandas 101 (simulada)', 'Monclova', '25700', 'Dirección simulada para pruebas') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A02', 1, 'main', id FROM fila;

-- A03 contactos_cliente
WITH fila AS (
    INSERT INTO siged.contactos_cliente (cliente, tipo, valor, verificado_en) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A01' AND escenario = 1 AND registro = 'main'), 'CORREO', 'cliente.1@siged.example', '2026-01-01T10:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A03', 1, 'main', id FROM fila;

-- A04 segmentos_cliente
WITH fila AS (
    INSERT INTO siged.segmentos_cliente (codigo, descripcion) VALUES ('CARGA-SEG-1', 'Tecnología móvil') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A04', 1, 'main', id FROM fila;

-- A05 clientes_segmentos
WITH fila AS (
    INSERT INTO siged.clientes_segmentos (cliente, segmento, desde) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A01' AND escenario = 1 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'A04' AND escenario = 1 AND registro = 'main'), '2026-01-01T11:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A05', 1, 'main', id FROM fila;

-- A07 consentimientos_cliente
WITH fila AS (
    INSERT INTO siged.consentimientos_cliente (cliente, finalidad, decision, otorgado_en, version_aviso) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A01' AND escenario = 1 AND registro = 'main'), 'AVISOS_PEDIDO', 'OTORGA', '2026-01-01T10:00:00+00:00', 'AVISO-SIMULADO-V1') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A07', 1, 'main', id FROM fila;

-- A08 solicitudes_datos_personales
WITH fila AS (
    INSERT INTO siged.solicitudes_datos_personales (cliente, folio, tipo, recibida_en, estado) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A01' AND escenario = 1 AND registro = 'main'), 'CARGA-ARCO-1', 'ACCESO', '2026-01-24T12:00:00+00:00', 'RECIBIDA') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A08', 1, 'main', id FROM fila;

-- A10 preferencias_cliente
WITH fila AS (
    INSERT INTO siged.preferencias_cliente (cliente, ambito, habilitada, actualizada_en) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A01' AND escenario = 1 AND registro = 'main'), 'AVISOS_PEDIDO', TRUE, '2026-01-01T11:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A10', 1, 'main', id FROM fila;

-- A13 marcas
WITH fila AS (
    INSERT INTO siged.marcas (codigo, nombre) VALUES ('CAT-APPLE', 'Apple') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A13', 1, 'main', id FROM fila;

-- A14 categorias_producto
WITH fila AS (
    INSERT INTO siged.categorias_producto (codigo, nombre) VALUES ('CAT-DEP-1', 'Celulares') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A14', 1, 'main', id FROM fila;

-- A15 atributos_producto
WITH fila AS (
    INSERT INTO siged.atributos_producto (codigo, nombre) VALUES ('CAT-COLOR-1', 'Color — Celulares') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A15', 1, 'main', id FROM fila;

-- A16 valores_atributo
WITH fila AS (
    INSERT INTO siged.valores_atributo (atributo, codigo, etiqueta) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A15' AND escenario = 1 AND registro = 'main'), 'NEGRO', 'Negro') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A16', 1, 'main', id FROM fila;

-- A19 listas_precio
WITH fila AS (
    INSERT INTO siged.listas_precio (codigo, nombre, moneda, activa) VALUES ('CARGA-PUBLICO-1', 'Precio público Celulares', 'MXN', TRUE) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A19', 1, 'main', id FROM fila;

-- A26 metodos_pago
WITH fila AS (
    INSERT INTO siged.metodos_pago (codigo, descripcion) VALUES ('CARGA-EFECTIVO', 'Efectivo') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A26', 1, 'main', id FROM fila;

-- A33 pedidos_online
WITH fila AS (
    INSERT INTO siged.pedidos_online (cliente, folio, creado_en, destino_linea, destino_localidad, destino_cp) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A01' AND escenario = 1 AND registro = 'main'), 'CARGA-PED-1', '2026-01-11T10:00:00+00:00', 'Calle de las Jacarandas 101 (simulada)', 'Monclova', '25700') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A33', 1, 'main', id FROM fila;

-- A36 reservas_producto
WITH fila AS (
    INSERT INTO siged.reservas_producto (pedido, creada_en, vence_en) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A33' AND escenario = 1 AND registro = 'main'), '2026-01-11T10:00:00+00:00', '2026-01-11T15:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A36', 1, 'main', id FROM fila;

-- A41 promociones
WITH fila AS (
    INSERT INTO siged.promociones (codigo, nombre, vigente_desde, vigente_hasta) VALUES ('CARGA-PROMO-1', 'Promoción de Celulares', '2026-01-08T12:00:00+00:00', '2026-01-12T12:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A41', 1, 'main', id FROM fila;

-- A42 reglas_promocion
WITH fila AS (
    INSERT INTO siged.reglas_promocion (promocion, numero_regla, tipo, umbral) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A41' AND escenario = 1 AND registro = 'main'), 1, 'DESCUENTO_FIJO', 100) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A42', 1, 'main', id FROM fila;

-- A44 cupones
WITH fila AS (
    INSERT INTO siged.cupones (promocion, codigo, limite_usos, emitido_en) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A41' AND escenario = 1 AND registro = 'main'), 'CARGA-CUPON-1', 50, '2026-01-08T09:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A44', 1, 'main', id FROM fila;

-- A49 programas_fidelizacion
WITH fila AS (
    INSERT INTO siged.programas_fidelizacion (codigo, nombre, activo) VALUES ('CARGA-FID-1', 'Club Celulares', TRUE) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A49', 1, 'main', id FROM fila;

-- A01 clientes
WITH fila AS (
    INSERT INTO siged.clientes (codigo, nombre, registrado) VALUES ('CARGA-CLI-2', 'Mateo Beltrán', '2026-02-01T09:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A01', 2, 'main', id FROM fila;

-- A02 direcciones_cliente
WITH fila AS (
    INSERT INTO siged.direcciones_cliente (cliente, alias, linea_1, localidad, codigo_postal, referencia) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A01' AND escenario = 2 AND registro = 'main'), 'DOMICILIO', 'Calle de las Jacarandas 102 (simulada)', 'Saltillo', '25000', 'Dirección simulada para pruebas') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A02', 2, 'main', id FROM fila;

-- A03 contactos_cliente
WITH fila AS (
    INSERT INTO siged.contactos_cliente (cliente, tipo, valor, verificado_en) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A01' AND escenario = 2 AND registro = 'main'), 'CORREO', 'cliente.2@siged.example', '2026-02-01T10:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A03', 2, 'main', id FROM fila;

-- A04 segmentos_cliente
WITH fila AS (
    INSERT INTO siged.segmentos_cliente (codigo, descripcion) VALUES ('CARGA-SEG-2', 'Productividad') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A04', 2, 'main', id FROM fila;

-- A05 clientes_segmentos
WITH fila AS (
    INSERT INTO siged.clientes_segmentos (cliente, segmento, desde) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A01' AND escenario = 2 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'A04' AND escenario = 2 AND registro = 'main'), '2026-02-01T11:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A05', 2, 'main', id FROM fila;

-- A07 consentimientos_cliente
WITH fila AS (
    INSERT INTO siged.consentimientos_cliente (cliente, finalidad, decision, otorgado_en, version_aviso) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A01' AND escenario = 2 AND registro = 'main'), 'AVISOS_PEDIDO', 'OTORGA', '2026-02-01T10:00:00+00:00', 'AVISO-SIMULADO-V1') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A07', 2, 'main', id FROM fila;

-- A08 solicitudes_datos_personales
WITH fila AS (
    INSERT INTO siged.solicitudes_datos_personales (cliente, folio, tipo, recibida_en, estado) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A01' AND escenario = 2 AND registro = 'main'), 'CARGA-ARCO-2', 'ACCESO', '2026-02-24T12:00:00+00:00', 'RECIBIDA') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A08', 2, 'main', id FROM fila;

-- A10 preferencias_cliente
WITH fila AS (
    INSERT INTO siged.preferencias_cliente (cliente, ambito, habilitada, actualizada_en) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A01' AND escenario = 2 AND registro = 'main'), 'AVISOS_PEDIDO', TRUE, '2026-02-01T11:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A10', 2, 'main', id FROM fila;

-- A13 marcas
WITH fila AS (
    INSERT INTO siged.marcas (codigo, nombre) VALUES ('CAT-SAMSUNG', 'Samsung') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A13', 2, 'main', id FROM fila;

-- A14 categorias_producto
WITH fila AS (
    INSERT INTO siged.categorias_producto (codigo, nombre) VALUES ('CAT-DEP-2', 'Tabletas') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A14', 2, 'main', id FROM fila;

-- A15 atributos_producto
WITH fila AS (
    INSERT INTO siged.atributos_producto (codigo, nombre) VALUES ('CAT-COLOR-2', 'Color — Tabletas') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A15', 2, 'main', id FROM fila;

-- A16 valores_atributo
WITH fila AS (
    INSERT INTO siged.valores_atributo (atributo, codigo, etiqueta) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A15' AND escenario = 2 AND registro = 'main'), 'GRIS', 'Gris') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A16', 2, 'main', id FROM fila;

-- A19 listas_precio
WITH fila AS (
    INSERT INTO siged.listas_precio (codigo, nombre, moneda, activa) VALUES ('CARGA-PUBLICO-2', 'Precio público Tabletas', 'MXN', TRUE) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A19', 2, 'main', id FROM fila;

-- A26 metodos_pago
WITH fila AS (
    INSERT INTO siged.metodos_pago (codigo, descripcion) VALUES ('CARGA-TARJETA-SIM', 'Tarjeta simulada') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A26', 2, 'main', id FROM fila;

-- A33 pedidos_online
WITH fila AS (
    INSERT INTO siged.pedidos_online (cliente, folio, creado_en, destino_linea, destino_localidad, destino_cp) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A01' AND escenario = 2 AND registro = 'main'), 'CARGA-PED-2', '2026-02-11T10:00:00+00:00', 'Calle de las Jacarandas 102 (simulada)', 'Saltillo', '25000') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A33', 2, 'main', id FROM fila;

-- A36 reservas_producto
WITH fila AS (
    INSERT INTO siged.reservas_producto (pedido, creada_en, vence_en) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A33' AND escenario = 2 AND registro = 'main'), '2026-02-11T10:00:00+00:00', '2026-02-11T15:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A36', 2, 'main', id FROM fila;

-- A38 transacciones_pago
WITH fila AS (
    INSERT INTO siged.transacciones_pago (pedido, metodo, origen, referencia, tipo, resultado, ocurrido_en, importe) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A33' AND escenario = 2 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'A26' AND escenario = 2 AND registro = 'main'), 'PASARELA-SIMULADA', 'CARGA-CAPTURA-2', 'CAPTURA', 'APROBADA', '2026-02-11T11:00:00+00:00', 45998) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A38', 2, 'main', id FROM fila;

-- A41 promociones
WITH fila AS (
    INSERT INTO siged.promociones (codigo, nombre, vigente_desde, vigente_hasta) VALUES ('CARGA-PROMO-2', 'Promoción de Tabletas', '2026-02-08T12:00:00+00:00', '2026-02-12T12:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A41', 2, 'main', id FROM fila;

-- A42 reglas_promocion
WITH fila AS (
    INSERT INTO siged.reglas_promocion (promocion, numero_regla, tipo, umbral) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A41' AND escenario = 2 AND registro = 'main'), 1, 'DESCUENTO_FIJO', 100) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A42', 2, 'main', id FROM fila;

-- A44 cupones
WITH fila AS (
    INSERT INTO siged.cupones (promocion, codigo, limite_usos, emitido_en) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A41' AND escenario = 2 AND registro = 'main'), 'CARGA-CUPON-2', 50, '2026-02-08T09:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A44', 2, 'main', id FROM fila;

-- A49 programas_fidelizacion
WITH fila AS (
    INSERT INTO siged.programas_fidelizacion (codigo, nombre, activo) VALUES ('CARGA-FID-2', 'Club Tabletas', TRUE) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A49', 2, 'main', id FROM fila;

-- A01 clientes
WITH fila AS (
    INSERT INTO siged.clientes (codigo, nombre, registrado) VALUES ('CARGA-CLI-3', 'Lucía Carranza', '2026-03-01T09:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A01', 3, 'main', id FROM fila;

-- A02 direcciones_cliente
WITH fila AS (
    INSERT INTO siged.direcciones_cliente (cliente, alias, linea_1, localidad, codigo_postal, referencia) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A01' AND escenario = 3 AND registro = 'main'), 'DOMICILIO', 'Calle de las Jacarandas 103 (simulada)', 'Torreón', '27000', 'Dirección simulada para pruebas') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A02', 3, 'main', id FROM fila;

-- A03 contactos_cliente
WITH fila AS (
    INSERT INTO siged.contactos_cliente (cliente, tipo, valor, verificado_en) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A01' AND escenario = 3 AND registro = 'main'), 'CORREO', 'cliente.3@siged.example', '2026-03-01T10:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A03', 3, 'main', id FROM fila;

-- A04 segmentos_cliente
WITH fila AS (
    INSERT INTO siged.segmentos_cliente (codigo, descripcion) VALUES ('CARGA-SEG-3', 'Audio personal') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A04', 3, 'main', id FROM fila;

-- A05 clientes_segmentos
WITH fila AS (
    INSERT INTO siged.clientes_segmentos (cliente, segmento, desde) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A01' AND escenario = 3 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'A04' AND escenario = 3 AND registro = 'main'), '2026-03-01T11:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A05', 3, 'main', id FROM fila;

-- A07 consentimientos_cliente
WITH fila AS (
    INSERT INTO siged.consentimientos_cliente (cliente, finalidad, decision, otorgado_en, version_aviso) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A01' AND escenario = 3 AND registro = 'main'), 'AVISOS_PEDIDO', 'OTORGA', '2026-03-01T10:00:00+00:00', 'AVISO-SIMULADO-V1') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A07', 3, 'main', id FROM fila;

-- A08 solicitudes_datos_personales
WITH fila AS (
    INSERT INTO siged.solicitudes_datos_personales (cliente, folio, tipo, recibida_en, estado) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A01' AND escenario = 3 AND registro = 'main'), 'CARGA-ARCO-3', 'ACCESO', '2026-03-24T12:00:00+00:00', 'RECIBIDA') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A08', 3, 'main', id FROM fila;

-- A09 metodos_pago_cliente
WITH fila AS (
    INSERT INTO siged.metodos_pago_cliente (cliente, metodo, emisor, token_protegido, registrado_en) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A01' AND escenario = 3 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'A26' AND escenario = 2 AND registro = 'main'), 'PASARELA-SIMULADA', decode('44454D4F5F544F4B454E5F3030', 'hex'), '2026-03-01T11:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A09', 3, 'main', id FROM fila;

-- A10 preferencias_cliente
WITH fila AS (
    INSERT INTO siged.preferencias_cliente (cliente, ambito, habilitada, actualizada_en) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A01' AND escenario = 3 AND registro = 'main'), 'AVISOS_PEDIDO', TRUE, '2026-03-01T11:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A10', 3, 'main', id FROM fila;

-- A13 marcas
WITH fila AS (
    INSERT INTO siged.marcas (codigo, nombre) VALUES ('CAT-SONY', 'Sony') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A13', 3, 'main', id FROM fila;

-- A14 categorias_producto
WITH fila AS (
    INSERT INTO siged.categorias_producto (codigo, nombre) VALUES ('CAT-DEP-3', 'Audio') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A14', 3, 'main', id FROM fila;

-- A15 atributos_producto
WITH fila AS (
    INSERT INTO siged.atributos_producto (codigo, nombre) VALUES ('CAT-COLOR-3', 'Color — Audio') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A15', 3, 'main', id FROM fila;

-- A16 valores_atributo
WITH fila AS (
    INSERT INTO siged.valores_atributo (atributo, codigo, etiqueta) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A15' AND escenario = 3 AND registro = 'main'), 'NEGRO', 'Negro') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A16', 3, 'main', id FROM fila;

-- A19 listas_precio
WITH fila AS (
    INSERT INTO siged.listas_precio (codigo, nombre, moneda, activa) VALUES ('CARGA-PUBLICO-3', 'Precio público Audio', 'MXN', TRUE) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A19', 3, 'main', id FROM fila;

-- A26 metodos_pago
WITH fila AS (
    INSERT INTO siged.metodos_pago (codigo, descripcion) VALUES ('CARGA-TRANSFERENCIA', 'Transferencia simulada') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A26', 3, 'main', id FROM fila;

-- A33 pedidos_online
WITH fila AS (
    INSERT INTO siged.pedidos_online (cliente, folio, creado_en, destino_linea, destino_localidad, destino_cp) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A01' AND escenario = 3 AND registro = 'main'), 'CARGA-PED-3', '2026-03-11T10:00:00+00:00', 'Calle de las Jacarandas 103 (simulada)', 'Torreón', '27000') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A33', 3, 'main', id FROM fila;

-- A36 reservas_producto
WITH fila AS (
    INSERT INTO siged.reservas_producto (pedido, creada_en, vence_en) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A33' AND escenario = 3 AND registro = 'main'), '2026-03-11T10:00:00+00:00', '2026-03-11T15:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A36', 3, 'main', id FROM fila;

-- A38 transacciones_pago
WITH fila AS (
    INSERT INTO siged.transacciones_pago (pedido, metodo, origen, referencia, tipo, resultado, ocurrido_en, importe) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A33' AND escenario = 3 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'A26' AND escenario = 2 AND registro = 'main'), 'PASARELA-SIMULADA', 'CARGA-CAPTURA-3', 'CAPTURA', 'APROBADA', '2026-03-11T11:00:00+00:00', 10998) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A38', 3, 'main', id FROM fila;

-- A41 promociones
WITH fila AS (
    INSERT INTO siged.promociones (codigo, nombre, vigente_desde, vigente_hasta) VALUES ('CARGA-PROMO-3', 'Promoción de Audio', '2026-03-08T12:00:00+00:00', '2026-03-12T12:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A41', 3, 'main', id FROM fila;

-- A42 reglas_promocion
WITH fila AS (
    INSERT INTO siged.reglas_promocion (promocion, numero_regla, tipo, umbral) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A41' AND escenario = 3 AND registro = 'main'), 1, 'DESCUENTO_FIJO', 100) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A42', 3, 'main', id FROM fila;

-- A44 cupones
WITH fila AS (
    INSERT INTO siged.cupones (promocion, codigo, limite_usos, emitido_en) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A41' AND escenario = 3 AND registro = 'main'), 'CARGA-CUPON-3', 50, '2026-03-08T09:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A44', 3, 'main', id FROM fila;

-- A49 programas_fidelizacion
WITH fila AS (
    INSERT INTO siged.programas_fidelizacion (codigo, nombre, activo) VALUES ('CARGA-FID-3', 'Club Audio', TRUE) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A49', 3, 'main', id FROM fila;

-- A01 clientes
WITH fila AS (
    INSERT INTO siged.clientes (codigo, nombre, registrado) VALUES ('CARGA-CLI-4', 'Iván Duarte', '2026-04-01T09:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A01', 4, 'main', id FROM fila;

-- A02 direcciones_cliente
WITH fila AS (
    INSERT INTO siged.direcciones_cliente (cliente, alias, linea_1, localidad, codigo_postal, referencia) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A01' AND escenario = 4 AND registro = 'main'), 'DOMICILIO', 'Calle de las Jacarandas 104 (simulada)', 'Piedras Negras', '26000', 'Dirección simulada para pruebas') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A02', 4, 'main', id FROM fila;

-- A03 contactos_cliente
WITH fila AS (
    INSERT INTO siged.contactos_cliente (cliente, tipo, valor, verificado_en) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A01' AND escenario = 4 AND registro = 'main'), 'CORREO', 'cliente.4@siged.example', '2026-04-01T10:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A03', 4, 'main', id FROM fila;

-- A04 segmentos_cliente
WITH fila AS (
    INSERT INTO siged.segmentos_cliente (codigo, descripcion) VALUES ('CARGA-SEG-4', 'Videojuegos') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A04', 4, 'main', id FROM fila;

-- A05 clientes_segmentos
WITH fila AS (
    INSERT INTO siged.clientes_segmentos (cliente, segmento, desde) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A01' AND escenario = 4 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'A04' AND escenario = 4 AND registro = 'main'), '2026-04-01T11:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A05', 4, 'main', id FROM fila;

-- A07 consentimientos_cliente
WITH fila AS (
    INSERT INTO siged.consentimientos_cliente (cliente, finalidad, decision, otorgado_en, version_aviso) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A01' AND escenario = 4 AND registro = 'main'), 'AVISOS_PEDIDO', 'OTORGA', '2026-04-01T10:00:00+00:00', 'AVISO-SIMULADO-V1') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A07', 4, 'main', id FROM fila;

-- A08 solicitudes_datos_personales
WITH fila AS (
    INSERT INTO siged.solicitudes_datos_personales (cliente, folio, tipo, recibida_en, estado) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A01' AND escenario = 4 AND registro = 'main'), 'CARGA-ARCO-4', 'ACCESO', '2026-04-24T12:00:00+00:00', 'RECIBIDA') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A08', 4, 'main', id FROM fila;

-- A09 metodos_pago_cliente
WITH fila AS (
    INSERT INTO siged.metodos_pago_cliente (cliente, metodo, emisor, token_protegido, registrado_en) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A01' AND escenario = 4 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'A26' AND escenario = 2 AND registro = 'main'), 'PASARELA-SIMULADA', decode('44454D4F5F544F4B454E5F3040', 'hex'), '2026-04-01T11:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A09', 4, 'main', id FROM fila;

-- A10 preferencias_cliente
WITH fila AS (
    INSERT INTO siged.preferencias_cliente (cliente, ambito, habilitada, actualizada_en) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A01' AND escenario = 4 AND registro = 'main'), 'AVISOS_PEDIDO', TRUE, '2026-04-01T11:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A10', 4, 'main', id FROM fila;

-- A13 marcas
WITH fila AS (
    INSERT INTO siged.marcas (codigo, nombre) VALUES ('CAT-NINTENDO', 'Nintendo') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A13', 4, 'main', id FROM fila;

-- A14 categorias_producto
WITH fila AS (
    INSERT INTO siged.categorias_producto (codigo, nombre) VALUES ('CAT-DEP-4', 'Videojuegos') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A14', 4, 'main', id FROM fila;

-- A15 atributos_producto
WITH fila AS (
    INSERT INTO siged.atributos_producto (codigo, nombre) VALUES ('CAT-COLOR-4', 'Color — Videojuegos') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A15', 4, 'main', id FROM fila;

-- A16 valores_atributo
WITH fila AS (
    INSERT INTO siged.valores_atributo (atributo, codigo, etiqueta) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A15' AND escenario = 4 AND registro = 'main'), 'BLANCO', 'Blanco') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A16', 4, 'main', id FROM fila;

-- A19 listas_precio
WITH fila AS (
    INSERT INTO siged.listas_precio (codigo, nombre, moneda, activa) VALUES ('CARGA-PUBLICO-4', 'Precio público Videojuegos', 'MXN', TRUE) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A19', 4, 'main', id FROM fila;

-- A26 metodos_pago
WITH fila AS (
    INSERT INTO siged.metodos_pago (codigo, descripcion) VALUES ('CARGA-VALE', 'Vale de tienda') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A26', 4, 'main', id FROM fila;

-- A33 pedidos_online
WITH fila AS (
    INSERT INTO siged.pedidos_online (cliente, folio, creado_en, destino_linea, destino_localidad, destino_cp) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A01' AND escenario = 4 AND registro = 'main'), 'CARGA-PED-4', '2026-04-11T10:00:00+00:00', 'Calle de las Jacarandas 104 (simulada)', 'Piedras Negras', '26000') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A33', 4, 'main', id FROM fila;

-- A36 reservas_producto
WITH fila AS (
    INSERT INTO siged.reservas_producto (pedido, creada_en, vence_en) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A33' AND escenario = 4 AND registro = 'main'), '2026-04-11T10:00:00+00:00', '2026-04-11T15:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A36', 4, 'main', id FROM fila;

-- A38 transacciones_pago
WITH fila AS (
    INSERT INTO siged.transacciones_pago (pedido, metodo, origen, referencia, tipo, resultado, ocurrido_en, importe) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A33' AND escenario = 4 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'A26' AND escenario = 2 AND registro = 'main'), 'PASARELA-SIMULADA', 'CARGA-CAPTURA-4', 'CAPTURA', 'APROBADA', '2026-04-11T11:00:00+00:00', 12598) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A38', 4, 'main', id FROM fila;

-- A41 promociones
WITH fila AS (
    INSERT INTO siged.promociones (codigo, nombre, vigente_desde, vigente_hasta) VALUES ('CARGA-PROMO-4', 'Promoción de Videojuegos', '2026-04-08T12:00:00+00:00', '2026-04-12T12:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A41', 4, 'main', id FROM fila;

-- A42 reglas_promocion
WITH fila AS (
    INSERT INTO siged.reglas_promocion (promocion, numero_regla, tipo, umbral) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A41' AND escenario = 4 AND registro = 'main'), 1, 'DESCUENTO_FIJO', 100) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A42', 4, 'main', id FROM fila;

-- A44 cupones
WITH fila AS (
    INSERT INTO siged.cupones (promocion, codigo, limite_usos, emitido_en) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A41' AND escenario = 4 AND registro = 'main'), 'CARGA-CUPON-4', 50, '2026-04-08T09:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A44', 4, 'main', id FROM fila;

-- A49 programas_fidelizacion
WITH fila AS (
    INSERT INTO siged.programas_fidelizacion (codigo, nombre, activo) VALUES ('CARGA-FID-4', 'Club Videojuegos', TRUE) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A49', 4, 'main', id FROM fila;

-- A01 clientes
WITH fila AS (
    INSERT INTO siged.clientes (codigo, nombre, registrado) VALUES ('CARGA-CLI-5', 'Sofía Escamilla', '2026-05-01T09:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A01', 5, 'main', id FROM fila;

-- A02 direcciones_cliente
WITH fila AS (
    INSERT INTO siged.direcciones_cliente (cliente, alias, linea_1, localidad, codigo_postal, referencia) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A01' AND escenario = 5 AND registro = 'main'), 'DOMICILIO', 'Calle de las Jacarandas 105 (simulada)', 'Ramos Arizpe', '25900', 'Dirección simulada para pruebas') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A02', 5, 'main', id FROM fila;

-- A03 contactos_cliente
WITH fila AS (
    INSERT INTO siged.contactos_cliente (cliente, tipo, valor, verificado_en) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A01' AND escenario = 5 AND registro = 'main'), 'CORREO', 'cliente.5@siged.example', '2026-05-01T10:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A03', 5, 'main', id FROM fila;

-- A04 segmentos_cliente
WITH fila AS (
    INSERT INTO siged.segmentos_cliente (codigo, descripcion) VALUES ('CARGA-SEG-5', 'Accesorios de oficina') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A04', 5, 'main', id FROM fila;

-- A05 clientes_segmentos
WITH fila AS (
    INSERT INTO siged.clientes_segmentos (cliente, segmento, desde) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A01' AND escenario = 5 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'A04' AND escenario = 5 AND registro = 'main'), '2026-05-01T11:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A05', 5, 'main', id FROM fila;

-- A07 consentimientos_cliente
WITH fila AS (
    INSERT INTO siged.consentimientos_cliente (cliente, finalidad, decision, otorgado_en, version_aviso) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A01' AND escenario = 5 AND registro = 'main'), 'AVISOS_PEDIDO', 'OTORGA', '2026-05-01T10:00:00+00:00', 'AVISO-SIMULADO-V1') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A07', 5, 'main', id FROM fila;

-- A08 solicitudes_datos_personales
WITH fila AS (
    INSERT INTO siged.solicitudes_datos_personales (cliente, folio, tipo, recibida_en, estado) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A01' AND escenario = 5 AND registro = 'main'), 'CARGA-ARCO-5', 'ACCESO', '2026-05-24T12:00:00+00:00', 'RECIBIDA') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A08', 5, 'main', id FROM fila;

-- A09 metodos_pago_cliente
WITH fila AS (
    INSERT INTO siged.metodos_pago_cliente (cliente, metodo, emisor, token_protegido, registrado_en) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A01' AND escenario = 5 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'A26' AND escenario = 2 AND registro = 'main'), 'PASARELA-SIMULADA', decode('44454D4F5F544F4B454E5F3050', 'hex'), '2026-05-01T11:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A09', 5, 'main', id FROM fila;

-- A10 preferencias_cliente
WITH fila AS (
    INSERT INTO siged.preferencias_cliente (cliente, ambito, habilitada, actualizada_en) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A01' AND escenario = 5 AND registro = 'main'), 'AVISOS_PEDIDO', TRUE, '2026-05-01T11:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A10', 5, 'main', id FROM fila;

-- A13 marcas
WITH fila AS (
    INSERT INTO siged.marcas (codigo, nombre) VALUES ('CAT-LOGITECH', 'Logitech') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A13', 5, 'main', id FROM fila;

-- A14 categorias_producto
WITH fila AS (
    INSERT INTO siged.categorias_producto (codigo, nombre) VALUES ('CAT-DEP-5', 'Periféricos') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A14', 5, 'main', id FROM fila;

-- A15 atributos_producto
WITH fila AS (
    INSERT INTO siged.atributos_producto (codigo, nombre) VALUES ('CAT-COLOR-5', 'Color — Periféricos') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A15', 5, 'main', id FROM fila;

-- A16 valores_atributo
WITH fila AS (
    INSERT INTO siged.valores_atributo (atributo, codigo, etiqueta) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A15' AND escenario = 5 AND registro = 'main'), 'GRAFITO', 'Grafito') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A16', 5, 'main', id FROM fila;

-- A19 listas_precio
WITH fila AS (
    INSERT INTO siged.listas_precio (codigo, nombre, moneda, activa) VALUES ('CARGA-PUBLICO-5', 'Precio público Periféricos', 'MXN', TRUE) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A19', 5, 'main', id FROM fila;

-- A26 metodos_pago
WITH fila AS (
    INSERT INTO siged.metodos_pago (codigo, descripcion) VALUES ('CARGA-PUNTOS', 'Puntos de fidelidad') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A26', 5, 'main', id FROM fila;

-- A33 pedidos_online
WITH fila AS (
    INSERT INTO siged.pedidos_online (cliente, folio, creado_en, destino_linea, destino_localidad, destino_cp) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A01' AND escenario = 5 AND registro = 'main'), 'CARGA-PED-5', '2026-05-11T10:00:00+00:00', 'Calle de las Jacarandas 105 (simulada)', 'Ramos Arizpe', '25900') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A33', 5, 'main', id FROM fila;

-- A36 reservas_producto
WITH fila AS (
    INSERT INTO siged.reservas_producto (pedido, creada_en, vence_en) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A33' AND escenario = 5 AND registro = 'main'), '2026-05-11T10:00:00+00:00', '2026-05-11T15:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A36', 5, 'main', id FROM fila;

-- A38 transacciones_pago
WITH fila AS (
    INSERT INTO siged.transacciones_pago (pedido, metodo, origen, referencia, tipo, resultado, ocurrido_en, importe) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A33' AND escenario = 5 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'A26' AND escenario = 2 AND registro = 'main'), 'PASARELA-SIMULADA', 'CARGA-CAPTURA-5', 'CAPTURA', 'APROBADA', '2026-05-11T11:00:00+00:00', 3998) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A38', 5, 'main', id FROM fila;

-- A41 promociones
WITH fila AS (
    INSERT INTO siged.promociones (codigo, nombre, vigente_desde, vigente_hasta) VALUES ('CARGA-PROMO-5', 'Promoción de Periféricos', '2026-05-08T12:00:00+00:00', '2026-05-12T12:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A41', 5, 'main', id FROM fila;

-- A42 reglas_promocion
WITH fila AS (
    INSERT INTO siged.reglas_promocion (promocion, numero_regla, tipo, umbral) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A41' AND escenario = 5 AND registro = 'main'), 1, 'DESCUENTO_FIJO', 100) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A42', 5, 'main', id FROM fila;

-- A44 cupones
WITH fila AS (
    INSERT INTO siged.cupones (promocion, codigo, limite_usos, emitido_en) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A41' AND escenario = 5 AND registro = 'main'), 'CARGA-CUPON-5', 50, '2026-05-08T09:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A44', 5, 'main', id FROM fila;

-- A49 programas_fidelizacion
WITH fila AS (
    INSERT INTO siged.programas_fidelizacion (codigo, nombre, activo) VALUES ('CARGA-FID-5', 'Club Periféricos', TRUE) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A49', 5, 'main', id FROM fila;

-- B01 proveedores
WITH fila AS (
    INSERT INTO siged.proveedores (codigo, razon_social, activa) VALUES ('CARGA-PROV-1', 'Distribución Académica del Norte', TRUE) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B01', 1, 'main', id FROM fila;

-- B02 contactos_proveedor
WITH fila AS (
    INSERT INTO siged.contactos_proveedor (proveedor, nombre, medio, valor) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B01' AND escenario = 1 AND registro = 'main'), 'Mesa comercial de práctica', 'CORREO', 'proveedor.1@siged.example') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B02', 1, 'main', id FROM fila;

-- B03 direcciones_proveedor
WITH fila AS (
    INSERT INTO siged.direcciones_proveedor (proveedor, alias, domicilio, localidad, codigo_postal) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B01' AND escenario = 1 AND registro = 'main'), 'ALMACEN-ORIGEN', 'Avenida Industrial 201 (simulada)', 'Monclova', '25700') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B03', 1, 'main', id FROM fila;

-- B04 contratos_proveedor
WITH fila AS (
    INSERT INTO siged.contratos_proveedor (proveedor, folio, inicio, fin, estado) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B01' AND escenario = 1 AND registro = 'main'), 'CARGA-SUMIN-1', '2026-01-01', '2026-01-28', 'VIGENTE') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B04', 1, 'main', id FROM fila;

-- B06 cotizaciones_proveedor
WITH fila AS (
    INSERT INTO siged.cotizaciones_proveedor (proveedor, referencia, emitida_en, vence_en, moneda) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B01' AND escenario = 1 AND registro = 'main'), 'CARGA-COT-1', '2026-01-02T08:00:00+00:00', '2026-01-07T12:00:00+00:00', 'MXN') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B06', 1, 'main', id FROM fila;

-- B09 documentos_proveedor
WITH fila AS (
    INSERT INTO siged.documentos_proveedor (proveedor, referencia, tipo, emitido_el, recurso) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B01' AND escenario = 1 AND registro = 'main'), 'CARGA-FICHA-PROV-1', 'FICHA_SIMULADA', '2026-01-01', 'simulado://proveedor/1/ficha') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B09', 1, 'main', id FROM fila;

-- B10 condiciones_comerciales_proveedor
WITH fila AS (
    INSERT INTO siged.condiciones_comerciales_proveedor (contrato, tipo, desde, hasta, valor) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B04' AND escenario = 1 AND registro = 'main'), 'PLAZO_PAGO', '2026-01-01', '2026-01-28', '30 días naturales (simulado)') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B10', 1, 'main', id FROM fila;

-- B19 facturas_proveedor
WITH fila AS (
    INSERT INTO siged.facturas_proveedor (proveedor, referencia, tipo, moneda, emitido_el, vence_el, estado) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B01' AND escenario = 1 AND registro = 'main'), 'CARGA-FAC-1', 'FACTURA', 'MXN', '2026-01-06', '2026-02-06', 'LIBERADA') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B19', 1, 'main', id FROM fila;
WITH fila AS (
    INSERT INTO siged.facturas_proveedor (referencia, tipo, emitido_el, factura_original, estado) VALUES ('CARGA-NC-1', 'NOTA_CREDITO', '2026-01-18', (SELECT id FROM carga_ids WHERE tabla = 'B19' AND escenario = 1 AND registro = 'main'), 'APLICADA') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B19', 1, 'nota', id FROM fila;

-- B35 rutas_distribucion
WITH fila AS (
    INSERT INTO siged.rutas_distribucion (codigo, numero_edicion, nombre, activa) VALUES ('CARGA-RUTA-1', 1, 'Reparto urbano Monclova', TRUE) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B35', 1, 'main', id FROM fila;

-- B37 vehiculos
WITH fila AS (
    INSERT INTO siged.vehiculos (codigo, referencia_unidad, activa) VALUES ('CARGA-UNI-1', 'VEHICULO-SIMULADO-1', TRUE) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B37', 1, 'main', id FROM fila;

-- B45 devoluciones_proveedor
WITH fila AS (
    INSERT INTO siged.devoluciones_proveedor (proveedor, folio, confirmada_en, estado) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B01' AND escenario = 1 AND registro = 'main'), 'CARGA-RET-PROV-1', '2026-01-18T10:00:00+00:00', 'CONFIRMADA') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B45', 1, 'main', id FROM fila;

-- B01 proveedores
WITH fila AS (
    INSERT INTO siged.proveedores (codigo, razon_social, activa) VALUES ('CARGA-PROV-2', 'Integración Electrónica de Aula', TRUE) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B01', 2, 'main', id FROM fila;

-- B02 contactos_proveedor
WITH fila AS (
    INSERT INTO siged.contactos_proveedor (proveedor, nombre, medio, valor) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B01' AND escenario = 2 AND registro = 'main'), 'Mesa comercial de práctica', 'CORREO', 'proveedor.2@siged.example') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B02', 2, 'main', id FROM fila;

-- B03 direcciones_proveedor
WITH fila AS (
    INSERT INTO siged.direcciones_proveedor (proveedor, alias, domicilio, localidad, codigo_postal) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B01' AND escenario = 2 AND registro = 'main'), 'ALMACEN-ORIGEN', 'Avenida Industrial 202 (simulada)', 'Saltillo', '25000') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B03', 2, 'main', id FROM fila;

-- B04 contratos_proveedor
WITH fila AS (
    INSERT INTO siged.contratos_proveedor (proveedor, folio, inicio, fin, estado) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B01' AND escenario = 2 AND registro = 'main'), 'CARGA-SUMIN-2', '2026-02-01', '2026-02-28', 'VIGENTE') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B04', 2, 'main', id FROM fila;

-- B06 cotizaciones_proveedor
WITH fila AS (
    INSERT INTO siged.cotizaciones_proveedor (proveedor, referencia, emitida_en, vence_en, moneda) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B01' AND escenario = 2 AND registro = 'main'), 'CARGA-COT-2', '2026-02-02T08:00:00+00:00', '2026-02-07T12:00:00+00:00', 'MXN') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B06', 2, 'main', id FROM fila;

-- B09 documentos_proveedor
WITH fila AS (
    INSERT INTO siged.documentos_proveedor (proveedor, referencia, tipo, emitido_el, recurso) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B01' AND escenario = 2 AND registro = 'main'), 'CARGA-FICHA-PROV-2', 'FICHA_SIMULADA', '2026-02-01', 'simulado://proveedor/2/ficha') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B09', 2, 'main', id FROM fila;

-- B10 condiciones_comerciales_proveedor
WITH fila AS (
    INSERT INTO siged.condiciones_comerciales_proveedor (contrato, tipo, desde, hasta, valor) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B04' AND escenario = 2 AND registro = 'main'), 'PLAZO_PAGO', '2026-02-01', '2026-02-28', '30 días naturales (simulado)') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B10', 2, 'main', id FROM fila;

-- B19 facturas_proveedor
WITH fila AS (
    INSERT INTO siged.facturas_proveedor (proveedor, referencia, tipo, moneda, emitido_el, vence_el, estado) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B01' AND escenario = 2 AND registro = 'main'), 'CARGA-FAC-2', 'FACTURA', 'MXN', '2026-02-06', '2026-03-06', 'LIBERADA') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B19', 2, 'main', id FROM fila;
WITH fila AS (
    INSERT INTO siged.facturas_proveedor (referencia, tipo, emitido_el, factura_original, estado) VALUES ('CARGA-NC-2', 'NOTA_CREDITO', '2026-02-18', (SELECT id FROM carga_ids WHERE tabla = 'B19' AND escenario = 2 AND registro = 'main'), 'APLICADA') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B19', 2, 'nota', id FROM fila;

-- B35 rutas_distribucion
WITH fila AS (
    INSERT INTO siged.rutas_distribucion (codigo, numero_edicion, nombre, activa) VALUES ('CARGA-RUTA-2', 1, 'Reparto urbano Saltillo', TRUE) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B35', 2, 'main', id FROM fila;

-- B37 vehiculos
WITH fila AS (
    INSERT INTO siged.vehiculos (codigo, referencia_unidad, activa) VALUES ('CARGA-UNI-2', 'VEHICULO-SIMULADO-2', TRUE) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B37', 2, 'main', id FROM fila;

-- B45 devoluciones_proveedor
WITH fila AS (
    INSERT INTO siged.devoluciones_proveedor (proveedor, folio, confirmada_en, estado) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B01' AND escenario = 2 AND registro = 'main'), 'CARGA-RET-PROV-2', '2026-02-18T10:00:00+00:00', 'CONFIRMADA') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B45', 2, 'main', id FROM fila;

-- B01 proveedores
WITH fila AS (
    INSERT INTO siged.proveedores (codigo, razon_social, activa) VALUES ('CARGA-PROV-3', 'Suministros Sonoros de Práctica', TRUE) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B01', 3, 'main', id FROM fila;

-- B02 contactos_proveedor
WITH fila AS (
    INSERT INTO siged.contactos_proveedor (proveedor, nombre, medio, valor) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B01' AND escenario = 3 AND registro = 'main'), 'Mesa comercial de práctica', 'CORREO', 'proveedor.3@siged.example') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B02', 3, 'main', id FROM fila;

-- B03 direcciones_proveedor
WITH fila AS (
    INSERT INTO siged.direcciones_proveedor (proveedor, alias, domicilio, localidad, codigo_postal) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B01' AND escenario = 3 AND registro = 'main'), 'ALMACEN-ORIGEN', 'Avenida Industrial 203 (simulada)', 'Torreón', '27000') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B03', 3, 'main', id FROM fila;

-- B04 contratos_proveedor
WITH fila AS (
    INSERT INTO siged.contratos_proveedor (proveedor, folio, inicio, fin, estado) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B01' AND escenario = 3 AND registro = 'main'), 'CARGA-SUMIN-3', '2026-03-01', '2026-03-28', 'VIGENTE') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B04', 3, 'main', id FROM fila;

-- B06 cotizaciones_proveedor
WITH fila AS (
    INSERT INTO siged.cotizaciones_proveedor (proveedor, referencia, emitida_en, vence_en, moneda) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B01' AND escenario = 3 AND registro = 'main'), 'CARGA-COT-3', '2026-03-02T08:00:00+00:00', '2026-03-07T12:00:00+00:00', 'MXN') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B06', 3, 'main', id FROM fila;

-- B09 documentos_proveedor
WITH fila AS (
    INSERT INTO siged.documentos_proveedor (proveedor, referencia, tipo, emitido_el, recurso) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B01' AND escenario = 3 AND registro = 'main'), 'CARGA-FICHA-PROV-3', 'FICHA_SIMULADA', '2026-03-01', 'simulado://proveedor/3/ficha') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B09', 3, 'main', id FROM fila;

-- B10 condiciones_comerciales_proveedor
WITH fila AS (
    INSERT INTO siged.condiciones_comerciales_proveedor (contrato, tipo, desde, hasta, valor) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B04' AND escenario = 3 AND registro = 'main'), 'PLAZO_PAGO', '2026-03-01', '2026-03-28', '30 días naturales (simulado)') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B10', 3, 'main', id FROM fila;

-- B19 facturas_proveedor
WITH fila AS (
    INSERT INTO siged.facturas_proveedor (proveedor, referencia, tipo, moneda, emitido_el, vence_el, estado) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B01' AND escenario = 3 AND registro = 'main'), 'CARGA-FAC-3', 'FACTURA', 'MXN', '2026-03-06', '2026-04-06', 'LIBERADA') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B19', 3, 'main', id FROM fila;
WITH fila AS (
    INSERT INTO siged.facturas_proveedor (referencia, tipo, emitido_el, factura_original, estado) VALUES ('CARGA-NC-3', 'NOTA_CREDITO', '2026-03-18', (SELECT id FROM carga_ids WHERE tabla = 'B19' AND escenario = 3 AND registro = 'main'), 'APLICADA') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B19', 3, 'nota', id FROM fila;

-- B35 rutas_distribucion
WITH fila AS (
    INSERT INTO siged.rutas_distribucion (codigo, numero_edicion, nombre, activa) VALUES ('CARGA-RUTA-3', 1, 'Reparto urbano Torreón', TRUE) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B35', 3, 'main', id FROM fila;

-- B37 vehiculos
WITH fila AS (
    INSERT INTO siged.vehiculos (codigo, referencia_unidad, activa) VALUES ('CARGA-UNI-3', 'VEHICULO-SIMULADO-3', TRUE) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B37', 3, 'main', id FROM fila;

-- B45 devoluciones_proveedor
WITH fila AS (
    INSERT INTO siged.devoluciones_proveedor (proveedor, folio, confirmada_en, estado) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B01' AND escenario = 3 AND registro = 'main'), 'CARGA-RET-PROV-3', '2026-03-18T10:00:00+00:00', 'CONFIRMADA') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B45', 3, 'main', id FROM fila;

-- B01 proveedores
WITH fila AS (
    INSERT INTO siged.proveedores (codigo, razon_social, activa) VALUES ('CARGA-PROV-4', 'Mayorista de Videojuegos Simulado', TRUE) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B01', 4, 'main', id FROM fila;

-- B02 contactos_proveedor
WITH fila AS (
    INSERT INTO siged.contactos_proveedor (proveedor, nombre, medio, valor) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B01' AND escenario = 4 AND registro = 'main'), 'Mesa comercial de práctica', 'CORREO', 'proveedor.4@siged.example') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B02', 4, 'main', id FROM fila;

-- B03 direcciones_proveedor
WITH fila AS (
    INSERT INTO siged.direcciones_proveedor (proveedor, alias, domicilio, localidad, codigo_postal) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B01' AND escenario = 4 AND registro = 'main'), 'ALMACEN-ORIGEN', 'Avenida Industrial 204 (simulada)', 'Piedras Negras', '26000') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B03', 4, 'main', id FROM fila;

-- B04 contratos_proveedor
WITH fila AS (
    INSERT INTO siged.contratos_proveedor (proveedor, folio, inicio, fin, estado) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B01' AND escenario = 4 AND registro = 'main'), 'CARGA-SUMIN-4', '2026-04-01', '2026-04-28', 'VIGENTE') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B04', 4, 'main', id FROM fila;

-- B06 cotizaciones_proveedor
WITH fila AS (
    INSERT INTO siged.cotizaciones_proveedor (proveedor, referencia, emitida_en, vence_en, moneda) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B01' AND escenario = 4 AND registro = 'main'), 'CARGA-COT-4', '2026-04-02T08:00:00+00:00', '2026-04-07T12:00:00+00:00', 'MXN') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B06', 4, 'main', id FROM fila;

-- B09 documentos_proveedor
WITH fila AS (
    INSERT INTO siged.documentos_proveedor (proveedor, referencia, tipo, emitido_el, recurso) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B01' AND escenario = 4 AND registro = 'main'), 'CARGA-FICHA-PROV-4', 'FICHA_SIMULADA', '2026-04-01', 'simulado://proveedor/4/ficha') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B09', 4, 'main', id FROM fila;

-- B10 condiciones_comerciales_proveedor
WITH fila AS (
    INSERT INTO siged.condiciones_comerciales_proveedor (contrato, tipo, desde, hasta, valor) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B04' AND escenario = 4 AND registro = 'main'), 'PLAZO_PAGO', '2026-04-01', '2026-04-28', '30 días naturales (simulado)') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B10', 4, 'main', id FROM fila;

-- B19 facturas_proveedor
WITH fila AS (
    INSERT INTO siged.facturas_proveedor (proveedor, referencia, tipo, moneda, emitido_el, vence_el, estado) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B01' AND escenario = 4 AND registro = 'main'), 'CARGA-FAC-4', 'FACTURA', 'MXN', '2026-04-06', '2026-05-06', 'LIBERADA') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B19', 4, 'main', id FROM fila;
WITH fila AS (
    INSERT INTO siged.facturas_proveedor (referencia, tipo, emitido_el, factura_original, estado) VALUES ('CARGA-NC-4', 'NOTA_CREDITO', '2026-04-18', (SELECT id FROM carga_ids WHERE tabla = 'B19' AND escenario = 4 AND registro = 'main'), 'APLICADA') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B19', 4, 'nota', id FROM fila;

-- B35 rutas_distribucion
WITH fila AS (
    INSERT INTO siged.rutas_distribucion (codigo, numero_edicion, nombre, activa) VALUES ('CARGA-RUTA-4', 1, 'Reparto urbano Piedras Negras', TRUE) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B35', 4, 'main', id FROM fila;

-- B37 vehiculos
WITH fila AS (
    INSERT INTO siged.vehiculos (codigo, referencia_unidad, activa) VALUES ('CARGA-UNI-4', 'VEHICULO-SIMULADO-4', TRUE) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B37', 4, 'main', id FROM fila;

-- B45 devoluciones_proveedor
WITH fila AS (
    INSERT INTO siged.devoluciones_proveedor (proveedor, folio, confirmada_en, estado) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B01' AND escenario = 4 AND registro = 'main'), 'CARGA-RET-PROV-4', '2026-04-18T10:00:00+00:00', 'CONFIRMADA') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B45', 4, 'main', id FROM fila;

-- B01 proveedores
WITH fila AS (
    INSERT INTO siged.proveedores (codigo, razon_social, activa) VALUES ('CARGA-PROV-5', 'Periféricos Escolares del Centro', TRUE) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B01', 5, 'main', id FROM fila;

-- B02 contactos_proveedor
WITH fila AS (
    INSERT INTO siged.contactos_proveedor (proveedor, nombre, medio, valor) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B01' AND escenario = 5 AND registro = 'main'), 'Mesa comercial de práctica', 'CORREO', 'proveedor.5@siged.example') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B02', 5, 'main', id FROM fila;

-- B03 direcciones_proveedor
WITH fila AS (
    INSERT INTO siged.direcciones_proveedor (proveedor, alias, domicilio, localidad, codigo_postal) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B01' AND escenario = 5 AND registro = 'main'), 'ALMACEN-ORIGEN', 'Avenida Industrial 205 (simulada)', 'Ramos Arizpe', '25900') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B03', 5, 'main', id FROM fila;

-- B04 contratos_proveedor
WITH fila AS (
    INSERT INTO siged.contratos_proveedor (proveedor, folio, inicio, fin, estado) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B01' AND escenario = 5 AND registro = 'main'), 'CARGA-SUMIN-5', '2026-05-01', '2026-05-28', 'VIGENTE') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B04', 5, 'main', id FROM fila;

-- B06 cotizaciones_proveedor
WITH fila AS (
    INSERT INTO siged.cotizaciones_proveedor (proveedor, referencia, emitida_en, vence_en, moneda) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B01' AND escenario = 5 AND registro = 'main'), 'CARGA-COT-5', '2026-05-02T08:00:00+00:00', '2026-05-07T12:00:00+00:00', 'MXN') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B06', 5, 'main', id FROM fila;

-- B09 documentos_proveedor
WITH fila AS (
    INSERT INTO siged.documentos_proveedor (proveedor, referencia, tipo, emitido_el, recurso) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B01' AND escenario = 5 AND registro = 'main'), 'CARGA-FICHA-PROV-5', 'FICHA_SIMULADA', '2026-05-01', 'simulado://proveedor/5/ficha') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B09', 5, 'main', id FROM fila;

-- B10 condiciones_comerciales_proveedor
WITH fila AS (
    INSERT INTO siged.condiciones_comerciales_proveedor (contrato, tipo, desde, hasta, valor) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B04' AND escenario = 5 AND registro = 'main'), 'PLAZO_PAGO', '2026-05-01', '2026-05-28', '30 días naturales (simulado)') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B10', 5, 'main', id FROM fila;

-- B19 facturas_proveedor
WITH fila AS (
    INSERT INTO siged.facturas_proveedor (proveedor, referencia, tipo, moneda, emitido_el, vence_el, estado) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B01' AND escenario = 5 AND registro = 'main'), 'CARGA-FAC-5', 'FACTURA', 'MXN', '2026-05-06', '2026-06-06', 'LIBERADA') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B19', 5, 'main', id FROM fila;
WITH fila AS (
    INSERT INTO siged.facturas_proveedor (referencia, tipo, emitido_el, factura_original, estado) VALUES ('CARGA-NC-5', 'NOTA_CREDITO', '2026-05-18', (SELECT id FROM carga_ids WHERE tabla = 'B19' AND escenario = 5 AND registro = 'main'), 'APLICADA') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B19', 5, 'nota', id FROM fila;

-- B35 rutas_distribucion
WITH fila AS (
    INSERT INTO siged.rutas_distribucion (codigo, numero_edicion, nombre, activa) VALUES ('CARGA-RUTA-5', 1, 'Reparto urbano Ramos Arizpe', TRUE) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B35', 5, 'main', id FROM fila;

-- B37 vehiculos
WITH fila AS (
    INSERT INTO siged.vehiculos (codigo, referencia_unidad, activa) VALUES ('CARGA-UNI-5', 'VEHICULO-SIMULADO-5', TRUE) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B37', 5, 'main', id FROM fila;

-- B45 devoluciones_proveedor
WITH fila AS (
    INSERT INTO siged.devoluciones_proveedor (proveedor, folio, confirmada_en, estado) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B01' AND escenario = 5 AND registro = 'main'), 'CARGA-RET-PROV-5', '2026-05-18T10:00:00+00:00', 'CONFIRMADA') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B45', 5, 'main', id FROM fila;

-- C01 sucursales
WITH fila AS (
    INSERT INTO siged.sucursales (codigo, nombre, tipo) VALUES ('CARGA-SUC-1', 'Sucursal Monclova', 'TIENDA') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C01', 1, 'main', id FROM fila;

-- C02 departamentos_organizacionales
WITH fila AS (
    INSERT INTO siged.departamentos_organizacionales (codigo, nombre) VALUES ('CARGA-DEP-1', 'Ventas') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C02', 1, 'main', id FROM fila;

-- C03 areas_sucursal
WITH fila AS (
    INSERT INTO siged.areas_sucursal (establecimiento, departamento, codigo, nombre) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C01' AND escenario = 1 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'C02' AND escenario = 1 AND registro = 'main'), 'AREA-1', 'Área de Ventas') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C03', 1, 'main', id FROM fila;

-- C04 puestos_trabajo
WITH fila AS (
    INSERT INTO siged.puestos_trabajo (codigo, nombre, descripcion) VALUES ('CARGA-PUE-1', 'Operador de tienda', 'Puesto de ventas') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C04', 1, 'main', id FROM fila;

-- C06 horarios_sucursal
WITH fila AS (
    INSERT INTO siged.horarios_sucursal (establecimiento, dia_semana, ordinal, abre, cierra) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C01' AND escenario = 1 AND registro = 'main'), 1, 1, '09:00:00', '20:00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C06', 1, 'main', id FROM fila;

-- C07 calendarios_operativos
WITH fila AS (
    INSERT INTO siged.calendarios_operativos (establecimiento, fecha, tipo, motivo) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C01' AND escenario = 1 AND registro = 'main'), '2026-01-26', 'CIERRE_PROGRAMADO', 'Inventario general de sucursal') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C07', 1, 'main', id FROM fila;

-- C08 centros_costo
WITH fila AS (
    INSERT INTO siged.centros_costo (codigo, nombre, activo) VALUES ('CARGA-CC-1', 'Centro de costo Ventas', TRUE) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C08', 1, 'main', id FROM fila;

-- C09 asignaciones_centro_costo
WITH fila AS (
    INSERT INTO siged.asignaciones_centro_costo (centro, area, desde) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C08' AND escenario = 1 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'C03' AND escenario = 1 AND registro = 'main'), '2025-01-02') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C09', 1, 'main', id FROM fila;

-- C10 activos_sucursal
WITH fila AS (
    INSERT INTO siged.activos_sucursal (establecimiento, codigo, nombre, alta_el) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C01' AND escenario = 1 AND registro = 'main'), 'CARGA-ACT-1', 'Terminal POS', '2025-01-03') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C10', 1, 'main', id FROM fila;

-- C11 empleados
WITH fila AS (
    INSERT INTO siged.empleados (numero_empleado, nombre, alta_el) VALUES ('CARGA-EMP-1', 'Elena Márquez', '2025-01-02') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C11', 1, 'main', id FROM fila;

-- C12 contratos_laborales
WITH fila AS (
    INSERT INTO siged.contratos_laborales (empleado, folio, tipo, inicio) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C11' AND escenario = 1 AND registro = 'main'), 'CARGA-CONLAB-1', 'INDEFINIDO', '2025-01-02') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C12', 1, 'main', id FROM fila;

-- C13 turnos_empleado
WITH fila AS (
    INSERT INTO siged.turnos_empleado (empleado, area, inicio, fin) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C11' AND escenario = 1 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'C03' AND escenario = 1 AND registro = 'main'), '2026-01-10T09:00:00+00:00', '2026-01-10T17:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C13', 1, 'main', id FROM fila;

-- C14 asistencias
WITH fila AS (
    INSERT INTO siged.asistencias (turno, tipo, ocurrido_en, referencia) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C13' AND escenario = 1 AND registro = 'main'), 'ENTRADA', '2026-01-10T09:00:00+00:00', 'CARGA-ASIS-1') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C14', 1, 'main', id FROM fila;

-- C15 ausencias
WITH fila AS (
    INSERT INTO siged.ausencias (empleado, desde, hasta_exclusiva, tipo) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C11' AND escenario = 1 AND registro = 'main'), '2026-01-20', '2026-01-21', 'PERMISO') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C15', 1, 'main', id FROM fila;

-- C16 solicitudes_vacaciones
WITH fila AS (
    INSERT INTO siged.solicitudes_vacaciones (empleado, folio, desde, hasta_exclusiva, estado) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C11' AND escenario = 1 AND registro = 'main'), 'CARGA-VAC-1', '2026-01-24', '2026-01-25', 'SOLICITADA') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C16', 1, 'main', id FROM fila;

-- C17 periodos_nomina
WITH fila AS (
    INSERT INTO siged.periodos_nomina (codigo, inicio, fin_exclusivo, estado) VALUES ('CARGA-NOM-1', '2026-01-01', '2026-02-01', 'CERRADO') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C17', 1, 'main', id FROM fila;

-- C18 recibos_nomina
WITH fila AS (
    INSERT INTO siged.recibos_nomina (empleado, periodo, folio, emitido_en) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C11' AND escenario = 1 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'C17' AND escenario = 1 AND registro = 'main'), 'CARGA-RECIBO-1', '2026-01-28T12:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C18', 1, 'main', id FROM fila;

-- C19 conceptos_nomina
WITH fila AS (
    INSERT INTO siged.conceptos_nomina (codigo, descripcion, tipo) VALUES ('CARGA-CONCEPTO-1', 'Sueldo base', 'PERCEPCION') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C19', 1, 'main', id FROM fila;

-- C20 detalles_recibo_nomina
WITH fila AS (
    INSERT INTO siged.detalles_recibo_nomina (recibo, numero_linea, concepto, importe) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C18' AND escenario = 1 AND registro = 'main'), 1, (SELECT id FROM carga_ids WHERE tabla = 'C19' AND escenario = 1 AND registro = 'main'), 10500) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C20', 1, 'main', id FROM fila;

-- C21 cuentas_contables
WITH fila AS (
    INSERT INTO siged.cuentas_contables (codigo, nombre, activa) VALUES ('CARGA-BANCOS', 'Bancos', TRUE) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C21', 1, 'main', id FROM fila;

-- C22 polizas_contables
WITH fila AS (
    INSERT INTO siged.polizas_contables (folio, fecha_contable, tipo, concepto, factura, estado) VALUES ('CARGA-POL-1', '2026-01-06', 'FACTURA_PROVEEDOR', 'Reconocimiento simulado de compra de iPhone 16', (SELECT id FROM carga_ids WHERE tabla = 'B19' AND escenario = 1 AND registro = 'main'), 'CONTABILIZADA') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C22', 1, 'main', id FROM fila;

-- C24 periodos_contables
WITH fila AS (
    INSERT INTO siged.periodos_contables (fecha_inicio, fecha_fin_exclusiva, estado) VALUES ('2026-01-01', '2026-02-01', 'A') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C24', 1, 'main', id FROM fila;

-- C25 cuentas_bancarias_empresa
WITH fila AS (
    INSERT INTO siged.cuentas_bancarias_empresa (institucion, referencia_cuenta, moneda, activa) VALUES ('TESORERIA-SIMULADA', 'CUENTA-FICTICIA-1', 'MXN', TRUE) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C25', 1, 'main', id FROM fila;

-- C27 cuentas_por_pagar
WITH fila AS (
    INSERT INTO siged.cuentas_por_pagar (factura, reconocida_en) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B19' AND escenario = 1 AND registro = 'main'), '2026-01-06T15:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C27', 1, 'main', id FROM fila;

-- C28 cuentas_por_cobrar
WITH fila AS (
    INSERT INTO siged.cuentas_por_cobrar (nota_credito, reconocido_en, importe_original) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B19' AND escenario = 1 AND registro = 'nota'), '2026-01-18T14:00:00+00:00', 11779) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C28', 1, 'main', id FROM fila;

-- C29 presupuestos
WITH fila AS (
    INSERT INTO siged.presupuestos (codigo, periodo, moneda, estado) VALUES ('CARGA-PRES-1', (SELECT id FROM carga_ids WHERE tabla = 'C24' AND escenario = 1 AND registro = 'main'), 'MXN', 'APROBADO') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C29', 1, 'main', id FROM fila;

-- C31 usuarios
WITH fila AS (
    INSERT INTO siged.usuarios (identificador, verificador, empleado, activa) VALUES ('operador.1@siged.example', decode('44454D4F5F4355454E54415F444553484142494C4954414441', 'hex'), (SELECT id FROM carga_ids WHERE tabla = 'C11' AND escenario = 1 AND registro = 'main'), FALSE) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C31', 1, 'main', id FROM fila;

-- C32 roles
WITH fila AS (
    INSERT INTO siged.roles (codigo, descripcion) VALUES ('CARGA-ROL-1', 'Rol de Ventas') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C32', 1, 'main', id FROM fila;

-- C33 permisos
WITH fila AS (
    INSERT INTO siged.permisos (codigo, descripcion) VALUES ('CARGA-PERM-1', 'Consultar operaciones de Ventas') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C33', 1, 'main', id FROM fila;

-- C34 usuarios_roles
WITH fila AS (
    INSERT INTO siged.usuarios_roles (usuario, rol, desde) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 1 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'C32' AND escenario = 1 AND registro = 'main'), '2026-01-01T12:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C34', 1, 'main', id FROM fila;

-- C35 roles_permisos
WITH fila AS (
    INSERT INTO siged.roles_permisos (rol, permiso) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C32' AND escenario = 1 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'C33' AND escenario = 1 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C35', 1, 'main', id FROM fila;

-- C36 sesiones_usuario
WITH fila AS (
    INSERT INTO siged.sesiones_usuario (usuario, referencia_protegida, iniciada_en, vence_en, revocada_en) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 1 AND registro = 'main'), decode('44454D4F5F4355454E54415F444553484142494C4954414441', 'hex'), '2026-01-02T09:00:00+00:00', '2026-01-02T10:00:00+00:00', '2026-01-02T10:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C36', 1, 'main', id FROM fila;

-- C37 intentos_acceso
WITH fila AS (
    INSERT INTO siged.intentos_acceso (usuario, referencia, ocurrido_en, resultado) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 1 AND registro = 'main'), 'CARGA-INT-1', '2026-01-03T12:00:00+00:00', 'CUENTA_INACTIVA') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C37', 1, 'main', id FROM fila;

-- C38 factores_autenticacion
WITH fila AS (
    INSERT INTO siged.factores_autenticacion (usuario, tipo, referencia, registrado_en, revocado_en) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 1 AND registro = 'main'), 'FACTOR_SIMULADO', 'CARGA-FACTOR-1', '2026-01-01T09:00:00+00:00', '2026-01-01T10:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C38', 1, 'main', id FROM fila;

-- C39 tokens_recuperacion
WITH fila AS (
    INSERT INTO siged.tokens_recuperacion (usuario, referencia_protegida, emitida_en, vence_en) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 1 AND registro = 'main'), decode('44454D4F5F4355454E54415F444553484142494C4954414441', 'hex'), '2026-01-01T09:00:00+00:00', '2026-01-01T10:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C39', 1, 'main', id FROM fila;

-- C40 bitacoras_acceso
WITH fila AS (
    INSERT INTO siged.bitacoras_acceso (usuario, recurso, operacion, ocurrido_en, resultado) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 1 AND registro = 'main'), 'CATALOGO_PRODUCTOS', 'CONSULTAR', '2026-01-03T12:00:00+00:00', 'DENEGADO') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C40', 1, 'main', id FROM fila;

-- C45 documentos_corporativos
WITH fila AS (
    INSERT INTO siged.documentos_corporativos (codigo, titulo, clase) VALUES ('CARGA-DOC-1', 'Política de aprobación de compras', 'POLITICA_COMPRAS') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C45', 1, 'main', id FROM fila;

-- C47 incidentes_seguridad
WITH fila AS (
    INSERT INTO siged.incidentes_seguridad (referencia, reportante, abierto_en, estado) VALUES ('CARGA-INC-SEG-1', (SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 1 AND registro = 'main'), '2026-01-03T13:00:00+00:00', 'EN_REVISION') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C47', 1, 'main', id FROM fila;

-- C49 notificaciones_sistema
WITH fila AS (
    INSERT INTO siged.notificaciones_sistema (referencia, tipo, mensaje, creada_en) VALUES ('CARGA-AVISO-1', 'OPERACION', 'Se registró una recepción de iPhone 16.', '2026-01-06T16:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C49', 1, 'main', id FROM fila;

-- C50 destinatarios_notificacion
WITH fila AS (
    INSERT INTO siged.destinatarios_notificacion (notificacion, usuario) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C49' AND escenario = 1 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 1 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C50', 1, 'main', id FROM fila;

-- C01 sucursales
WITH fila AS (
    INSERT INTO siged.sucursales (codigo, nombre, tipo) VALUES ('CARGA-SUC-2', 'Sucursal Saltillo', 'TIENDA') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C01', 2, 'main', id FROM fila;

-- C02 departamentos_organizacionales
WITH fila AS (
    INSERT INTO siged.departamentos_organizacionales (codigo, nombre) VALUES ('CARGA-DEP-2', 'Logística') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C02', 2, 'main', id FROM fila;

-- C03 areas_sucursal
WITH fila AS (
    INSERT INTO siged.areas_sucursal (establecimiento, departamento, codigo, nombre) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C01' AND escenario = 2 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'C02' AND escenario = 2 AND registro = 'main'), 'AREA-2', 'Área de Logística') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C03', 2, 'main', id FROM fila;

-- C04 puestos_trabajo
WITH fila AS (
    INSERT INTO siged.puestos_trabajo (codigo, nombre, descripcion) VALUES ('CARGA-PUE-2', 'Coordinador logístico', 'Puesto de logística') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C04', 2, 'main', id FROM fila;

-- C06 horarios_sucursal
WITH fila AS (
    INSERT INTO siged.horarios_sucursal (establecimiento, dia_semana, ordinal, abre, cierra) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C01' AND escenario = 2 AND registro = 'main'), 2, 1, '09:00:00', '20:00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C06', 2, 'main', id FROM fila;

-- C07 calendarios_operativos
WITH fila AS (
    INSERT INTO siged.calendarios_operativos (establecimiento, fecha, tipo, motivo) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C01' AND escenario = 2 AND registro = 'main'), '2026-02-26', 'CIERRE_PROGRAMADO', 'Inventario general de sucursal') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C07', 2, 'main', id FROM fila;

-- C08 centros_costo
WITH fila AS (
    INSERT INTO siged.centros_costo (codigo, nombre, activo) VALUES ('CARGA-CC-2', 'Centro de costo Logística', TRUE) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C08', 2, 'main', id FROM fila;

-- C09 asignaciones_centro_costo
WITH fila AS (
    INSERT INTO siged.asignaciones_centro_costo (centro, area, desde) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C08' AND escenario = 2 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'C03' AND escenario = 2 AND registro = 'main'), '2025-01-02') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C09', 2, 'main', id FROM fila;

-- C10 activos_sucursal
WITH fila AS (
    INSERT INTO siged.activos_sucursal (establecimiento, codigo, nombre, alta_el) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C01' AND escenario = 2 AND registro = 'main'), 'CARGA-ACT-2', 'Escáner de códigos', '2025-01-03') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C10', 2, 'main', id FROM fila;

-- C11 empleados
WITH fila AS (
    INSERT INTO siged.empleados (numero_empleado, nombre, alta_el) VALUES ('CARGA-EMP-2', 'Diego Salas', '2025-01-02') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C11', 2, 'main', id FROM fila;

-- C12 contratos_laborales
WITH fila AS (
    INSERT INTO siged.contratos_laborales (empleado, folio, tipo, inicio) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C11' AND escenario = 2 AND registro = 'main'), 'CARGA-CONLAB-2', 'INDEFINIDO', '2025-01-02') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C12', 2, 'main', id FROM fila;

-- C13 turnos_empleado
WITH fila AS (
    INSERT INTO siged.turnos_empleado (empleado, area, inicio, fin) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C11' AND escenario = 2 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'C03' AND escenario = 2 AND registro = 'main'), '2026-02-10T09:00:00+00:00', '2026-02-10T17:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C13', 2, 'main', id FROM fila;

-- C14 asistencias
WITH fila AS (
    INSERT INTO siged.asistencias (turno, tipo, ocurrido_en, referencia) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C13' AND escenario = 2 AND registro = 'main'), 'ENTRADA', '2026-02-10T09:00:00+00:00', 'CARGA-ASIS-2') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C14', 2, 'main', id FROM fila;

-- C15 ausencias
WITH fila AS (
    INSERT INTO siged.ausencias (empleado, desde, hasta_exclusiva, tipo) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C11' AND escenario = 2 AND registro = 'main'), '2026-02-20', '2026-02-21', 'PERMISO') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C15', 2, 'main', id FROM fila;

-- C16 solicitudes_vacaciones
WITH fila AS (
    INSERT INTO siged.solicitudes_vacaciones (empleado, folio, desde, hasta_exclusiva, estado) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C11' AND escenario = 2 AND registro = 'main'), 'CARGA-VAC-2', '2026-02-24', '2026-02-25', 'SOLICITADA') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C16', 2, 'main', id FROM fila;

-- C17 periodos_nomina
WITH fila AS (
    INSERT INTO siged.periodos_nomina (codigo, inicio, fin_exclusivo, estado) VALUES ('CARGA-NOM-2', '2026-02-01', '2026-03-01', 'CERRADO') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C17', 2, 'main', id FROM fila;

-- C18 recibos_nomina
WITH fila AS (
    INSERT INTO siged.recibos_nomina (empleado, periodo, folio, emitido_en) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C11' AND escenario = 2 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'C17' AND escenario = 2 AND registro = 'main'), 'CARGA-RECIBO-2', '2026-02-28T12:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C18', 2, 'main', id FROM fila;

-- C19 conceptos_nomina
WITH fila AS (
    INSERT INTO siged.conceptos_nomina (codigo, descripcion, tipo) VALUES ('CARGA-CONCEPTO-2', 'Bono de puntualidad', 'PERCEPCION') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C19', 2, 'main', id FROM fila;

-- C20 detalles_recibo_nomina
WITH fila AS (
    INSERT INTO siged.detalles_recibo_nomina (recibo, numero_linea, concepto, importe) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C18' AND escenario = 2 AND registro = 'main'), 1, (SELECT id FROM carga_ids WHERE tabla = 'C19' AND escenario = 2 AND registro = 'main'), 950) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C20', 2, 'main', id FROM fila;

-- C21 cuentas_contables
WITH fila AS (
    INSERT INTO siged.cuentas_contables (codigo, nombre, activa) VALUES ('CARGA-PROVEEDORES', 'Proveedores', TRUE) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C21', 2, 'main', id FROM fila;

-- C22 polizas_contables
WITH fila AS (
    INSERT INTO siged.polizas_contables (folio, fecha_contable, tipo, concepto, factura, estado) VALUES ('CARGA-POL-2', '2026-02-06', 'FACTURA_PROVEEDOR', 'Reconocimiento simulado de compra de Galaxy Tab S10 Ultra', (SELECT id FROM carga_ids WHERE tabla = 'B19' AND escenario = 2 AND registro = 'main'), 'CONTABILIZADA') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C22', 2, 'main', id FROM fila;

-- C23 movimientos_poliza
WITH fila AS (
    INSERT INTO siged.movimientos_poliza (poliza, numero_linea, cuenta, lado, importe) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C22' AND escenario = 2 AND registro = 'main'), 2, (SELECT id FROM carga_ids WHERE tabla = 'C21' AND escenario = 2 AND registro = 'main'), 'A', 303580) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C23', 2, 'abono', id FROM fila;

-- C24 periodos_contables
WITH fila AS (
    INSERT INTO siged.periodos_contables (fecha_inicio, fecha_fin_exclusiva, estado) VALUES ('2026-02-01', '2026-03-01', 'A') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C24', 2, 'main', id FROM fila;

-- C25 cuentas_bancarias_empresa
WITH fila AS (
    INSERT INTO siged.cuentas_bancarias_empresa (institucion, referencia_cuenta, moneda, activa) VALUES ('TESORERIA-SIMULADA', 'CUENTA-FICTICIA-2', 'MXN', TRUE) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C25', 2, 'main', id FROM fila;

-- C27 cuentas_por_pagar
WITH fila AS (
    INSERT INTO siged.cuentas_por_pagar (factura, reconocida_en) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B19' AND escenario = 2 AND registro = 'main'), '2026-02-06T15:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C27', 2, 'main', id FROM fila;

-- C28 cuentas_por_cobrar
WITH fila AS (
    INSERT INTO siged.cuentas_por_cobrar (nota_credito, reconocido_en, importe_original) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B19' AND escenario = 2 AND registro = 'nota'), '2026-02-18T14:00:00+00:00', 15079) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C28', 2, 'main', id FROM fila;

-- C29 presupuestos
WITH fila AS (
    INSERT INTO siged.presupuestos (codigo, periodo, moneda, estado) VALUES ('CARGA-PRES-2', (SELECT id FROM carga_ids WHERE tabla = 'C24' AND escenario = 2 AND registro = 'main'), 'MXN', 'APROBADO') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C29', 2, 'main', id FROM fila;

-- C31 usuarios
WITH fila AS (
    INSERT INTO siged.usuarios (identificador, verificador, empleado, activa) VALUES ('operador.2@siged.example', decode('44454D4F5F4355454E54415F444553484142494C4954414441', 'hex'), (SELECT id FROM carga_ids WHERE tabla = 'C11' AND escenario = 2 AND registro = 'main'), FALSE) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C31', 2, 'main', id FROM fila;

-- C32 roles
WITH fila AS (
    INSERT INTO siged.roles (codigo, descripcion) VALUES ('CARGA-ROL-2', 'Rol de Logística') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C32', 2, 'main', id FROM fila;

-- C33 permisos
WITH fila AS (
    INSERT INTO siged.permisos (codigo, descripcion) VALUES ('CARGA-PERM-2', 'Consultar operaciones de Logística') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C33', 2, 'main', id FROM fila;

-- C34 usuarios_roles
WITH fila AS (
    INSERT INTO siged.usuarios_roles (usuario, rol, desde) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 2 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'C32' AND escenario = 2 AND registro = 'main'), '2026-02-01T12:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C34', 2, 'main', id FROM fila;

-- C35 roles_permisos
WITH fila AS (
    INSERT INTO siged.roles_permisos (rol, permiso) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C32' AND escenario = 2 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'C33' AND escenario = 2 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C35', 2, 'main', id FROM fila;

-- C36 sesiones_usuario
WITH fila AS (
    INSERT INTO siged.sesiones_usuario (usuario, referencia_protegida, iniciada_en, vence_en, revocada_en) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 2 AND registro = 'main'), decode('44454D4F5F4355454E54415F444553484142494C4954414441', 'hex'), '2026-02-02T09:00:00+00:00', '2026-02-02T10:00:00+00:00', '2026-02-02T10:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C36', 2, 'main', id FROM fila;

-- C37 intentos_acceso
WITH fila AS (
    INSERT INTO siged.intentos_acceso (usuario, referencia, ocurrido_en, resultado) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 2 AND registro = 'main'), 'CARGA-INT-2', '2026-02-03T12:00:00+00:00', 'CUENTA_INACTIVA') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C37', 2, 'main', id FROM fila;

-- C38 factores_autenticacion
WITH fila AS (
    INSERT INTO siged.factores_autenticacion (usuario, tipo, referencia, registrado_en, revocado_en) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 2 AND registro = 'main'), 'FACTOR_SIMULADO', 'CARGA-FACTOR-2', '2026-02-01T09:00:00+00:00', '2026-02-01T10:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C38', 2, 'main', id FROM fila;

-- C39 tokens_recuperacion
WITH fila AS (
    INSERT INTO siged.tokens_recuperacion (usuario, referencia_protegida, emitida_en, vence_en) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 2 AND registro = 'main'), decode('44454D4F5F4355454E54415F444553484142494C4954414441', 'hex'), '2026-02-01T09:00:00+00:00', '2026-02-01T10:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C39', 2, 'main', id FROM fila;

-- C40 bitacoras_acceso
WITH fila AS (
    INSERT INTO siged.bitacoras_acceso (usuario, recurso, operacion, ocurrido_en, resultado) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 2 AND registro = 'main'), 'CATALOGO_PRODUCTOS', 'CONSULTAR', '2026-02-03T12:00:00+00:00', 'DENEGADO') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C40', 2, 'main', id FROM fila;

-- C45 documentos_corporativos
WITH fila AS (
    INSERT INTO siged.documentos_corporativos (codigo, titulo, clase) VALUES ('CARGA-DOC-2', 'Manual de recepción', 'MANUAL') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C45', 2, 'main', id FROM fila;

-- C47 incidentes_seguridad
WITH fila AS (
    INSERT INTO siged.incidentes_seguridad (referencia, reportante, abierto_en, estado) VALUES ('CARGA-INC-SEG-2', (SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 2 AND registro = 'main'), '2026-02-03T13:00:00+00:00', 'EN_REVISION') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C47', 2, 'main', id FROM fila;

-- C49 notificaciones_sistema
WITH fila AS (
    INSERT INTO siged.notificaciones_sistema (referencia, tipo, mensaje, creada_en) VALUES ('CARGA-AVISO-2', 'OPERACION', 'Se registró una recepción de Galaxy Tab S10 Ultra.', '2026-02-06T16:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C49', 2, 'main', id FROM fila;

-- C50 destinatarios_notificacion
WITH fila AS (
    INSERT INTO siged.destinatarios_notificacion (notificacion, usuario) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C49' AND escenario = 2 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 2 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C50', 2, 'main', id FROM fila;

-- C01 sucursales
WITH fila AS (
    INSERT INTO siged.sucursales (codigo, nombre, tipo) VALUES ('CARGA-SUC-3', 'Sucursal Torreón', 'TIENDA') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C01', 3, 'main', id FROM fila;

-- C02 departamentos_organizacionales
WITH fila AS (
    INSERT INTO siged.departamentos_organizacionales (codigo, nombre) VALUES ('CARGA-DEP-3', 'Compras') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C02', 3, 'main', id FROM fila;

-- C03 areas_sucursal
WITH fila AS (
    INSERT INTO siged.areas_sucursal (establecimiento, departamento, codigo, nombre) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C01' AND escenario = 3 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'C02' AND escenario = 3 AND registro = 'main'), 'AREA-3', 'Área de Compras') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C03', 3, 'main', id FROM fila;

-- C04 puestos_trabajo
WITH fila AS (
    INSERT INTO siged.puestos_trabajo (codigo, nombre, descripcion) VALUES ('CARGA-PUE-3', 'Analista de compras', 'Puesto de compras') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C04', 3, 'main', id FROM fila;

-- C06 horarios_sucursal
WITH fila AS (
    INSERT INTO siged.horarios_sucursal (establecimiento, dia_semana, ordinal, abre, cierra) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C01' AND escenario = 3 AND registro = 'main'), 3, 1, '09:00:00', '20:00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C06', 3, 'main', id FROM fila;

-- C07 calendarios_operativos
WITH fila AS (
    INSERT INTO siged.calendarios_operativos (establecimiento, fecha, tipo, motivo) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C01' AND escenario = 3 AND registro = 'main'), '2026-03-26', 'CIERRE_PROGRAMADO', 'Inventario general de sucursal') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C07', 3, 'main', id FROM fila;

-- C08 centros_costo
WITH fila AS (
    INSERT INTO siged.centros_costo (codigo, nombre, activo) VALUES ('CARGA-CC-3', 'Centro de costo Compras', TRUE) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C08', 3, 'main', id FROM fila;

-- C09 asignaciones_centro_costo
WITH fila AS (
    INSERT INTO siged.asignaciones_centro_costo (centro, area, desde) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C08' AND escenario = 3 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'C03' AND escenario = 3 AND registro = 'main'), '2025-01-02') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C09', 3, 'main', id FROM fila;

-- C10 activos_sucursal
WITH fila AS (
    INSERT INTO siged.activos_sucursal (establecimiento, codigo, nombre, alta_el) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C01' AND escenario = 3 AND registro = 'main'), 'CARGA-ACT-3', 'Impresora de etiquetas', '2025-01-03') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C10', 3, 'main', id FROM fila;

-- C11 empleados
WITH fila AS (
    INSERT INTO siged.empleados (numero_empleado, nombre, alta_el) VALUES ('CARGA-EMP-3', 'Irene Paredes', '2025-01-02') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C11', 3, 'main', id FROM fila;

-- C12 contratos_laborales
WITH fila AS (
    INSERT INTO siged.contratos_laborales (empleado, folio, tipo, inicio) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C11' AND escenario = 3 AND registro = 'main'), 'CARGA-CONLAB-3', 'INDEFINIDO', '2025-01-02') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C12', 3, 'main', id FROM fila;

-- C13 turnos_empleado
WITH fila AS (
    INSERT INTO siged.turnos_empleado (empleado, area, inicio, fin) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C11' AND escenario = 3 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'C03' AND escenario = 3 AND registro = 'main'), '2026-03-10T09:00:00+00:00', '2026-03-10T17:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C13', 3, 'main', id FROM fila;

-- C14 asistencias
WITH fila AS (
    INSERT INTO siged.asistencias (turno, tipo, ocurrido_en, referencia) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C13' AND escenario = 3 AND registro = 'main'), 'ENTRADA', '2026-03-10T09:00:00+00:00', 'CARGA-ASIS-3') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C14', 3, 'main', id FROM fila;

-- C15 ausencias
WITH fila AS (
    INSERT INTO siged.ausencias (empleado, desde, hasta_exclusiva, tipo) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C11' AND escenario = 3 AND registro = 'main'), '2026-03-20', '2026-03-21', 'PERMISO') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C15', 3, 'main', id FROM fila;

-- C16 solicitudes_vacaciones
WITH fila AS (
    INSERT INTO siged.solicitudes_vacaciones (empleado, folio, desde, hasta_exclusiva, estado) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C11' AND escenario = 3 AND registro = 'main'), 'CARGA-VAC-3', '2026-03-24', '2026-03-25', 'SOLICITADA') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C16', 3, 'main', id FROM fila;

-- C17 periodos_nomina
WITH fila AS (
    INSERT INTO siged.periodos_nomina (codigo, inicio, fin_exclusivo, estado) VALUES ('CARGA-NOM-3', '2026-03-01', '2026-04-01', 'CERRADO') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C17', 3, 'main', id FROM fila;

-- C18 recibos_nomina
WITH fila AS (
    INSERT INTO siged.recibos_nomina (empleado, periodo, folio, emitido_en) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C11' AND escenario = 3 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'C17' AND escenario = 3 AND registro = 'main'), 'CARGA-RECIBO-3', '2026-03-28T12:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C18', 3, 'main', id FROM fila;

-- C19 conceptos_nomina
WITH fila AS (
    INSERT INTO siged.conceptos_nomina (codigo, descripcion, tipo) VALUES ('CARGA-CONCEPTO-3', 'Bono de productividad', 'PERCEPCION') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C19', 3, 'main', id FROM fila;

-- C20 detalles_recibo_nomina
WITH fila AS (
    INSERT INTO siged.detalles_recibo_nomina (recibo, numero_linea, concepto, importe) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C18' AND escenario = 3 AND registro = 'main'), 1, (SELECT id FROM carga_ids WHERE tabla = 'C19' AND escenario = 3 AND registro = 'main'), 1250) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C20', 3, 'main', id FROM fila;

-- C21 cuentas_contables
WITH fila AS (
    INSERT INTO siged.cuentas_contables (codigo, nombre, activa) VALUES ('CARGA-INVENTARIO', 'Inventario de mercancías', TRUE) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C21', 3, 'main', id FROM fila;

-- C22 polizas_contables
WITH fila AS (
    INSERT INTO siged.polizas_contables (folio, fecha_contable, tipo, concepto, factura, estado) VALUES ('CARGA-POL-3', '2026-03-06', 'FACTURA_PROVEEDOR', 'Reconocimiento simulado de compra de WH-1000XM5', (SELECT id FROM carga_ids WHERE tabla = 'B19' AND escenario = 3 AND registro = 'main'), 'CONTABILIZADA') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C22', 3, 'main', id FROM fila;

-- C23 movimientos_poliza
WITH fila AS (
    INSERT INTO siged.movimientos_poliza (poliza, numero_linea, cuenta, lado, importe) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C22' AND escenario = 3 AND registro = 'main'), 1, (SELECT id FROM carga_ids WHERE tabla = 'C21' AND escenario = 3 AND registro = 'main'), 'C', 72580) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C23', 3, 'main', id FROM fila;
WITH fila AS (
    INSERT INTO siged.movimientos_poliza (poliza, numero_linea, cuenta, lado, importe) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C22' AND escenario = 3 AND registro = 'main'), 2, (SELECT id FROM carga_ids WHERE tabla = 'C21' AND escenario = 2 AND registro = 'main'), 'A', 72580) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C23', 3, 'abono', id FROM fila;

-- C24 periodos_contables
WITH fila AS (
    INSERT INTO siged.periodos_contables (fecha_inicio, fecha_fin_exclusiva, estado) VALUES ('2026-03-01', '2026-04-01', 'A') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C24', 3, 'main', id FROM fila;

-- C25 cuentas_bancarias_empresa
WITH fila AS (
    INSERT INTO siged.cuentas_bancarias_empresa (institucion, referencia_cuenta, moneda, activa) VALUES ('TESORERIA-SIMULADA', 'CUENTA-FICTICIA-3', 'MXN', TRUE) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C25', 3, 'main', id FROM fila;

-- C27 cuentas_por_pagar
WITH fila AS (
    INSERT INTO siged.cuentas_por_pagar (factura, reconocida_en) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B19' AND escenario = 3 AND registro = 'main'), '2026-03-06T15:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C27', 3, 'main', id FROM fila;

-- C28 cuentas_por_cobrar
WITH fila AS (
    INSERT INTO siged.cuentas_por_cobrar (nota_credito, reconocido_en, importe_original) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B19' AND escenario = 3 AND registro = 'nota'), '2026-03-18T14:00:00+00:00', 3529) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C28', 3, 'main', id FROM fila;

-- C29 presupuestos
WITH fila AS (
    INSERT INTO siged.presupuestos (codigo, periodo, moneda, estado) VALUES ('CARGA-PRES-3', (SELECT id FROM carga_ids WHERE tabla = 'C24' AND escenario = 3 AND registro = 'main'), 'MXN', 'APROBADO') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C29', 3, 'main', id FROM fila;

-- C30 partidas_presupuesto
WITH fila AS (
    INSERT INTO siged.partidas_presupuesto (presupuesto, numero_linea, centro, cuenta, importe) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C29' AND escenario = 3 AND registro = 'main'), 1, (SELECT id FROM carga_ids WHERE tabla = 'C08' AND escenario = 3 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'C21' AND escenario = 3 AND registro = 'main'), 108870) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C30', 3, 'main', id FROM fila;

-- C31 usuarios
WITH fila AS (
    INSERT INTO siged.usuarios (identificador, verificador, empleado, activa) VALUES ('operador.3@siged.example', decode('44454D4F5F4355454E54415F444553484142494C4954414441', 'hex'), (SELECT id FROM carga_ids WHERE tabla = 'C11' AND escenario = 3 AND registro = 'main'), FALSE) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C31', 3, 'main', id FROM fila;

-- C32 roles
WITH fila AS (
    INSERT INTO siged.roles (codigo, descripcion) VALUES ('CARGA-ROL-3', 'Rol de Compras') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C32', 3, 'main', id FROM fila;

-- C33 permisos
WITH fila AS (
    INSERT INTO siged.permisos (codigo, descripcion) VALUES ('CARGA-PERM-3', 'Consultar operaciones de Compras') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C33', 3, 'main', id FROM fila;

-- C34 usuarios_roles
WITH fila AS (
    INSERT INTO siged.usuarios_roles (usuario, rol, desde) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 3 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'C32' AND escenario = 3 AND registro = 'main'), '2026-03-01T12:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C34', 3, 'main', id FROM fila;

-- C35 roles_permisos
WITH fila AS (
    INSERT INTO siged.roles_permisos (rol, permiso) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C32' AND escenario = 3 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'C33' AND escenario = 3 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C35', 3, 'main', id FROM fila;

-- C36 sesiones_usuario
WITH fila AS (
    INSERT INTO siged.sesiones_usuario (usuario, referencia_protegida, iniciada_en, vence_en, revocada_en) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 3 AND registro = 'main'), decode('44454D4F5F4355454E54415F444553484142494C4954414441', 'hex'), '2026-03-02T09:00:00+00:00', '2026-03-02T10:00:00+00:00', '2026-03-02T10:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C36', 3, 'main', id FROM fila;

-- C37 intentos_acceso
WITH fila AS (
    INSERT INTO siged.intentos_acceso (usuario, referencia, ocurrido_en, resultado) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 3 AND registro = 'main'), 'CARGA-INT-3', '2026-03-03T12:00:00+00:00', 'CUENTA_INACTIVA') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C37', 3, 'main', id FROM fila;

-- C38 factores_autenticacion
WITH fila AS (
    INSERT INTO siged.factores_autenticacion (usuario, tipo, referencia, registrado_en, revocado_en) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 3 AND registro = 'main'), 'FACTOR_SIMULADO', 'CARGA-FACTOR-3', '2026-03-01T09:00:00+00:00', '2026-03-01T10:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C38', 3, 'main', id FROM fila;

-- C39 tokens_recuperacion
WITH fila AS (
    INSERT INTO siged.tokens_recuperacion (usuario, referencia_protegida, emitida_en, vence_en) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 3 AND registro = 'main'), decode('44454D4F5F4355454E54415F444553484142494C4954414441', 'hex'), '2026-03-01T09:00:00+00:00', '2026-03-01T10:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C39', 3, 'main', id FROM fila;

-- C40 bitacoras_acceso
WITH fila AS (
    INSERT INTO siged.bitacoras_acceso (usuario, recurso, operacion, ocurrido_en, resultado) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 3 AND registro = 'main'), 'CATALOGO_PRODUCTOS', 'CONSULTAR', '2026-03-03T12:00:00+00:00', 'DENEGADO') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C40', 3, 'main', id FROM fila;

-- C45 documentos_corporativos
WITH fila AS (
    INSERT INTO siged.documentos_corporativos (codigo, titulo, clase) VALUES ('CARGA-DOC-3', 'Procedimiento de caja', 'MANUAL') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C45', 3, 'main', id FROM fila;

-- C47 incidentes_seguridad
WITH fila AS (
    INSERT INTO siged.incidentes_seguridad (referencia, reportante, abierto_en, estado) VALUES ('CARGA-INC-SEG-3', (SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 3 AND registro = 'main'), '2026-03-03T13:00:00+00:00', 'EN_REVISION') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C47', 3, 'main', id FROM fila;

-- C49 notificaciones_sistema
WITH fila AS (
    INSERT INTO siged.notificaciones_sistema (referencia, tipo, mensaje, creada_en) VALUES ('CARGA-AVISO-3', 'OPERACION', 'Se registró una recepción de WH-1000XM5.', '2026-03-06T16:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C49', 3, 'main', id FROM fila;

-- C50 destinatarios_notificacion
WITH fila AS (
    INSERT INTO siged.destinatarios_notificacion (notificacion, usuario) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C49' AND escenario = 3 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 3 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C50', 3, 'main', id FROM fila;

-- C01 sucursales
WITH fila AS (
    INSERT INTO siged.sucursales (codigo, nombre, tipo) VALUES ('CARGA-SUC-4', 'Sucursal Piedras Negras', 'TIENDA') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C01', 4, 'main', id FROM fila;

-- C02 departamentos_organizacionales
WITH fila AS (
    INSERT INTO siged.departamentos_organizacionales (codigo, nombre) VALUES ('CARGA-DEP-4', 'Finanzas') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C02', 4, 'main', id FROM fila;

-- C03 areas_sucursal
WITH fila AS (
    INSERT INTO siged.areas_sucursal (establecimiento, departamento, codigo, nombre) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C01' AND escenario = 4 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'C02' AND escenario = 4 AND registro = 'main'), 'AREA-4', 'Área de Finanzas') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C03', 4, 'main', id FROM fila;

-- C04 puestos_trabajo
WITH fila AS (
    INSERT INTO siged.puestos_trabajo (codigo, nombre, descripcion) VALUES ('CARGA-PUE-4', 'Analista contable', 'Puesto de finanzas') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C04', 4, 'main', id FROM fila;

-- C06 horarios_sucursal
WITH fila AS (
    INSERT INTO siged.horarios_sucursal (establecimiento, dia_semana, ordinal, abre, cierra) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C01' AND escenario = 4 AND registro = 'main'), 4, 1, '09:00:00', '20:00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C06', 4, 'main', id FROM fila;

-- C07 calendarios_operativos
WITH fila AS (
    INSERT INTO siged.calendarios_operativos (establecimiento, fecha, tipo, motivo) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C01' AND escenario = 4 AND registro = 'main'), '2026-04-26', 'CIERRE_PROGRAMADO', 'Inventario general de sucursal') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C07', 4, 'main', id FROM fila;

-- C08 centros_costo
WITH fila AS (
    INSERT INTO siged.centros_costo (codigo, nombre, activo) VALUES ('CARGA-CC-4', 'Centro de costo Finanzas', TRUE) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C08', 4, 'main', id FROM fila;

-- C09 asignaciones_centro_costo
WITH fila AS (
    INSERT INTO siged.asignaciones_centro_costo (centro, area, desde) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C08' AND escenario = 4 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'C03' AND escenario = 4 AND registro = 'main'), '2025-01-02') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C09', 4, 'main', id FROM fila;

-- C10 activos_sucursal
WITH fila AS (
    INSERT INTO siged.activos_sucursal (establecimiento, codigo, nombre, alta_el) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C01' AND escenario = 4 AND registro = 'main'), 'CARGA-ACT-4', 'Gabinete de tesorería', '2025-01-03') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C10', 4, 'main', id FROM fila;

-- C11 empleados
WITH fila AS (
    INSERT INTO siged.empleados (numero_empleado, nombre, alta_el) VALUES ('CARGA-EMP-4', 'Rafael Olvera', '2025-01-02') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C11', 4, 'main', id FROM fila;

-- C12 contratos_laborales
WITH fila AS (
    INSERT INTO siged.contratos_laborales (empleado, folio, tipo, inicio) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C11' AND escenario = 4 AND registro = 'main'), 'CARGA-CONLAB-4', 'INDEFINIDO', '2025-01-02') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C12', 4, 'main', id FROM fila;

-- C13 turnos_empleado
WITH fila AS (
    INSERT INTO siged.turnos_empleado (empleado, area, inicio, fin) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C11' AND escenario = 4 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'C03' AND escenario = 4 AND registro = 'main'), '2026-04-10T09:00:00+00:00', '2026-04-10T17:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C13', 4, 'main', id FROM fila;

-- C14 asistencias
WITH fila AS (
    INSERT INTO siged.asistencias (turno, tipo, ocurrido_en, referencia) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C13' AND escenario = 4 AND registro = 'main'), 'ENTRADA', '2026-04-10T09:00:00+00:00', 'CARGA-ASIS-4') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C14', 4, 'main', id FROM fila;

-- C15 ausencias
WITH fila AS (
    INSERT INTO siged.ausencias (empleado, desde, hasta_exclusiva, tipo) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C11' AND escenario = 4 AND registro = 'main'), '2026-04-20', '2026-04-21', 'PERMISO') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C15', 4, 'main', id FROM fila;

-- C16 solicitudes_vacaciones
WITH fila AS (
    INSERT INTO siged.solicitudes_vacaciones (empleado, folio, desde, hasta_exclusiva, estado) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C11' AND escenario = 4 AND registro = 'main'), 'CARGA-VAC-4', '2026-04-24', '2026-04-25', 'SOLICITADA') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C16', 4, 'main', id FROM fila;

-- C17 periodos_nomina
WITH fila AS (
    INSERT INTO siged.periodos_nomina (codigo, inicio, fin_exclusivo, estado) VALUES ('CARGA-NOM-4', '2026-04-01', '2026-05-01', 'CERRADO') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C17', 4, 'main', id FROM fila;

-- C18 recibos_nomina
WITH fila AS (
    INSERT INTO siged.recibos_nomina (empleado, periodo, folio, emitido_en) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C11' AND escenario = 4 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'C17' AND escenario = 4 AND registro = 'main'), 'CARGA-RECIBO-4', '2026-04-28T12:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C18', 4, 'main', id FROM fila;

-- C19 conceptos_nomina
WITH fila AS (
    INSERT INTO siged.conceptos_nomina (codigo, descripcion, tipo) VALUES ('CARGA-CONCEPTO-4', 'Prima dominical', 'PERCEPCION') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C19', 4, 'main', id FROM fila;

-- C20 detalles_recibo_nomina
WITH fila AS (
    INSERT INTO siged.detalles_recibo_nomina (recibo, numero_linea, concepto, importe) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C18' AND escenario = 4 AND registro = 'main'), 1, (SELECT id FROM carga_ids WHERE tabla = 'C19' AND escenario = 4 AND registro = 'main'), 480) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C20', 4, 'main', id FROM fila;

-- C21 cuentas_contables
WITH fila AS (
    INSERT INTO siged.cuentas_contables (codigo, nombre, activa) VALUES ('CARGA-VENTAS', 'Ventas de mercancías', TRUE) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C21', 4, 'main', id FROM fila;

-- C22 polizas_contables
WITH fila AS (
    INSERT INTO siged.polizas_contables (folio, fecha_contable, tipo, concepto, factura, estado) VALUES ('CARGA-POL-4', '2026-04-06', 'FACTURA_PROVEEDOR', 'Reconocimiento simulado de compra de Nintendo Switch – Modelo OLED', (SELECT id FROM carga_ids WHERE tabla = 'B19' AND escenario = 4 AND registro = 'main'), 'CONTABILIZADA') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C22', 4, 'main', id FROM fila;

-- C23 movimientos_poliza
WITH fila AS (
    INSERT INTO siged.movimientos_poliza (poliza, numero_linea, cuenta, lado, importe) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C22' AND escenario = 4 AND registro = 'main'), 1, (SELECT id FROM carga_ids WHERE tabla = 'C21' AND escenario = 3 AND registro = 'main'), 'C', 83140) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C23', 4, 'main', id FROM fila;
WITH fila AS (
    INSERT INTO siged.movimientos_poliza (poliza, numero_linea, cuenta, lado, importe) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C22' AND escenario = 4 AND registro = 'main'), 2, (SELECT id FROM carga_ids WHERE tabla = 'C21' AND escenario = 2 AND registro = 'main'), 'A', 83140) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C23', 4, 'abono', id FROM fila;

-- C24 periodos_contables
WITH fila AS (
    INSERT INTO siged.periodos_contables (fecha_inicio, fecha_fin_exclusiva, estado) VALUES ('2026-04-01', '2026-05-01', 'A') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C24', 4, 'main', id FROM fila;

-- C25 cuentas_bancarias_empresa
WITH fila AS (
    INSERT INTO siged.cuentas_bancarias_empresa (institucion, referencia_cuenta, moneda, activa) VALUES ('TESORERIA-SIMULADA', 'CUENTA-FICTICIA-4', 'MXN', TRUE) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C25', 4, 'main', id FROM fila;

-- C27 cuentas_por_pagar
WITH fila AS (
    INSERT INTO siged.cuentas_por_pagar (factura, reconocida_en) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B19' AND escenario = 4 AND registro = 'main'), '2026-04-06T15:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C27', 4, 'main', id FROM fila;

-- C28 cuentas_por_cobrar
WITH fila AS (
    INSERT INTO siged.cuentas_por_cobrar (nota_credito, reconocido_en, importe_original) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B19' AND escenario = 4 AND registro = 'nota'), '2026-04-18T14:00:00+00:00', 4057) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C28', 4, 'main', id FROM fila;

-- C29 presupuestos
WITH fila AS (
    INSERT INTO siged.presupuestos (codigo, periodo, moneda, estado) VALUES ('CARGA-PRES-4', (SELECT id FROM carga_ids WHERE tabla = 'C24' AND escenario = 4 AND registro = 'main'), 'MXN', 'APROBADO') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C29', 4, 'main', id FROM fila;

-- C30 partidas_presupuesto
WITH fila AS (
    INSERT INTO siged.partidas_presupuesto (presupuesto, numero_linea, centro, cuenta, importe) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C29' AND escenario = 4 AND registro = 'main'), 1, (SELECT id FROM carga_ids WHERE tabla = 'C08' AND escenario = 4 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'C21' AND escenario = 3 AND registro = 'main'), 124710) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C30', 4, 'main', id FROM fila;

-- C31 usuarios
WITH fila AS (
    INSERT INTO siged.usuarios (identificador, verificador, empleado, activa) VALUES ('operador.4@siged.example', decode('44454D4F5F4355454E54415F444553484142494C4954414441', 'hex'), (SELECT id FROM carga_ids WHERE tabla = 'C11' AND escenario = 4 AND registro = 'main'), FALSE) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C31', 4, 'main', id FROM fila;

-- C32 roles
WITH fila AS (
    INSERT INTO siged.roles (codigo, descripcion) VALUES ('CARGA-ROL-4', 'Rol de Finanzas') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C32', 4, 'main', id FROM fila;

-- C33 permisos
WITH fila AS (
    INSERT INTO siged.permisos (codigo, descripcion) VALUES ('CARGA-PERM-4', 'Consultar operaciones de Finanzas') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C33', 4, 'main', id FROM fila;

-- C34 usuarios_roles
WITH fila AS (
    INSERT INTO siged.usuarios_roles (usuario, rol, desde) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 4 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'C32' AND escenario = 4 AND registro = 'main'), '2026-04-01T12:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C34', 4, 'main', id FROM fila;

-- C35 roles_permisos
WITH fila AS (
    INSERT INTO siged.roles_permisos (rol, permiso) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C32' AND escenario = 4 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'C33' AND escenario = 4 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C35', 4, 'main', id FROM fila;

-- C36 sesiones_usuario
WITH fila AS (
    INSERT INTO siged.sesiones_usuario (usuario, referencia_protegida, iniciada_en, vence_en, revocada_en) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 4 AND registro = 'main'), decode('44454D4F5F4355454E54415F444553484142494C4954414441', 'hex'), '2026-04-02T09:00:00+00:00', '2026-04-02T10:00:00+00:00', '2026-04-02T10:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C36', 4, 'main', id FROM fila;

-- C37 intentos_acceso
WITH fila AS (
    INSERT INTO siged.intentos_acceso (usuario, referencia, ocurrido_en, resultado) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 4 AND registro = 'main'), 'CARGA-INT-4', '2026-04-03T12:00:00+00:00', 'CUENTA_INACTIVA') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C37', 4, 'main', id FROM fila;

-- C38 factores_autenticacion
WITH fila AS (
    INSERT INTO siged.factores_autenticacion (usuario, tipo, referencia, registrado_en, revocado_en) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 4 AND registro = 'main'), 'FACTOR_SIMULADO', 'CARGA-FACTOR-4', '2026-04-01T09:00:00+00:00', '2026-04-01T10:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C38', 4, 'main', id FROM fila;

-- C39 tokens_recuperacion
WITH fila AS (
    INSERT INTO siged.tokens_recuperacion (usuario, referencia_protegida, emitida_en, vence_en) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 4 AND registro = 'main'), decode('44454D4F5F4355454E54415F444553484142494C4954414441', 'hex'), '2026-04-01T09:00:00+00:00', '2026-04-01T10:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C39', 4, 'main', id FROM fila;

-- C40 bitacoras_acceso
WITH fila AS (
    INSERT INTO siged.bitacoras_acceso (usuario, recurso, operacion, ocurrido_en, resultado) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 4 AND registro = 'main'), 'CATALOGO_PRODUCTOS', 'CONSULTAR', '2026-04-03T12:00:00+00:00', 'DENEGADO') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C40', 4, 'main', id FROM fila;

-- C45 documentos_corporativos
WITH fila AS (
    INSERT INTO siged.documentos_corporativos (codigo, titulo, clase) VALUES ('CARGA-DOC-4', 'Guía de tesorería', 'MANUAL') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C45', 4, 'main', id FROM fila;

-- C47 incidentes_seguridad
WITH fila AS (
    INSERT INTO siged.incidentes_seguridad (referencia, reportante, abierto_en, estado) VALUES ('CARGA-INC-SEG-4', (SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 4 AND registro = 'main'), '2026-04-03T13:00:00+00:00', 'EN_REVISION') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C47', 4, 'main', id FROM fila;

-- C49 notificaciones_sistema
WITH fila AS (
    INSERT INTO siged.notificaciones_sistema (referencia, tipo, mensaje, creada_en) VALUES ('CARGA-AVISO-4', 'OPERACION', 'Se registró una recepción de Nintendo Switch – Modelo OLED.', '2026-04-06T16:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C49', 4, 'main', id FROM fila;

-- C50 destinatarios_notificacion
WITH fila AS (
    INSERT INTO siged.destinatarios_notificacion (notificacion, usuario) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C49' AND escenario = 4 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 4 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C50', 4, 'main', id FROM fila;

-- C01 sucursales
WITH fila AS (
    INSERT INTO siged.sucursales (codigo, nombre, tipo) VALUES ('CARGA-SUC-5', 'Sucursal Ramos Arizpe', 'TIENDA') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C01', 5, 'main', id FROM fila;

-- C02 departamentos_organizacionales
WITH fila AS (
    INSERT INTO siged.departamentos_organizacionales (codigo, nombre) VALUES ('CARGA-DEP-5', 'Calidad') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C02', 5, 'main', id FROM fila;

-- C03 areas_sucursal
WITH fila AS (
    INSERT INTO siged.areas_sucursal (establecimiento, departamento, codigo, nombre) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C01' AND escenario = 5 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'C02' AND escenario = 5 AND registro = 'main'), 'AREA-5', 'Área de Calidad') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C03', 5, 'main', id FROM fila;

-- C04 puestos_trabajo
WITH fila AS (
    INSERT INTO siged.puestos_trabajo (codigo, nombre, descripcion) VALUES ('CARGA-PUE-5', 'Inspector de calidad', 'Puesto de calidad') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C04', 5, 'main', id FROM fila;

-- C06 horarios_sucursal
WITH fila AS (
    INSERT INTO siged.horarios_sucursal (establecimiento, dia_semana, ordinal, abre, cierra) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C01' AND escenario = 5 AND registro = 'main'), 5, 1, '09:00:00', '20:00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C06', 5, 'main', id FROM fila;

-- C07 calendarios_operativos
WITH fila AS (
    INSERT INTO siged.calendarios_operativos (establecimiento, fecha, tipo, motivo) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C01' AND escenario = 5 AND registro = 'main'), '2026-05-26', 'CIERRE_PROGRAMADO', 'Inventario general de sucursal') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C07', 5, 'main', id FROM fila;

-- C08 centros_costo
WITH fila AS (
    INSERT INTO siged.centros_costo (codigo, nombre, activo) VALUES ('CARGA-CC-5', 'Centro de costo Calidad', TRUE) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C08', 5, 'main', id FROM fila;

-- C09 asignaciones_centro_costo
WITH fila AS (
    INSERT INTO siged.asignaciones_centro_costo (centro, area, desde) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C08' AND escenario = 5 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'C03' AND escenario = 5 AND registro = 'main'), '2025-01-02') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C09', 5, 'main', id FROM fila;

-- C10 activos_sucursal
WITH fila AS (
    INSERT INTO siged.activos_sucursal (establecimiento, codigo, nombre, alta_el) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C01' AND escenario = 5 AND registro = 'main'), 'CARGA-ACT-5', 'Mesa de inspección', '2025-01-03') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C10', 5, 'main', id FROM fila;

-- C11 empleados
WITH fila AS (
    INSERT INTO siged.empleados (numero_empleado, nombre, alta_el) VALUES ('CARGA-EMP-5', 'Valeria Ríos', '2025-01-02') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C11', 5, 'main', id FROM fila;

-- C12 contratos_laborales
WITH fila AS (
    INSERT INTO siged.contratos_laborales (empleado, folio, tipo, inicio) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C11' AND escenario = 5 AND registro = 'main'), 'CARGA-CONLAB-5', 'INDEFINIDO', '2025-01-02') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C12', 5, 'main', id FROM fila;

-- C13 turnos_empleado
WITH fila AS (
    INSERT INTO siged.turnos_empleado (empleado, area, inicio, fin) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C11' AND escenario = 5 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'C03' AND escenario = 5 AND registro = 'main'), '2026-05-10T09:00:00+00:00', '2026-05-10T17:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C13', 5, 'main', id FROM fila;

-- C14 asistencias
WITH fila AS (
    INSERT INTO siged.asistencias (turno, tipo, ocurrido_en, referencia) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C13' AND escenario = 5 AND registro = 'main'), 'ENTRADA', '2026-05-10T09:00:00+00:00', 'CARGA-ASIS-5') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C14', 5, 'main', id FROM fila;

-- C15 ausencias
WITH fila AS (
    INSERT INTO siged.ausencias (empleado, desde, hasta_exclusiva, tipo) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C11' AND escenario = 5 AND registro = 'main'), '2026-05-20', '2026-05-21', 'PERMISO') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C15', 5, 'main', id FROM fila;

-- C16 solicitudes_vacaciones
WITH fila AS (
    INSERT INTO siged.solicitudes_vacaciones (empleado, folio, desde, hasta_exclusiva, estado) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C11' AND escenario = 5 AND registro = 'main'), 'CARGA-VAC-5', '2026-05-24', '2026-05-25', 'SOLICITADA') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C16', 5, 'main', id FROM fila;

-- C17 periodos_nomina
WITH fila AS (
    INSERT INTO siged.periodos_nomina (codigo, inicio, fin_exclusivo, estado) VALUES ('CARGA-NOM-5', '2026-05-01', '2026-06-01', 'CERRADO') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C17', 5, 'main', id FROM fila;

-- C18 recibos_nomina
WITH fila AS (
    INSERT INTO siged.recibos_nomina (empleado, periodo, folio, emitido_en) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C11' AND escenario = 5 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'C17' AND escenario = 5 AND registro = 'main'), 'CARGA-RECIBO-5', '2026-05-28T12:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C18', 5, 'main', id FROM fila;

-- C19 conceptos_nomina
WITH fila AS (
    INSERT INTO siged.conceptos_nomina (codigo, descripcion, tipo) VALUES ('CARGA-CONCEPTO-5', 'Bono de calidad', 'PERCEPCION') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C19', 5, 'main', id FROM fila;

-- C20 detalles_recibo_nomina
WITH fila AS (
    INSERT INTO siged.detalles_recibo_nomina (recibo, numero_linea, concepto, importe) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C18' AND escenario = 5 AND registro = 'main'), 1, (SELECT id FROM carga_ids WHERE tabla = 'C19' AND escenario = 5 AND registro = 'main'), 700) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C20', 5, 'main', id FROM fila;

-- C21 cuentas_contables
WITH fila AS (
    INSERT INTO siged.cuentas_contables (codigo, nombre, activa) VALUES ('CARGA-CLIENTES', 'Cuentas por cobrar', TRUE) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C21', 5, 'main', id FROM fila;

-- C22 polizas_contables
WITH fila AS (
    INSERT INTO siged.polizas_contables (folio, fecha_contable, tipo, concepto, factura, estado) VALUES ('CARGA-POL-5', '2026-05-06', 'FACTURA_PROVEEDOR', 'Reconocimiento simulado de compra de MX Master 3S', (SELECT id FROM carga_ids WHERE tabla = 'B19' AND escenario = 5 AND registro = 'main'), 'CONTABILIZADA') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C22', 5, 'main', id FROM fila;

-- C23 movimientos_poliza
WITH fila AS (
    INSERT INTO siged.movimientos_poliza (poliza, numero_linea, cuenta, lado, importe) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C22' AND escenario = 5 AND registro = 'main'), 1, (SELECT id FROM carga_ids WHERE tabla = 'C21' AND escenario = 3 AND registro = 'main'), 'C', 26380) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C23', 5, 'main', id FROM fila;
WITH fila AS (
    INSERT INTO siged.movimientos_poliza (poliza, numero_linea, cuenta, lado, importe) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C22' AND escenario = 5 AND registro = 'main'), 2, (SELECT id FROM carga_ids WHERE tabla = 'C21' AND escenario = 2 AND registro = 'main'), 'A', 26380) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C23', 5, 'abono', id FROM fila;

-- C24 periodos_contables
WITH fila AS (
    INSERT INTO siged.periodos_contables (fecha_inicio, fecha_fin_exclusiva, estado) VALUES ('2026-05-01', '2026-06-01', 'A') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C24', 5, 'main', id FROM fila;

-- C25 cuentas_bancarias_empresa
WITH fila AS (
    INSERT INTO siged.cuentas_bancarias_empresa (institucion, referencia_cuenta, moneda, activa) VALUES ('TESORERIA-SIMULADA', 'CUENTA-FICTICIA-5', 'MXN', TRUE) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C25', 5, 'main', id FROM fila;

-- C27 cuentas_por_pagar
WITH fila AS (
    INSERT INTO siged.cuentas_por_pagar (factura, reconocida_en) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B19' AND escenario = 5 AND registro = 'main'), '2026-05-06T15:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C27', 5, 'main', id FROM fila;

-- C28 cuentas_por_cobrar
WITH fila AS (
    INSERT INTO siged.cuentas_por_cobrar (nota_credito, reconocido_en, importe_original) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B19' AND escenario = 5 AND registro = 'nota'), '2026-05-18T14:00:00+00:00', 1219) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C28', 5, 'main', id FROM fila;

-- C29 presupuestos
WITH fila AS (
    INSERT INTO siged.presupuestos (codigo, periodo, moneda, estado) VALUES ('CARGA-PRES-5', (SELECT id FROM carga_ids WHERE tabla = 'C24' AND escenario = 5 AND registro = 'main'), 'MXN', 'APROBADO') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C29', 5, 'main', id FROM fila;

-- C30 partidas_presupuesto
WITH fila AS (
    INSERT INTO siged.partidas_presupuesto (presupuesto, numero_linea, centro, cuenta, importe) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C29' AND escenario = 5 AND registro = 'main'), 1, (SELECT id FROM carga_ids WHERE tabla = 'C08' AND escenario = 5 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'C21' AND escenario = 3 AND registro = 'main'), 39570) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C30', 5, 'main', id FROM fila;

-- C31 usuarios
WITH fila AS (
    INSERT INTO siged.usuarios (identificador, verificador, empleado, activa) VALUES ('operador.5@siged.example', decode('44454D4F5F4355454E54415F444553484142494C4954414441', 'hex'), (SELECT id FROM carga_ids WHERE tabla = 'C11' AND escenario = 5 AND registro = 'main'), FALSE) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C31', 5, 'main', id FROM fila;

-- C32 roles
WITH fila AS (
    INSERT INTO siged.roles (codigo, descripcion) VALUES ('CARGA-ROL-5', 'Rol de Calidad') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C32', 5, 'main', id FROM fila;

-- C33 permisos
WITH fila AS (
    INSERT INTO siged.permisos (codigo, descripcion) VALUES ('CARGA-PERM-5', 'Consultar operaciones de Calidad') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C33', 5, 'main', id FROM fila;

-- C34 usuarios_roles
WITH fila AS (
    INSERT INTO siged.usuarios_roles (usuario, rol, desde) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 5 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'C32' AND escenario = 5 AND registro = 'main'), '2026-05-01T12:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C34', 5, 'main', id FROM fila;

-- C35 roles_permisos
WITH fila AS (
    INSERT INTO siged.roles_permisos (rol, permiso) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C32' AND escenario = 5 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'C33' AND escenario = 5 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C35', 5, 'main', id FROM fila;

-- C36 sesiones_usuario
WITH fila AS (
    INSERT INTO siged.sesiones_usuario (usuario, referencia_protegida, iniciada_en, vence_en, revocada_en) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 5 AND registro = 'main'), decode('44454D4F5F4355454E54415F444553484142494C4954414441', 'hex'), '2026-05-02T09:00:00+00:00', '2026-05-02T10:00:00+00:00', '2026-05-02T10:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C36', 5, 'main', id FROM fila;

-- C37 intentos_acceso
WITH fila AS (
    INSERT INTO siged.intentos_acceso (usuario, referencia, ocurrido_en, resultado) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 5 AND registro = 'main'), 'CARGA-INT-5', '2026-05-03T12:00:00+00:00', 'CUENTA_INACTIVA') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C37', 5, 'main', id FROM fila;

-- C38 factores_autenticacion
WITH fila AS (
    INSERT INTO siged.factores_autenticacion (usuario, tipo, referencia, registrado_en, revocado_en) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 5 AND registro = 'main'), 'FACTOR_SIMULADO', 'CARGA-FACTOR-5', '2026-05-01T09:00:00+00:00', '2026-05-01T10:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C38', 5, 'main', id FROM fila;

-- C39 tokens_recuperacion
WITH fila AS (
    INSERT INTO siged.tokens_recuperacion (usuario, referencia_protegida, emitida_en, vence_en) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 5 AND registro = 'main'), decode('44454D4F5F4355454E54415F444553484142494C4954414441', 'hex'), '2026-05-01T09:00:00+00:00', '2026-05-01T10:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C39', 5, 'main', id FROM fila;

-- C40 bitacoras_acceso
WITH fila AS (
    INSERT INTO siged.bitacoras_acceso (usuario, recurso, operacion, ocurrido_en, resultado) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 5 AND registro = 'main'), 'CATALOGO_PRODUCTOS', 'CONSULTAR', '2026-05-03T12:00:00+00:00', 'DENEGADO') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C40', 5, 'main', id FROM fila;

-- C45 documentos_corporativos
WITH fila AS (
    INSERT INTO siged.documentos_corporativos (codigo, titulo, clase) VALUES ('CARGA-DOC-5', 'Manual de calidad', 'MANUAL') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C45', 5, 'main', id FROM fila;

-- C46 versiones_documento
WITH fila AS (
    INSERT INTO siged.versiones_documento (documento, numero_version, publicador, publicada_en) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C45' AND escenario = 5 AND registro = 'main'), 1, (SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 1 AND registro = 'main'), '2026-05-01T08:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C46', 5, 'main', id FROM fila;

-- C47 incidentes_seguridad
WITH fila AS (
    INSERT INTO siged.incidentes_seguridad (referencia, reportante, abierto_en, estado) VALUES ('CARGA-INC-SEG-5', (SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 5 AND registro = 'main'), '2026-05-03T13:00:00+00:00', 'EN_REVISION') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C47', 5, 'main', id FROM fila;

-- C48 acciones_correctivas
WITH fila AS (
    INSERT INTO siged.acciones_correctivas (incidente, numero_accion, responsable, descripcion, registrada_en) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C47' AND escenario = 5 AND registro = 'main'), 1, (SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 1 AND registro = 'main'), 'Revisar el intento sobre la cuenta deshabilitada', '2026-05-04T12:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C48', 5, 'main', id FROM fila;

-- C49 notificaciones_sistema
WITH fila AS (
    INSERT INTO siged.notificaciones_sistema (referencia, tipo, mensaje, creada_en) VALUES ('CARGA-AVISO-5', 'OPERACION', 'Se registró una recepción de MX Master 3S.', '2026-05-06T16:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C49', 5, 'main', id FROM fila;

-- C50 destinatarios_notificacion
WITH fila AS (
    INSERT INTO siged.destinatarios_notificacion (notificacion, usuario) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C49' AND escenario = 5 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 5 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C50', 5, 'main', id FROM fila;

-- A06 cuentas_cliente
WITH fila AS (
    INSERT INTO siged.cuentas_cliente (cliente, programa, afiliada_en) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A01' AND escenario = 1 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'A49' AND escenario = 1 AND registro = 'main'), '2026-01-01T11:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A06', 1, 'main', id FROM fila;

-- A09 metodos_pago_cliente
WITH fila AS (
    INSERT INTO siged.metodos_pago_cliente (cliente, metodo, emisor, token_protegido, registrado_en) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A01' AND escenario = 1 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'A26' AND escenario = 2 AND registro = 'main'), 'PASARELA-SIMULADA', decode('44454D4F5F544F4B454E5F3010', 'hex'), '2026-01-01T11:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A09', 1, 'main', id FROM fila;

-- A11 productos
WITH fila AS (
    INSERT INTO siged.productos (marca, categoria, nombre, descripcion, activo) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A13' AND escenario = 1 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'A14' AND escenario = 1 AND registro = 'main'), 'iPhone 16', '128 GB de almacenamiento', TRUE) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A11', 1, 'main', id FROM fila;

-- A12 variantes_producto
WITH fila AS (
    INSERT INTO siged.variantes_producto (producto, sku, control_por_lote, activo) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A11' AND escenario = 1 AND registro = 'main'), 'CAT-IPHONE16-128-NEGRO', TRUE, TRUE) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A12', 1, 'main', id FROM fila;

-- A17 variantes_atributos
WITH fila AS (
    INSERT INTO siged.variantes_atributos (variante, valor) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A12' AND escenario = 1 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'A16' AND escenario = 1 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A17', 1, 'main', id FROM fila;

-- A18 imagenes_producto
WITH fila AS (
    INSERT INTO siged.imagenes_producto (producto, ordinal, referencia_recurso, texto_alternativo) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A11' AND escenario = 1 AND registro = 'main'), 1, 'https://support.apple.com/es-mx/121029', 'Ficha oficial de Apple iPhone 16') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A18', 1, 'main', id FROM fila;

-- A20 precios_producto
WITH fila AS (
    INSERT INTO siged.precios_producto (lista, variante, vigente_desde, importe) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A19' AND escenario = 1 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'A12' AND escenario = 1 AND registro = 'main'), '2026-01-01T09:00:00+00:00', 17999) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A20', 1, 'main', id FROM fila;

-- A21 terminales_venta
WITH fila AS (
    INSERT INTO siged.terminales_venta (establecimiento, codigo, activa) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C01' AND escenario = 1 AND registro = 'main'), 'CARGA-CAJA-1', TRUE) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A21', 1, 'main', id FROM fila;

-- A22 sesiones_caja
WITH fila AS (
    INSERT INTO siged.sesiones_caja (terminal, operador, abierta_en, cerrada_en, fondo_inicial) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A21' AND escenario = 1 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 1 AND registro = 'main'), '2026-01-10T09:00:00+00:00', '2026-01-10T18:00:00+00:00', 1500) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A22', 1, 'main', id FROM fila;

-- A23 ventas
WITH fila AS (
    INSERT INTO siged.ventas (folio, cliente_pos, sesion_caja) VALUES ('CARGA-POS-1', (SELECT id FROM carga_ids WHERE tabla = 'A01' AND escenario = 1 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'A22' AND escenario = 1 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A23', 1, 'main', id FROM fila;
WITH fila AS (
    INSERT INTO siged.ventas (folio, pedido) VALUES ('CARGA-WEB-1', (SELECT id FROM carga_ids WHERE tabla = 'A33' AND escenario = 1 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A23', 1, 'web', id FROM fila;

-- A24 detalles_venta
WITH fila AS (
    INSERT INTO siged.detalles_venta (venta, numero_linea, variante_pos, cantidad, precio_pos, descuento_pos, impuesto_pos) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A23' AND escenario = 1 AND registro = 'main'), 1, (SELECT id FROM carga_ids WHERE tabla = 'A12' AND escenario = 1 AND registro = 'main'), 2, 17999, 100, 0) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A24', 1, 'main', id FROM fila;

-- A25 pagos_venta
WITH fila AS (
    INSERT INTO siged.pagos_venta (venta_pos, metodo_pos, referencia_acto, importe_pos, aplicado_en) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A23' AND escenario = 1 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'A26' AND escenario = 1 AND registro = 'main'), 'CARGA-POS-PAGO-1', 35898, '2026-01-10T11:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A25', 1, 'main', id FROM fila;

-- A27 movimientos_caja
WITH fila AS (
    INSERT INTO siged.movimientos_caja (sesion, referencia, tipo, importe, ocurrido_en, motivo) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A22' AND escenario = 1 AND registro = 'main'), 'CARGA-RETIRO-1', 'RETIRO', 1000, '2026-01-10T17:00:00+00:00', 'Retiro de efectivo a caja fuerte') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A27', 1, 'main', id FROM fila;

-- A28 cortes_caja
WITH fila AS (
    INSERT INTO siged.cortes_caja (sesion, numero_corte, contado_en, efectivo_contado) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A22' AND escenario = 1 AND registro = 'main'), 1, '2026-01-10T18:00:00+00:00', 36398) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A28', 1, 'main', id FROM fila;

-- A29 comprobantes_venta
WITH fila AS (
    INSERT INTO siged.comprobantes_venta (venta, folio, emitido_en, tipo) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A23' AND escenario = 1 AND registro = 'main'), 'CARGA-TICKET-1', '2026-01-10T11:00:00+00:00', 'TICKET_SIMULADO') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A29', 1, 'main', id FROM fila;

-- A30 historial_estado_venta
WITH fila AS (
    INSERT INTO siged.historial_estado_venta (venta, numero_evento, estado_destino, ocurrido_en, referencia_acto, actor) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A23' AND escenario = 1 AND registro = 'main'), 1, 'PREPARACION', '2026-01-10T10:00:00+00:00', 'CARGA-VTA-POS-INI-1', (SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 1 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A30', 1, 'main-inicio', id FROM fila;
WITH fila AS (
    INSERT INTO siged.historial_estado_venta (venta, numero_evento, estado_destino, ocurrido_en, referencia_acto, actor) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A23' AND escenario = 1 AND registro = 'main'), 2, 'CONFIRMADA', '2026-01-10T11:00:00+00:00', 'CARGA-VTA-POS-FIN-1', (SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 1 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A30', 1, 'main-fin', id FROM fila;
WITH fila AS (
    INSERT INTO siged.historial_estado_venta (venta, numero_evento, estado_destino, ocurrido_en, referencia_acto, actor) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A23' AND escenario = 1 AND registro = 'web'), 1, 'PREPARACION', '2026-01-11T10:00:00+00:00', 'CARGA-VTA-WEB-INI-1', (SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 1 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A30', 1, 'web-inicio', id FROM fila;

-- A31 carritos_compra
WITH fila AS (
    INSERT INTO siged.carritos_compra (cuenta, creado_en, cerrado_en) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A06' AND escenario = 1 AND registro = 'main'), '2026-01-11T09:00:00+00:00', '2026-01-11T10:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A31', 1, 'main', id FROM fila;

-- A32 articulos_carrito
WITH fila AS (
    INSERT INTO siged.articulos_carrito (carrito, variante, cantidad) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A31' AND escenario = 1 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'A12' AND escenario = 1 AND registro = 'main'), 2) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A32', 1, 'main', id FROM fila;

-- A34 detalles_pedido
WITH fila AS (
    INSERT INTO siged.detalles_pedido (pedido, numero_linea, variante, cantidad_pedida, precio_unitario, descuento_linea, impuesto_linea) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A33' AND escenario = 1 AND registro = 'main'), 1, (SELECT id FROM carga_ids WHERE tabla = 'A12' AND escenario = 1 AND registro = 'main'), 2, 17999, 0, 0) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A34', 1, 'main', id FROM fila;

-- A35 historial_estado_pedido
WITH fila AS (
    INSERT INTO siged.historial_estado_pedido (pedido, numero_evento, estado_destino, ocurrido_en, referencia_acto, actor) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A33' AND escenario = 1 AND registro = 'main'), 1, 'PENDIENTE', '2026-01-11T10:00:00+00:00', 'CARGA-ESTPED-1-1', (SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 1 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A35', 1, 'evt1', id FROM fila;
WITH fila AS (
    INSERT INTO siged.historial_estado_pedido (pedido, numero_evento, estado_destino, ocurrido_en, referencia_acto, actor) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A33' AND escenario = 1 AND registro = 'main'), 3, 'EN_PREPARACION', '2026-01-11T12:00:00+00:00', 'CARGA-ESTPED-3-1', (SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 1 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A35', 1, 'evt3', id FROM fila;

-- A38 transacciones_pago
WITH fila AS (
    INSERT INTO siged.transacciones_pago (pedido, metodo, origen, referencia, tipo, resultado, ocurrido_en, importe) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A33' AND escenario = 1 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'A26' AND escenario = 2 AND registro = 'main'), 'PASARELA-SIMULADA', 'CARGA-CAPTURA-1', 'CAPTURA', 'APROBADA', '2026-01-11T11:00:00+00:00', 35998) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A38', 1, 'main', id FROM fila;

-- A39 resenas_producto
WITH fila AS (
    INSERT INTO siged.resenas_producto (cliente, producto, calificacion, comentario, publicada_en) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A01' AND escenario = 1 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'A11' AND escenario = 1 AND registro = 'main'), 5, 'Reseña ficticia para probar el catálogo', '2026-01-13T12:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A39', 1, 'main', id FROM fila;

-- A40 listas_deseos
WITH fila AS (
    INSERT INTO siged.listas_deseos (cliente, producto, guardado_en) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A01' AND escenario = 1 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'A11' AND escenario = 1 AND registro = 'main'), '2026-01-09T12:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A40', 1, 'main', id FROM fila;

-- A43 productos_promocion
WITH fila AS (
    INSERT INTO siged.productos_promocion (promocion, variante) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A41' AND escenario = 1 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'A12' AND escenario = 1 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A43', 1, 'main', id FROM fila;

-- A45 redenciones_cupon
WITH fila AS (
    INSERT INTO siged.redenciones_cupon (cupon, venta, registrado_en) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A44' AND escenario = 1 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'A23' AND escenario = 1 AND registro = 'main'), '2026-01-10T11:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A45', 1, 'main', id FROM fila;

-- A46 devoluciones_venta
WITH fila AS (
    INSERT INTO siged.devoluciones_venta (venta, folio, solicitada_en, estado) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A23' AND escenario = 1 AND registro = 'main'), 'CARGA-DEVCLI-1', '2026-01-14T09:00:00+00:00', 'ACEPTADA') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A46', 1, 'main', id FROM fila;

-- A47 detalles_devolucion
WITH fila AS (
    INSERT INTO siged.detalles_devolucion (devolucion, partida_venta, cantidad_solicitada, cantidad_aceptada, inicio_asignacion) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A46' AND escenario = 1 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'A24' AND escenario = 1 AND registro = 'main'), 1, 1, 1) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A47', 1, 'main', id FROM fila;

-- A48 reembolsos
WITH fila AS (
    INSERT INTO siged.reembolsos (pago, devolucion, referencia, importe, registrada_en, estado) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A25' AND escenario = 1 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'A46' AND escenario = 1 AND registro = 'main'), 'CARGA-REEMB-1', 17949, '2026-01-14T12:00:00+00:00', 'CONFIRMADO') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A48', 1, 'main', id FROM fila;

-- A50 movimientos_puntos
WITH fila AS (
    INSERT INTO siged.movimientos_puntos (cuenta, tipo, variacion, referencia, confirmado_en) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A06' AND escenario = 1 AND registro = 'main'), 'ACUMULACION', 359, 'CARGA-PUNTOS-MOV-1', '2026-01-12T13:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A50', 1, 'main', id FROM fila;

-- A06 cuentas_cliente
WITH fila AS (
    INSERT INTO siged.cuentas_cliente (cliente, programa, afiliada_en) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A01' AND escenario = 2 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'A49' AND escenario = 2 AND registro = 'main'), '2026-02-01T11:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A06', 2, 'main', id FROM fila;

-- A09 metodos_pago_cliente
WITH fila AS (
    INSERT INTO siged.metodos_pago_cliente (cliente, metodo, emisor, token_protegido, registrado_en) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A01' AND escenario = 2 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'A26' AND escenario = 2 AND registro = 'main'), 'PASARELA-SIMULADA', decode('44454D4F5F544F4B454E5F3020', 'hex'), '2026-02-01T11:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A09', 2, 'main', id FROM fila;

-- A11 productos
WITH fila AS (
    INSERT INTO siged.productos (marca, categoria, nombre, descripcion, activo) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A13' AND escenario = 2 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'A14' AND escenario = 2 AND registro = 'main'), 'Galaxy Tab S10 Ultra', 'Wi-Fi, pantalla de 14.6 pulgadas, 256 GB', TRUE) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A11', 2, 'main', id FROM fila;

-- A12 variantes_producto
WITH fila AS (
    INSERT INTO siged.variantes_producto (producto, sku, control_por_lote, activo) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A11' AND escenario = 2 AND registro = 'main'), 'CAT-TAB-S10-ULTRA-256-GRIS', TRUE, TRUE) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A12', 2, 'main', id FROM fila;

-- A17 variantes_atributos
WITH fila AS (
    INSERT INTO siged.variantes_atributos (variante, valor) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A12' AND escenario = 2 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'A16' AND escenario = 2 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A17', 2, 'main', id FROM fila;

-- A18 imagenes_producto
WITH fila AS (
    INSERT INTO siged.imagenes_producto (producto, ordinal, referencia_recurso, texto_alternativo) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A11' AND escenario = 2 AND registro = 'main'), 1, 'https://www.samsung.com/mx/tablets/galaxy-tab-s/galaxy-tab-s10-ultra-gray-256gb-sm-x920nzaamxo/buy/', 'Ficha oficial de Samsung Galaxy Tab S10 Ultra') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A18', 2, 'main', id FROM fila;

-- A20 precios_producto
WITH fila AS (
    INSERT INTO siged.precios_producto (lista, variante, vigente_desde, importe) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A19' AND escenario = 2 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'A12' AND escenario = 2 AND registro = 'main'), '2026-02-01T09:00:00+00:00', 22999) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A20', 2, 'main', id FROM fila;

-- A21 terminales_venta
WITH fila AS (
    INSERT INTO siged.terminales_venta (establecimiento, codigo, activa) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C01' AND escenario = 2 AND registro = 'main'), 'CARGA-CAJA-2', TRUE) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A21', 2, 'main', id FROM fila;

-- A22 sesiones_caja
WITH fila AS (
    INSERT INTO siged.sesiones_caja (terminal, operador, abierta_en, cerrada_en, fondo_inicial) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A21' AND escenario = 2 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 2 AND registro = 'main'), '2026-02-10T09:00:00+00:00', '2026-02-10T18:00:00+00:00', 1500) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A22', 2, 'main', id FROM fila;

-- A23 ventas
WITH fila AS (
    INSERT INTO siged.ventas (folio, cliente_pos, sesion_caja) VALUES ('CARGA-POS-2', (SELECT id FROM carga_ids WHERE tabla = 'A01' AND escenario = 2 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'A22' AND escenario = 2 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A23', 2, 'main', id FROM fila;
WITH fila AS (
    INSERT INTO siged.ventas (folio, pedido) VALUES ('CARGA-WEB-2', (SELECT id FROM carga_ids WHERE tabla = 'A33' AND escenario = 2 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A23', 2, 'web', id FROM fila;

-- A24 detalles_venta
WITH fila AS (
    INSERT INTO siged.detalles_venta (venta, numero_linea, variante_pos, cantidad, precio_pos, descuento_pos, impuesto_pos) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A23' AND escenario = 2 AND registro = 'main'), 1, (SELECT id FROM carga_ids WHERE tabla = 'A12' AND escenario = 2 AND registro = 'main'), 2, 22999, 100, 0) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A24', 2, 'main', id FROM fila;

-- A25 pagos_venta
WITH fila AS (
    INSERT INTO siged.pagos_venta (venta_pos, metodo_pos, referencia_acto, importe_pos, aplicado_en) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A23' AND escenario = 2 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'A26' AND escenario = 1 AND registro = 'main'), 'CARGA-POS-PAGO-2', 45898, '2026-02-10T11:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A25', 2, 'main', id FROM fila;
WITH fila AS (
    INSERT INTO siged.pagos_venta (referencia_acto, captura, aplicado_en) VALUES ('CARGA-WEB-PAGO-2', (SELECT id FROM carga_ids WHERE tabla = 'A38' AND escenario = 2 AND registro = 'main'), '2026-02-11T11:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A25', 2, 'web', id FROM fila;

-- A27 movimientos_caja
WITH fila AS (
    INSERT INTO siged.movimientos_caja (sesion, referencia, tipo, importe, ocurrido_en, motivo) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A22' AND escenario = 2 AND registro = 'main'), 'CARGA-RETIRO-2', 'RETIRO', 1000, '2026-02-10T17:00:00+00:00', 'Retiro de efectivo a caja fuerte') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A27', 2, 'main', id FROM fila;

-- A28 cortes_caja
WITH fila AS (
    INSERT INTO siged.cortes_caja (sesion, numero_corte, contado_en, efectivo_contado) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A22' AND escenario = 2 AND registro = 'main'), 1, '2026-02-10T18:00:00+00:00', 46398) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A28', 2, 'main', id FROM fila;

-- A29 comprobantes_venta
WITH fila AS (
    INSERT INTO siged.comprobantes_venta (venta, folio, emitido_en, tipo) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A23' AND escenario = 2 AND registro = 'main'), 'CARGA-TICKET-2', '2026-02-10T11:00:00+00:00', 'TICKET_SIMULADO') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A29', 2, 'main', id FROM fila;

-- A30 historial_estado_venta
WITH fila AS (
    INSERT INTO siged.historial_estado_venta (venta, numero_evento, estado_destino, ocurrido_en, referencia_acto, actor) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A23' AND escenario = 2 AND registro = 'main'), 1, 'PREPARACION', '2026-02-10T10:00:00+00:00', 'CARGA-VTA-POS-INI-2', (SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 2 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A30', 2, 'main-inicio', id FROM fila;
WITH fila AS (
    INSERT INTO siged.historial_estado_venta (venta, numero_evento, estado_destino, ocurrido_en, referencia_acto, actor) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A23' AND escenario = 2 AND registro = 'main'), 2, 'CONFIRMADA', '2026-02-10T11:00:00+00:00', 'CARGA-VTA-POS-FIN-2', (SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 2 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A30', 2, 'main-fin', id FROM fila;
WITH fila AS (
    INSERT INTO siged.historial_estado_venta (venta, numero_evento, estado_destino, ocurrido_en, referencia_acto, actor) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A23' AND escenario = 2 AND registro = 'web'), 1, 'PREPARACION', '2026-02-11T10:00:00+00:00', 'CARGA-VTA-WEB-INI-2', (SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 2 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A30', 2, 'web-inicio', id FROM fila;
WITH fila AS (
    INSERT INTO siged.historial_estado_venta (venta, numero_evento, estado_destino, ocurrido_en, referencia_acto, actor, captura) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A23' AND escenario = 2 AND registro = 'web'), 2, 'CONFIRMADA', '2026-02-11T11:00:00+00:00', 'CARGA-VTA-WEB-FIN-2', (SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 2 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'A38' AND escenario = 2 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A30', 2, 'web-fin', id FROM fila;

-- A31 carritos_compra
WITH fila AS (
    INSERT INTO siged.carritos_compra (cuenta, creado_en, cerrado_en) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A06' AND escenario = 2 AND registro = 'main'), '2026-02-11T09:00:00+00:00', '2026-02-11T10:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A31', 2, 'main', id FROM fila;

-- A32 articulos_carrito
WITH fila AS (
    INSERT INTO siged.articulos_carrito (carrito, variante, cantidad) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A31' AND escenario = 2 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'A12' AND escenario = 2 AND registro = 'main'), 2) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A32', 2, 'main', id FROM fila;

-- A34 detalles_pedido
WITH fila AS (
    INSERT INTO siged.detalles_pedido (pedido, numero_linea, variante, cantidad_pedida, precio_unitario, descuento_linea, impuesto_linea) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A33' AND escenario = 2 AND registro = 'main'), 1, (SELECT id FROM carga_ids WHERE tabla = 'A12' AND escenario = 2 AND registro = 'main'), 2, 22999, 0, 0) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A34', 2, 'main', id FROM fila;

-- A35 historial_estado_pedido
WITH fila AS (
    INSERT INTO siged.historial_estado_pedido (pedido, numero_evento, estado_destino, ocurrido_en, referencia_acto, actor) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A33' AND escenario = 2 AND registro = 'main'), 1, 'PENDIENTE', '2026-02-11T10:00:00+00:00', 'CARGA-ESTPED-1-2', (SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 2 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A35', 2, 'evt1', id FROM fila;
WITH fila AS (
    INSERT INTO siged.historial_estado_pedido (pedido, numero_evento, estado_destino, ocurrido_en, referencia_acto, actor, captura) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A33' AND escenario = 2 AND registro = 'main'), 2, 'CONFIRMADO', '2026-02-11T11:00:00+00:00', 'CARGA-ESTPED-2-2', (SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 2 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'A38' AND escenario = 2 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A35', 2, 'evt2', id FROM fila;
WITH fila AS (
    INSERT INTO siged.historial_estado_pedido (pedido, numero_evento, estado_destino, ocurrido_en, referencia_acto, actor) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A33' AND escenario = 2 AND registro = 'main'), 3, 'EN_PREPARACION', '2026-02-11T12:00:00+00:00', 'CARGA-ESTPED-3-2', (SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 2 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A35', 2, 'evt3', id FROM fila;

-- A39 resenas_producto
WITH fila AS (
    INSERT INTO siged.resenas_producto (cliente, producto, calificacion, comentario, publicada_en) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A01' AND escenario = 2 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'A11' AND escenario = 2 AND registro = 'main'), 4, 'Reseña ficticia para probar el catálogo', '2026-02-13T12:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A39', 2, 'main', id FROM fila;

-- A40 listas_deseos
WITH fila AS (
    INSERT INTO siged.listas_deseos (cliente, producto, guardado_en) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A01' AND escenario = 2 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'A11' AND escenario = 2 AND registro = 'main'), '2026-02-09T12:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A40', 2, 'main', id FROM fila;

-- A43 productos_promocion
WITH fila AS (
    INSERT INTO siged.productos_promocion (promocion, variante) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A41' AND escenario = 2 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'A12' AND escenario = 2 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A43', 2, 'main', id FROM fila;

-- A45 redenciones_cupon
WITH fila AS (
    INSERT INTO siged.redenciones_cupon (cupon, venta, registrado_en) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A44' AND escenario = 2 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'A23' AND escenario = 2 AND registro = 'main'), '2026-02-10T11:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A45', 2, 'main', id FROM fila;

-- A46 devoluciones_venta
WITH fila AS (
    INSERT INTO siged.devoluciones_venta (venta, folio, solicitada_en, estado) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A23' AND escenario = 2 AND registro = 'main'), 'CARGA-DEVCLI-2', '2026-02-14T09:00:00+00:00', 'ACEPTADA') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A46', 2, 'main', id FROM fila;

-- A47 detalles_devolucion
WITH fila AS (
    INSERT INTO siged.detalles_devolucion (devolucion, partida_venta, cantidad_solicitada, cantidad_aceptada, inicio_asignacion) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A46' AND escenario = 2 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'A24' AND escenario = 2 AND registro = 'main'), 1, 1, 1) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A47', 2, 'main', id FROM fila;

-- A48 reembolsos
WITH fila AS (
    INSERT INTO siged.reembolsos (pago, devolucion, referencia, importe, registrada_en, estado) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A25' AND escenario = 2 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'A46' AND escenario = 2 AND registro = 'main'), 'CARGA-REEMB-2', 22949, '2026-02-14T12:00:00+00:00', 'CONFIRMADO') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A48', 2, 'main', id FROM fila;

-- A50 movimientos_puntos
WITH fila AS (
    INSERT INTO siged.movimientos_puntos (cuenta, tipo, variacion, referencia, confirmado_en) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A06' AND escenario = 2 AND registro = 'main'), 'ACUMULACION', 459, 'CARGA-PUNTOS-MOV-2', '2026-02-12T13:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A50', 2, 'main', id FROM fila;

-- A06 cuentas_cliente
WITH fila AS (
    INSERT INTO siged.cuentas_cliente (cliente, programa, afiliada_en) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A01' AND escenario = 3 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'A49' AND escenario = 3 AND registro = 'main'), '2026-03-01T11:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A06', 3, 'main', id FROM fila;

-- A11 productos
WITH fila AS (
    INSERT INTO siged.productos (marca, categoria, nombre, descripcion, activo) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A13' AND escenario = 3 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'A14' AND escenario = 3 AND registro = 'main'), 'WH-1000XM5', 'Audífonos inalámbricos con cancelación de ruido', TRUE) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A11', 3, 'main', id FROM fila;

-- A12 variantes_producto
WITH fila AS (
    INSERT INTO siged.variantes_producto (producto, sku, control_por_lote, activo) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A11' AND escenario = 3 AND registro = 'main'), 'CAT-WH-1000XM5-NEGRO', TRUE, TRUE) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A12', 3, 'main', id FROM fila;

-- A17 variantes_atributos
WITH fila AS (
    INSERT INTO siged.variantes_atributos (variante, valor) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A12' AND escenario = 3 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'A16' AND escenario = 3 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A17', 3, 'main', id FROM fila;

-- A18 imagenes_producto
WITH fila AS (
    INSERT INTO siged.imagenes_producto (producto, ordinal, referencia_recurso, texto_alternativo) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A11' AND escenario = 3 AND registro = 'main'), 1, 'https://www.sony.com.mx/electronics/diadema-auriculares/wh-1000xm5/specifications', 'Ficha oficial de Sony WH-1000XM5') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A18', 3, 'main', id FROM fila;

-- A20 precios_producto
WITH fila AS (
    INSERT INTO siged.precios_producto (lista, variante, vigente_desde, importe) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A19' AND escenario = 3 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'A12' AND escenario = 3 AND registro = 'main'), '2026-03-01T09:00:00+00:00', 5499) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A20', 3, 'main', id FROM fila;

-- A21 terminales_venta
WITH fila AS (
    INSERT INTO siged.terminales_venta (establecimiento, codigo, activa) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C01' AND escenario = 3 AND registro = 'main'), 'CARGA-CAJA-3', TRUE) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A21', 3, 'main', id FROM fila;

-- A22 sesiones_caja
WITH fila AS (
    INSERT INTO siged.sesiones_caja (terminal, operador, abierta_en, cerrada_en, fondo_inicial) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A21' AND escenario = 3 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 3 AND registro = 'main'), '2026-03-10T09:00:00+00:00', '2026-03-10T18:00:00+00:00', 1500) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A22', 3, 'main', id FROM fila;

-- A23 ventas
WITH fila AS (
    INSERT INTO siged.ventas (folio, cliente_pos, sesion_caja) VALUES ('CARGA-POS-3', (SELECT id FROM carga_ids WHERE tabla = 'A01' AND escenario = 3 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'A22' AND escenario = 3 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A23', 3, 'main', id FROM fila;
WITH fila AS (
    INSERT INTO siged.ventas (folio, pedido) VALUES ('CARGA-WEB-3', (SELECT id FROM carga_ids WHERE tabla = 'A33' AND escenario = 3 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A23', 3, 'web', id FROM fila;

-- A24 detalles_venta
WITH fila AS (
    INSERT INTO siged.detalles_venta (venta, numero_linea, variante_pos, cantidad, precio_pos, descuento_pos, impuesto_pos) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A23' AND escenario = 3 AND registro = 'main'), 1, (SELECT id FROM carga_ids WHERE tabla = 'A12' AND escenario = 3 AND registro = 'main'), 2, 5499, 100, 0) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A24', 3, 'main', id FROM fila;

-- A25 pagos_venta
WITH fila AS (
    INSERT INTO siged.pagos_venta (venta_pos, metodo_pos, referencia_acto, importe_pos, aplicado_en) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A23' AND escenario = 3 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'A26' AND escenario = 1 AND registro = 'main'), 'CARGA-POS-PAGO-3', 10898, '2026-03-10T11:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A25', 3, 'main', id FROM fila;
WITH fila AS (
    INSERT INTO siged.pagos_venta (referencia_acto, captura, aplicado_en) VALUES ('CARGA-WEB-PAGO-3', (SELECT id FROM carga_ids WHERE tabla = 'A38' AND escenario = 3 AND registro = 'main'), '2026-03-11T11:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A25', 3, 'web', id FROM fila;

-- A27 movimientos_caja
WITH fila AS (
    INSERT INTO siged.movimientos_caja (sesion, referencia, tipo, importe, ocurrido_en, motivo) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A22' AND escenario = 3 AND registro = 'main'), 'CARGA-RETIRO-3', 'RETIRO', 1000, '2026-03-10T17:00:00+00:00', 'Retiro de efectivo a caja fuerte') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A27', 3, 'main', id FROM fila;

-- A28 cortes_caja
WITH fila AS (
    INSERT INTO siged.cortes_caja (sesion, numero_corte, contado_en, efectivo_contado) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A22' AND escenario = 3 AND registro = 'main'), 1, '2026-03-10T18:00:00+00:00', 11398) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A28', 3, 'main', id FROM fila;

-- A29 comprobantes_venta
WITH fila AS (
    INSERT INTO siged.comprobantes_venta (venta, folio, emitido_en, tipo) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A23' AND escenario = 3 AND registro = 'main'), 'CARGA-TICKET-3', '2026-03-10T11:00:00+00:00', 'TICKET_SIMULADO') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A29', 3, 'main', id FROM fila;

-- A30 historial_estado_venta
WITH fila AS (
    INSERT INTO siged.historial_estado_venta (venta, numero_evento, estado_destino, ocurrido_en, referencia_acto, actor) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A23' AND escenario = 3 AND registro = 'main'), 1, 'PREPARACION', '2026-03-10T10:00:00+00:00', 'CARGA-VTA-POS-INI-3', (SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 3 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A30', 3, 'main-inicio', id FROM fila;
WITH fila AS (
    INSERT INTO siged.historial_estado_venta (venta, numero_evento, estado_destino, ocurrido_en, referencia_acto, actor) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A23' AND escenario = 3 AND registro = 'main'), 2, 'CONFIRMADA', '2026-03-10T11:00:00+00:00', 'CARGA-VTA-POS-FIN-3', (SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 3 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A30', 3, 'main-fin', id FROM fila;
WITH fila AS (
    INSERT INTO siged.historial_estado_venta (venta, numero_evento, estado_destino, ocurrido_en, referencia_acto, actor) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A23' AND escenario = 3 AND registro = 'web'), 1, 'PREPARACION', '2026-03-11T10:00:00+00:00', 'CARGA-VTA-WEB-INI-3', (SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 3 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A30', 3, 'web-inicio', id FROM fila;
WITH fila AS (
    INSERT INTO siged.historial_estado_venta (venta, numero_evento, estado_destino, ocurrido_en, referencia_acto, actor, captura) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A23' AND escenario = 3 AND registro = 'web'), 2, 'CONFIRMADA', '2026-03-11T11:00:00+00:00', 'CARGA-VTA-WEB-FIN-3', (SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 3 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'A38' AND escenario = 3 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A30', 3, 'web-fin', id FROM fila;

-- A31 carritos_compra
WITH fila AS (
    INSERT INTO siged.carritos_compra (cuenta, creado_en, cerrado_en) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A06' AND escenario = 3 AND registro = 'main'), '2026-03-11T09:00:00+00:00', '2026-03-11T10:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A31', 3, 'main', id FROM fila;

-- A32 articulos_carrito
WITH fila AS (
    INSERT INTO siged.articulos_carrito (carrito, variante, cantidad) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A31' AND escenario = 3 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'A12' AND escenario = 3 AND registro = 'main'), 2) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A32', 3, 'main', id FROM fila;

-- A34 detalles_pedido
WITH fila AS (
    INSERT INTO siged.detalles_pedido (pedido, numero_linea, variante, cantidad_pedida, precio_unitario, descuento_linea, impuesto_linea) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A33' AND escenario = 3 AND registro = 'main'), 1, (SELECT id FROM carga_ids WHERE tabla = 'A12' AND escenario = 3 AND registro = 'main'), 2, 5499, 0, 0) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A34', 3, 'main', id FROM fila;

-- A35 historial_estado_pedido
WITH fila AS (
    INSERT INTO siged.historial_estado_pedido (pedido, numero_evento, estado_destino, ocurrido_en, referencia_acto, actor) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A33' AND escenario = 3 AND registro = 'main'), 1, 'PENDIENTE', '2026-03-11T10:00:00+00:00', 'CARGA-ESTPED-1-3', (SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 3 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A35', 3, 'evt1', id FROM fila;
WITH fila AS (
    INSERT INTO siged.historial_estado_pedido (pedido, numero_evento, estado_destino, ocurrido_en, referencia_acto, actor, captura) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A33' AND escenario = 3 AND registro = 'main'), 2, 'CONFIRMADO', '2026-03-11T11:00:00+00:00', 'CARGA-ESTPED-2-3', (SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 3 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'A38' AND escenario = 3 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A35', 3, 'evt2', id FROM fila;
WITH fila AS (
    INSERT INTO siged.historial_estado_pedido (pedido, numero_evento, estado_destino, ocurrido_en, referencia_acto, actor) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A33' AND escenario = 3 AND registro = 'main'), 3, 'EN_PREPARACION', '2026-03-11T12:00:00+00:00', 'CARGA-ESTPED-3-3', (SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 3 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A35', 3, 'evt3', id FROM fila;

-- A39 resenas_producto
WITH fila AS (
    INSERT INTO siged.resenas_producto (cliente, producto, calificacion, comentario, publicada_en) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A01' AND escenario = 3 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'A11' AND escenario = 3 AND registro = 'main'), 5, 'Reseña ficticia para probar el catálogo', '2026-03-13T12:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A39', 3, 'main', id FROM fila;

-- A40 listas_deseos
WITH fila AS (
    INSERT INTO siged.listas_deseos (cliente, producto, guardado_en) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A01' AND escenario = 3 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'A11' AND escenario = 3 AND registro = 'main'), '2026-03-09T12:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A40', 3, 'main', id FROM fila;

-- A43 productos_promocion
WITH fila AS (
    INSERT INTO siged.productos_promocion (promocion, variante) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A41' AND escenario = 3 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'A12' AND escenario = 3 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A43', 3, 'main', id FROM fila;

-- A45 redenciones_cupon
WITH fila AS (
    INSERT INTO siged.redenciones_cupon (cupon, venta, registrado_en) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A44' AND escenario = 3 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'A23' AND escenario = 3 AND registro = 'main'), '2026-03-10T11:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A45', 3, 'main', id FROM fila;

-- A46 devoluciones_venta
WITH fila AS (
    INSERT INTO siged.devoluciones_venta (venta, folio, solicitada_en, estado) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A23' AND escenario = 3 AND registro = 'main'), 'CARGA-DEVCLI-3', '2026-03-14T09:00:00+00:00', 'ACEPTADA') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A46', 3, 'main', id FROM fila;

-- A47 detalles_devolucion
WITH fila AS (
    INSERT INTO siged.detalles_devolucion (devolucion, partida_venta, cantidad_solicitada, cantidad_aceptada, inicio_asignacion) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A46' AND escenario = 3 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'A24' AND escenario = 3 AND registro = 'main'), 1, 1, 1) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A47', 3, 'main', id FROM fila;

-- A48 reembolsos
WITH fila AS (
    INSERT INTO siged.reembolsos (pago, devolucion, referencia, importe, registrada_en, estado) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A25' AND escenario = 3 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'A46' AND escenario = 3 AND registro = 'main'), 'CARGA-REEMB-3', 5449, '2026-03-14T12:00:00+00:00', 'CONFIRMADO') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A48', 3, 'main', id FROM fila;

-- A50 movimientos_puntos
WITH fila AS (
    INSERT INTO siged.movimientos_puntos (cuenta, tipo, variacion, referencia, confirmado_en) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A06' AND escenario = 3 AND registro = 'main'), 'ACUMULACION', 109, 'CARGA-PUNTOS-MOV-3', '2026-03-12T13:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A50', 3, 'main', id FROM fila;

-- A06 cuentas_cliente
WITH fila AS (
    INSERT INTO siged.cuentas_cliente (cliente, programa, afiliada_en) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A01' AND escenario = 4 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'A49' AND escenario = 4 AND registro = 'main'), '2026-04-01T11:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A06', 4, 'main', id FROM fila;

-- A11 productos
WITH fila AS (
    INSERT INTO siged.productos (marca, categoria, nombre, descripcion, activo) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A13' AND escenario = 4 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'A14' AND escenario = 4 AND registro = 'main'), 'Nintendo Switch – Modelo OLED', 'Consola OLED de 7 pulgadas con 64 GB', TRUE) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A11', 4, 'main', id FROM fila;

-- A12 variantes_producto
WITH fila AS (
    INSERT INTO siged.variantes_producto (producto, sku, control_por_lote, activo) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A11' AND escenario = 4 AND registro = 'main'), 'CAT-SWITCH-OLED-BLANCO', TRUE, TRUE) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A12', 4, 'main', id FROM fila;

-- A17 variantes_atributos
WITH fila AS (
    INSERT INTO siged.variantes_atributos (variante, valor) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A12' AND escenario = 4 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'A16' AND escenario = 4 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A17', 4, 'main', id FROM fila;

-- A18 imagenes_producto
WITH fila AS (
    INSERT INTO siged.imagenes_producto (producto, ordinal, referencia_recurso, texto_alternativo) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A11' AND escenario = 4 AND registro = 'main'), 1, 'https://www.nintendo.com/es-mx/store/products/nintendo-switch-oled-model-white-set/', 'Ficha oficial de Nintendo Nintendo Switch – Modelo OLED') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A18', 4, 'main', id FROM fila;

-- A20 precios_producto
WITH fila AS (
    INSERT INTO siged.precios_producto (lista, variante, vigente_desde, importe) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A19' AND escenario = 4 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'A12' AND escenario = 4 AND registro = 'main'), '2026-04-01T09:00:00+00:00', 6299) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A20', 4, 'main', id FROM fila;

-- A21 terminales_venta
WITH fila AS (
    INSERT INTO siged.terminales_venta (establecimiento, codigo, activa) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C01' AND escenario = 4 AND registro = 'main'), 'CARGA-CAJA-4', TRUE) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A21', 4, 'main', id FROM fila;

-- A22 sesiones_caja
WITH fila AS (
    INSERT INTO siged.sesiones_caja (terminal, operador, abierta_en, cerrada_en, fondo_inicial) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A21' AND escenario = 4 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 4 AND registro = 'main'), '2026-04-10T09:00:00+00:00', '2026-04-10T18:00:00+00:00', 1500) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A22', 4, 'main', id FROM fila;

-- A23 ventas
WITH fila AS (
    INSERT INTO siged.ventas (folio, cliente_pos, sesion_caja) VALUES ('CARGA-POS-4', (SELECT id FROM carga_ids WHERE tabla = 'A01' AND escenario = 4 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'A22' AND escenario = 4 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A23', 4, 'main', id FROM fila;
WITH fila AS (
    INSERT INTO siged.ventas (folio, pedido) VALUES ('CARGA-WEB-4', (SELECT id FROM carga_ids WHERE tabla = 'A33' AND escenario = 4 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A23', 4, 'web', id FROM fila;

-- A24 detalles_venta
WITH fila AS (
    INSERT INTO siged.detalles_venta (venta, numero_linea, variante_pos, cantidad, precio_pos, descuento_pos, impuesto_pos) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A23' AND escenario = 4 AND registro = 'main'), 1, (SELECT id FROM carga_ids WHERE tabla = 'A12' AND escenario = 4 AND registro = 'main'), 2, 6299, 100, 0) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A24', 4, 'main', id FROM fila;

-- A25 pagos_venta
WITH fila AS (
    INSERT INTO siged.pagos_venta (venta_pos, metodo_pos, referencia_acto, importe_pos, aplicado_en) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A23' AND escenario = 4 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'A26' AND escenario = 1 AND registro = 'main'), 'CARGA-POS-PAGO-4', 12498, '2026-04-10T11:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A25', 4, 'main', id FROM fila;
WITH fila AS (
    INSERT INTO siged.pagos_venta (referencia_acto, captura, aplicado_en) VALUES ('CARGA-WEB-PAGO-4', (SELECT id FROM carga_ids WHERE tabla = 'A38' AND escenario = 4 AND registro = 'main'), '2026-04-11T11:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A25', 4, 'web', id FROM fila;

-- A27 movimientos_caja
WITH fila AS (
    INSERT INTO siged.movimientos_caja (sesion, referencia, tipo, importe, ocurrido_en, motivo) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A22' AND escenario = 4 AND registro = 'main'), 'CARGA-RETIRO-4', 'RETIRO', 1000, '2026-04-10T17:00:00+00:00', 'Retiro de efectivo a caja fuerte') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A27', 4, 'main', id FROM fila;

-- A28 cortes_caja
WITH fila AS (
    INSERT INTO siged.cortes_caja (sesion, numero_corte, contado_en, efectivo_contado) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A22' AND escenario = 4 AND registro = 'main'), 1, '2026-04-10T18:00:00+00:00', 12998) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A28', 4, 'main', id FROM fila;

-- A29 comprobantes_venta
WITH fila AS (
    INSERT INTO siged.comprobantes_venta (venta, folio, emitido_en, tipo) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A23' AND escenario = 4 AND registro = 'main'), 'CARGA-TICKET-4', '2026-04-10T11:00:00+00:00', 'TICKET_SIMULADO') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A29', 4, 'main', id FROM fila;

-- A30 historial_estado_venta
WITH fila AS (
    INSERT INTO siged.historial_estado_venta (venta, numero_evento, estado_destino, ocurrido_en, referencia_acto, actor) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A23' AND escenario = 4 AND registro = 'main'), 1, 'PREPARACION', '2026-04-10T10:00:00+00:00', 'CARGA-VTA-POS-INI-4', (SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 4 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A30', 4, 'main-inicio', id FROM fila;
WITH fila AS (
    INSERT INTO siged.historial_estado_venta (venta, numero_evento, estado_destino, ocurrido_en, referencia_acto, actor) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A23' AND escenario = 4 AND registro = 'main'), 2, 'CONFIRMADA', '2026-04-10T11:00:00+00:00', 'CARGA-VTA-POS-FIN-4', (SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 4 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A30', 4, 'main-fin', id FROM fila;
WITH fila AS (
    INSERT INTO siged.historial_estado_venta (venta, numero_evento, estado_destino, ocurrido_en, referencia_acto, actor) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A23' AND escenario = 4 AND registro = 'web'), 1, 'PREPARACION', '2026-04-11T10:00:00+00:00', 'CARGA-VTA-WEB-INI-4', (SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 4 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A30', 4, 'web-inicio', id FROM fila;
WITH fila AS (
    INSERT INTO siged.historial_estado_venta (venta, numero_evento, estado_destino, ocurrido_en, referencia_acto, actor, captura) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A23' AND escenario = 4 AND registro = 'web'), 2, 'CONFIRMADA', '2026-04-11T11:00:00+00:00', 'CARGA-VTA-WEB-FIN-4', (SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 4 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'A38' AND escenario = 4 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A30', 4, 'web-fin', id FROM fila;

-- A31 carritos_compra
WITH fila AS (
    INSERT INTO siged.carritos_compra (cuenta, creado_en, cerrado_en) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A06' AND escenario = 4 AND registro = 'main'), '2026-04-11T09:00:00+00:00', '2026-04-11T10:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A31', 4, 'main', id FROM fila;

-- A32 articulos_carrito
WITH fila AS (
    INSERT INTO siged.articulos_carrito (carrito, variante, cantidad) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A31' AND escenario = 4 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'A12' AND escenario = 4 AND registro = 'main'), 2) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A32', 4, 'main', id FROM fila;

-- A34 detalles_pedido
WITH fila AS (
    INSERT INTO siged.detalles_pedido (pedido, numero_linea, variante, cantidad_pedida, precio_unitario, descuento_linea, impuesto_linea) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A33' AND escenario = 4 AND registro = 'main'), 1, (SELECT id FROM carga_ids WHERE tabla = 'A12' AND escenario = 4 AND registro = 'main'), 2, 6299, 0, 0) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A34', 4, 'main', id FROM fila;

-- A35 historial_estado_pedido
WITH fila AS (
    INSERT INTO siged.historial_estado_pedido (pedido, numero_evento, estado_destino, ocurrido_en, referencia_acto, actor) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A33' AND escenario = 4 AND registro = 'main'), 1, 'PENDIENTE', '2026-04-11T10:00:00+00:00', 'CARGA-ESTPED-1-4', (SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 4 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A35', 4, 'evt1', id FROM fila;
WITH fila AS (
    INSERT INTO siged.historial_estado_pedido (pedido, numero_evento, estado_destino, ocurrido_en, referencia_acto, actor, captura) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A33' AND escenario = 4 AND registro = 'main'), 2, 'CONFIRMADO', '2026-04-11T11:00:00+00:00', 'CARGA-ESTPED-2-4', (SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 4 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'A38' AND escenario = 4 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A35', 4, 'evt2', id FROM fila;
WITH fila AS (
    INSERT INTO siged.historial_estado_pedido (pedido, numero_evento, estado_destino, ocurrido_en, referencia_acto, actor) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A33' AND escenario = 4 AND registro = 'main'), 3, 'EN_PREPARACION', '2026-04-11T12:00:00+00:00', 'CARGA-ESTPED-3-4', (SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 4 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A35', 4, 'evt3', id FROM fila;

-- A39 resenas_producto
WITH fila AS (
    INSERT INTO siged.resenas_producto (cliente, producto, calificacion, comentario, publicada_en) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A01' AND escenario = 4 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'A11' AND escenario = 4 AND registro = 'main'), 4, 'Reseña ficticia para probar el catálogo', '2026-04-13T12:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A39', 4, 'main', id FROM fila;

-- A40 listas_deseos
WITH fila AS (
    INSERT INTO siged.listas_deseos (cliente, producto, guardado_en) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A01' AND escenario = 4 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'A11' AND escenario = 4 AND registro = 'main'), '2026-04-09T12:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A40', 4, 'main', id FROM fila;

-- A43 productos_promocion
WITH fila AS (
    INSERT INTO siged.productos_promocion (promocion, variante) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A41' AND escenario = 4 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'A12' AND escenario = 4 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A43', 4, 'main', id FROM fila;

-- A45 redenciones_cupon
WITH fila AS (
    INSERT INTO siged.redenciones_cupon (cupon, venta, registrado_en) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A44' AND escenario = 4 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'A23' AND escenario = 4 AND registro = 'main'), '2026-04-10T11:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A45', 4, 'main', id FROM fila;

-- A46 devoluciones_venta
WITH fila AS (
    INSERT INTO siged.devoluciones_venta (venta, folio, solicitada_en, estado) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A23' AND escenario = 4 AND registro = 'main'), 'CARGA-DEVCLI-4', '2026-04-14T09:00:00+00:00', 'ACEPTADA') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A46', 4, 'main', id FROM fila;

-- A47 detalles_devolucion
WITH fila AS (
    INSERT INTO siged.detalles_devolucion (devolucion, partida_venta, cantidad_solicitada, cantidad_aceptada, inicio_asignacion) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A46' AND escenario = 4 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'A24' AND escenario = 4 AND registro = 'main'), 1, 1, 1) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A47', 4, 'main', id FROM fila;

-- A48 reembolsos
WITH fila AS (
    INSERT INTO siged.reembolsos (pago, devolucion, referencia, importe, registrada_en, estado) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A25' AND escenario = 4 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'A46' AND escenario = 4 AND registro = 'main'), 'CARGA-REEMB-4', 6249, '2026-04-14T12:00:00+00:00', 'CONFIRMADO') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A48', 4, 'main', id FROM fila;

-- A50 movimientos_puntos
WITH fila AS (
    INSERT INTO siged.movimientos_puntos (cuenta, tipo, variacion, referencia, confirmado_en) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A06' AND escenario = 4 AND registro = 'main'), 'ACUMULACION', 125, 'CARGA-PUNTOS-MOV-4', '2026-04-12T13:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A50', 4, 'main', id FROM fila;

-- A06 cuentas_cliente
WITH fila AS (
    INSERT INTO siged.cuentas_cliente (cliente, programa, afiliada_en) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A01' AND escenario = 5 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'A49' AND escenario = 5 AND registro = 'main'), '2026-05-01T11:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A06', 5, 'main', id FROM fila;

-- A11 productos
WITH fila AS (
    INSERT INTO siged.productos (marca, categoria, nombre, descripcion, activo) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A13' AND escenario = 5 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'A14' AND escenario = 5 AND registro = 'main'), 'MX Master 3S', 'Mouse inalámbrico para productividad', TRUE) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A11', 5, 'main', id FROM fila;

-- A12 variantes_producto
WITH fila AS (
    INSERT INTO siged.variantes_producto (producto, sku, control_por_lote, activo) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A11' AND escenario = 5 AND registro = 'main'), 'CAT-MX-MASTER-3S-GRAFITO', TRUE, TRUE) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A12', 5, 'main', id FROM fila;

-- A17 variantes_atributos
WITH fila AS (
    INSERT INTO siged.variantes_atributos (variante, valor) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A12' AND escenario = 5 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'A16' AND escenario = 5 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A17', 5, 'main', id FROM fila;

-- A18 imagenes_producto
WITH fila AS (
    INSERT INTO siged.imagenes_producto (producto, ordinal, referencia_recurso, texto_alternativo) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A11' AND escenario = 5 AND registro = 'main'), 1, 'https://www.logitech.com/es-mx/shop/p/mx-master-3s.910-006561', 'Ficha oficial de Logitech MX Master 3S') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A18', 5, 'main', id FROM fila;

-- A20 precios_producto
WITH fila AS (
    INSERT INTO siged.precios_producto (lista, variante, vigente_desde, importe) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A19' AND escenario = 5 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'A12' AND escenario = 5 AND registro = 'main'), '2026-05-01T09:00:00+00:00', 1999) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A20', 5, 'main', id FROM fila;

-- A21 terminales_venta
WITH fila AS (
    INSERT INTO siged.terminales_venta (establecimiento, codigo, activa) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C01' AND escenario = 5 AND registro = 'main'), 'CARGA-CAJA-5', TRUE) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A21', 5, 'main', id FROM fila;

-- A22 sesiones_caja
WITH fila AS (
    INSERT INTO siged.sesiones_caja (terminal, operador, abierta_en, cerrada_en, fondo_inicial) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A21' AND escenario = 5 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 5 AND registro = 'main'), '2026-05-10T09:00:00+00:00', '2026-05-10T18:00:00+00:00', 1500) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A22', 5, 'main', id FROM fila;

-- A23 ventas
WITH fila AS (
    INSERT INTO siged.ventas (folio, cliente_pos, sesion_caja) VALUES ('CARGA-POS-5', (SELECT id FROM carga_ids WHERE tabla = 'A01' AND escenario = 5 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'A22' AND escenario = 5 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A23', 5, 'main', id FROM fila;
WITH fila AS (
    INSERT INTO siged.ventas (folio, pedido) VALUES ('CARGA-WEB-5', (SELECT id FROM carga_ids WHERE tabla = 'A33' AND escenario = 5 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A23', 5, 'web', id FROM fila;

-- A24 detalles_venta
WITH fila AS (
    INSERT INTO siged.detalles_venta (venta, numero_linea, variante_pos, cantidad, precio_pos, descuento_pos, impuesto_pos) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A23' AND escenario = 5 AND registro = 'main'), 1, (SELECT id FROM carga_ids WHERE tabla = 'A12' AND escenario = 5 AND registro = 'main'), 2, 1999, 100, 0) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A24', 5, 'main', id FROM fila;

-- A25 pagos_venta
WITH fila AS (
    INSERT INTO siged.pagos_venta (venta_pos, metodo_pos, referencia_acto, importe_pos, aplicado_en) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A23' AND escenario = 5 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'A26' AND escenario = 1 AND registro = 'main'), 'CARGA-POS-PAGO-5', 3898, '2026-05-10T11:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A25', 5, 'main', id FROM fila;
WITH fila AS (
    INSERT INTO siged.pagos_venta (referencia_acto, captura, aplicado_en) VALUES ('CARGA-WEB-PAGO-5', (SELECT id FROM carga_ids WHERE tabla = 'A38' AND escenario = 5 AND registro = 'main'), '2026-05-11T11:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A25', 5, 'web', id FROM fila;

-- A27 movimientos_caja
WITH fila AS (
    INSERT INTO siged.movimientos_caja (sesion, referencia, tipo, importe, ocurrido_en, motivo) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A22' AND escenario = 5 AND registro = 'main'), 'CARGA-RETIRO-5', 'RETIRO', 1000, '2026-05-10T17:00:00+00:00', 'Retiro de efectivo a caja fuerte') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A27', 5, 'main', id FROM fila;

-- A28 cortes_caja
WITH fila AS (
    INSERT INTO siged.cortes_caja (sesion, numero_corte, contado_en, efectivo_contado) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A22' AND escenario = 5 AND registro = 'main'), 1, '2026-05-10T18:00:00+00:00', 4398) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A28', 5, 'main', id FROM fila;

-- A29 comprobantes_venta
WITH fila AS (
    INSERT INTO siged.comprobantes_venta (venta, folio, emitido_en, tipo) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A23' AND escenario = 5 AND registro = 'main'), 'CARGA-TICKET-5', '2026-05-10T11:00:00+00:00', 'TICKET_SIMULADO') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A29', 5, 'main', id FROM fila;

-- A30 historial_estado_venta
WITH fila AS (
    INSERT INTO siged.historial_estado_venta (venta, numero_evento, estado_destino, ocurrido_en, referencia_acto, actor) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A23' AND escenario = 5 AND registro = 'main'), 1, 'PREPARACION', '2026-05-10T10:00:00+00:00', 'CARGA-VTA-POS-INI-5', (SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 5 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A30', 5, 'main-inicio', id FROM fila;
WITH fila AS (
    INSERT INTO siged.historial_estado_venta (venta, numero_evento, estado_destino, ocurrido_en, referencia_acto, actor) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A23' AND escenario = 5 AND registro = 'main'), 2, 'CONFIRMADA', '2026-05-10T11:00:00+00:00', 'CARGA-VTA-POS-FIN-5', (SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 5 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A30', 5, 'main-fin', id FROM fila;
WITH fila AS (
    INSERT INTO siged.historial_estado_venta (venta, numero_evento, estado_destino, ocurrido_en, referencia_acto, actor) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A23' AND escenario = 5 AND registro = 'web'), 1, 'PREPARACION', '2026-05-11T10:00:00+00:00', 'CARGA-VTA-WEB-INI-5', (SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 5 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A30', 5, 'web-inicio', id FROM fila;
WITH fila AS (
    INSERT INTO siged.historial_estado_venta (venta, numero_evento, estado_destino, ocurrido_en, referencia_acto, actor, captura) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A23' AND escenario = 5 AND registro = 'web'), 2, 'CONFIRMADA', '2026-05-11T11:00:00+00:00', 'CARGA-VTA-WEB-FIN-5', (SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 5 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'A38' AND escenario = 5 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A30', 5, 'web-fin', id FROM fila;

-- A31 carritos_compra
WITH fila AS (
    INSERT INTO siged.carritos_compra (cuenta, creado_en, cerrado_en) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A06' AND escenario = 5 AND registro = 'main'), '2026-05-11T09:00:00+00:00', '2026-05-11T10:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A31', 5, 'main', id FROM fila;

-- A32 articulos_carrito
WITH fila AS (
    INSERT INTO siged.articulos_carrito (carrito, variante, cantidad) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A31' AND escenario = 5 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'A12' AND escenario = 5 AND registro = 'main'), 2) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A32', 5, 'main', id FROM fila;

-- A34 detalles_pedido
WITH fila AS (
    INSERT INTO siged.detalles_pedido (pedido, numero_linea, variante, cantidad_pedida, precio_unitario, descuento_linea, impuesto_linea) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A33' AND escenario = 5 AND registro = 'main'), 1, (SELECT id FROM carga_ids WHERE tabla = 'A12' AND escenario = 5 AND registro = 'main'), 2, 1999, 0, 0) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A34', 5, 'main', id FROM fila;

-- A35 historial_estado_pedido
WITH fila AS (
    INSERT INTO siged.historial_estado_pedido (pedido, numero_evento, estado_destino, ocurrido_en, referencia_acto, actor) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A33' AND escenario = 5 AND registro = 'main'), 1, 'PENDIENTE', '2026-05-11T10:00:00+00:00', 'CARGA-ESTPED-1-5', (SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 5 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A35', 5, 'evt1', id FROM fila;
WITH fila AS (
    INSERT INTO siged.historial_estado_pedido (pedido, numero_evento, estado_destino, ocurrido_en, referencia_acto, actor, captura) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A33' AND escenario = 5 AND registro = 'main'), 2, 'CONFIRMADO', '2026-05-11T11:00:00+00:00', 'CARGA-ESTPED-2-5', (SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 5 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'A38' AND escenario = 5 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A35', 5, 'evt2', id FROM fila;
WITH fila AS (
    INSERT INTO siged.historial_estado_pedido (pedido, numero_evento, estado_destino, ocurrido_en, referencia_acto, actor) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A33' AND escenario = 5 AND registro = 'main'), 3, 'EN_PREPARACION', '2026-05-11T12:00:00+00:00', 'CARGA-ESTPED-3-5', (SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 5 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A35', 5, 'evt3', id FROM fila;

-- A39 resenas_producto
WITH fila AS (
    INSERT INTO siged.resenas_producto (cliente, producto, calificacion, comentario, publicada_en) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A01' AND escenario = 5 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'A11' AND escenario = 5 AND registro = 'main'), 5, 'Reseña ficticia para probar el catálogo', '2026-05-13T12:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A39', 5, 'main', id FROM fila;

-- A40 listas_deseos
WITH fila AS (
    INSERT INTO siged.listas_deseos (cliente, producto, guardado_en) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A01' AND escenario = 5 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'A11' AND escenario = 5 AND registro = 'main'), '2026-05-09T12:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A40', 5, 'main', id FROM fila;

-- A43 productos_promocion
WITH fila AS (
    INSERT INTO siged.productos_promocion (promocion, variante) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A41' AND escenario = 5 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'A12' AND escenario = 5 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A43', 5, 'main', id FROM fila;

-- A45 redenciones_cupon
WITH fila AS (
    INSERT INTO siged.redenciones_cupon (cupon, venta, registrado_en) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A44' AND escenario = 5 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'A23' AND escenario = 5 AND registro = 'main'), '2026-05-10T11:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A45', 5, 'main', id FROM fila;

-- A46 devoluciones_venta
WITH fila AS (
    INSERT INTO siged.devoluciones_venta (venta, folio, solicitada_en, estado) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A23' AND escenario = 5 AND registro = 'main'), 'CARGA-DEVCLI-5', '2026-05-14T09:00:00+00:00', 'ACEPTADA') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A46', 5, 'main', id FROM fila;

-- A47 detalles_devolucion
WITH fila AS (
    INSERT INTO siged.detalles_devolucion (devolucion, partida_venta, cantidad_solicitada, cantidad_aceptada, inicio_asignacion) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A46' AND escenario = 5 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'A24' AND escenario = 5 AND registro = 'main'), 1, 1, 1) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A47', 5, 'main', id FROM fila;

-- A48 reembolsos
WITH fila AS (
    INSERT INTO siged.reembolsos (pago, devolucion, referencia, importe, registrada_en, estado) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A25' AND escenario = 5 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'A46' AND escenario = 5 AND registro = 'main'), 'CARGA-REEMB-5', 1949, '2026-05-14T12:00:00+00:00', 'CONFIRMADO') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A48', 5, 'main', id FROM fila;

-- A50 movimientos_puntos
WITH fila AS (
    INSERT INTO siged.movimientos_puntos (cuenta, tipo, variacion, referencia, confirmado_en) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A06' AND escenario = 5 AND registro = 'main'), 'ACUMULACION', 39, 'CARGA-PUNTOS-MOV-5', '2026-05-12T13:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A50', 5, 'main', id FROM fila;

-- B05 productos_proveedor
WITH fila AS (
    INSERT INTO siged.productos_proveedor (proveedor, variante, sku_proveedor) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B01' AND escenario = 1 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'A12' AND escenario = 1 AND registro = 'main'), 'SIM-IPHONE16-128-NEGRO') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B05', 1, 'main', id FROM fila;

-- B07 detalles_cotizacion_proveedor
WITH fila AS (
    INSERT INTO siged.detalles_cotizacion_proveedor (cotizacion, numero_linea, variante, cantidad, costo_unitario) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B06' AND escenario = 1 AND registro = 'main'), 1, (SELECT id FROM carga_ids WHERE tabla = 'A12' AND escenario = 1 AND registro = 'main'), 22, 11879) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B07', 1, 'main', id FROM fila;

-- B08 evaluaciones_proveedor
WITH fila AS (
    INSERT INTO siged.evaluaciones_proveedor (proveedor, evaluador, realizada_en, puntuacion, observacion) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B01' AND escenario = 1 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 2 AND registro = 'main'), '2026-01-22T12:00:00+00:00', 4, 'Recepción parcial con una unidad rechazada') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B08', 1, 'main', id FROM fila;

-- B11 solicitudes_compra
WITH fila AS (
    INSERT INTO siged.solicitudes_compra (folio, solicitante, presentada_en, estado) VALUES ('CARGA-SOLCOMP-1', (SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 1 AND registro = 'main'), '2026-01-02T09:00:00+00:00', 'AUTORIZADA') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B11', 1, 'main', id FROM fila;

-- B12 detalles_solicitud_compra
WITH fila AS (
    INSERT INTO siged.detalles_solicitud_compra (solicitud, numero_linea, variante, cantidad_solicitada) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B11' AND escenario = 1 AND registro = 'main'), 1, (SELECT id FROM carga_ids WHERE tabla = 'A12' AND escenario = 1 AND registro = 'main'), 22) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B12', 1, 'main', id FROM fila;

-- B13 ordenes_compra
WITH fila AS (
    INSERT INTO siged.ordenes_compra (folio, numero_revision, proveedor, preparador, presentada_en, estado) VALUES ('CARGA-OC-1', 1, (SELECT id FROM carga_ids WHERE tabla = 'B01' AND escenario = 1 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 1 AND registro = 'main'), '2026-01-04T09:00:00+00:00', 'EMITIDA') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B13', 1, 'main', id FROM fila;

-- B14 detalles_orden_compra
WITH fila AS (
    INSERT INTO siged.detalles_orden_compra (revision, numero_linea, solicitud, cantidad_autorizada, costo_neto) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B13' AND escenario = 1 AND registro = 'main'), 1, (SELECT id FROM carga_ids WHERE tabla = 'B12' AND escenario = 1 AND registro = 'main'), 22, 11879) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B14', 1, 'main', id FROM fila;

-- B15 aprobaciones_compra
WITH fila AS (
    INSERT INTO siged.aprobaciones_compra (revision, nivel, aprobador, decision, decidida_en) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B13' AND escenario = 1 AND registro = 'main'), 1, (SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 2 AND registro = 'main'), 'A', '2026-01-04T10:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B15', 1, 'main', id FROM fila;
WITH fila AS (
    INSERT INTO siged.aprobaciones_compra (revision, nivel, aprobador, decision, decidida_en) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B13' AND escenario = 1 AND registro = 'main'), 2, (SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 3 AND registro = 'main'), 'A', '2026-01-04T11:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B15', 1, 'segundo', id FROM fila;

-- B16 recepciones_compra
WITH fila AS (
    INSERT INTO siged.recepciones_compra (revision, referencia, recibida_en, confirmada_en, estado) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B13' AND escenario = 1 AND registro = 'main'), 'CARGA-REC-1', '2026-01-06T09:00:00+00:00', '2026-01-06T12:00:00+00:00', 'CONFIRMADA') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B16', 1, 'main', id FROM fila;

-- B17 detalles_recepcion
WITH fila AS (
    INSERT INTO siged.detalles_recepcion (recepcion, partida_orden, aceptada, rechazada) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B16' AND escenario = 1 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'B14' AND escenario = 1 AND registro = 'main'), 20, 1) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B17', 1, 'main', id FROM fila;

-- B18 partidas_factura_proveedor
WITH fila AS (
    INSERT INTO siged.partidas_factura_proveedor (documento, numero_linea, cantidad, precio_unitario_neto, impuesto_informado) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B19' AND escenario = 1 AND registro = 'main'), 1, 20, 11879, 0) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B18', 1, 'main', id FROM fila;

-- B20 conciliaciones_factura_compra
WITH fila AS (
    INSERT INTO siged.conciliaciones_factura_compra (referencia, tipo, autor, confirmado_en, partida_factura, detalle_recepcion, cantidad) VALUES ('CARGA-CONC-1', 'APLICACION', (SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 1 AND registro = 'main'), '2026-01-06T14:00:00+00:00', (SELECT id FROM carga_ids WHERE tabla = 'B18' AND escenario = 1 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'B17' AND escenario = 1 AND registro = 'main'), 20) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B20', 1, 'main', id FROM fila;

-- B21 almacenes
WITH fila AS (
    INSERT INTO siged.almacenes (establecimiento, codigo, nombre) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C01' AND escenario = 1 AND registro = 'main'), 'CARGA-ALM-1', 'Almacén de Monclova') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B21', 1, 'main', id FROM fila;

-- B22 zonas_almacen
WITH fila AS (
    INSERT INTO siged.zonas_almacen (almacen, codigo, nombre) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B21' AND escenario = 1 AND registro = 'main'), 'CARGA-ZONA-1', 'Resguardo de electrónicos') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B22', 1, 'main', id FROM fila;

-- B23 ubicaciones_almacen
WITH fila AS (
    INSERT INTO siged.ubicaciones_almacen (zona, codigo, activa) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B22' AND escenario = 1 AND registro = 'main'), 'CARGA-UBI-1', TRUE) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B23', 1, 'main', id FROM fila;

-- B25 lotes_inventario
WITH fila AS (
    INSERT INTO siged.lotes_inventario (variante, codigo_lote) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A12' AND escenario = 1 AND registro = 'main'), 'LOTE-FICTICIO-1') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B25', 1, 'main', id FROM fila;

-- B26 movimientos_inventario
WITH fila AS (
    INSERT INTO siged.movimientos_inventario (contabilizado_en, recepcion) VALUES ('2026-01-06T12:00:00+00:00', (SELECT id FROM carga_ids WHERE tabla = 'B16' AND escenario = 1 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B26', 1, 'compra', id FROM fila;
WITH fila AS (
    INSERT INTO siged.movimientos_inventario (contabilizado_en, venta_pos) VALUES ('2026-01-10T11:00:00+00:00', (SELECT id FROM carga_ids WHERE tabla = 'A23' AND escenario = 1 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B26', 1, 'pos', id FROM fila;
WITH fila AS (
    INSERT INTO siged.movimientos_inventario (contabilizado_en, devolucion_cliente, referencia_confirmacion) VALUES ('2026-01-14T11:00:00+00:00', (SELECT id FROM carga_ids WHERE tabla = 'A46' AND escenario = 1 AND registro = 'main'), 'CARGA-IN-CLI-1') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B26', 1, 'devcli', id FROM fila;
WITH fila AS (
    INSERT INTO siged.movimientos_inventario (contabilizado_en, devolucion_proveedor, referencia_confirmacion) VALUES ('2026-01-18T10:00:00+00:00', (SELECT id FROM carga_ids WHERE tabla = 'B45' AND escenario = 1 AND registro = 'main'), 'CARGA-DEV-P-1') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B26', 1, 'devprov', id FROM fila;

-- B28 conteos_fisicos
WITH fila AS (
    INSERT INTO siged.conteos_fisicos (almacen, referencia, iniciada_en, cerrada_en) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B21' AND escenario = 1 AND registro = 'main'), 'CARGA-CONTEO-1', '2026-01-22T09:00:00+00:00', '2026-01-22T10:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B28', 1, 'main', id FROM fila;

-- B36 paradas_ruta
WITH fila AS (
    INSERT INTO siged.paradas_ruta (ruta, ordinal, establecimiento) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B35' AND escenario = 1 AND registro = 'main'), 1, (SELECT id FROM carga_ids WHERE tabla = 'C01' AND escenario = 1 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B36', 1, 'main', id FROM fila;

-- B38 conductores
WITH fila AS (
    INSERT INTO siged.conductores (empleado, identificador_habilitacion, vence_el) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C11' AND escenario = 1 AND registro = 'main'), 'LICENCIA-SIMULADA-1', '2027-01-01') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B38', 1, 'main', id FROM fila;

-- B39 asignaciones_transporte
WITH fila AS (
    INSERT INTO siged.asignaciones_transporte (ruta, vehiculo, conductor, desde, hasta) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B35' AND escenario = 1 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'B37' AND escenario = 1 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'B38' AND escenario = 1 AND registro = 'main'), '2026-01-11T12:00:00+00:00', '2026-01-12T18:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B39', 1, 'main', id FROM fila;

-- B41 inspecciones_calidad
WITH fila AS (
    INSERT INTO siged.inspecciones_calidad (inspector, iniciada_en, cerrada_en, referencia, recepcion) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 2 AND registro = 'main'), '2026-01-06T10:00:00+00:00', '2026-01-06T11:00:00+00:00', 'CARGA-CAL-1', (SELECT id FROM carga_ids WHERE tabla = 'B16' AND escenario = 1 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B41', 1, 'main', id FROM fila;

-- B42 detalles_inspeccion
WITH fila AS (
    INSERT INTO siged.detalles_inspeccion (inspeccion, numero_linea, detalle_recepcion, cantidad_revisada, resultado) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B41' AND escenario = 1 AND registro = 'main'), 1, (SELECT id FROM carga_ids WHERE tabla = 'B17' AND escenario = 1 AND registro = 'main'), 21, 'ACEPTACION_PARCIAL') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B42', 1, 'main', id FROM fila;

-- B43 incidencias_inventario
WITH fila AS (
    INSERT INTO siged.incidencias_inventario (autor, tipo, estado, reportada_en, descripcion, detalle_recepcion) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 2 AND registro = 'main'), 'DANO_RECEPCION', 'CERRADA', '2026-01-06T11:00:00+00:00', 'Una caja llegó dañada y su unidad se rechazó', (SELECT id FROM carga_ids WHERE tabla = 'B17' AND escenario = 1 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B43', 1, 'main', id FROM fila;

-- B46 detalles_devolucion_proveedor
WITH fila AS (
    INSERT INTO siged.detalles_devolucion_proveedor (devolucion, numero_linea, recepcion, cantidad_devuelta) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B45' AND escenario = 1 AND registro = 'main'), 1, (SELECT id FROM carga_ids WHERE tabla = 'B17' AND escenario = 1 AND registro = 'main'), 1) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B46', 1, 'main', id FROM fila;

-- B47 ordenes_reposicion
WITH fila AS (
    INSERT INTO siged.ordenes_reposicion (almacen_destino, folio, solicitada_en, estado) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B21' AND escenario = 1 AND registro = 'main'), 'CARGA-REP-1', '2026-01-23T12:00:00+00:00', 'SOLICITADA') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B47', 1, 'main', id FROM fila;

-- B48 detalles_reposicion
WITH fila AS (
    INSERT INTO siged.detalles_reposicion (reposicion, numero_linea, variante, cantidad) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B47' AND escenario = 1 AND registro = 'main'), 1, (SELECT id FROM carga_ids WHERE tabla = 'A12' AND escenario = 1 AND registro = 'main'), 10) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B48', 1, 'main', id FROM fila;

-- B49 mantenimientos_almacen
WITH fila AS (
    INSERT INTO siged.mantenimientos_almacen (almacen, referencia, programado_en, descripcion) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B21' AND escenario = 1 AND registro = 'main'), 'CARGA-MANT-1', '2026-01-25T12:00:00+00:00', 'Revisión preventiva de estantes y señalización') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B49', 1, 'main', id FROM fila;

-- B05 productos_proveedor
WITH fila AS (
    INSERT INTO siged.productos_proveedor (proveedor, variante, sku_proveedor) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B01' AND escenario = 2 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'A12' AND escenario = 2 AND registro = 'main'), 'SIM-TAB-S10-ULTRA-256-GRIS') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B05', 2, 'main', id FROM fila;

-- B07 detalles_cotizacion_proveedor
WITH fila AS (
    INSERT INTO siged.detalles_cotizacion_proveedor (cotizacion, numero_linea, variante, cantidad, costo_unitario) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B06' AND escenario = 2 AND registro = 'main'), 1, (SELECT id FROM carga_ids WHERE tabla = 'A12' AND escenario = 2 AND registro = 'main'), 22, 15179) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B07', 2, 'main', id FROM fila;

-- B08 evaluaciones_proveedor
WITH fila AS (
    INSERT INTO siged.evaluaciones_proveedor (proveedor, evaluador, realizada_en, puntuacion, observacion) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B01' AND escenario = 2 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 3 AND registro = 'main'), '2026-02-22T12:00:00+00:00', 4, 'Recepción parcial con una unidad rechazada') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B08', 2, 'main', id FROM fila;

-- B11 solicitudes_compra
WITH fila AS (
    INSERT INTO siged.solicitudes_compra (folio, solicitante, presentada_en, estado) VALUES ('CARGA-SOLCOMP-2', (SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 2 AND registro = 'main'), '2026-02-02T09:00:00+00:00', 'AUTORIZADA') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B11', 2, 'main', id FROM fila;

-- B12 detalles_solicitud_compra
WITH fila AS (
    INSERT INTO siged.detalles_solicitud_compra (solicitud, numero_linea, variante, cantidad_solicitada) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B11' AND escenario = 2 AND registro = 'main'), 1, (SELECT id FROM carga_ids WHERE tabla = 'A12' AND escenario = 2 AND registro = 'main'), 22) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B12', 2, 'main', id FROM fila;

-- B13 ordenes_compra
WITH fila AS (
    INSERT INTO siged.ordenes_compra (folio, numero_revision, proveedor, preparador, presentada_en, estado) VALUES ('CARGA-OC-2', 1, (SELECT id FROM carga_ids WHERE tabla = 'B01' AND escenario = 2 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 2 AND registro = 'main'), '2026-02-04T09:00:00+00:00', 'EMITIDA') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B13', 2, 'main', id FROM fila;

-- B14 detalles_orden_compra
WITH fila AS (
    INSERT INTO siged.detalles_orden_compra (revision, numero_linea, solicitud, cantidad_autorizada, costo_neto) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B13' AND escenario = 2 AND registro = 'main'), 1, (SELECT id FROM carga_ids WHERE tabla = 'B12' AND escenario = 2 AND registro = 'main'), 22, 15179) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B14', 2, 'main', id FROM fila;

-- B15 aprobaciones_compra
WITH fila AS (
    INSERT INTO siged.aprobaciones_compra (revision, nivel, aprobador, decision, decidida_en) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B13' AND escenario = 2 AND registro = 'main'), 1, (SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 3 AND registro = 'main'), 'A', '2026-02-04T10:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B15', 2, 'main', id FROM fila;
WITH fila AS (
    INSERT INTO siged.aprobaciones_compra (revision, nivel, aprobador, decision, decidida_en) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B13' AND escenario = 2 AND registro = 'main'), 2, (SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 4 AND registro = 'main'), 'A', '2026-02-04T11:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B15', 2, 'segundo', id FROM fila;

-- B16 recepciones_compra
WITH fila AS (
    INSERT INTO siged.recepciones_compra (revision, referencia, recibida_en, confirmada_en, estado) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B13' AND escenario = 2 AND registro = 'main'), 'CARGA-REC-2', '2026-02-06T09:00:00+00:00', '2026-02-06T12:00:00+00:00', 'CONFIRMADA') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B16', 2, 'main', id FROM fila;

-- B17 detalles_recepcion
WITH fila AS (
    INSERT INTO siged.detalles_recepcion (recepcion, partida_orden, aceptada, rechazada) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B16' AND escenario = 2 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'B14' AND escenario = 2 AND registro = 'main'), 20, 1) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B17', 2, 'main', id FROM fila;

-- B18 partidas_factura_proveedor
WITH fila AS (
    INSERT INTO siged.partidas_factura_proveedor (documento, numero_linea, cantidad, precio_unitario_neto, impuesto_informado) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B19' AND escenario = 2 AND registro = 'main'), 1, 20, 15179, 0) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B18', 2, 'main', id FROM fila;

-- B20 conciliaciones_factura_compra
WITH fila AS (
    INSERT INTO siged.conciliaciones_factura_compra (referencia, tipo, autor, confirmado_en, partida_factura, detalle_recepcion, cantidad) VALUES ('CARGA-CONC-2', 'APLICACION', (SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 2 AND registro = 'main'), '2026-02-06T14:00:00+00:00', (SELECT id FROM carga_ids WHERE tabla = 'B18' AND escenario = 2 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'B17' AND escenario = 2 AND registro = 'main'), 20) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B20', 2, 'main', id FROM fila;

-- B21 almacenes
WITH fila AS (
    INSERT INTO siged.almacenes (establecimiento, codigo, nombre) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C01' AND escenario = 2 AND registro = 'main'), 'CARGA-ALM-2', 'Almacén de Saltillo') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B21', 2, 'main', id FROM fila;

-- B22 zonas_almacen
WITH fila AS (
    INSERT INTO siged.zonas_almacen (almacen, codigo, nombre) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B21' AND escenario = 2 AND registro = 'main'), 'CARGA-ZONA-2', 'Resguardo de electrónicos') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B22', 2, 'main', id FROM fila;

-- B23 ubicaciones_almacen
WITH fila AS (
    INSERT INTO siged.ubicaciones_almacen (zona, codigo, activa) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B22' AND escenario = 2 AND registro = 'main'), 'CARGA-UBI-2', TRUE) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B23', 2, 'main', id FROM fila;

-- B25 lotes_inventario
WITH fila AS (
    INSERT INTO siged.lotes_inventario (variante, codigo_lote) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A12' AND escenario = 2 AND registro = 'main'), 'LOTE-FICTICIO-2') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B25', 2, 'main', id FROM fila;

-- B26 movimientos_inventario
WITH fila AS (
    INSERT INTO siged.movimientos_inventario (contabilizado_en, recepcion) VALUES ('2026-02-06T12:00:00+00:00', (SELECT id FROM carga_ids WHERE tabla = 'B16' AND escenario = 2 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B26', 2, 'compra', id FROM fila;
WITH fila AS (
    INSERT INTO siged.movimientos_inventario (contabilizado_en, venta_pos) VALUES ('2026-02-10T11:00:00+00:00', (SELECT id FROM carga_ids WHERE tabla = 'A23' AND escenario = 2 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B26', 2, 'pos', id FROM fila;
WITH fila AS (
    INSERT INTO siged.movimientos_inventario (contabilizado_en, devolucion_cliente, referencia_confirmacion) VALUES ('2026-02-14T11:00:00+00:00', (SELECT id FROM carga_ids WHERE tabla = 'A46' AND escenario = 2 AND registro = 'main'), 'CARGA-IN-CLI-2') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B26', 2, 'devcli', id FROM fila;
WITH fila AS (
    INSERT INTO siged.movimientos_inventario (contabilizado_en, devolucion_proveedor, referencia_confirmacion) VALUES ('2026-02-18T10:00:00+00:00', (SELECT id FROM carga_ids WHERE tabla = 'B45' AND escenario = 2 AND registro = 'main'), 'CARGA-DEV-P-2') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B26', 2, 'devprov', id FROM fila;

-- B28 conteos_fisicos
WITH fila AS (
    INSERT INTO siged.conteos_fisicos (almacen, referencia, iniciada_en, cerrada_en) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B21' AND escenario = 2 AND registro = 'main'), 'CARGA-CONTEO-2', '2026-02-22T09:00:00+00:00', '2026-02-22T10:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B28', 2, 'main', id FROM fila;

-- B36 paradas_ruta
WITH fila AS (
    INSERT INTO siged.paradas_ruta (ruta, ordinal, establecimiento) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B35' AND escenario = 2 AND registro = 'main'), 1, (SELECT id FROM carga_ids WHERE tabla = 'C01' AND escenario = 2 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B36', 2, 'main', id FROM fila;

-- B38 conductores
WITH fila AS (
    INSERT INTO siged.conductores (empleado, identificador_habilitacion, vence_el) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C11' AND escenario = 2 AND registro = 'main'), 'LICENCIA-SIMULADA-2', '2027-01-01') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B38', 2, 'main', id FROM fila;

-- B39 asignaciones_transporte
WITH fila AS (
    INSERT INTO siged.asignaciones_transporte (ruta, vehiculo, conductor, desde, hasta) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B35' AND escenario = 2 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'B37' AND escenario = 2 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'B38' AND escenario = 2 AND registro = 'main'), '2026-02-11T12:00:00+00:00', '2026-02-12T18:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B39', 2, 'main', id FROM fila;

-- B41 inspecciones_calidad
WITH fila AS (
    INSERT INTO siged.inspecciones_calidad (inspector, iniciada_en, cerrada_en, referencia, recepcion) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 3 AND registro = 'main'), '2026-02-06T10:00:00+00:00', '2026-02-06T11:00:00+00:00', 'CARGA-CAL-2', (SELECT id FROM carga_ids WHERE tabla = 'B16' AND escenario = 2 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B41', 2, 'main', id FROM fila;

-- B42 detalles_inspeccion
WITH fila AS (
    INSERT INTO siged.detalles_inspeccion (inspeccion, numero_linea, detalle_recepcion, cantidad_revisada, resultado) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B41' AND escenario = 2 AND registro = 'main'), 1, (SELECT id FROM carga_ids WHERE tabla = 'B17' AND escenario = 2 AND registro = 'main'), 21, 'ACEPTACION_PARCIAL') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B42', 2, 'main', id FROM fila;

-- B43 incidencias_inventario
WITH fila AS (
    INSERT INTO siged.incidencias_inventario (autor, tipo, estado, reportada_en, descripcion, detalle_recepcion) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 3 AND registro = 'main'), 'DANO_RECEPCION', 'CERRADA', '2026-02-06T11:00:00+00:00', 'Una caja llegó dañada y su unidad se rechazó', (SELECT id FROM carga_ids WHERE tabla = 'B17' AND escenario = 2 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B43', 2, 'main', id FROM fila;

-- B46 detalles_devolucion_proveedor
WITH fila AS (
    INSERT INTO siged.detalles_devolucion_proveedor (devolucion, numero_linea, recepcion, cantidad_devuelta) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B45' AND escenario = 2 AND registro = 'main'), 1, (SELECT id FROM carga_ids WHERE tabla = 'B17' AND escenario = 2 AND registro = 'main'), 1) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B46', 2, 'main', id FROM fila;

-- B47 ordenes_reposicion
WITH fila AS (
    INSERT INTO siged.ordenes_reposicion (almacen_destino, folio, solicitada_en, estado) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B21' AND escenario = 2 AND registro = 'main'), 'CARGA-REP-2', '2026-02-23T12:00:00+00:00', 'SOLICITADA') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B47', 2, 'main', id FROM fila;

-- B48 detalles_reposicion
WITH fila AS (
    INSERT INTO siged.detalles_reposicion (reposicion, numero_linea, variante, cantidad) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B47' AND escenario = 2 AND registro = 'main'), 1, (SELECT id FROM carga_ids WHERE tabla = 'A12' AND escenario = 2 AND registro = 'main'), 10) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B48', 2, 'main', id FROM fila;

-- B49 mantenimientos_almacen
WITH fila AS (
    INSERT INTO siged.mantenimientos_almacen (almacen, referencia, programado_en, descripcion) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B21' AND escenario = 2 AND registro = 'main'), 'CARGA-MANT-2', '2026-02-25T12:00:00+00:00', 'Revisión preventiva de estantes y señalización') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B49', 2, 'main', id FROM fila;

-- B05 productos_proveedor
WITH fila AS (
    INSERT INTO siged.productos_proveedor (proveedor, variante, sku_proveedor) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B01' AND escenario = 3 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'A12' AND escenario = 3 AND registro = 'main'), 'SIM-WH-1000XM5-NEGRO') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B05', 3, 'main', id FROM fila;

-- B07 detalles_cotizacion_proveedor
WITH fila AS (
    INSERT INTO siged.detalles_cotizacion_proveedor (cotizacion, numero_linea, variante, cantidad, costo_unitario) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B06' AND escenario = 3 AND registro = 'main'), 1, (SELECT id FROM carga_ids WHERE tabla = 'A12' AND escenario = 3 AND registro = 'main'), 22, 3629) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B07', 3, 'main', id FROM fila;

-- B08 evaluaciones_proveedor
WITH fila AS (
    INSERT INTO siged.evaluaciones_proveedor (proveedor, evaluador, realizada_en, puntuacion, observacion) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B01' AND escenario = 3 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 4 AND registro = 'main'), '2026-03-22T12:00:00+00:00', 4, 'Recepción parcial con una unidad rechazada') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B08', 3, 'main', id FROM fila;

-- B11 solicitudes_compra
WITH fila AS (
    INSERT INTO siged.solicitudes_compra (folio, solicitante, presentada_en, estado) VALUES ('CARGA-SOLCOMP-3', (SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 3 AND registro = 'main'), '2026-03-02T09:00:00+00:00', 'AUTORIZADA') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B11', 3, 'main', id FROM fila;

-- B12 detalles_solicitud_compra
WITH fila AS (
    INSERT INTO siged.detalles_solicitud_compra (solicitud, numero_linea, variante, cantidad_solicitada) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B11' AND escenario = 3 AND registro = 'main'), 1, (SELECT id FROM carga_ids WHERE tabla = 'A12' AND escenario = 3 AND registro = 'main'), 22) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B12', 3, 'main', id FROM fila;

-- B13 ordenes_compra
WITH fila AS (
    INSERT INTO siged.ordenes_compra (folio, numero_revision, proveedor, preparador, presentada_en, estado) VALUES ('CARGA-OC-3', 1, (SELECT id FROM carga_ids WHERE tabla = 'B01' AND escenario = 3 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 3 AND registro = 'main'), '2026-03-04T09:00:00+00:00', 'EMITIDA') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B13', 3, 'main', id FROM fila;

-- B14 detalles_orden_compra
WITH fila AS (
    INSERT INTO siged.detalles_orden_compra (revision, numero_linea, solicitud, cantidad_autorizada, costo_neto) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B13' AND escenario = 3 AND registro = 'main'), 1, (SELECT id FROM carga_ids WHERE tabla = 'B12' AND escenario = 3 AND registro = 'main'), 22, 3629) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B14', 3, 'main', id FROM fila;

-- B15 aprobaciones_compra
WITH fila AS (
    INSERT INTO siged.aprobaciones_compra (revision, nivel, aprobador, decision, decidida_en) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B13' AND escenario = 3 AND registro = 'main'), 1, (SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 4 AND registro = 'main'), 'A', '2026-03-04T10:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B15', 3, 'main', id FROM fila;

-- B16 recepciones_compra
WITH fila AS (
    INSERT INTO siged.recepciones_compra (revision, referencia, recibida_en, confirmada_en, estado) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B13' AND escenario = 3 AND registro = 'main'), 'CARGA-REC-3', '2026-03-06T09:00:00+00:00', '2026-03-06T12:00:00+00:00', 'CONFIRMADA') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B16', 3, 'main', id FROM fila;

-- B17 detalles_recepcion
WITH fila AS (
    INSERT INTO siged.detalles_recepcion (recepcion, partida_orden, aceptada, rechazada) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B16' AND escenario = 3 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'B14' AND escenario = 3 AND registro = 'main'), 20, 1) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B17', 3, 'main', id FROM fila;

-- B18 partidas_factura_proveedor
WITH fila AS (
    INSERT INTO siged.partidas_factura_proveedor (documento, numero_linea, cantidad, precio_unitario_neto, impuesto_informado) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B19' AND escenario = 3 AND registro = 'main'), 1, 20, 3629, 0) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B18', 3, 'main', id FROM fila;

-- B20 conciliaciones_factura_compra
WITH fila AS (
    INSERT INTO siged.conciliaciones_factura_compra (referencia, tipo, autor, confirmado_en, partida_factura, detalle_recepcion, cantidad) VALUES ('CARGA-CONC-3', 'APLICACION', (SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 3 AND registro = 'main'), '2026-03-06T14:00:00+00:00', (SELECT id FROM carga_ids WHERE tabla = 'B18' AND escenario = 3 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'B17' AND escenario = 3 AND registro = 'main'), 20) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B20', 3, 'main', id FROM fila;

-- B21 almacenes
WITH fila AS (
    INSERT INTO siged.almacenes (establecimiento, codigo, nombre) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C01' AND escenario = 3 AND registro = 'main'), 'CARGA-ALM-3', 'Almacén de Torreón') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B21', 3, 'main', id FROM fila;

-- B22 zonas_almacen
WITH fila AS (
    INSERT INTO siged.zonas_almacen (almacen, codigo, nombre) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B21' AND escenario = 3 AND registro = 'main'), 'CARGA-ZONA-3', 'Resguardo de electrónicos') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B22', 3, 'main', id FROM fila;

-- B23 ubicaciones_almacen
WITH fila AS (
    INSERT INTO siged.ubicaciones_almacen (zona, codigo, activa) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B22' AND escenario = 3 AND registro = 'main'), 'CARGA-UBI-3', TRUE) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B23', 3, 'main', id FROM fila;

-- B25 lotes_inventario
WITH fila AS (
    INSERT INTO siged.lotes_inventario (variante, codigo_lote) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A12' AND escenario = 3 AND registro = 'main'), 'LOTE-FICTICIO-3') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B25', 3, 'main', id FROM fila;

-- B26 movimientos_inventario
WITH fila AS (
    INSERT INTO siged.movimientos_inventario (contabilizado_en, recepcion) VALUES ('2026-03-06T12:00:00+00:00', (SELECT id FROM carga_ids WHERE tabla = 'B16' AND escenario = 3 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B26', 3, 'compra', id FROM fila;
WITH fila AS (
    INSERT INTO siged.movimientos_inventario (contabilizado_en, venta_pos) VALUES ('2026-03-10T11:00:00+00:00', (SELECT id FROM carga_ids WHERE tabla = 'A23' AND escenario = 3 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B26', 3, 'pos', id FROM fila;
WITH fila AS (
    INSERT INTO siged.movimientos_inventario (contabilizado_en, devolucion_cliente, referencia_confirmacion) VALUES ('2026-03-14T11:00:00+00:00', (SELECT id FROM carga_ids WHERE tabla = 'A46' AND escenario = 3 AND registro = 'main'), 'CARGA-IN-CLI-3') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B26', 3, 'devcli', id FROM fila;
WITH fila AS (
    INSERT INTO siged.movimientos_inventario (contabilizado_en, devolucion_proveedor, referencia_confirmacion) VALUES ('2026-03-18T10:00:00+00:00', (SELECT id FROM carga_ids WHERE tabla = 'B45' AND escenario = 3 AND registro = 'main'), 'CARGA-DEV-P-3') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B26', 3, 'devprov', id FROM fila;

-- B28 conteos_fisicos
WITH fila AS (
    INSERT INTO siged.conteos_fisicos (almacen, referencia, iniciada_en, cerrada_en) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B21' AND escenario = 3 AND registro = 'main'), 'CARGA-CONTEO-3', '2026-03-22T09:00:00+00:00', '2026-03-22T10:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B28', 3, 'main', id FROM fila;

-- B36 paradas_ruta
WITH fila AS (
    INSERT INTO siged.paradas_ruta (ruta, ordinal, establecimiento) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B35' AND escenario = 3 AND registro = 'main'), 1, (SELECT id FROM carga_ids WHERE tabla = 'C01' AND escenario = 3 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B36', 3, 'main', id FROM fila;

-- B38 conductores
WITH fila AS (
    INSERT INTO siged.conductores (empleado, identificador_habilitacion, vence_el) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C11' AND escenario = 3 AND registro = 'main'), 'LICENCIA-SIMULADA-3', '2027-01-01') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B38', 3, 'main', id FROM fila;

-- B39 asignaciones_transporte
WITH fila AS (
    INSERT INTO siged.asignaciones_transporte (ruta, vehiculo, conductor, desde, hasta) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B35' AND escenario = 3 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'B37' AND escenario = 3 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'B38' AND escenario = 3 AND registro = 'main'), '2026-03-11T12:00:00+00:00', '2026-03-12T18:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B39', 3, 'main', id FROM fila;

-- B41 inspecciones_calidad
WITH fila AS (
    INSERT INTO siged.inspecciones_calidad (inspector, iniciada_en, cerrada_en, referencia, recepcion) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 4 AND registro = 'main'), '2026-03-06T10:00:00+00:00', '2026-03-06T11:00:00+00:00', 'CARGA-CAL-3', (SELECT id FROM carga_ids WHERE tabla = 'B16' AND escenario = 3 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B41', 3, 'main', id FROM fila;

-- B42 detalles_inspeccion
WITH fila AS (
    INSERT INTO siged.detalles_inspeccion (inspeccion, numero_linea, detalle_recepcion, cantidad_revisada, resultado) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B41' AND escenario = 3 AND registro = 'main'), 1, (SELECT id FROM carga_ids WHERE tabla = 'B17' AND escenario = 3 AND registro = 'main'), 21, 'ACEPTACION_PARCIAL') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B42', 3, 'main', id FROM fila;

-- B43 incidencias_inventario
WITH fila AS (
    INSERT INTO siged.incidencias_inventario (autor, tipo, estado, reportada_en, descripcion, detalle_recepcion) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 4 AND registro = 'main'), 'DANO_RECEPCION', 'CERRADA', '2026-03-06T11:00:00+00:00', 'Una caja llegó dañada y su unidad se rechazó', (SELECT id FROM carga_ids WHERE tabla = 'B17' AND escenario = 3 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B43', 3, 'main', id FROM fila;

-- B46 detalles_devolucion_proveedor
WITH fila AS (
    INSERT INTO siged.detalles_devolucion_proveedor (devolucion, numero_linea, recepcion, cantidad_devuelta) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B45' AND escenario = 3 AND registro = 'main'), 1, (SELECT id FROM carga_ids WHERE tabla = 'B17' AND escenario = 3 AND registro = 'main'), 1) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B46', 3, 'main', id FROM fila;

-- B47 ordenes_reposicion
WITH fila AS (
    INSERT INTO siged.ordenes_reposicion (almacen_destino, folio, solicitada_en, estado) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B21' AND escenario = 3 AND registro = 'main'), 'CARGA-REP-3', '2026-03-23T12:00:00+00:00', 'SOLICITADA') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B47', 3, 'main', id FROM fila;

-- B48 detalles_reposicion
WITH fila AS (
    INSERT INTO siged.detalles_reposicion (reposicion, numero_linea, variante, cantidad) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B47' AND escenario = 3 AND registro = 'main'), 1, (SELECT id FROM carga_ids WHERE tabla = 'A12' AND escenario = 3 AND registro = 'main'), 10) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B48', 3, 'main', id FROM fila;

-- B49 mantenimientos_almacen
WITH fila AS (
    INSERT INTO siged.mantenimientos_almacen (almacen, referencia, programado_en, descripcion) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B21' AND escenario = 3 AND registro = 'main'), 'CARGA-MANT-3', '2026-03-25T12:00:00+00:00', 'Revisión preventiva de estantes y señalización') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B49', 3, 'main', id FROM fila;

-- B05 productos_proveedor
WITH fila AS (
    INSERT INTO siged.productos_proveedor (proveedor, variante, sku_proveedor) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B01' AND escenario = 4 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'A12' AND escenario = 4 AND registro = 'main'), 'SIM-SWITCH-OLED-BLANCO') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B05', 4, 'main', id FROM fila;

-- B07 detalles_cotizacion_proveedor
WITH fila AS (
    INSERT INTO siged.detalles_cotizacion_proveedor (cotizacion, numero_linea, variante, cantidad, costo_unitario) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B06' AND escenario = 4 AND registro = 'main'), 1, (SELECT id FROM carga_ids WHERE tabla = 'A12' AND escenario = 4 AND registro = 'main'), 22, 4157) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B07', 4, 'main', id FROM fila;

-- B08 evaluaciones_proveedor
WITH fila AS (
    INSERT INTO siged.evaluaciones_proveedor (proveedor, evaluador, realizada_en, puntuacion, observacion) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B01' AND escenario = 4 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 5 AND registro = 'main'), '2026-04-22T12:00:00+00:00', 4, 'Recepción parcial con una unidad rechazada') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B08', 4, 'main', id FROM fila;

-- B11 solicitudes_compra
WITH fila AS (
    INSERT INTO siged.solicitudes_compra (folio, solicitante, presentada_en, estado) VALUES ('CARGA-SOLCOMP-4', (SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 4 AND registro = 'main'), '2026-04-02T09:00:00+00:00', 'AUTORIZADA') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B11', 4, 'main', id FROM fila;

-- B12 detalles_solicitud_compra
WITH fila AS (
    INSERT INTO siged.detalles_solicitud_compra (solicitud, numero_linea, variante, cantidad_solicitada) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B11' AND escenario = 4 AND registro = 'main'), 1, (SELECT id FROM carga_ids WHERE tabla = 'A12' AND escenario = 4 AND registro = 'main'), 22) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B12', 4, 'main', id FROM fila;

-- B13 ordenes_compra
WITH fila AS (
    INSERT INTO siged.ordenes_compra (folio, numero_revision, proveedor, preparador, presentada_en, estado) VALUES ('CARGA-OC-4', 1, (SELECT id FROM carga_ids WHERE tabla = 'B01' AND escenario = 4 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 4 AND registro = 'main'), '2026-04-04T09:00:00+00:00', 'EMITIDA') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B13', 4, 'main', id FROM fila;

-- B14 detalles_orden_compra
WITH fila AS (
    INSERT INTO siged.detalles_orden_compra (revision, numero_linea, solicitud, cantidad_autorizada, costo_neto) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B13' AND escenario = 4 AND registro = 'main'), 1, (SELECT id FROM carga_ids WHERE tabla = 'B12' AND escenario = 4 AND registro = 'main'), 22, 4157) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B14', 4, 'main', id FROM fila;

-- B15 aprobaciones_compra
WITH fila AS (
    INSERT INTO siged.aprobaciones_compra (revision, nivel, aprobador, decision, decidida_en) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B13' AND escenario = 4 AND registro = 'main'), 1, (SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 5 AND registro = 'main'), 'A', '2026-04-04T10:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B15', 4, 'main', id FROM fila;

-- B16 recepciones_compra
WITH fila AS (
    INSERT INTO siged.recepciones_compra (revision, referencia, recibida_en, confirmada_en, estado) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B13' AND escenario = 4 AND registro = 'main'), 'CARGA-REC-4', '2026-04-06T09:00:00+00:00', '2026-04-06T12:00:00+00:00', 'CONFIRMADA') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B16', 4, 'main', id FROM fila;

-- B17 detalles_recepcion
WITH fila AS (
    INSERT INTO siged.detalles_recepcion (recepcion, partida_orden, aceptada, rechazada) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B16' AND escenario = 4 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'B14' AND escenario = 4 AND registro = 'main'), 20, 1) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B17', 4, 'main', id FROM fila;

-- B18 partidas_factura_proveedor
WITH fila AS (
    INSERT INTO siged.partidas_factura_proveedor (documento, numero_linea, cantidad, precio_unitario_neto, impuesto_informado) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B19' AND escenario = 4 AND registro = 'main'), 1, 20, 4157, 0) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B18', 4, 'main', id FROM fila;

-- B20 conciliaciones_factura_compra
WITH fila AS (
    INSERT INTO siged.conciliaciones_factura_compra (referencia, tipo, autor, confirmado_en, partida_factura, detalle_recepcion, cantidad) VALUES ('CARGA-CONC-4', 'APLICACION', (SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 4 AND registro = 'main'), '2026-04-06T14:00:00+00:00', (SELECT id FROM carga_ids WHERE tabla = 'B18' AND escenario = 4 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'B17' AND escenario = 4 AND registro = 'main'), 20) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B20', 4, 'main', id FROM fila;

-- B21 almacenes
WITH fila AS (
    INSERT INTO siged.almacenes (establecimiento, codigo, nombre) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C01' AND escenario = 4 AND registro = 'main'), 'CARGA-ALM-4', 'Almacén de Piedras Negras') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B21', 4, 'main', id FROM fila;

-- B22 zonas_almacen
WITH fila AS (
    INSERT INTO siged.zonas_almacen (almacen, codigo, nombre) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B21' AND escenario = 4 AND registro = 'main'), 'CARGA-ZONA-4', 'Resguardo de electrónicos') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B22', 4, 'main', id FROM fila;

-- B23 ubicaciones_almacen
WITH fila AS (
    INSERT INTO siged.ubicaciones_almacen (zona, codigo, activa) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B22' AND escenario = 4 AND registro = 'main'), 'CARGA-UBI-4', TRUE) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B23', 4, 'main', id FROM fila;

-- B25 lotes_inventario
WITH fila AS (
    INSERT INTO siged.lotes_inventario (variante, codigo_lote) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A12' AND escenario = 4 AND registro = 'main'), 'LOTE-FICTICIO-4') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B25', 4, 'main', id FROM fila;

-- B26 movimientos_inventario
WITH fila AS (
    INSERT INTO siged.movimientos_inventario (contabilizado_en, recepcion) VALUES ('2026-04-06T12:00:00+00:00', (SELECT id FROM carga_ids WHERE tabla = 'B16' AND escenario = 4 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B26', 4, 'compra', id FROM fila;
WITH fila AS (
    INSERT INTO siged.movimientos_inventario (contabilizado_en, venta_pos) VALUES ('2026-04-10T11:00:00+00:00', (SELECT id FROM carga_ids WHERE tabla = 'A23' AND escenario = 4 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B26', 4, 'pos', id FROM fila;
WITH fila AS (
    INSERT INTO siged.movimientos_inventario (contabilizado_en, devolucion_cliente, referencia_confirmacion) VALUES ('2026-04-14T11:00:00+00:00', (SELECT id FROM carga_ids WHERE tabla = 'A46' AND escenario = 4 AND registro = 'main'), 'CARGA-IN-CLI-4') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B26', 4, 'devcli', id FROM fila;
WITH fila AS (
    INSERT INTO siged.movimientos_inventario (contabilizado_en, devolucion_proveedor, referencia_confirmacion) VALUES ('2026-04-18T10:00:00+00:00', (SELECT id FROM carga_ids WHERE tabla = 'B45' AND escenario = 4 AND registro = 'main'), 'CARGA-DEV-P-4') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B26', 4, 'devprov', id FROM fila;

-- B28 conteos_fisicos
WITH fila AS (
    INSERT INTO siged.conteos_fisicos (almacen, referencia, iniciada_en, cerrada_en) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B21' AND escenario = 4 AND registro = 'main'), 'CARGA-CONTEO-4', '2026-04-22T09:00:00+00:00', '2026-04-22T10:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B28', 4, 'main', id FROM fila;

-- B36 paradas_ruta
WITH fila AS (
    INSERT INTO siged.paradas_ruta (ruta, ordinal, establecimiento) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B35' AND escenario = 4 AND registro = 'main'), 1, (SELECT id FROM carga_ids WHERE tabla = 'C01' AND escenario = 4 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B36', 4, 'main', id FROM fila;

-- B38 conductores
WITH fila AS (
    INSERT INTO siged.conductores (empleado, identificador_habilitacion, vence_el) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C11' AND escenario = 4 AND registro = 'main'), 'LICENCIA-SIMULADA-4', '2027-01-01') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B38', 4, 'main', id FROM fila;

-- B39 asignaciones_transporte
WITH fila AS (
    INSERT INTO siged.asignaciones_transporte (ruta, vehiculo, conductor, desde, hasta) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B35' AND escenario = 4 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'B37' AND escenario = 4 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'B38' AND escenario = 4 AND registro = 'main'), '2026-04-11T12:00:00+00:00', '2026-04-12T18:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B39', 4, 'main', id FROM fila;

-- B41 inspecciones_calidad
WITH fila AS (
    INSERT INTO siged.inspecciones_calidad (inspector, iniciada_en, cerrada_en, referencia, recepcion) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 5 AND registro = 'main'), '2026-04-06T10:00:00+00:00', '2026-04-06T11:00:00+00:00', 'CARGA-CAL-4', (SELECT id FROM carga_ids WHERE tabla = 'B16' AND escenario = 4 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B41', 4, 'main', id FROM fila;

-- B42 detalles_inspeccion
WITH fila AS (
    INSERT INTO siged.detalles_inspeccion (inspeccion, numero_linea, detalle_recepcion, cantidad_revisada, resultado) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B41' AND escenario = 4 AND registro = 'main'), 1, (SELECT id FROM carga_ids WHERE tabla = 'B17' AND escenario = 4 AND registro = 'main'), 21, 'ACEPTACION_PARCIAL') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B42', 4, 'main', id FROM fila;

-- B43 incidencias_inventario
WITH fila AS (
    INSERT INTO siged.incidencias_inventario (autor, tipo, estado, reportada_en, descripcion, detalle_recepcion) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 5 AND registro = 'main'), 'DANO_RECEPCION', 'CERRADA', '2026-04-06T11:00:00+00:00', 'Una caja llegó dañada y su unidad se rechazó', (SELECT id FROM carga_ids WHERE tabla = 'B17' AND escenario = 4 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B43', 4, 'main', id FROM fila;

-- B46 detalles_devolucion_proveedor
WITH fila AS (
    INSERT INTO siged.detalles_devolucion_proveedor (devolucion, numero_linea, recepcion, cantidad_devuelta) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B45' AND escenario = 4 AND registro = 'main'), 1, (SELECT id FROM carga_ids WHERE tabla = 'B17' AND escenario = 4 AND registro = 'main'), 1) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B46', 4, 'main', id FROM fila;

-- B47 ordenes_reposicion
WITH fila AS (
    INSERT INTO siged.ordenes_reposicion (almacen_destino, folio, solicitada_en, estado) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B21' AND escenario = 4 AND registro = 'main'), 'CARGA-REP-4', '2026-04-23T12:00:00+00:00', 'SOLICITADA') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B47', 4, 'main', id FROM fila;

-- B48 detalles_reposicion
WITH fila AS (
    INSERT INTO siged.detalles_reposicion (reposicion, numero_linea, variante, cantidad) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B47' AND escenario = 4 AND registro = 'main'), 1, (SELECT id FROM carga_ids WHERE tabla = 'A12' AND escenario = 4 AND registro = 'main'), 10) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B48', 4, 'main', id FROM fila;

-- B49 mantenimientos_almacen
WITH fila AS (
    INSERT INTO siged.mantenimientos_almacen (almacen, referencia, programado_en, descripcion) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B21' AND escenario = 4 AND registro = 'main'), 'CARGA-MANT-4', '2026-04-25T12:00:00+00:00', 'Revisión preventiva de estantes y señalización') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B49', 4, 'main', id FROM fila;

-- B05 productos_proveedor
WITH fila AS (
    INSERT INTO siged.productos_proveedor (proveedor, variante, sku_proveedor) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B01' AND escenario = 5 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'A12' AND escenario = 5 AND registro = 'main'), 'SIM-MX-MASTER-3S-GRAFITO') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B05', 5, 'main', id FROM fila;

-- B07 detalles_cotizacion_proveedor
WITH fila AS (
    INSERT INTO siged.detalles_cotizacion_proveedor (cotizacion, numero_linea, variante, cantidad, costo_unitario) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B06' AND escenario = 5 AND registro = 'main'), 1, (SELECT id FROM carga_ids WHERE tabla = 'A12' AND escenario = 5 AND registro = 'main'), 22, 1319) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B07', 5, 'main', id FROM fila;

-- B08 evaluaciones_proveedor
WITH fila AS (
    INSERT INTO siged.evaluaciones_proveedor (proveedor, evaluador, realizada_en, puntuacion, observacion) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B01' AND escenario = 5 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 1 AND registro = 'main'), '2026-05-22T12:00:00+00:00', 4, 'Recepción parcial con una unidad rechazada') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B08', 5, 'main', id FROM fila;

-- B11 solicitudes_compra
WITH fila AS (
    INSERT INTO siged.solicitudes_compra (folio, solicitante, presentada_en, estado) VALUES ('CARGA-SOLCOMP-5', (SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 5 AND registro = 'main'), '2026-05-02T09:00:00+00:00', 'AUTORIZADA') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B11', 5, 'main', id FROM fila;

-- B12 detalles_solicitud_compra
WITH fila AS (
    INSERT INTO siged.detalles_solicitud_compra (solicitud, numero_linea, variante, cantidad_solicitada) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B11' AND escenario = 5 AND registro = 'main'), 1, (SELECT id FROM carga_ids WHERE tabla = 'A12' AND escenario = 5 AND registro = 'main'), 22) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B12', 5, 'main', id FROM fila;

-- B13 ordenes_compra
WITH fila AS (
    INSERT INTO siged.ordenes_compra (folio, numero_revision, proveedor, preparador, presentada_en, estado) VALUES ('CARGA-OC-5', 1, (SELECT id FROM carga_ids WHERE tabla = 'B01' AND escenario = 5 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 5 AND registro = 'main'), '2026-05-04T09:00:00+00:00', 'EMITIDA') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B13', 5, 'main', id FROM fila;

-- B14 detalles_orden_compra
WITH fila AS (
    INSERT INTO siged.detalles_orden_compra (revision, numero_linea, solicitud, cantidad_autorizada, costo_neto) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B13' AND escenario = 5 AND registro = 'main'), 1, (SELECT id FROM carga_ids WHERE tabla = 'B12' AND escenario = 5 AND registro = 'main'), 22, 1319) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B14', 5, 'main', id FROM fila;

-- B15 aprobaciones_compra
WITH fila AS (
    INSERT INTO siged.aprobaciones_compra (revision, nivel, aprobador, decision, decidida_en) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B13' AND escenario = 5 AND registro = 'main'), 1, (SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 1 AND registro = 'main'), 'A', '2026-05-04T10:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B15', 5, 'main', id FROM fila;

-- B16 recepciones_compra
WITH fila AS (
    INSERT INTO siged.recepciones_compra (revision, referencia, recibida_en, confirmada_en, estado) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B13' AND escenario = 5 AND registro = 'main'), 'CARGA-REC-5', '2026-05-06T09:00:00+00:00', '2026-05-06T12:00:00+00:00', 'CONFIRMADA') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B16', 5, 'main', id FROM fila;

-- B17 detalles_recepcion
WITH fila AS (
    INSERT INTO siged.detalles_recepcion (recepcion, partida_orden, aceptada, rechazada) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B16' AND escenario = 5 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'B14' AND escenario = 5 AND registro = 'main'), 20, 1) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B17', 5, 'main', id FROM fila;

-- B18 partidas_factura_proveedor
WITH fila AS (
    INSERT INTO siged.partidas_factura_proveedor (documento, numero_linea, cantidad, precio_unitario_neto, impuesto_informado) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B19' AND escenario = 5 AND registro = 'main'), 1, 20, 1319, 0) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B18', 5, 'main', id FROM fila;

-- B20 conciliaciones_factura_compra
WITH fila AS (
    INSERT INTO siged.conciliaciones_factura_compra (referencia, tipo, autor, confirmado_en, partida_factura, detalle_recepcion, cantidad) VALUES ('CARGA-CONC-5', 'APLICACION', (SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 5 AND registro = 'main'), '2026-05-06T14:00:00+00:00', (SELECT id FROM carga_ids WHERE tabla = 'B18' AND escenario = 5 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'B17' AND escenario = 5 AND registro = 'main'), 20) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B20', 5, 'main', id FROM fila;

-- B21 almacenes
WITH fila AS (
    INSERT INTO siged.almacenes (establecimiento, codigo, nombre) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C01' AND escenario = 5 AND registro = 'main'), 'CARGA-ALM-5', 'Almacén de Ramos Arizpe') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B21', 5, 'main', id FROM fila;

-- B22 zonas_almacen
WITH fila AS (
    INSERT INTO siged.zonas_almacen (almacen, codigo, nombre) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B21' AND escenario = 5 AND registro = 'main'), 'CARGA-ZONA-5', 'Resguardo de electrónicos') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B22', 5, 'main', id FROM fila;

-- B23 ubicaciones_almacen
WITH fila AS (
    INSERT INTO siged.ubicaciones_almacen (zona, codigo, activa) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B22' AND escenario = 5 AND registro = 'main'), 'CARGA-UBI-5', TRUE) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B23', 5, 'main', id FROM fila;

-- B25 lotes_inventario
WITH fila AS (
    INSERT INTO siged.lotes_inventario (variante, codigo_lote) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A12' AND escenario = 5 AND registro = 'main'), 'LOTE-FICTICIO-5') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B25', 5, 'main', id FROM fila;

-- B26 movimientos_inventario
WITH fila AS (
    INSERT INTO siged.movimientos_inventario (contabilizado_en, recepcion) VALUES ('2026-05-06T12:00:00+00:00', (SELECT id FROM carga_ids WHERE tabla = 'B16' AND escenario = 5 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B26', 5, 'compra', id FROM fila;
WITH fila AS (
    INSERT INTO siged.movimientos_inventario (contabilizado_en, venta_pos) VALUES ('2026-05-10T11:00:00+00:00', (SELECT id FROM carga_ids WHERE tabla = 'A23' AND escenario = 5 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B26', 5, 'pos', id FROM fila;
WITH fila AS (
    INSERT INTO siged.movimientos_inventario (contabilizado_en, devolucion_cliente, referencia_confirmacion) VALUES ('2026-05-14T11:00:00+00:00', (SELECT id FROM carga_ids WHERE tabla = 'A46' AND escenario = 5 AND registro = 'main'), 'CARGA-IN-CLI-5') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B26', 5, 'devcli', id FROM fila;
WITH fila AS (
    INSERT INTO siged.movimientos_inventario (contabilizado_en, devolucion_proveedor, referencia_confirmacion) VALUES ('2026-05-18T10:00:00+00:00', (SELECT id FROM carga_ids WHERE tabla = 'B45' AND escenario = 5 AND registro = 'main'), 'CARGA-DEV-P-5') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B26', 5, 'devprov', id FROM fila;

-- B28 conteos_fisicos
WITH fila AS (
    INSERT INTO siged.conteos_fisicos (almacen, referencia, iniciada_en, cerrada_en) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B21' AND escenario = 5 AND registro = 'main'), 'CARGA-CONTEO-5', '2026-05-22T09:00:00+00:00', '2026-05-22T10:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B28', 5, 'main', id FROM fila;

-- B31 transferencias_inventario
WITH fila AS (
    INSERT INTO siged.transferencias_inventario (almacen_origen, almacen_destino, solicitada_en) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B21' AND escenario = 5 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'B21' AND escenario = 1 AND registro = 'main'), '2026-05-15T09:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B31', 5, 'main', id FROM fila;

-- B32 detalles_transferencia
WITH fila AS (
    INSERT INTO siged.detalles_transferencia (transferencia, numero_linea, variante, cantidad_solicitada) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B31' AND escenario = 5 AND registro = 'main'), 1, (SELECT id FROM carga_ids WHERE tabla = 'A12' AND escenario = 5 AND registro = 'main'), 2) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B32', 5, 'main', id FROM fila;

-- B36 paradas_ruta
WITH fila AS (
    INSERT INTO siged.paradas_ruta (ruta, ordinal, establecimiento) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B35' AND escenario = 5 AND registro = 'main'), 1, (SELECT id FROM carga_ids WHERE tabla = 'C01' AND escenario = 5 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B36', 5, 'main', id FROM fila;

-- B38 conductores
WITH fila AS (
    INSERT INTO siged.conductores (empleado, identificador_habilitacion, vence_el) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C11' AND escenario = 5 AND registro = 'main'), 'LICENCIA-SIMULADA-5', '2027-01-01') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B38', 5, 'main', id FROM fila;

-- B39 asignaciones_transporte
WITH fila AS (
    INSERT INTO siged.asignaciones_transporte (ruta, vehiculo, conductor, desde, hasta) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B35' AND escenario = 5 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'B37' AND escenario = 5 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'B38' AND escenario = 5 AND registro = 'main'), '2026-05-11T12:00:00+00:00', '2026-05-12T18:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B39', 5, 'main', id FROM fila;

-- B41 inspecciones_calidad
WITH fila AS (
    INSERT INTO siged.inspecciones_calidad (inspector, iniciada_en, cerrada_en, referencia, recepcion) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 1 AND registro = 'main'), '2026-05-06T10:00:00+00:00', '2026-05-06T11:00:00+00:00', 'CARGA-CAL-5', (SELECT id FROM carga_ids WHERE tabla = 'B16' AND escenario = 5 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B41', 5, 'main', id FROM fila;

-- B42 detalles_inspeccion
WITH fila AS (
    INSERT INTO siged.detalles_inspeccion (inspeccion, numero_linea, detalle_recepcion, cantidad_revisada, resultado) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B41' AND escenario = 5 AND registro = 'main'), 1, (SELECT id FROM carga_ids WHERE tabla = 'B17' AND escenario = 5 AND registro = 'main'), 21, 'ACEPTACION_PARCIAL') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B42', 5, 'main', id FROM fila;

-- B43 incidencias_inventario
WITH fila AS (
    INSERT INTO siged.incidencias_inventario (autor, tipo, estado, reportada_en, descripcion, detalle_recepcion) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 1 AND registro = 'main'), 'DANO_RECEPCION', 'CERRADA', '2026-05-06T11:00:00+00:00', 'Una caja llegó dañada y su unidad se rechazó', (SELECT id FROM carga_ids WHERE tabla = 'B17' AND escenario = 5 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B43', 5, 'main', id FROM fila;

-- B46 detalles_devolucion_proveedor
WITH fila AS (
    INSERT INTO siged.detalles_devolucion_proveedor (devolucion, numero_linea, recepcion, cantidad_devuelta) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B45' AND escenario = 5 AND registro = 'main'), 1, (SELECT id FROM carga_ids WHERE tabla = 'B17' AND escenario = 5 AND registro = 'main'), 1) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B46', 5, 'main', id FROM fila;

-- B47 ordenes_reposicion
WITH fila AS (
    INSERT INTO siged.ordenes_reposicion (almacen_destino, folio, solicitada_en, estado) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B21' AND escenario = 5 AND registro = 'main'), 'CARGA-REP-5', '2026-05-23T12:00:00+00:00', 'SOLICITADA') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B47', 5, 'main', id FROM fila;

-- B48 detalles_reposicion
WITH fila AS (
    INSERT INTO siged.detalles_reposicion (reposicion, numero_linea, variante, cantidad) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B47' AND escenario = 5 AND registro = 'main'), 1, (SELECT id FROM carga_ids WHERE tabla = 'A12' AND escenario = 5 AND registro = 'main'), 10) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B48', 5, 'main', id FROM fila;

-- B49 mantenimientos_almacen
WITH fila AS (
    INSERT INTO siged.mantenimientos_almacen (almacen, referencia, programado_en, descripcion) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B21' AND escenario = 5 AND registro = 'main'), 'CARGA-MANT-5', '2026-05-25T12:00:00+00:00', 'Revisión preventiva de estantes y señalización') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B49', 5, 'main', id FROM fila;

-- C05 asignaciones_puesto
WITH fila AS (
    INSERT INTO siged.asignaciones_puesto (empleado, puesto, area, desde) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C11' AND escenario = 1 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'C04' AND escenario = 1 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'C03' AND escenario = 1 AND registro = 'main'), '2025-01-02') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C05', 1, 'main', id FROM fila;

-- C23 movimientos_poliza
WITH fila AS (
    INSERT INTO siged.movimientos_poliza (poliza, numero_linea, cuenta, lado, importe) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C22' AND escenario = 1 AND registro = 'main'), 1, (SELECT id FROM carga_ids WHERE tabla = 'C21' AND escenario = 3 AND registro = 'main'), 'C', 237580) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C23', 1, 'main', id FROM fila;
WITH fila AS (
    INSERT INTO siged.movimientos_poliza (poliza, numero_linea, cuenta, lado, importe) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C22' AND escenario = 1 AND registro = 'main'), 2, (SELECT id FROM carga_ids WHERE tabla = 'C21' AND escenario = 2 AND registro = 'main'), 'A', 237580) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C23', 1, 'abono', id FROM fila;

-- C26 movimientos_bancarios
WITH fila AS (
    INSERT INTO siged.movimientos_bancarios (cuenta, referencia_acto, tipo, importe, estado, por_pagar) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C25' AND escenario = 1 AND registro = 'main'), 'CARGA-PAGO-PROV-1', 'PAGO', 237480, 'CONFIRMADO', (SELECT id FROM carga_ids WHERE tabla = 'C27' AND escenario = 1 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C26', 1, 'main', id FROM fila;
WITH fila AS (
    INSERT INTO siged.movimientos_bancarios (cuenta, referencia_acto, tipo, importe, estado, por_cobrar) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C25' AND escenario = 1 AND registro = 'main'), 'CARGA-COBRO-CRED-1', 'COBRO', 5889, 'CONFIRMADO', (SELECT id FROM carga_ids WHERE tabla = 'C28' AND escenario = 1 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C26', 1, 'cobro', id FROM fila;

-- C30 partidas_presupuesto
WITH fila AS (
    INSERT INTO siged.partidas_presupuesto (presupuesto, numero_linea, centro, cuenta, importe) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C29' AND escenario = 1 AND registro = 'main'), 1, (SELECT id FROM carga_ids WHERE tabla = 'C08' AND escenario = 1 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'C21' AND escenario = 3 AND registro = 'main'), 356370) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C30', 1, 'main', id FROM fila;

-- C41 eventos_auditoria
WITH fila AS (
    INSERT INTO siged.eventos_auditoria (referencia_acto, actor, tipo, ocurrido_en, revision_compra) VALUES ('CARGA-AUD-1', (SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 1 AND registro = 'main'), 'EMISION_COMPRA', '2026-01-04T14:00:00+00:00', (SELECT id FROM carga_ids WHERE tabla = 'B13' AND escenario = 1 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C41', 1, 'main', id FROM fila;

-- C42 cambios_datos_auditados
WITH fila AS (
    INSERT INTO siged.cambios_datos_auditados (evento, numero_cambio, campo, valor_anterior, valor_nuevo) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C41' AND escenario = 1 AND registro = 'main'), 1, 'estado', 'APROBADA', 'EMITIDA') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C42', 1, 'main', id FROM fila;

-- C46 versiones_documento
WITH fila AS (
    INSERT INTO siged.versiones_documento (documento, numero_version, publicador, publicada_en, vigente_desde, moneda_umbral, umbral, formula) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C45' AND escenario = 1 AND registro = 'main'), 1, (SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 2 AND registro = 'main'), '2026-01-01T08:00:00+00:00', '2026-01-01T09:00:00+00:00', 'MXN', 100000, 'NETO_LINEA_V1') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C46', 1, 'main', id FROM fila;

-- C48 acciones_correctivas
WITH fila AS (
    INSERT INTO siged.acciones_correctivas (incidente, numero_accion, responsable, descripcion, registrada_en) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C47' AND escenario = 1 AND registro = 'main'), 1, (SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 2 AND registro = 'main'), 'Revisar el intento sobre la cuenta deshabilitada', '2026-01-04T12:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C48', 1, 'main', id FROM fila;

-- C05 asignaciones_puesto
WITH fila AS (
    INSERT INTO siged.asignaciones_puesto (empleado, puesto, area, desde) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C11' AND escenario = 2 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'C04' AND escenario = 2 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'C03' AND escenario = 2 AND registro = 'main'), '2025-01-02') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C05', 2, 'main', id FROM fila;

-- C23 movimientos_poliza
WITH fila AS (
    INSERT INTO siged.movimientos_poliza (poliza, numero_linea, cuenta, lado, importe) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C22' AND escenario = 2 AND registro = 'main'), 1, (SELECT id FROM carga_ids WHERE tabla = 'C21' AND escenario = 3 AND registro = 'main'), 'C', 303580) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C23', 2, 'main', id FROM fila;

-- C26 movimientos_bancarios
WITH fila AS (
    INSERT INTO siged.movimientos_bancarios (cuenta, referencia_acto, tipo, importe, estado, por_pagar) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C25' AND escenario = 2 AND registro = 'main'), 'CARGA-PAGO-PROV-2', 'PAGO', 303480, 'CONFIRMADO', (SELECT id FROM carga_ids WHERE tabla = 'C27' AND escenario = 2 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C26', 2, 'main', id FROM fila;
WITH fila AS (
    INSERT INTO siged.movimientos_bancarios (cuenta, referencia_acto, tipo, importe, estado, por_cobrar) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C25' AND escenario = 2 AND registro = 'main'), 'CARGA-COBRO-CRED-2', 'COBRO', 7539, 'CONFIRMADO', (SELECT id FROM carga_ids WHERE tabla = 'C28' AND escenario = 2 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C26', 2, 'cobro', id FROM fila;

-- C30 partidas_presupuesto
WITH fila AS (
    INSERT INTO siged.partidas_presupuesto (presupuesto, numero_linea, centro, cuenta, importe) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C29' AND escenario = 2 AND registro = 'main'), 1, (SELECT id FROM carga_ids WHERE tabla = 'C08' AND escenario = 2 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'C21' AND escenario = 3 AND registro = 'main'), 455370) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C30', 2, 'main', id FROM fila;

-- C41 eventos_auditoria
WITH fila AS (
    INSERT INTO siged.eventos_auditoria (referencia_acto, actor, tipo, ocurrido_en, revision_compra) VALUES ('CARGA-AUD-2', (SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 2 AND registro = 'main'), 'EMISION_COMPRA', '2026-02-04T14:00:00+00:00', (SELECT id FROM carga_ids WHERE tabla = 'B13' AND escenario = 2 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C41', 2, 'main', id FROM fila;

-- C42 cambios_datos_auditados
WITH fila AS (
    INSERT INTO siged.cambios_datos_auditados (evento, numero_cambio, campo, valor_anterior, valor_nuevo) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C41' AND escenario = 2 AND registro = 'main'), 1, 'estado', 'APROBADA', 'EMITIDA') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C42', 2, 'main', id FROM fila;

-- C46 versiones_documento
WITH fila AS (
    INSERT INTO siged.versiones_documento (documento, numero_version, publicador, publicada_en) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C45' AND escenario = 2 AND registro = 'main'), 1, (SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 3 AND registro = 'main'), '2026-02-01T08:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C46', 2, 'main', id FROM fila;

-- C48 acciones_correctivas
WITH fila AS (
    INSERT INTO siged.acciones_correctivas (incidente, numero_accion, responsable, descripcion, registrada_en) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C47' AND escenario = 2 AND registro = 'main'), 1, (SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 3 AND registro = 'main'), 'Revisar el intento sobre la cuenta deshabilitada', '2026-02-04T12:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C48', 2, 'main', id FROM fila;

-- C05 asignaciones_puesto
WITH fila AS (
    INSERT INTO siged.asignaciones_puesto (empleado, puesto, area, desde) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C11' AND escenario = 3 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'C04' AND escenario = 3 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'C03' AND escenario = 3 AND registro = 'main'), '2025-01-02') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C05', 3, 'main', id FROM fila;

-- C26 movimientos_bancarios
WITH fila AS (
    INSERT INTO siged.movimientos_bancarios (cuenta, referencia_acto, tipo, importe, estado, por_pagar) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C25' AND escenario = 3 AND registro = 'main'), 'CARGA-PAGO-PROV-3', 'PAGO', 72480, 'CONFIRMADO', (SELECT id FROM carga_ids WHERE tabla = 'C27' AND escenario = 3 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C26', 3, 'main', id FROM fila;
WITH fila AS (
    INSERT INTO siged.movimientos_bancarios (cuenta, referencia_acto, tipo, importe, estado, por_cobrar) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C25' AND escenario = 3 AND registro = 'main'), 'CARGA-COBRO-CRED-3', 'COBRO', 1764, 'CONFIRMADO', (SELECT id FROM carga_ids WHERE tabla = 'C28' AND escenario = 3 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C26', 3, 'cobro', id FROM fila;

-- C41 eventos_auditoria
WITH fila AS (
    INSERT INTO siged.eventos_auditoria (referencia_acto, actor, tipo, ocurrido_en, revision_compra) VALUES ('CARGA-AUD-3', (SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 3 AND registro = 'main'), 'EMISION_COMPRA', '2026-03-04T14:00:00+00:00', (SELECT id FROM carga_ids WHERE tabla = 'B13' AND escenario = 3 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C41', 3, 'main', id FROM fila;

-- C42 cambios_datos_auditados
WITH fila AS (
    INSERT INTO siged.cambios_datos_auditados (evento, numero_cambio, campo, valor_anterior, valor_nuevo) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C41' AND escenario = 3 AND registro = 'main'), 1, 'estado', 'APROBADA', 'EMITIDA') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C42', 3, 'main', id FROM fila;

-- C46 versiones_documento
WITH fila AS (
    INSERT INTO siged.versiones_documento (documento, numero_version, publicador, publicada_en) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C45' AND escenario = 3 AND registro = 'main'), 1, (SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 4 AND registro = 'main'), '2026-03-01T08:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C46', 3, 'main', id FROM fila;

-- C48 acciones_correctivas
WITH fila AS (
    INSERT INTO siged.acciones_correctivas (incidente, numero_accion, responsable, descripcion, registrada_en) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C47' AND escenario = 3 AND registro = 'main'), 1, (SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 4 AND registro = 'main'), 'Revisar el intento sobre la cuenta deshabilitada', '2026-03-04T12:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C48', 3, 'main', id FROM fila;

-- C05 asignaciones_puesto
WITH fila AS (
    INSERT INTO siged.asignaciones_puesto (empleado, puesto, area, desde) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C11' AND escenario = 4 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'C04' AND escenario = 4 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'C03' AND escenario = 4 AND registro = 'main'), '2025-01-02') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C05', 4, 'main', id FROM fila;

-- C26 movimientos_bancarios
WITH fila AS (
    INSERT INTO siged.movimientos_bancarios (cuenta, referencia_acto, tipo, importe, estado, por_pagar) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C25' AND escenario = 4 AND registro = 'main'), 'CARGA-PAGO-PROV-4', 'PAGO', 83040, 'CONFIRMADO', (SELECT id FROM carga_ids WHERE tabla = 'C27' AND escenario = 4 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C26', 4, 'main', id FROM fila;
WITH fila AS (
    INSERT INTO siged.movimientos_bancarios (cuenta, referencia_acto, tipo, importe, estado, por_cobrar) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C25' AND escenario = 4 AND registro = 'main'), 'CARGA-COBRO-CRED-4', 'COBRO', 2028, 'CONFIRMADO', (SELECT id FROM carga_ids WHERE tabla = 'C28' AND escenario = 4 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C26', 4, 'cobro', id FROM fila;

-- C41 eventos_auditoria
WITH fila AS (
    INSERT INTO siged.eventos_auditoria (referencia_acto, actor, tipo, ocurrido_en, revision_compra) VALUES ('CARGA-AUD-4', (SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 4 AND registro = 'main'), 'EMISION_COMPRA', '2026-04-04T14:00:00+00:00', (SELECT id FROM carga_ids WHERE tabla = 'B13' AND escenario = 4 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C41', 4, 'main', id FROM fila;

-- C42 cambios_datos_auditados
WITH fila AS (
    INSERT INTO siged.cambios_datos_auditados (evento, numero_cambio, campo, valor_anterior, valor_nuevo) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C41' AND escenario = 4 AND registro = 'main'), 1, 'estado', 'APROBADA', 'EMITIDA') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C42', 4, 'main', id FROM fila;

-- C46 versiones_documento
WITH fila AS (
    INSERT INTO siged.versiones_documento (documento, numero_version, publicador, publicada_en) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C45' AND escenario = 4 AND registro = 'main'), 1, (SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 5 AND registro = 'main'), '2026-04-01T08:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C46', 4, 'main', id FROM fila;

-- C48 acciones_correctivas
WITH fila AS (
    INSERT INTO siged.acciones_correctivas (incidente, numero_accion, responsable, descripcion, registrada_en) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C47' AND escenario = 4 AND registro = 'main'), 1, (SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 5 AND registro = 'main'), 'Revisar el intento sobre la cuenta deshabilitada', '2026-04-04T12:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C48', 4, 'main', id FROM fila;

-- C05 asignaciones_puesto
WITH fila AS (
    INSERT INTO siged.asignaciones_puesto (empleado, puesto, area, desde) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C11' AND escenario = 5 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'C04' AND escenario = 5 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'C03' AND escenario = 5 AND registro = 'main'), '2025-01-02') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C05', 5, 'main', id FROM fila;

-- C26 movimientos_bancarios
WITH fila AS (
    INSERT INTO siged.movimientos_bancarios (cuenta, referencia_acto, tipo, importe, estado, por_pagar) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C25' AND escenario = 5 AND registro = 'main'), 'CARGA-PAGO-PROV-5', 'PAGO', 26280, 'CONFIRMADO', (SELECT id FROM carga_ids WHERE tabla = 'C27' AND escenario = 5 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C26', 5, 'main', id FROM fila;
WITH fila AS (
    INSERT INTO siged.movimientos_bancarios (cuenta, referencia_acto, tipo, importe, estado, por_cobrar) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C25' AND escenario = 5 AND registro = 'main'), 'CARGA-COBRO-CRED-5', 'COBRO', 609, 'CONFIRMADO', (SELECT id FROM carga_ids WHERE tabla = 'C28' AND escenario = 5 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C26', 5, 'cobro', id FROM fila;

-- C41 eventos_auditoria
WITH fila AS (
    INSERT INTO siged.eventos_auditoria (referencia_acto, actor, tipo, ocurrido_en, revision_compra) VALUES ('CARGA-AUD-5', (SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 5 AND registro = 'main'), 'EMISION_COMPRA', '2026-05-04T14:00:00+00:00', (SELECT id FROM carga_ids WHERE tabla = 'B13' AND escenario = 5 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C41', 5, 'main', id FROM fila;

-- C42 cambios_datos_auditados
WITH fila AS (
    INSERT INTO siged.cambios_datos_auditados (evento, numero_cambio, campo, valor_anterior, valor_nuevo) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C41' AND escenario = 5 AND registro = 'main'), 1, 'estado', 'APROBADA', 'EMITIDA') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C42', 5, 'main', id FROM fila;

-- A24 detalles_venta
WITH fila AS (
    INSERT INTO siged.detalles_venta (venta, numero_linea, partida_pedido, cantidad) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A23' AND escenario = 1 AND registro = 'web'), 1, (SELECT id FROM carga_ids WHERE tabla = 'A34' AND escenario = 1 AND registro = 'main'), 2) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A24', 1, 'web', id FROM fila;

-- A25 pagos_venta
WITH fila AS (
    INSERT INTO siged.pagos_venta (referencia_acto, captura, aplicado_en) VALUES ('CARGA-WEB-PAGO-1', (SELECT id FROM carga_ids WHERE tabla = 'A38' AND escenario = 1 AND registro = 'main'), '2026-01-11T11:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A25', 1, 'web', id FROM fila;

-- A30 historial_estado_venta
WITH fila AS (
    INSERT INTO siged.historial_estado_venta (venta, numero_evento, estado_destino, ocurrido_en, referencia_acto, actor, captura) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A23' AND escenario = 1 AND registro = 'web'), 2, 'CONFIRMADA', '2026-01-11T11:00:00+00:00', 'CARGA-VTA-WEB-FIN-1', (SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 1 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'A38' AND escenario = 1 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A30', 1, 'web-fin', id FROM fila;

-- A35 historial_estado_pedido
WITH fila AS (
    INSERT INTO siged.historial_estado_pedido (pedido, numero_evento, estado_destino, ocurrido_en, referencia_acto, actor, captura) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A33' AND escenario = 1 AND registro = 'main'), 2, 'CONFIRMADO', '2026-01-11T11:00:00+00:00', 'CARGA-ESTPED-2-1', (SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 1 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'A38' AND escenario = 1 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A35', 1, 'evt2', id FROM fila;

-- A24 detalles_venta
WITH fila AS (
    INSERT INTO siged.detalles_venta (venta, numero_linea, partida_pedido, cantidad) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A23' AND escenario = 2 AND registro = 'web'), 1, (SELECT id FROM carga_ids WHERE tabla = 'A34' AND escenario = 2 AND registro = 'main'), 2) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A24', 2, 'web', id FROM fila;
WITH fila AS (
    INSERT INTO siged.detalles_venta (venta, numero_linea, partida_pedido, cantidad) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A23' AND escenario = 3 AND registro = 'web'), 1, (SELECT id FROM carga_ids WHERE tabla = 'A34' AND escenario = 3 AND registro = 'main'), 2) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A24', 3, 'web', id FROM fila;
WITH fila AS (
    INSERT INTO siged.detalles_venta (venta, numero_linea, partida_pedido, cantidad) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A23' AND escenario = 4 AND registro = 'web'), 1, (SELECT id FROM carga_ids WHERE tabla = 'A34' AND escenario = 4 AND registro = 'main'), 2) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A24', 4, 'web', id FROM fila;
WITH fila AS (
    INSERT INTO siged.detalles_venta (venta, numero_linea, partida_pedido, cantidad) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A23' AND escenario = 5 AND registro = 'web'), 1, (SELECT id FROM carga_ids WHERE tabla = 'A34' AND escenario = 5 AND registro = 'main'), 2) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A24', 5, 'web', id FROM fila;

-- B18 partidas_factura_proveedor
WITH fila AS (
    INSERT INTO siged.partidas_factura_proveedor (documento, numero_linea, cantidad, precio_unitario_neto, impuesto_informado, linea_original, detalle_devuelto) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B19' AND escenario = 1 AND registro = 'nota'), 1, 1, 11879, 0, (SELECT id FROM carga_ids WHERE tabla = 'B18' AND escenario = 1 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'B46' AND escenario = 1 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B18', 1, 'nota', id FROM fila;

-- B20 conciliaciones_factura_compra
WITH fila AS (
    INSERT INTO siged.conciliaciones_factura_compra (referencia, tipo, autor, confirmado_en, aplicacion_original, motivo, linea_correctiva) VALUES ('CARGA-CONC-REV-1', 'REVERSION', (SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 2 AND registro = 'main'), '2026-01-18T14:00:00+00:00', (SELECT id FROM carga_ids WHERE tabla = 'B20' AND escenario = 1 AND registro = 'main'), 'Nota de crédito por una unidad devuelta', (SELECT id FROM carga_ids WHERE tabla = 'B18' AND escenario = 1 AND registro = 'nota')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B20', 1, 'reversa', id FROM fila;
WITH fila AS (
    INSERT INTO siged.conciliaciones_factura_compra (referencia, tipo, autor, confirmado_en, partida_factura, detalle_recepcion, cantidad, linea_correctiva) VALUES ('CARGA-CONC-NETA-1', 'APLICACION', (SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 2 AND registro = 'main'), '2026-01-18T14:00:00+00:00', (SELECT id FROM carga_ids WHERE tabla = 'B18' AND escenario = 1 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'B17' AND escenario = 1 AND registro = 'main'), 19, (SELECT id FROM carga_ids WHERE tabla = 'B18' AND escenario = 1 AND registro = 'nota')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B20', 1, 'neta', id FROM fila;

-- B24 existencias_inventario
WITH fila AS (
    INSERT INTO siged.existencias_inventario (ubicacion, lote) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B23' AND escenario = 1 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'B25' AND escenario = 1 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B24', 1, 'main', id FROM fila;
WITH fila AS (
    INSERT INTO siged.existencias_inventario (ubicacion, lote) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B23' AND escenario = 2 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'B25' AND escenario = 1 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B24', 1, 'destino', id FROM fila;

-- B27 detalles_movimiento_inventario
WITH fila AS (
    INSERT INTO siged.detalles_movimiento_inventario (cantidad, posicion, detalle_recepcion) VALUES (20, (SELECT id FROM carga_ids WHERE tabla = 'B24' AND escenario = 1 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'B17' AND escenario = 1 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B27', 1, 'compra', id FROM fila;
WITH fila AS (
    INSERT INTO siged.detalles_movimiento_inventario (cantidad, posicion, partida_venta) VALUES (2, (SELECT id FROM carga_ids WHERE tabla = 'B24' AND escenario = 1 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'A24' AND escenario = 1 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B27', 1, 'pos', id FROM fila;
WITH fila AS (
    INSERT INTO siged.detalles_movimiento_inventario (cantidad, movimiento, posicion, detalle_devolucion_cliente) VALUES (1, (SELECT id FROM carga_ids WHERE tabla = 'B26' AND escenario = 1 AND registro = 'devcli'), (SELECT id FROM carga_ids WHERE tabla = 'B24' AND escenario = 1 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'A47' AND escenario = 1 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B27', 1, 'devcli', id FROM fila;
WITH fila AS (
    INSERT INTO siged.detalles_movimiento_inventario (cantidad, movimiento, posicion, detalle_devolucion_proveedor) VALUES (1, (SELECT id FROM carga_ids WHERE tabla = 'B26' AND escenario = 1 AND registro = 'devprov'), (SELECT id FROM carga_ids WHERE tabla = 'B24' AND escenario = 1 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'B46' AND escenario = 1 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B27', 1, 'devprov', id FROM fila;

-- B29 detalles_conteo_fisico
WITH fila AS (
    INSERT INTO siged.detalles_conteo_fisico (conteo, posicion, cantidad_contada, medida_en) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B28' AND escenario = 1 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'B24' AND escenario = 1 AND registro = 'main'), 13, '2026-01-22T09:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B29', 1, 'main', id FROM fila;

-- B31 transferencias_inventario
WITH fila AS (
    INSERT INTO siged.transferencias_inventario (almacen_origen, almacen_destino, solicitada_en) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B21' AND escenario = 1 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'B21' AND escenario = 2 AND registro = 'main'), '2026-01-15T09:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B31', 1, 'main', id FROM fila;

-- B32 detalles_transferencia
WITH fila AS (
    INSERT INTO siged.detalles_transferencia (transferencia, numero_linea, variante, cantidad_solicitada) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B31' AND escenario = 1 AND registro = 'main'), 1, (SELECT id FROM carga_ids WHERE tabla = 'A12' AND escenario = 1 AND registro = 'main'), 2) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B32', 1, 'main', id FROM fila;

-- B33 envios
WITH fila AS (
    INSERT INTO siged.envios (pedido, asignacion_transporte, referencia, estado, despachado_en) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A33' AND escenario = 1 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'B39' AND escenario = 1 AND registro = 'main'), 'CARGA-ENVIO-1', 'ENTREGADO', '2026-01-11T13:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B33', 1, 'main', id FROM fila;

-- B34 paquetes_envio
WITH fila AS (
    INSERT INTO siged.paquetes_envio (envio, numero_paquete) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B33' AND escenario = 1 AND registro = 'main'), 1) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B34', 1, 'main', id FROM fila;

-- B40 seguimientos_envio
WITH fila AS (
    INSERT INTO siged.seguimientos_envio (paquete, tipo, ocurrido_en, origen, referencia_evento) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B34' AND escenario = 1 AND registro = 'main'), 'ENTREGA_EXITOSA', '2026-01-12T12:00:00+00:00', 'REPARTO-SIMULADO', 'CARGA-ENTREGA-1') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B40', 1, 'main', id FROM fila;

-- B50 partidas_paquete
WITH fila AS (
    INSERT INTO siged.partidas_paquete (paquete, partida, cantidad_empacada) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B34' AND escenario = 1 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'A34' AND escenario = 1 AND registro = 'main'), 2) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B50', 1, 'main', id FROM fila;

-- B18 partidas_factura_proveedor
WITH fila AS (
    INSERT INTO siged.partidas_factura_proveedor (documento, numero_linea, cantidad, precio_unitario_neto, impuesto_informado, linea_original, detalle_devuelto) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B19' AND escenario = 2 AND registro = 'nota'), 1, 1, 15179, 0, (SELECT id FROM carga_ids WHERE tabla = 'B18' AND escenario = 2 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'B46' AND escenario = 2 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B18', 2, 'nota', id FROM fila;

-- B20 conciliaciones_factura_compra
WITH fila AS (
    INSERT INTO siged.conciliaciones_factura_compra (referencia, tipo, autor, confirmado_en, aplicacion_original, motivo, linea_correctiva) VALUES ('CARGA-CONC-REV-2', 'REVERSION', (SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 3 AND registro = 'main'), '2026-02-18T14:00:00+00:00', (SELECT id FROM carga_ids WHERE tabla = 'B20' AND escenario = 2 AND registro = 'main'), 'Nota de crédito por una unidad devuelta', (SELECT id FROM carga_ids WHERE tabla = 'B18' AND escenario = 2 AND registro = 'nota')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B20', 2, 'reversa', id FROM fila;
WITH fila AS (
    INSERT INTO siged.conciliaciones_factura_compra (referencia, tipo, autor, confirmado_en, partida_factura, detalle_recepcion, cantidad, linea_correctiva) VALUES ('CARGA-CONC-NETA-2', 'APLICACION', (SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 3 AND registro = 'main'), '2026-02-18T14:00:00+00:00', (SELECT id FROM carga_ids WHERE tabla = 'B18' AND escenario = 2 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'B17' AND escenario = 2 AND registro = 'main'), 19, (SELECT id FROM carga_ids WHERE tabla = 'B18' AND escenario = 2 AND registro = 'nota')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B20', 2, 'neta', id FROM fila;

-- B24 existencias_inventario
WITH fila AS (
    INSERT INTO siged.existencias_inventario (ubicacion, lote) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B23' AND escenario = 2 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'B25' AND escenario = 2 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B24', 2, 'main', id FROM fila;
WITH fila AS (
    INSERT INTO siged.existencias_inventario (ubicacion, lote) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B23' AND escenario = 3 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'B25' AND escenario = 2 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B24', 2, 'destino', id FROM fila;

-- B27 detalles_movimiento_inventario
WITH fila AS (
    INSERT INTO siged.detalles_movimiento_inventario (cantidad, posicion, detalle_recepcion) VALUES (20, (SELECT id FROM carga_ids WHERE tabla = 'B24' AND escenario = 2 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'B17' AND escenario = 2 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B27', 2, 'compra', id FROM fila;
WITH fila AS (
    INSERT INTO siged.detalles_movimiento_inventario (cantidad, posicion, partida_venta) VALUES (2, (SELECT id FROM carga_ids WHERE tabla = 'B24' AND escenario = 2 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'A24' AND escenario = 2 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B27', 2, 'pos', id FROM fila;
WITH fila AS (
    INSERT INTO siged.detalles_movimiento_inventario (cantidad, movimiento, posicion, detalle_devolucion_cliente) VALUES (1, (SELECT id FROM carga_ids WHERE tabla = 'B26' AND escenario = 2 AND registro = 'devcli'), (SELECT id FROM carga_ids WHERE tabla = 'B24' AND escenario = 2 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'A47' AND escenario = 2 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B27', 2, 'devcli', id FROM fila;
WITH fila AS (
    INSERT INTO siged.detalles_movimiento_inventario (cantidad, movimiento, posicion, detalle_devolucion_proveedor) VALUES (1, (SELECT id FROM carga_ids WHERE tabla = 'B26' AND escenario = 2 AND registro = 'devprov'), (SELECT id FROM carga_ids WHERE tabla = 'B24' AND escenario = 2 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'B46' AND escenario = 2 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B27', 2, 'devprov', id FROM fila;

-- B29 detalles_conteo_fisico
WITH fila AS (
    INSERT INTO siged.detalles_conteo_fisico (conteo, posicion, cantidad_contada, medida_en) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B28' AND escenario = 2 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'B24' AND escenario = 2 AND registro = 'main'), 13, '2026-02-22T09:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B29', 2, 'main', id FROM fila;

-- B31 transferencias_inventario
WITH fila AS (
    INSERT INTO siged.transferencias_inventario (almacen_origen, almacen_destino, solicitada_en) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B21' AND escenario = 2 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'B21' AND escenario = 3 AND registro = 'main'), '2026-02-15T09:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B31', 2, 'main', id FROM fila;

-- B32 detalles_transferencia
WITH fila AS (
    INSERT INTO siged.detalles_transferencia (transferencia, numero_linea, variante, cantidad_solicitada) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B31' AND escenario = 2 AND registro = 'main'), 1, (SELECT id FROM carga_ids WHERE tabla = 'A12' AND escenario = 2 AND registro = 'main'), 2) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B32', 2, 'main', id FROM fila;

-- B33 envios
WITH fila AS (
    INSERT INTO siged.envios (pedido, asignacion_transporte, referencia, estado, despachado_en) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A33' AND escenario = 2 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'B39' AND escenario = 2 AND registro = 'main'), 'CARGA-ENVIO-2', 'ENTREGADO', '2026-02-11T13:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B33', 2, 'main', id FROM fila;

-- B34 paquetes_envio
WITH fila AS (
    INSERT INTO siged.paquetes_envio (envio, numero_paquete) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B33' AND escenario = 2 AND registro = 'main'), 1) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B34', 2, 'main', id FROM fila;

-- B40 seguimientos_envio
WITH fila AS (
    INSERT INTO siged.seguimientos_envio (paquete, tipo, ocurrido_en, origen, referencia_evento) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B34' AND escenario = 2 AND registro = 'main'), 'ENTREGA_EXITOSA', '2026-02-12T12:00:00+00:00', 'REPARTO-SIMULADO', 'CARGA-ENTREGA-2') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B40', 2, 'main', id FROM fila;

-- B50 partidas_paquete
WITH fila AS (
    INSERT INTO siged.partidas_paquete (paquete, partida, cantidad_empacada) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B34' AND escenario = 2 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'A34' AND escenario = 2 AND registro = 'main'), 2) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B50', 2, 'main', id FROM fila;

-- B18 partidas_factura_proveedor
WITH fila AS (
    INSERT INTO siged.partidas_factura_proveedor (documento, numero_linea, cantidad, precio_unitario_neto, impuesto_informado, linea_original, detalle_devuelto) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B19' AND escenario = 3 AND registro = 'nota'), 1, 1, 3629, 0, (SELECT id FROM carga_ids WHERE tabla = 'B18' AND escenario = 3 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'B46' AND escenario = 3 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B18', 3, 'nota', id FROM fila;

-- B20 conciliaciones_factura_compra
WITH fila AS (
    INSERT INTO siged.conciliaciones_factura_compra (referencia, tipo, autor, confirmado_en, aplicacion_original, motivo, linea_correctiva) VALUES ('CARGA-CONC-REV-3', 'REVERSION', (SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 4 AND registro = 'main'), '2026-03-18T14:00:00+00:00', (SELECT id FROM carga_ids WHERE tabla = 'B20' AND escenario = 3 AND registro = 'main'), 'Nota de crédito por una unidad devuelta', (SELECT id FROM carga_ids WHERE tabla = 'B18' AND escenario = 3 AND registro = 'nota')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B20', 3, 'reversa', id FROM fila;
WITH fila AS (
    INSERT INTO siged.conciliaciones_factura_compra (referencia, tipo, autor, confirmado_en, partida_factura, detalle_recepcion, cantidad, linea_correctiva) VALUES ('CARGA-CONC-NETA-3', 'APLICACION', (SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 4 AND registro = 'main'), '2026-03-18T14:00:00+00:00', (SELECT id FROM carga_ids WHERE tabla = 'B18' AND escenario = 3 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'B17' AND escenario = 3 AND registro = 'main'), 19, (SELECT id FROM carga_ids WHERE tabla = 'B18' AND escenario = 3 AND registro = 'nota')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B20', 3, 'neta', id FROM fila;

-- B24 existencias_inventario
WITH fila AS (
    INSERT INTO siged.existencias_inventario (ubicacion, lote) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B23' AND escenario = 3 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'B25' AND escenario = 3 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B24', 3, 'main', id FROM fila;
WITH fila AS (
    INSERT INTO siged.existencias_inventario (ubicacion, lote) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B23' AND escenario = 4 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'B25' AND escenario = 3 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B24', 3, 'destino', id FROM fila;

-- B27 detalles_movimiento_inventario
WITH fila AS (
    INSERT INTO siged.detalles_movimiento_inventario (cantidad, posicion, detalle_recepcion) VALUES (20, (SELECT id FROM carga_ids WHERE tabla = 'B24' AND escenario = 3 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'B17' AND escenario = 3 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B27', 3, 'compra', id FROM fila;
WITH fila AS (
    INSERT INTO siged.detalles_movimiento_inventario (cantidad, posicion, partida_venta) VALUES (2, (SELECT id FROM carga_ids WHERE tabla = 'B24' AND escenario = 3 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'A24' AND escenario = 3 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B27', 3, 'pos', id FROM fila;
WITH fila AS (
    INSERT INTO siged.detalles_movimiento_inventario (cantidad, movimiento, posicion, detalle_devolucion_cliente) VALUES (1, (SELECT id FROM carga_ids WHERE tabla = 'B26' AND escenario = 3 AND registro = 'devcli'), (SELECT id FROM carga_ids WHERE tabla = 'B24' AND escenario = 3 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'A47' AND escenario = 3 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B27', 3, 'devcli', id FROM fila;
WITH fila AS (
    INSERT INTO siged.detalles_movimiento_inventario (cantidad, movimiento, posicion, detalle_devolucion_proveedor) VALUES (1, (SELECT id FROM carga_ids WHERE tabla = 'B26' AND escenario = 3 AND registro = 'devprov'), (SELECT id FROM carga_ids WHERE tabla = 'B24' AND escenario = 3 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'B46' AND escenario = 3 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B27', 3, 'devprov', id FROM fila;

-- B29 detalles_conteo_fisico
WITH fila AS (
    INSERT INTO siged.detalles_conteo_fisico (conteo, posicion, cantidad_contada, medida_en) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B28' AND escenario = 3 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'B24' AND escenario = 3 AND registro = 'main'), 13, '2026-03-22T09:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B29', 3, 'main', id FROM fila;

-- B31 transferencias_inventario
WITH fila AS (
    INSERT INTO siged.transferencias_inventario (almacen_origen, almacen_destino, solicitada_en) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B21' AND escenario = 3 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'B21' AND escenario = 4 AND registro = 'main'), '2026-03-15T09:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B31', 3, 'main', id FROM fila;

-- B32 detalles_transferencia
WITH fila AS (
    INSERT INTO siged.detalles_transferencia (transferencia, numero_linea, variante, cantidad_solicitada) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B31' AND escenario = 3 AND registro = 'main'), 1, (SELECT id FROM carga_ids WHERE tabla = 'A12' AND escenario = 3 AND registro = 'main'), 2) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B32', 3, 'main', id FROM fila;

-- B33 envios
WITH fila AS (
    INSERT INTO siged.envios (pedido, asignacion_transporte, referencia, estado, despachado_en) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A33' AND escenario = 3 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'B39' AND escenario = 3 AND registro = 'main'), 'CARGA-ENVIO-3', 'ENTREGADO', '2026-03-11T13:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B33', 3, 'main', id FROM fila;

-- B34 paquetes_envio
WITH fila AS (
    INSERT INTO siged.paquetes_envio (envio, numero_paquete) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B33' AND escenario = 3 AND registro = 'main'), 1) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B34', 3, 'main', id FROM fila;

-- B40 seguimientos_envio
WITH fila AS (
    INSERT INTO siged.seguimientos_envio (paquete, tipo, ocurrido_en, origen, referencia_evento) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B34' AND escenario = 3 AND registro = 'main'), 'ENTREGA_EXITOSA', '2026-03-12T12:00:00+00:00', 'REPARTO-SIMULADO', 'CARGA-ENTREGA-3') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B40', 3, 'main', id FROM fila;

-- B50 partidas_paquete
WITH fila AS (
    INSERT INTO siged.partidas_paquete (paquete, partida, cantidad_empacada) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B34' AND escenario = 3 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'A34' AND escenario = 3 AND registro = 'main'), 2) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B50', 3, 'main', id FROM fila;

-- B18 partidas_factura_proveedor
WITH fila AS (
    INSERT INTO siged.partidas_factura_proveedor (documento, numero_linea, cantidad, precio_unitario_neto, impuesto_informado, linea_original, detalle_devuelto) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B19' AND escenario = 4 AND registro = 'nota'), 1, 1, 4157, 0, (SELECT id FROM carga_ids WHERE tabla = 'B18' AND escenario = 4 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'B46' AND escenario = 4 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B18', 4, 'nota', id FROM fila;

-- B20 conciliaciones_factura_compra
WITH fila AS (
    INSERT INTO siged.conciliaciones_factura_compra (referencia, tipo, autor, confirmado_en, aplicacion_original, motivo, linea_correctiva) VALUES ('CARGA-CONC-REV-4', 'REVERSION', (SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 5 AND registro = 'main'), '2026-04-18T14:00:00+00:00', (SELECT id FROM carga_ids WHERE tabla = 'B20' AND escenario = 4 AND registro = 'main'), 'Nota de crédito por una unidad devuelta', (SELECT id FROM carga_ids WHERE tabla = 'B18' AND escenario = 4 AND registro = 'nota')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B20', 4, 'reversa', id FROM fila;
WITH fila AS (
    INSERT INTO siged.conciliaciones_factura_compra (referencia, tipo, autor, confirmado_en, partida_factura, detalle_recepcion, cantidad, linea_correctiva) VALUES ('CARGA-CONC-NETA-4', 'APLICACION', (SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 5 AND registro = 'main'), '2026-04-18T14:00:00+00:00', (SELECT id FROM carga_ids WHERE tabla = 'B18' AND escenario = 4 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'B17' AND escenario = 4 AND registro = 'main'), 19, (SELECT id FROM carga_ids WHERE tabla = 'B18' AND escenario = 4 AND registro = 'nota')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B20', 4, 'neta', id FROM fila;

-- B24 existencias_inventario
WITH fila AS (
    INSERT INTO siged.existencias_inventario (ubicacion, lote) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B23' AND escenario = 4 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'B25' AND escenario = 4 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B24', 4, 'main', id FROM fila;
WITH fila AS (
    INSERT INTO siged.existencias_inventario (ubicacion, lote) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B23' AND escenario = 5 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'B25' AND escenario = 4 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B24', 4, 'destino', id FROM fila;

-- B27 detalles_movimiento_inventario
WITH fila AS (
    INSERT INTO siged.detalles_movimiento_inventario (cantidad, posicion, detalle_recepcion) VALUES (20, (SELECT id FROM carga_ids WHERE tabla = 'B24' AND escenario = 4 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'B17' AND escenario = 4 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B27', 4, 'compra', id FROM fila;
WITH fila AS (
    INSERT INTO siged.detalles_movimiento_inventario (cantidad, posicion, partida_venta) VALUES (2, (SELECT id FROM carga_ids WHERE tabla = 'B24' AND escenario = 4 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'A24' AND escenario = 4 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B27', 4, 'pos', id FROM fila;
WITH fila AS (
    INSERT INTO siged.detalles_movimiento_inventario (cantidad, movimiento, posicion, detalle_devolucion_cliente) VALUES (1, (SELECT id FROM carga_ids WHERE tabla = 'B26' AND escenario = 4 AND registro = 'devcli'), (SELECT id FROM carga_ids WHERE tabla = 'B24' AND escenario = 4 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'A47' AND escenario = 4 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B27', 4, 'devcli', id FROM fila;
WITH fila AS (
    INSERT INTO siged.detalles_movimiento_inventario (cantidad, movimiento, posicion, detalle_devolucion_proveedor) VALUES (1, (SELECT id FROM carga_ids WHERE tabla = 'B26' AND escenario = 4 AND registro = 'devprov'), (SELECT id FROM carga_ids WHERE tabla = 'B24' AND escenario = 4 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'B46' AND escenario = 4 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B27', 4, 'devprov', id FROM fila;

-- B29 detalles_conteo_fisico
WITH fila AS (
    INSERT INTO siged.detalles_conteo_fisico (conteo, posicion, cantidad_contada, medida_en) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B28' AND escenario = 4 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'B24' AND escenario = 4 AND registro = 'main'), 13, '2026-04-22T09:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B29', 4, 'main', id FROM fila;

-- B31 transferencias_inventario
WITH fila AS (
    INSERT INTO siged.transferencias_inventario (almacen_origen, almacen_destino, solicitada_en) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B21' AND escenario = 4 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'B21' AND escenario = 5 AND registro = 'main'), '2026-04-15T09:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B31', 4, 'main', id FROM fila;

-- B32 detalles_transferencia
WITH fila AS (
    INSERT INTO siged.detalles_transferencia (transferencia, numero_linea, variante, cantidad_solicitada) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B31' AND escenario = 4 AND registro = 'main'), 1, (SELECT id FROM carga_ids WHERE tabla = 'A12' AND escenario = 4 AND registro = 'main'), 2) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B32', 4, 'main', id FROM fila;

-- B33 envios
WITH fila AS (
    INSERT INTO siged.envios (pedido, asignacion_transporte, referencia, estado, despachado_en) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A33' AND escenario = 4 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'B39' AND escenario = 4 AND registro = 'main'), 'CARGA-ENVIO-4', 'ENTREGADO', '2026-04-11T13:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B33', 4, 'main', id FROM fila;

-- B34 paquetes_envio
WITH fila AS (
    INSERT INTO siged.paquetes_envio (envio, numero_paquete) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B33' AND escenario = 4 AND registro = 'main'), 1) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B34', 4, 'main', id FROM fila;

-- B40 seguimientos_envio
WITH fila AS (
    INSERT INTO siged.seguimientos_envio (paquete, tipo, ocurrido_en, origen, referencia_evento) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B34' AND escenario = 4 AND registro = 'main'), 'ENTREGA_EXITOSA', '2026-04-12T12:00:00+00:00', 'REPARTO-SIMULADO', 'CARGA-ENTREGA-4') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B40', 4, 'main', id FROM fila;

-- B50 partidas_paquete
WITH fila AS (
    INSERT INTO siged.partidas_paquete (paquete, partida, cantidad_empacada) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B34' AND escenario = 4 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'A34' AND escenario = 4 AND registro = 'main'), 2) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B50', 4, 'main', id FROM fila;

-- B18 partidas_factura_proveedor
WITH fila AS (
    INSERT INTO siged.partidas_factura_proveedor (documento, numero_linea, cantidad, precio_unitario_neto, impuesto_informado, linea_original, detalle_devuelto) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B19' AND escenario = 5 AND registro = 'nota'), 1, 1, 1319, 0, (SELECT id FROM carga_ids WHERE tabla = 'B18' AND escenario = 5 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'B46' AND escenario = 5 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B18', 5, 'nota', id FROM fila;

-- B20 conciliaciones_factura_compra
WITH fila AS (
    INSERT INTO siged.conciliaciones_factura_compra (referencia, tipo, autor, confirmado_en, aplicacion_original, motivo, linea_correctiva) VALUES ('CARGA-CONC-REV-5', 'REVERSION', (SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 1 AND registro = 'main'), '2026-05-18T14:00:00+00:00', (SELECT id FROM carga_ids WHERE tabla = 'B20' AND escenario = 5 AND registro = 'main'), 'Nota de crédito por una unidad devuelta', (SELECT id FROM carga_ids WHERE tabla = 'B18' AND escenario = 5 AND registro = 'nota')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B20', 5, 'reversa', id FROM fila;
WITH fila AS (
    INSERT INTO siged.conciliaciones_factura_compra (referencia, tipo, autor, confirmado_en, partida_factura, detalle_recepcion, cantidad, linea_correctiva) VALUES ('CARGA-CONC-NETA-5', 'APLICACION', (SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 1 AND registro = 'main'), '2026-05-18T14:00:00+00:00', (SELECT id FROM carga_ids WHERE tabla = 'B18' AND escenario = 5 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'B17' AND escenario = 5 AND registro = 'main'), 19, (SELECT id FROM carga_ids WHERE tabla = 'B18' AND escenario = 5 AND registro = 'nota')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B20', 5, 'neta', id FROM fila;

-- B24 existencias_inventario
WITH fila AS (
    INSERT INTO siged.existencias_inventario (ubicacion, lote) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B23' AND escenario = 5 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'B25' AND escenario = 5 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B24', 5, 'main', id FROM fila;
WITH fila AS (
    INSERT INTO siged.existencias_inventario (ubicacion, lote) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B23' AND escenario = 1 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'B25' AND escenario = 5 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B24', 5, 'destino', id FROM fila;

-- B27 detalles_movimiento_inventario
WITH fila AS (
    INSERT INTO siged.detalles_movimiento_inventario (cantidad, posicion, detalle_recepcion) VALUES (20, (SELECT id FROM carga_ids WHERE tabla = 'B24' AND escenario = 5 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'B17' AND escenario = 5 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B27', 5, 'compra', id FROM fila;
WITH fila AS (
    INSERT INTO siged.detalles_movimiento_inventario (cantidad, posicion, partida_venta) VALUES (2, (SELECT id FROM carga_ids WHERE tabla = 'B24' AND escenario = 5 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'A24' AND escenario = 5 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B27', 5, 'pos', id FROM fila;
WITH fila AS (
    INSERT INTO siged.detalles_movimiento_inventario (cantidad, movimiento, posicion, detalle_devolucion_cliente) VALUES (1, (SELECT id FROM carga_ids WHERE tabla = 'B26' AND escenario = 5 AND registro = 'devcli'), (SELECT id FROM carga_ids WHERE tabla = 'B24' AND escenario = 5 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'A47' AND escenario = 5 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B27', 5, 'devcli', id FROM fila;

-- B26 movimientos_inventario
WITH fila AS (
    INSERT INTO siged.movimientos_inventario (contabilizado_en, transferencia, etapa_transferencia, referencia_confirmacion) VALUES ('2026-05-15T10:00:00+00:00', (SELECT id FROM carga_ids WHERE tabla = 'B31' AND escenario = 5 AND registro = 'main'), 'DESPACHO', 'CARGA-TR-S-5') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B26', 5, 'trSalida', id FROM fila;

-- B27 detalles_movimiento_inventario
WITH fila AS (
    INSERT INTO siged.detalles_movimiento_inventario (cantidad, movimiento, posicion, partida_transferencia) VALUES (2, (SELECT id FROM carga_ids WHERE tabla = 'B26' AND escenario = 5 AND registro = 'trSalida'), (SELECT id FROM carga_ids WHERE tabla = 'B24' AND escenario = 5 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'B32' AND escenario = 5 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B27', 5, 'trSalida', id FROM fila;

-- B26 movimientos_inventario
WITH fila AS (
    INSERT INTO siged.movimientos_inventario (contabilizado_en, transferencia, etapa_transferencia, referencia_confirmacion) VALUES ('2026-05-16T11:00:00+00:00', (SELECT id FROM carga_ids WHERE tabla = 'B31' AND escenario = 5 AND registro = 'main'), 'RECEPCION', 'CARGA-TR-R-5') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B26', 5, 'trEntrada', id FROM fila;

-- B27 detalles_movimiento_inventario
WITH fila AS (
    INSERT INTO siged.detalles_movimiento_inventario (cantidad, movimiento, posicion, tramo_salida) VALUES (2, (SELECT id FROM carga_ids WHERE tabla = 'B26' AND escenario = 5 AND registro = 'trEntrada'), (SELECT id FROM carga_ids WHERE tabla = 'B24' AND escenario = 5 AND registro = 'destino'), (SELECT id FROM carga_ids WHERE tabla = 'B27' AND escenario = 5 AND registro = 'trSalida')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B27', 5, 'trEntrada', id FROM fila;
WITH fila AS (
    INSERT INTO siged.detalles_movimiento_inventario (cantidad, movimiento, posicion, detalle_devolucion_proveedor) VALUES (1, (SELECT id FROM carga_ids WHERE tabla = 'B26' AND escenario = 5 AND registro = 'devprov'), (SELECT id FROM carga_ids WHERE tabla = 'B24' AND escenario = 5 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'B46' AND escenario = 5 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B27', 5, 'devprov', id FROM fila;

-- B29 detalles_conteo_fisico
WITH fila AS (
    INSERT INTO siged.detalles_conteo_fisico (conteo, posicion, cantidad_contada, medida_en) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B28' AND escenario = 5 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'B24' AND escenario = 5 AND registro = 'main'), 13, '2026-05-22T09:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B29', 5, 'main', id FROM fila;

-- B33 envios
WITH fila AS (
    INSERT INTO siged.envios (pedido, asignacion_transporte, referencia, estado, despachado_en) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A33' AND escenario = 5 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'B39' AND escenario = 5 AND registro = 'main'), 'CARGA-ENVIO-5', 'ENTREGADO', '2026-05-11T13:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B33', 5, 'main', id FROM fila;

-- B34 paquetes_envio
WITH fila AS (
    INSERT INTO siged.paquetes_envio (envio, numero_paquete) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B33' AND escenario = 5 AND registro = 'main'), 1) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B34', 5, 'main', id FROM fila;

-- B40 seguimientos_envio
WITH fila AS (
    INSERT INTO siged.seguimientos_envio (paquete, tipo, ocurrido_en, origen, referencia_evento) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B34' AND escenario = 5 AND registro = 'main'), 'ENTREGA_EXITOSA', '2026-05-12T12:00:00+00:00', 'REPARTO-SIMULADO', 'CARGA-ENTREGA-5') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B40', 5, 'main', id FROM fila;

-- B50 partidas_paquete
WITH fila AS (
    INSERT INTO siged.partidas_paquete (paquete, partida, cantidad_empacada) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B34' AND escenario = 5 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'A34' AND escenario = 5 AND registro = 'main'), 2) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B50', 5, 'main', id FROM fila;

-- C43 solicitudes_autorizacion
WITH fila AS (
    INSERT INTO siged.solicitudes_autorizacion (solicitante, tipo, presentada_en, posicion, cantidad, motivo) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 1 AND registro = 'main'), 'MERMA_FISICA', '2026-01-21T10:00:00+00:00', (SELECT id FROM carga_ids WHERE tabla = 'B24' AND escenario = 1 AND registro = 'main'), 1, 'Unidad dañada en almacén') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C43', 1, 'main', id FROM fila;

-- C44 aprobaciones_administrativas
WITH fila AS (
    INSERT INTO siged.aprobaciones_administrativas (solicitud, aprobador, decision, decidida_en, observacion) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C43' AND escenario = 1 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 2 AND registro = 'main'), 'A', '2026-01-21T11:00:00+00:00', 'Inspección simulada revisada') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C44', 1, 'main', id FROM fila;

-- C43 solicitudes_autorizacion
WITH fila AS (
    INSERT INTO siged.solicitudes_autorizacion (solicitante, tipo, presentada_en, posicion, cantidad, motivo) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 2 AND registro = 'main'), 'MERMA_FISICA', '2026-02-21T10:00:00+00:00', (SELECT id FROM carga_ids WHERE tabla = 'B24' AND escenario = 2 AND registro = 'main'), 1, 'Unidad dañada en almacén') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C43', 2, 'main', id FROM fila;

-- C44 aprobaciones_administrativas
WITH fila AS (
    INSERT INTO siged.aprobaciones_administrativas (solicitud, aprobador, decision, decidida_en, observacion) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C43' AND escenario = 2 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 3 AND registro = 'main'), 'A', '2026-02-21T11:00:00+00:00', 'Inspección simulada revisada') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C44', 2, 'main', id FROM fila;

-- C43 solicitudes_autorizacion
WITH fila AS (
    INSERT INTO siged.solicitudes_autorizacion (solicitante, tipo, presentada_en, posicion, cantidad, motivo) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 3 AND registro = 'main'), 'MERMA_FISICA', '2026-03-21T10:00:00+00:00', (SELECT id FROM carga_ids WHERE tabla = 'B24' AND escenario = 3 AND registro = 'main'), 1, 'Unidad dañada en almacén') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C43', 3, 'main', id FROM fila;

-- C44 aprobaciones_administrativas
WITH fila AS (
    INSERT INTO siged.aprobaciones_administrativas (solicitud, aprobador, decision, decidida_en, observacion) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C43' AND escenario = 3 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 4 AND registro = 'main'), 'A', '2026-03-21T11:00:00+00:00', 'Inspección simulada revisada') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C44', 3, 'main', id FROM fila;

-- C43 solicitudes_autorizacion
WITH fila AS (
    INSERT INTO siged.solicitudes_autorizacion (solicitante, tipo, presentada_en, posicion, cantidad, motivo) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 4 AND registro = 'main'), 'MERMA_FISICA', '2026-04-21T10:00:00+00:00', (SELECT id FROM carga_ids WHERE tabla = 'B24' AND escenario = 4 AND registro = 'main'), 1, 'Unidad dañada en almacén') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C43', 4, 'main', id FROM fila;

-- C44 aprobaciones_administrativas
WITH fila AS (
    INSERT INTO siged.aprobaciones_administrativas (solicitud, aprobador, decision, decidida_en, observacion) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C43' AND escenario = 4 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 5 AND registro = 'main'), 'A', '2026-04-21T11:00:00+00:00', 'Inspección simulada revisada') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C44', 4, 'main', id FROM fila;

-- C43 solicitudes_autorizacion
WITH fila AS (
    INSERT INTO siged.solicitudes_autorizacion (solicitante, tipo, presentada_en, posicion, cantidad, motivo) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 5 AND registro = 'main'), 'MERMA_FISICA', '2026-05-21T10:00:00+00:00', (SELECT id FROM carga_ids WHERE tabla = 'B24' AND escenario = 5 AND registro = 'main'), 1, 'Unidad dañada en almacén') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C43', 5, 'main', id FROM fila;

-- C44 aprobaciones_administrativas
WITH fila AS (
    INSERT INTO siged.aprobaciones_administrativas (solicitud, aprobador, decision, decidida_en, observacion) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C43' AND escenario = 5 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 1 AND registro = 'main'), 'A', '2026-05-21T11:00:00+00:00', 'Inspección simulada revisada') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'C44', 5, 'main', id FROM fila;

-- A35 historial_estado_pedido
WITH fila AS (
    INSERT INTO siged.historial_estado_pedido (pedido, numero_evento, estado_destino, ocurrido_en, referencia_acto, actor, envio) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A33' AND escenario = 1 AND registro = 'main'), 4, 'DESPACHADO', '2026-01-11T13:00:00+00:00', 'CARGA-ESTPED-4-1', (SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 1 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'B33' AND escenario = 1 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A35', 1, 'evt4', id FROM fila;
WITH fila AS (
    INSERT INTO siged.historial_estado_pedido (pedido, numero_evento, estado_destino, ocurrido_en, referencia_acto, actor, evento_entrega) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A33' AND escenario = 1 AND registro = 'main'), 5, 'COMPLETADO', '2026-01-12T12:00:00+00:00', 'CARGA-ESTPED-5-1', (SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 1 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'B40' AND escenario = 1 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A35', 1, 'evt5', id FROM fila;

-- A37 detalles_reserva
WITH fila AS (
    INSERT INTO siged.detalles_reserva (reserva, partida, posicion, cantidad_reservada) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A36' AND escenario = 1 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'A34' AND escenario = 1 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'B24' AND escenario = 1 AND registro = 'main'), 2) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A37', 1, 'main', id FROM fila;

-- A35 historial_estado_pedido
WITH fila AS (
    INSERT INTO siged.historial_estado_pedido (pedido, numero_evento, estado_destino, ocurrido_en, referencia_acto, actor, envio) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A33' AND escenario = 2 AND registro = 'main'), 4, 'DESPACHADO', '2026-02-11T13:00:00+00:00', 'CARGA-ESTPED-4-2', (SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 2 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'B33' AND escenario = 2 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A35', 2, 'evt4', id FROM fila;
WITH fila AS (
    INSERT INTO siged.historial_estado_pedido (pedido, numero_evento, estado_destino, ocurrido_en, referencia_acto, actor, evento_entrega) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A33' AND escenario = 2 AND registro = 'main'), 5, 'COMPLETADO', '2026-02-12T12:00:00+00:00', 'CARGA-ESTPED-5-2', (SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 2 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'B40' AND escenario = 2 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A35', 2, 'evt5', id FROM fila;

-- A37 detalles_reserva
WITH fila AS (
    INSERT INTO siged.detalles_reserva (reserva, partida, posicion, cantidad_reservada) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A36' AND escenario = 2 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'A34' AND escenario = 2 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'B24' AND escenario = 2 AND registro = 'main'), 2) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A37', 2, 'main', id FROM fila;

-- A35 historial_estado_pedido
WITH fila AS (
    INSERT INTO siged.historial_estado_pedido (pedido, numero_evento, estado_destino, ocurrido_en, referencia_acto, actor, envio) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A33' AND escenario = 3 AND registro = 'main'), 4, 'DESPACHADO', '2026-03-11T13:00:00+00:00', 'CARGA-ESTPED-4-3', (SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 3 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'B33' AND escenario = 3 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A35', 3, 'evt4', id FROM fila;
WITH fila AS (
    INSERT INTO siged.historial_estado_pedido (pedido, numero_evento, estado_destino, ocurrido_en, referencia_acto, actor, evento_entrega) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A33' AND escenario = 3 AND registro = 'main'), 5, 'COMPLETADO', '2026-03-12T12:00:00+00:00', 'CARGA-ESTPED-5-3', (SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 3 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'B40' AND escenario = 3 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A35', 3, 'evt5', id FROM fila;

-- A37 detalles_reserva
WITH fila AS (
    INSERT INTO siged.detalles_reserva (reserva, partida, posicion, cantidad_reservada) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A36' AND escenario = 3 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'A34' AND escenario = 3 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'B24' AND escenario = 3 AND registro = 'main'), 2) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A37', 3, 'main', id FROM fila;

-- A35 historial_estado_pedido
WITH fila AS (
    INSERT INTO siged.historial_estado_pedido (pedido, numero_evento, estado_destino, ocurrido_en, referencia_acto, actor, envio) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A33' AND escenario = 4 AND registro = 'main'), 4, 'DESPACHADO', '2026-04-11T13:00:00+00:00', 'CARGA-ESTPED-4-4', (SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 4 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'B33' AND escenario = 4 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A35', 4, 'evt4', id FROM fila;
WITH fila AS (
    INSERT INTO siged.historial_estado_pedido (pedido, numero_evento, estado_destino, ocurrido_en, referencia_acto, actor, evento_entrega) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A33' AND escenario = 4 AND registro = 'main'), 5, 'COMPLETADO', '2026-04-12T12:00:00+00:00', 'CARGA-ESTPED-5-4', (SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 4 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'B40' AND escenario = 4 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A35', 4, 'evt5', id FROM fila;

-- A37 detalles_reserva
WITH fila AS (
    INSERT INTO siged.detalles_reserva (reserva, partida, posicion, cantidad_reservada) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A36' AND escenario = 4 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'A34' AND escenario = 4 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'B24' AND escenario = 4 AND registro = 'main'), 2) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A37', 4, 'main', id FROM fila;

-- A35 historial_estado_pedido
WITH fila AS (
    INSERT INTO siged.historial_estado_pedido (pedido, numero_evento, estado_destino, ocurrido_en, referencia_acto, actor, envio) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A33' AND escenario = 5 AND registro = 'main'), 4, 'DESPACHADO', '2026-05-11T13:00:00+00:00', 'CARGA-ESTPED-4-5', (SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 5 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'B33' AND escenario = 5 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A35', 5, 'evt4', id FROM fila;
WITH fila AS (
    INSERT INTO siged.historial_estado_pedido (pedido, numero_evento, estado_destino, ocurrido_en, referencia_acto, actor, evento_entrega) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A33' AND escenario = 5 AND registro = 'main'), 5, 'COMPLETADO', '2026-05-12T12:00:00+00:00', 'CARGA-ESTPED-5-5', (SELECT id FROM carga_ids WHERE tabla = 'C31' AND escenario = 5 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'B40' AND escenario = 5 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A35', 5, 'evt5', id FROM fila;

-- A37 detalles_reserva
WITH fila AS (
    INSERT INTO siged.detalles_reserva (reserva, partida, posicion, cantidad_reservada) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'A36' AND escenario = 5 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'A34' AND escenario = 5 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'B24' AND escenario = 5 AND registro = 'main'), 2) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'A37', 5, 'main', id FROM fila;

-- B26 movimientos_inventario
WITH fila AS (
    INSERT INTO siged.movimientos_inventario (contabilizado_en, envio) VALUES ('2026-01-11T13:00:00+00:00', (SELECT id FROM carga_ids WHERE tabla = 'B33' AND escenario = 1 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B26', 1, 'web', id FROM fila;

-- B27 detalles_movimiento_inventario
WITH fila AS (
    INSERT INTO siged.detalles_movimiento_inventario (cantidad, asignacion, detalle_reserva) VALUES (2, (SELECT id FROM carga_ids WHERE tabla = 'B50' AND escenario = 1 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'A37' AND escenario = 1 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B27', 1, 'web', id FROM fila;

-- B26 movimientos_inventario
WITH fila AS (
    INSERT INTO siged.movimientos_inventario (contabilizado_en, transferencia, etapa_transferencia, referencia_confirmacion) VALUES ('2026-01-15T10:00:00+00:00', (SELECT id FROM carga_ids WHERE tabla = 'B31' AND escenario = 1 AND registro = 'main'), 'DESPACHO', 'CARGA-TR-S-1') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B26', 1, 'trSalida', id FROM fila;

-- B27 detalles_movimiento_inventario
WITH fila AS (
    INSERT INTO siged.detalles_movimiento_inventario (cantidad, movimiento, posicion, partida_transferencia) VALUES (2, (SELECT id FROM carga_ids WHERE tabla = 'B26' AND escenario = 1 AND registro = 'trSalida'), (SELECT id FROM carga_ids WHERE tabla = 'B24' AND escenario = 1 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'B32' AND escenario = 1 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B27', 1, 'trSalida', id FROM fila;

-- B26 movimientos_inventario
WITH fila AS (
    INSERT INTO siged.movimientos_inventario (contabilizado_en, transferencia, etapa_transferencia, referencia_confirmacion) VALUES ('2026-01-16T11:00:00+00:00', (SELECT id FROM carga_ids WHERE tabla = 'B31' AND escenario = 1 AND registro = 'main'), 'RECEPCION', 'CARGA-TR-R-1') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B26', 1, 'trEntrada', id FROM fila;

-- B27 detalles_movimiento_inventario
WITH fila AS (
    INSERT INTO siged.detalles_movimiento_inventario (cantidad, movimiento, posicion, tramo_salida) VALUES (2, (SELECT id FROM carga_ids WHERE tabla = 'B26' AND escenario = 1 AND registro = 'trEntrada'), (SELECT id FROM carga_ids WHERE tabla = 'B24' AND escenario = 1 AND registro = 'destino'), (SELECT id FROM carga_ids WHERE tabla = 'B27' AND escenario = 1 AND registro = 'trSalida')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B27', 1, 'trEntrada', id FROM fila;

-- B44 mermas_inventario
WITH fila AS (
    INSERT INTO siged.mermas_inventario (aprobacion, confirmada_en) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C44' AND escenario = 1 AND registro = 'main'), '2026-01-21T12:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B44', 1, 'main', id FROM fila;

-- B26 movimientos_inventario
WITH fila AS (
    INSERT INTO siged.movimientos_inventario (contabilizado_en, envio) VALUES ('2026-02-11T13:00:00+00:00', (SELECT id FROM carga_ids WHERE tabla = 'B33' AND escenario = 2 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B26', 2, 'web', id FROM fila;

-- B27 detalles_movimiento_inventario
WITH fila AS (
    INSERT INTO siged.detalles_movimiento_inventario (cantidad, asignacion, detalle_reserva) VALUES (2, (SELECT id FROM carga_ids WHERE tabla = 'B50' AND escenario = 2 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'A37' AND escenario = 2 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B27', 2, 'web', id FROM fila;

-- B26 movimientos_inventario
WITH fila AS (
    INSERT INTO siged.movimientos_inventario (contabilizado_en, transferencia, etapa_transferencia, referencia_confirmacion) VALUES ('2026-02-15T10:00:00+00:00', (SELECT id FROM carga_ids WHERE tabla = 'B31' AND escenario = 2 AND registro = 'main'), 'DESPACHO', 'CARGA-TR-S-2') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B26', 2, 'trSalida', id FROM fila;

-- B27 detalles_movimiento_inventario
WITH fila AS (
    INSERT INTO siged.detalles_movimiento_inventario (cantidad, movimiento, posicion, partida_transferencia) VALUES (2, (SELECT id FROM carga_ids WHERE tabla = 'B26' AND escenario = 2 AND registro = 'trSalida'), (SELECT id FROM carga_ids WHERE tabla = 'B24' AND escenario = 2 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'B32' AND escenario = 2 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B27', 2, 'trSalida', id FROM fila;

-- B26 movimientos_inventario
WITH fila AS (
    INSERT INTO siged.movimientos_inventario (contabilizado_en, transferencia, etapa_transferencia, referencia_confirmacion) VALUES ('2026-02-16T11:00:00+00:00', (SELECT id FROM carga_ids WHERE tabla = 'B31' AND escenario = 2 AND registro = 'main'), 'RECEPCION', 'CARGA-TR-R-2') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B26', 2, 'trEntrada', id FROM fila;

-- B27 detalles_movimiento_inventario
WITH fila AS (
    INSERT INTO siged.detalles_movimiento_inventario (cantidad, movimiento, posicion, tramo_salida) VALUES (2, (SELECT id FROM carga_ids WHERE tabla = 'B26' AND escenario = 2 AND registro = 'trEntrada'), (SELECT id FROM carga_ids WHERE tabla = 'B24' AND escenario = 2 AND registro = 'destino'), (SELECT id FROM carga_ids WHERE tabla = 'B27' AND escenario = 2 AND registro = 'trSalida')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B27', 2, 'trEntrada', id FROM fila;

-- B44 mermas_inventario
WITH fila AS (
    INSERT INTO siged.mermas_inventario (aprobacion, confirmada_en) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C44' AND escenario = 2 AND registro = 'main'), '2026-02-21T12:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B44', 2, 'main', id FROM fila;

-- B26 movimientos_inventario
WITH fila AS (
    INSERT INTO siged.movimientos_inventario (contabilizado_en, envio) VALUES ('2026-03-11T13:00:00+00:00', (SELECT id FROM carga_ids WHERE tabla = 'B33' AND escenario = 3 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B26', 3, 'web', id FROM fila;

-- B27 detalles_movimiento_inventario
WITH fila AS (
    INSERT INTO siged.detalles_movimiento_inventario (cantidad, asignacion, detalle_reserva) VALUES (2, (SELECT id FROM carga_ids WHERE tabla = 'B50' AND escenario = 3 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'A37' AND escenario = 3 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B27', 3, 'web', id FROM fila;

-- B26 movimientos_inventario
WITH fila AS (
    INSERT INTO siged.movimientos_inventario (contabilizado_en, transferencia, etapa_transferencia, referencia_confirmacion) VALUES ('2026-03-15T10:00:00+00:00', (SELECT id FROM carga_ids WHERE tabla = 'B31' AND escenario = 3 AND registro = 'main'), 'DESPACHO', 'CARGA-TR-S-3') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B26', 3, 'trSalida', id FROM fila;

-- B27 detalles_movimiento_inventario
WITH fila AS (
    INSERT INTO siged.detalles_movimiento_inventario (cantidad, movimiento, posicion, partida_transferencia) VALUES (2, (SELECT id FROM carga_ids WHERE tabla = 'B26' AND escenario = 3 AND registro = 'trSalida'), (SELECT id FROM carga_ids WHERE tabla = 'B24' AND escenario = 3 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'B32' AND escenario = 3 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B27', 3, 'trSalida', id FROM fila;

-- B26 movimientos_inventario
WITH fila AS (
    INSERT INTO siged.movimientos_inventario (contabilizado_en, transferencia, etapa_transferencia, referencia_confirmacion) VALUES ('2026-03-16T11:00:00+00:00', (SELECT id FROM carga_ids WHERE tabla = 'B31' AND escenario = 3 AND registro = 'main'), 'RECEPCION', 'CARGA-TR-R-3') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B26', 3, 'trEntrada', id FROM fila;

-- B27 detalles_movimiento_inventario
WITH fila AS (
    INSERT INTO siged.detalles_movimiento_inventario (cantidad, movimiento, posicion, tramo_salida) VALUES (2, (SELECT id FROM carga_ids WHERE tabla = 'B26' AND escenario = 3 AND registro = 'trEntrada'), (SELECT id FROM carga_ids WHERE tabla = 'B24' AND escenario = 3 AND registro = 'destino'), (SELECT id FROM carga_ids WHERE tabla = 'B27' AND escenario = 3 AND registro = 'trSalida')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B27', 3, 'trEntrada', id FROM fila;

-- B44 mermas_inventario
WITH fila AS (
    INSERT INTO siged.mermas_inventario (aprobacion, confirmada_en) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C44' AND escenario = 3 AND registro = 'main'), '2026-03-21T12:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B44', 3, 'main', id FROM fila;

-- B26 movimientos_inventario
WITH fila AS (
    INSERT INTO siged.movimientos_inventario (contabilizado_en, envio) VALUES ('2026-04-11T13:00:00+00:00', (SELECT id FROM carga_ids WHERE tabla = 'B33' AND escenario = 4 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B26', 4, 'web', id FROM fila;

-- B27 detalles_movimiento_inventario
WITH fila AS (
    INSERT INTO siged.detalles_movimiento_inventario (cantidad, asignacion, detalle_reserva) VALUES (2, (SELECT id FROM carga_ids WHERE tabla = 'B50' AND escenario = 4 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'A37' AND escenario = 4 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B27', 4, 'web', id FROM fila;

-- B26 movimientos_inventario
WITH fila AS (
    INSERT INTO siged.movimientos_inventario (contabilizado_en, transferencia, etapa_transferencia, referencia_confirmacion) VALUES ('2026-04-15T10:00:00+00:00', (SELECT id FROM carga_ids WHERE tabla = 'B31' AND escenario = 4 AND registro = 'main'), 'DESPACHO', 'CARGA-TR-S-4') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B26', 4, 'trSalida', id FROM fila;

-- B27 detalles_movimiento_inventario
WITH fila AS (
    INSERT INTO siged.detalles_movimiento_inventario (cantidad, movimiento, posicion, partida_transferencia) VALUES (2, (SELECT id FROM carga_ids WHERE tabla = 'B26' AND escenario = 4 AND registro = 'trSalida'), (SELECT id FROM carga_ids WHERE tabla = 'B24' AND escenario = 4 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'B32' AND escenario = 4 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B27', 4, 'trSalida', id FROM fila;

-- B26 movimientos_inventario
WITH fila AS (
    INSERT INTO siged.movimientos_inventario (contabilizado_en, transferencia, etapa_transferencia, referencia_confirmacion) VALUES ('2026-04-16T11:00:00+00:00', (SELECT id FROM carga_ids WHERE tabla = 'B31' AND escenario = 4 AND registro = 'main'), 'RECEPCION', 'CARGA-TR-R-4') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B26', 4, 'trEntrada', id FROM fila;

-- B27 detalles_movimiento_inventario
WITH fila AS (
    INSERT INTO siged.detalles_movimiento_inventario (cantidad, movimiento, posicion, tramo_salida) VALUES (2, (SELECT id FROM carga_ids WHERE tabla = 'B26' AND escenario = 4 AND registro = 'trEntrada'), (SELECT id FROM carga_ids WHERE tabla = 'B24' AND escenario = 4 AND registro = 'destino'), (SELECT id FROM carga_ids WHERE tabla = 'B27' AND escenario = 4 AND registro = 'trSalida')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B27', 4, 'trEntrada', id FROM fila;

-- B44 mermas_inventario
WITH fila AS (
    INSERT INTO siged.mermas_inventario (aprobacion, confirmada_en) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C44' AND escenario = 4 AND registro = 'main'), '2026-04-21T12:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B44', 4, 'main', id FROM fila;

-- B26 movimientos_inventario
WITH fila AS (
    INSERT INTO siged.movimientos_inventario (contabilizado_en, envio) VALUES ('2026-05-11T13:00:00+00:00', (SELECT id FROM carga_ids WHERE tabla = 'B33' AND escenario = 5 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B26', 5, 'web', id FROM fila;

-- B27 detalles_movimiento_inventario
WITH fila AS (
    INSERT INTO siged.detalles_movimiento_inventario (cantidad, asignacion, detalle_reserva) VALUES (2, (SELECT id FROM carga_ids WHERE tabla = 'B50' AND escenario = 5 AND registro = 'main'), (SELECT id FROM carga_ids WHERE tabla = 'A37' AND escenario = 5 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B27', 5, 'web', id FROM fila;

-- B44 mermas_inventario
WITH fila AS (
    INSERT INTO siged.mermas_inventario (aprobacion, confirmada_en) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'C44' AND escenario = 5 AND registro = 'main'), '2026-05-21T12:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B44', 5, 'main', id FROM fila;

-- B30 ajustes_inventario
WITH fila AS (
    INSERT INTO siged.ajustes_inventario (merma, confirmada_en) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B44' AND escenario = 1 AND registro = 'main'), '2026-01-21T12:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B30', 1, 'main', id FROM fila;
WITH fila AS (
    INSERT INTO siged.ajustes_inventario (merma, confirmada_en) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B44' AND escenario = 2 AND registro = 'main'), '2026-02-21T12:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B30', 2, 'main', id FROM fila;
WITH fila AS (
    INSERT INTO siged.ajustes_inventario (merma, confirmada_en) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B44' AND escenario = 3 AND registro = 'main'), '2026-03-21T12:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B30', 3, 'main', id FROM fila;
WITH fila AS (
    INSERT INTO siged.ajustes_inventario (merma, confirmada_en) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B44' AND escenario = 4 AND registro = 'main'), '2026-04-21T12:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B30', 4, 'main', id FROM fila;
WITH fila AS (
    INSERT INTO siged.ajustes_inventario (merma, confirmada_en) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B44' AND escenario = 5 AND registro = 'main'), '2026-05-21T12:00:00+00:00') RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B30', 5, 'main', id FROM fila;

-- B26 movimientos_inventario
WITH fila AS (
    INSERT INTO siged.movimientos_inventario (contabilizado_en, ajuste) VALUES ('2026-01-21T12:00:00+00:00', (SELECT id FROM carga_ids WHERE tabla = 'B30' AND escenario = 1 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B26', 1, 'merma', id FROM fila;

-- B27 detalles_movimiento_inventario
WITH fila AS (
    INSERT INTO siged.detalles_movimiento_inventario (movimiento) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B26' AND escenario = 1 AND registro = 'merma')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B27', 1, 'merma', id FROM fila;

-- B26 movimientos_inventario
WITH fila AS (
    INSERT INTO siged.movimientos_inventario (contabilizado_en, ajuste) VALUES ('2026-02-21T12:00:00+00:00', (SELECT id FROM carga_ids WHERE tabla = 'B30' AND escenario = 2 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B26', 2, 'merma', id FROM fila;

-- B27 detalles_movimiento_inventario
WITH fila AS (
    INSERT INTO siged.detalles_movimiento_inventario (movimiento) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B26' AND escenario = 2 AND registro = 'merma')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B27', 2, 'merma', id FROM fila;

-- B26 movimientos_inventario
WITH fila AS (
    INSERT INTO siged.movimientos_inventario (contabilizado_en, ajuste) VALUES ('2026-03-21T12:00:00+00:00', (SELECT id FROM carga_ids WHERE tabla = 'B30' AND escenario = 3 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B26', 3, 'merma', id FROM fila;

-- B27 detalles_movimiento_inventario
WITH fila AS (
    INSERT INTO siged.detalles_movimiento_inventario (movimiento) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B26' AND escenario = 3 AND registro = 'merma')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B27', 3, 'merma', id FROM fila;

-- B26 movimientos_inventario
WITH fila AS (
    INSERT INTO siged.movimientos_inventario (contabilizado_en, ajuste) VALUES ('2026-04-21T12:00:00+00:00', (SELECT id FROM carga_ids WHERE tabla = 'B30' AND escenario = 4 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B26', 4, 'merma', id FROM fila;

-- B27 detalles_movimiento_inventario
WITH fila AS (
    INSERT INTO siged.detalles_movimiento_inventario (movimiento) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B26' AND escenario = 4 AND registro = 'merma')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B27', 4, 'merma', id FROM fila;

-- B26 movimientos_inventario
WITH fila AS (
    INSERT INTO siged.movimientos_inventario (contabilizado_en, ajuste) VALUES ('2026-05-21T12:00:00+00:00', (SELECT id FROM carga_ids WHERE tabla = 'B30' AND escenario = 5 AND registro = 'main')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B26', 5, 'merma', id FROM fila;

-- B27 detalles_movimiento_inventario
WITH fila AS (
    INSERT INTO siged.detalles_movimiento_inventario (movimiento) VALUES ((SELECT id FROM carga_ids WHERE tabla = 'B26' AND escenario = 5 AND registro = 'merma')) RETURNING id
)
INSERT INTO carga_ids (tabla, escenario, registro, id) SELECT 'B27', 5, 'merma', id FROM fila;

DO $verificar$
BEGIN
    IF (SELECT count(DISTINCT tabla) FROM carga_ids) <> 150
        OR (SELECT count(*) FROM carga_ids) <> 907
        OR EXISTS (SELECT 1 FROM carga_ids GROUP BY tabla HAVING count(*) < 5) THEN
        RAISE EXCEPTION 'La carga no cubre las 150 tablas';
    END IF;
END;
$verificar$;
SELECT tabla AS id_tabla, count(*) AS filas_insertadas FROM carga_ids GROUP BY tabla ORDER BY tabla;
COMMIT;
