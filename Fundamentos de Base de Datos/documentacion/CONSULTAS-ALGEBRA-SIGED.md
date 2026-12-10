# SIGED — Diez consultas en álgebra relacional y SQL

Fundamentos de Base de Datos, guía del integrador §4.2. Las consultas son de solo lectura y se numeran igual en los scripts de [SQL Server](../base-datos/sqlserver/07_consultas_integrador.sql) y [PostgreSQL](../base-datos/postgresql/07_consultas_integrador.sql). Los IDs A01–C50 se identifican en el [inventario](TABLAS.md).

## Notación

- `σ[p](R)` selecciona las filas que cumplen el predicado `p`. `π[campos](R)` proyecta los campos. Se usa proyección extendida para dar alias y calcular columnas.
- `R ⋈[p] S` es una unión interna por condición y `R ⟕[p] S` es una unión externa izquierda. `R ⋉[p] S` conserva las filas de R con coincidencia y `R ▷[p] S` conserva las que carecen de coincidencia. En SQL corresponden a `EXISTS` y `NOT EXISTS`, respectivamente.
- `γ[claves; agregados](R)` agrupa y calcula agregados. Una selección por encima de `γ` corresponde a `HAVING` cuando su predicado usa agregados. `⊎` denota unión con multiplicidad, equivalente a `UNION ALL`.
- Se usa la extensión con nulos y multiplicidad de SQL. `z(x)` representa `COALESCE(x, 0)`. El sufijo `⁺` equivale a seleccionar `aud_activo` verdadero. Las relaciones sin ese sufijo se consultan como evidencia histórica o como referencia de identidad, de acuerdo con el SQL. `t` representa el instante de consulta. El orden de presentación se aplica en el SQL.

## Q01 — ¿Qué variantes tienen precio publicado vigente?

```text
P = σ[activo](A11⁺)
V = σ[activo](A12⁺)
L = σ[activa](A19⁺)
PR = σ[vigente_desde ≤ t ∧ (vigente_hasta es nulo ∨ vigente_hasta > t)](A20⁺)
R = P ⋈[P.marca = M.id] A13⁺ M ⋈[V.producto = P.id] V
      ⋈[PR.variante = V.id] PR ⋈[PR.lista = L.id] L
Q01 = π[M.nombre, P.nombre, V.sku, L.codigo, L.moneda, PR.importe](R)
```

Muestra el catálogo agrupado visualmente por marca y lista. Si un precio expira, deja de salir en la consulta aunque se conserve su registro.

## Q02 — ¿Cuántos pedidos tiene cada cliente activo?

```text
R = A01⁺ C ⟕[C.id = O.cliente] A33⁺ O
G = γ[C.id, C.codigo, C.nombre; COUNT(O.id) → pedidos](R)
Q02 = π[C.codigo, C.nombre, pedidos](G)
```

Contar el identificador del pedido permite mostrar cero para un cliente sin pedidos. Incluye cuentas de demostración si el perfil sigue activo.

## Q03 — ¿Cuántas unidades se pidieron, entregaron, cancelaron o siguen pendientes?

```text
X = σ[tipo = ENTREGA_EXITOSA](B40⁺)
K = π[S.exito_entrega → exito]
      ((B40⁺ R ⋈[R.aprobacion_correccion = H.id] σ[decision = A](C44 H))
       ⋈[H.solicitud = S.id] C43 S)
XV = X ▷[X.id = K.exito] K
P = B50⁺ A ⋈[A.paquete = B34.id] B34⁺ ⋈[B34.envio = B33.id] B33⁺
      ⋈[A.partida = A34.id ∧ B33.pedido = A34.pedido] A34⁺
E = γ[A.partida; SUM(A.cantidad_empacada) → entregadas](P ⋉[B34.id = XV.paquete] XV)
R = (A33⁺ O ⋈[O.id = D.pedido] A34⁺ D) ⟕[D.id = E.partida] E
G = γ[O.id, O.folio; SUM(D.cantidad_pedida) → pedidas, SUM(z(E.entregadas)) → entregadas,
      SUM(z(D.cantidad_cancelada_al_cierre)) → canceladas,
      SUM(D.cantidad_pedida − z(E.entregadas) − z(D.cantidad_cancelada_al_cierre)) → pendientes](R)
Q03 = π[O.folio, pedidas, entregadas, canceladas, pendientes](G)
```

`K` se obtiene uniendo la corrección B40 a su aprobación C44 y esta a C43, y seleccionando la decisión aprobatoria. El uso de una semiunión cuenta las unidades de un paquete una vez aunque existan varios eventos. La carga completa contiene pedidos entregados. Una cantidad pendiente mayor que cero puede indicar entrega parcial o unidades sin entregar. Un resultado negativo revela una inconsistencia y queda visible.

## Q04 — ¿Qué recepciones confirmadas rechazaron mercancía?

