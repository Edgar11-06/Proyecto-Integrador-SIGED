SET NOCOUNT ON;

-- SIGED: diez consultas de Fundamentos de Base de Datos.
-- Solo lectura. Ejecutar después de la carga completa.
-- La notación de álgebra relacional está en documentacion/CONSULTAS-ALGEBRA-SIGED.md.

-- Q01. Catálogo publicado y precios dentro de su vigencia.
SELECT m.nombre AS marca, p.nombre AS producto, v.sku, l.codigo AS lista,
       l.moneda, pr.importe AS precio
FROM dbo.productos p
JOIN dbo.marcas m ON m.id = p.marca AND m.aud_activo = 1
JOIN dbo.variantes_producto v ON v.producto = p.id AND v.aud_activo = 1 AND v.activo = 1
JOIN dbo.precios_producto pr ON pr.variante = v.id AND pr.aud_activo = 1
JOIN dbo.listas_precio l ON l.id = pr.lista AND l.aud_activo = 1 AND l.activa = 1
WHERE p.aud_activo = 1 AND p.activo = 1
  AND pr.vigente_desde <= SYSDATETIMEOFFSET()
  AND (pr.vigente_hasta IS NULL OR pr.vigente_hasta > SYSDATETIMEOFFSET())
ORDER BY marca, producto, v.sku, lista;

-- Q02. Pedidos por cliente, incluidos clientes sin pedidos.
SELECT c.codigo, c.nombre, COUNT(o.id) AS pedidos
FROM dbo.clientes c
LEFT JOIN dbo.pedidos_online o ON o.cliente = c.id AND o.aud_activo = 1
WHERE c.aud_activo = 1
GROUP BY c.id, c.codigo, c.nombre
ORDER BY pedidos DESC, c.codigo;

-- Q03. Unidades pedidas, entregadas y pendientes por pedido.
WITH entregas AS (
    SELECT ap.partida, SUM(CAST(ap.cantidad_empacada AS bigint)) AS unidades_entregadas
    FROM dbo.partidas_paquete ap
    JOIN dbo.paquetes_envio pa ON pa.id = ap.paquete AND pa.aud_activo = 1
    JOIN dbo.envios e ON e.id = pa.envio AND e.aud_activo = 1
    JOIN dbo.detalles_pedido d ON d.id = ap.partida AND d.pedido = e.pedido AND d.aud_activo = 1
    WHERE ap.aud_activo = 1 AND EXISTS (
        SELECT 1 FROM dbo.seguimientos_envio ex
        WHERE ex.paquete = pa.id AND ex.aud_activo = 1 AND ex.tipo = 'ENTREGA_EXITOSA'
          AND NOT EXISTS (
              SELECT 1
              FROM dbo.seguimientos_envio correccion
              JOIN dbo.aprobaciones_administrativas aa ON aa.id = correccion.aprobacion_correccion
              JOIN dbo.solicitudes_autorizacion sa ON sa.id = aa.solicitud
              WHERE correccion.aud_activo = 1 AND aa.decision = 'A' AND sa.exito_entrega = ex.id
          )
    )
    GROUP BY ap.partida
)
SELECT o.folio,
       SUM(CAST(d.cantidad_pedida AS bigint)) AS unidades_pedidas,
       SUM(COALESCE(en.unidades_entregadas, 0)) AS unidades_entregadas,
       SUM(CAST(COALESCE(d.cantidad_cancelada_al_cierre, 0) AS bigint)) AS unidades_canceladas,
       SUM(CAST(d.cantidad_pedida AS bigint) - COALESCE(en.unidades_entregadas, 0)
           - COALESCE(d.cantidad_cancelada_al_cierre, 0)) AS unidades_pendientes
FROM dbo.pedidos_online o
JOIN dbo.detalles_pedido d ON d.pedido = o.id AND d.aud_activo = 1
LEFT JOIN entregas en ON en.partida = d.id
WHERE o.aud_activo = 1
GROUP BY o.id, o.folio
ORDER BY o.folio;

-- Q04. Recepciones confirmadas con mercancía rechazada.
SELECT o.folio AS orden, r.referencia AS recepcion, p.razon_social AS proveedor,
       SUM(CAST(d.aceptada AS bigint)) AS aceptadas,
       SUM(CAST(d.rechazada AS bigint)) AS rechazadas
FROM dbo.recepciones_compra r
JOIN dbo.ordenes_compra o ON o.id = r.revision AND o.aud_activo = 1
JOIN dbo.proveedores p ON p.id = o.proveedor AND p.aud_activo = 1
JOIN dbo.detalles_recepcion d ON d.recepcion = r.id AND d.aud_activo = 1
WHERE r.aud_activo = 1 AND r.confirmada_en IS NOT NULL
GROUP BY r.id, o.folio, r.referencia, p.razon_social
HAVING SUM(CAST(d.rechazada AS bigint)) > 0
ORDER BY o.folio, r.referencia;