```text
R = σ[confirmada_en no es nulo](B16⁺ R) ⋈[R.revision = O.id] B13⁺ O
      ⋈[O.proveedor = P.id] B01⁺ P ⋈[R.id = D.recepcion] B17⁺ D
G = γ[R.id, O.folio, R.referencia, P.razon_social;
      SUM(D.aceptada) → aceptadas, SUM(D.rechazada) → rechazadas](R)
Q04 = π[O.folio, R.referencia, P.razon_social, aceptadas, rechazadas](σ[rechazadas > 0](G))
```

El agrupamiento muestra totales por recepción. El filtro de rechazos se aplica después de agrupar.

## Q05 — ¿Qué partidas de órdenes emitidas aún tienen unidades por surtir?

```text
O = σ[estado = EMITIDA](B13⁺)
C = B17⁺ R ⋈[R.recepcion = E.id] σ[confirmada_en no es nulo](B16⁺ E)
L = ((B14⁺ D ⋈[D.revision = O.id] O) ⟕[D.solicitud = S.id] B12 S)
      ⋈[V.id = COALESCE(D.variante_directa, S.variante)] A12 V
J = L ⟕[R.partida_orden = D.id ∧ E.revision = O.id] C
G = γ[D.id, O.folio, O.numero_revision, D.numero_linea, V.sku, D.cantidad_autorizada;
      SUM(R.aceptada) → recibidas](J)
Q05 = π[folio, revision, linea, sku, autorizadas, z(recibidas), autorizadas − z(recibidas)]
      (σ[autorizadas > z(recibidas)](G))
```

Solo compara revisiones emitidas con sus recepciones confirmadas. Una línea sin recepción se cuenta como cero. La consulta presupone que las órdenes con remanente cerrado se distinguen mediante su estado y quedan fuera de `EMITIDA`.

## Q06 — ¿Cuánto se aplicó a cada venta confirmada, por canal?

```text
P = π[venta_pos → venta, 'POS' → canal, importe_pos → importe]
      (σ[venta_pos no es nulo](A25⁺))
T = σ[tipo = CAPTURA ∧ resultado = APROBADA](A38⁺)
D = π[V.id → venta, 'DIGITAL' → canal, T.importe]
      (A25⁺ A ⋈[A.captura = T.id] T ⋈[T.pedido = V.pedido] A23⁺ V)
R = ((P ⊎ D) B ⋈[B.venta = V.id] A23⁺ V)
      ⋉[V.id = H.venta] σ[estado_destino = CONFIRMADA](A30⁺ H)
G = γ[V.id, V.folio, B.canal; COUNT(*) → aplicaciones, SUM(B.importe) → importe_aplicado](R)
Q06 = π[folio, canal, aplicaciones, importe_aplicado](G)
```

La unión preserva los pagos de igual importe. La cifra muestra el importe aplicado a la venta. Los reembolsos no se restan en esta consulta.

## Q07 — ¿Cuántas unidades facturadas siguen conciliadas después de créditos y reversiones?

```text
N = σ[tipo = NOTA_CREDITO ∧ estado = APLICADA](B19⁺)
AC = γ[L.linea_original; SUM(L.cantidad) → acreditadas]
      (σ[L.linea_original no es nulo ∧ L.detalle_devuelto no es nulo](B18⁺ L)
       ⋈[L.documento = N.id] N)
AP = σ[partida_factura no es nulo](B20⁺ A) ▷[A.id = R.aplicacion_original] B20⁺ R
CO = γ[AP.partida_factura; SUM(AP.cantidad) → conciliadas](AP)
F = σ[tipo = FACTURA](B19⁺)
R = ((B18⁺ D ⋈[D.documento = F.id] F) ⟕[D.id = AC.linea_original] AC)
      ⟕[D.id = CO.partida_factura] CO
Q07 = π[F.referencia, D.numero_linea, D.cantidad, z(acreditadas), z(conciliadas),
        D.cantidad − z(acreditadas) − z(conciliadas)](R)
```

El crédito reduce las unidades en el alcance de devolución física. Las aplicaciones revertidas quedan fuera del total vigente. Una diferencia de cero significa que cuadran las cantidades bajo este alcance.

## Q08 — ¿Cuál es el saldo por pagar de cada factura?