-- Q05. Líneas de órdenes emitidas con unidades aún por surtir.
SELECT o.folio, o.numero_revision, d.numero_linea, v.sku, d.cantidad_autorizada,
       COALESCE(SUM(CAST(dr.aceptada AS bigint)), 0) AS recibidas,
       CAST(d.cantidad_autorizada AS bigint) - COALESCE(SUM(CAST(dr.aceptada AS bigint)), 0) AS por_surtir
FROM dbo.detalles_orden_compra d
JOIN dbo.ordenes_compra o ON o.id = d.revision AND o.aud_activo = 1 AND o.estado = 'EMITIDA'
LEFT JOIN dbo.detalles_solicitud_compra s ON s.id = d.solicitud
JOIN dbo.variantes_producto v ON v.id = COALESCE(d.variante_directa, s.variante)
LEFT JOIN (
    dbo.detalles_recepcion dr
    JOIN dbo.recepciones_compra r ON r.id = dr.recepcion AND r.aud_activo = 1
        AND r.confirmada_en IS NOT NULL
) ON dr.partida_orden = d.id AND dr.aud_activo = 1 AND r.revision = o.id
WHERE d.aud_activo = 1
GROUP BY d.id, o.folio, o.numero_revision, d.numero_linea, v.sku, d.cantidad_autorizada
HAVING CAST(d.cantidad_autorizada AS bigint) > COALESCE(SUM(CAST(dr.aceptada AS bigint)), 0)
ORDER BY o.folio, o.numero_revision, d.numero_linea;

-- Q06. Importe aplicado a cada venta confirmada, por canal.
WITH pagos AS (
    SELECT p.venta_pos AS venta, 'POS' AS canal, p.importe_pos AS importe
    FROM dbo.pagos_venta p
    WHERE p.aud_activo = 1 AND p.venta_pos IS NOT NULL
    UNION ALL
    SELECT v.id, 'DIGITAL', t.importe
    FROM dbo.pagos_venta p
    JOIN dbo.transacciones_pago t ON t.id = p.captura AND t.aud_activo = 1
        AND t.tipo = 'CAPTURA' AND t.resultado = 'APROBADA'
    JOIN dbo.ventas v ON v.pedido = t.pedido AND v.aud_activo = 1
    WHERE p.aud_activo = 1
)
SELECT v.folio, p.canal, COUNT(*) AS aplicaciones, SUM(p.importe) AS importe_aplicado
FROM pagos p
JOIN dbo.ventas v ON v.id = p.venta AND v.aud_activo = 1
WHERE EXISTS (SELECT 1 FROM dbo.historial_estado_venta h
    WHERE h.venta = v.id AND h.aud_activo = 1 AND h.estado_destino = 'CONFIRMADA')
GROUP BY v.id, v.folio, p.canal
ORDER BY p.canal, v.folio;

-- Q07. Unidades de factura originales, acreditadas y conciliadas vigentes.
WITH acreditadas AS (
    SELECT n.linea_original, SUM(CAST(n.cantidad AS bigint)) AS unidades
    FROM dbo.partidas_factura_proveedor n
    JOIN dbo.facturas_proveedor nc ON nc.id = n.documento AND nc.aud_activo = 1
        AND nc.tipo = 'NOTA_CREDITO' AND nc.estado = 'APLICADA'
    WHERE n.aud_activo = 1 AND n.linea_original IS NOT NULL AND n.detalle_devuelto IS NOT NULL
    GROUP BY n.linea_original
), conciliadas AS (
    SELECT a.partida_factura, SUM(CAST(a.cantidad AS bigint)) AS unidades
    FROM dbo.conciliaciones_factura_compra a
    WHERE a.aud_activo = 1 AND a.partida_factura IS NOT NULL
      AND NOT EXISTS (SELECT 1 FROM dbo.conciliaciones_factura_compra r
                      WHERE r.aplicacion_original = a.id AND r.aud_activo = 1)
    GROUP BY a.partida_factura
)
SELECT f.referencia AS factura, d.numero_linea, d.cantidad AS facturadas,
       COALESCE(a.unidades, 0) AS acreditadas, COALESCE(c.unidades, 0) AS conciliadas,
       CAST(d.cantidad AS bigint) - COALESCE(a.unidades, 0) - COALESCE(c.unidades, 0) AS diferencia
FROM dbo.partidas_factura_proveedor d
JOIN dbo.facturas_proveedor f ON f.id = d.documento AND f.aud_activo = 1 AND f.tipo = 'FACTURA'
LEFT JOIN acreditadas a ON a.linea_original = d.id
LEFT JOIN conciliadas c ON c.partida_factura = d.id
WHERE d.aud_activo = 1
ORDER BY f.referencia, d.numero_linea;

-- Q08. Saldo de obligaciones por factura, en la moneda del documento.
WITH totales AS (
    SELECT documento, SUM(ROUND(cantidad * precio_unitario_neto, 2) + impuesto_informado) AS importe
    FROM dbo.partidas_factura_proveedor
    WHERE aud_activo = 1
    GROUP BY documento
), pagos AS (
    SELECT p.por_pagar, SUM(p.importe) AS confirmado
    FROM dbo.movimientos_bancarios p
    WHERE p.aud_activo = 1 AND p.tipo = 'PAGO' AND p.estado = 'CONFIRMADO' AND p.por_pagar IS NOT NULL
      AND NOT EXISTS (SELECT 1 FROM dbo.movimientos_bancarios rev
        WHERE rev.movimiento_original = p.id AND rev.aud_activo = 1 AND rev.estado = 'CONFIRMADO')
    GROUP BY p.por_pagar
), creditos AS (
    SELECT n.factura_original, SUM(t.importe - COALESCE(c.importe_original, 0)) AS aplicado
    FROM dbo.facturas_proveedor n
    JOIN totales t ON t.documento = n.id
    LEFT JOIN dbo.cuentas_por_cobrar c ON c.nota_credito = n.id AND c.aud_activo = 1
    WHERE n.aud_activo = 1 AND n.tipo = 'NOTA_CREDITO' AND n.estado = 'APLICADA'
    GROUP BY n.factura_original
)
SELECT pr.razon_social AS proveedor, f.referencia AS factura, f.moneda,
       t.importe AS original, COALESCE(p.confirmado, 0) AS pagado,
       COALESCE(c.aplicado, 0) AS credito_aplicado,
       t.importe - COALESCE(p.confirmado, 0) - COALESCE(c.aplicado, 0) AS saldo_por_pagar
FROM dbo.cuentas_por_pagar ob
JOIN dbo.facturas_proveedor f ON f.id = ob.factura AND f.aud_activo = 1 AND f.tipo = 'FACTURA'
JOIN dbo.proveedores pr ON pr.id = f.proveedor
JOIN totales t ON t.documento = f.id
LEFT JOIN pagos p ON p.por_pagar = ob.id
LEFT JOIN creditos c ON c.factura_original = f.id
WHERE ob.aud_activo = 1
ORDER BY proveedor, factura;

-- Q09. Precios publicados en MXN por encima del promedio de precios vigentes en MXN.
WITH vigentes AS (
    SELECT pr.id, v.sku, p.nombre, l.codigo AS lista, pr.importe
    FROM dbo.precios_producto pr
    JOIN dbo.variantes_producto v ON v.id = pr.variante AND v.aud_activo = 1 AND v.activo = 1
    JOIN dbo.productos p ON p.id = v.producto AND p.aud_activo = 1 AND p.activo = 1
    JOIN dbo.listas_precio l ON l.id = pr.lista AND l.aud_activo = 1 AND l.activa = 1 AND l.moneda = 'MXN'
    WHERE pr.aud_activo = 1 AND pr.vigente_desde <= SYSDATETIMEOFFSET()
      AND (pr.vigente_hasta IS NULL OR pr.vigente_hasta > SYSDATETIMEOFFSET())
)
SELECT sku, nombre AS producto, lista, importe AS precio_mxn
FROM vigentes
WHERE importe > (SELECT AVG(importe) FROM vigentes)
ORDER BY precio_mxn DESC, sku, lista;

-- Q10. Pólizas contabilizadas que cuadran y tienen al menos dos movimientos activos.
SELECT p.folio, p.fecha_contable, COUNT(*) AS movimientos,
       SUM(CASE WHEN m.lado = 'C' THEN m.importe ELSE 0 END) AS cargos,
       SUM(CASE WHEN m.lado = 'A' THEN m.importe ELSE 0 END) AS abonos
FROM dbo.polizas_contables p
JOIN dbo.movimientos_poliza m ON m.poliza = p.id AND m.aud_activo = 1
WHERE p.aud_activo = 1 AND p.estado = 'CONTABILIZADA'
GROUP BY p.id, p.folio, p.fecha_contable
HAVING COUNT(*) >= 2
   AND SUM(CASE WHEN m.lado = 'C' THEN m.importe ELSE -m.importe END) = 0
ORDER BY p.fecha_contable, p.folio;