```text
T = γ[documento; SUM(ROUND(cantidad × precio_unitario_neto, 2) + impuesto_informado) → importe](B18⁺)
P = σ[tipo = PAGO ∧ estado = CONFIRMADO ∧ por_pagar no es nulo](C26⁺ M)
      ▷[M.id = R.movimiento_original] σ[estado = CONFIRMADO](C26⁺ R)
PG = γ[por_pagar; SUM(importe) → pagado](P)
N = σ[tipo = NOTA_CREDITO ∧ estado = APLICADA](B19⁺)
NC = γ[N.factura_original; SUM(T.importe − z(C.importe_original)) → credito]
       ((N ⋈[N.id = T.documento] T) ⟕[N.id = C.nota_credito] C28⁺ C)
F = σ[tipo = FACTURA](B19⁺)
R = (((C27⁺ O ⋈[O.factura = F.id] F) ⋈[F.proveedor = B01.id] B01)
      ⋈[F.id = T.documento] T) ⟕[O.id = PG.por_pagar] PG
Q08 = π[B01.razon_social, F.referencia, F.moneda, T.importe, z(PG.pagado), z(NC.credito),
        T.importe − z(PG.pagado) − z(NC.credito)](R ⟕[F.id = NC.factura_original] NC)
```

Descuenta pagos confirmados que siguen vigentes y solo la parte de cada crédito que redujo la deuda. El excedente reconocido en C28 queda fuera de esa parte. La consulta se limita a obligaciones originadas por factura y al alcance simulado de B18.

## Q09 — ¿Qué precios vigentes en MXN superan el promedio?

```text
P = σ[activo](A11⁺)
V = σ[activo](A12⁺)
L = σ[activa ∧ moneda = MXN](A19⁺)
PR = σ[vigente_desde ≤ t ∧ (vigente_hasta es nulo ∨ vigente_hasta > t)](A20⁺)
R = PR ⋈[PR.variante = V.id] V ⋈[V.producto = P.id] P ⋈[PR.lista = L.id] L
A = γ[∅; AVG(PR.importe) → promedio](R)
Q09 = π[V.sku, P.nombre, L.codigo, PR.importe](σ[PR.importe > A.promedio](R × A))
```

El promedio compara registros vigentes en la misma moneda. El SQL lo obtiene mediante una subconsulta escalar.

## Q10 — ¿Qué pólizas contabilizadas están balanceadas?

```text
R = σ[P.estado = CONTABILIZADA](C22⁺ P) ⋈[P.id = M.poliza] C23⁺ M
G = γ[P.id, P.folio, P.fecha_contable; COUNT(*) → movimientos,
      SUM(SI lado = C ENTONCES importe SI NO 0) → cargos,
      SUM(SI lado = A ENTONCES importe SI NO 0) → abonos](R)
Q10 = π[folio, fecha_contable, movimientos, cargos, abonos]
      (σ[movimientos ≥ 2 ∧ cargos = abonos](G))
```

El filtro presenta las contabilizadas con al menos dos movimientos y la misma suma en ambos lados. Una póliza que no aparezca requiere revisión aparte. La consulta no modifica el estado de ningún asiento.

## Comprobaciones ejecutadas

Se ejecutaron las diez consultas sobre el esquema y la carga completa en una base temporal PostgreSQL 18.3. El 29 de noviembre de 2026 se repitió la ejecución en la base local `tienda_departamental`, también en PostgreSQL 18.3, con los mismos conteos. [Reporte de la ejecución local](../evidencias/postgresql/instalacion-20261129-121715.txt).

| Consulta | Filas observadas |
|---|---:|
| Q01 | 5 |
| Q02 | 5 |
| Q03 | 5 |
| Q04 | 5 |
| Q05 | 5 |
| Q06 | 10 |
| Q07 | 5 |
| Q08 | 5 |
| Q09 | 2 |
| Q10 | 5 |

La suma de saldos de Q08 fue 0.00 MXN. Las notas de la carga cubren el saldo pendiente de esas obligaciones. En `tienda_departamental`, Q02 puede mostrar otra fila si se agregó el perfil web `cliente.demo`. Los cambios de catálogo, fechas de vigencia y datos adicionales también pueden cambiar los resultados.

El archivo de SQL Server pasó el analizador ScriptDom con diez sentencias SELECT. El 29 de noviembre de 2026 también se ejecutó completo en SSMS sobre `tienda_departamental`, en la instancia local `localhost\SQLEXPRESS`. SSMS confirmó la ejecución correcta.

| Consultas | Filas observadas en SQL Server | Captura |
|---|---|---|
| Q01–Q03 | 5, 6, 5 | [Resultados](../evidencias/consultas-sqlserver/01-Q01-a-Q03.jpg) |
| Q04–Q06 | 5, 5, 10 | [Resultados](../evidencias/consultas-sqlserver/02-Q04-a-Q06.jpg) y [filas finales de Q06](../evidencias/consultas-sqlserver/03-Q06-continuacion.jpg) |
| Q07–Q10 | 5, 5, 2, 5 | [Resultados](../evidencias/consultas-sqlserver/04-Q07-a-Q10.jpg) |

SQL Server devolvió 53 filas en total. Q02 incluyó un cliente web de demostración con cero pedidos y los otros nueve conteos coincidieron con los de PostgreSQL. En Q08 los cinco saldos observados fueron 0.00 MXN.
