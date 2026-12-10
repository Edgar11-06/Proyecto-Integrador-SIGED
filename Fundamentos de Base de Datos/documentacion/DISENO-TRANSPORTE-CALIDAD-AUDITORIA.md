# Procedencia de transporte, inspecciones y auditoría

Propuesta para cerrar las referencias de D10 en la [lista de aprobación](APROBACION-MODELO-DATOS.md). Complementa los diccionarios de [Logística](DICCIONARIO-LOGISTICA.md) y [Administración](DICCIONARIO-ADMINISTRACION.md). Mantiene los IDs y el reparto de las 150 tablas.

## B33 y B39 — Despacho y transporte

Se propone que **cada despacho propio B33 tenga una sola asignación de transporte B39 al salir**. Una asignación de vehículo, conductor y ruta puede transportar varios despachos. B33 guarda una FK opcional a B39 mientras está en preparación. Al confirmar la salida en este alcance, la asignación es obligatoria y debe estar vigente para la operación. Las FK de B39 identifican exactamente un vehículo B37, un conductor B38 y una ruta B35.

- Al despachar, verificar que el instante quede en el intervalo de asignación y que los recursos estén disponibles. Se propone prohibir intervalos superpuestos para el mismo vehículo o conductor. Una asignación compartida por varios despachos es compatible con esa regla. Si dos operadores usan recursos concurrentemente, coordinar la confirmación y comprobar ambos intervalos.
- La asignación preserva las referencias con las que se confirmó la salida. Se permite elegir otra antes del despacho. Una sustitución de vehículo después de que salió el envío requiere conservar otro acto y queda fuera de este primer alcance. La asignación histórica tampoco debe perder su itinerario. Falta decidir cómo proteger las paradas B36 de una ruta ya utilizada o representar otra edición.
- B33 obtiene conductor, vehículo y ruta desde B39. La PK de B33 identifica el despacho. B39 puede servir a varios despachos, por lo que sus datos no se repiten en B33. Una entrega delegada o con varios tramos necesitará otra definición antes de habilitarse.

## B41 y B42 — Inspecciones

Una inspección B41 identifica **una sesión de revisión**. Para el alcance inicial, su origen es una recepción de compra B16, una devolución de venta A46 o una posición B24 para inspección de almacén. Se propone exactamente una de esas FK. Cada origen puede tener varias inspecciones. Cada B42 pertenece a una sola B41. Una inspección cerrada tiene al menos un resultado.

| Ruta | Origen B41 | Origen y atributos propuestos en B42 |
|---|---|---|
| Recepción | B16 | FK a B17. Se valida que sea de la misma recepción. El SKU se obtiene desde B17 y su partida de compra. |
| Devolución de cliente | A46 | FK a A47. Se valida que pertenezca a la misma devolución. El SKU se obtiene desde su partida de venta. |
| Almacén | B24 | La posición se obtiene de B41. El SKU efectivo se obtiene de B24 o de su lote B25. |

B42 conserva cantidad revisada positiva y resultado. La cantidad describe lo que se inspeccionó en esa sesión. La aceptación definitiva de una recepción sigue en B17 y la de una devolución en A47. Si un hallazgo requiere investigación, B43 puede referenciar B42. Se mantiene como candidata `(id_inspeccion, numero_linea)` mientras el flujo permita registrar varios resultados, incluso sobre una misma partida. Antes de cerrar FNBC, confirmar cómo distinguir muestras, reinspecciones y resultados que se sustituyen. La comprobación de pertenencia exige cruzar la cabecera de la inspección con la partida.

## C41 y C42 — Eventos auditables y sus fuentes

Cada C41 registra **un evento** con instante, tipo y actor cuando se identifica. Se propone una referencia interna estable y única por evento para reconocer duplicados. C42 registra los cambios de campo de ese evento con clave candidata `(id_evento, numero_cambio)`. Un evento puede tener 0..N cambios. Los distintos valores de campos se conservan solo si corresponde a los datos permitidos para auditoría.

| Subtipo inicial de C41 | Referencia de origen y regla |
|---|---|
| Emisión de revisión de compra | FK opcional a B13, obligatoria para el subtipo. Varias acciones auditables pueden referirse a la misma revisión si representan hechos distintos. |
| Confirmación de movimiento de inventario | FK opcional a B26, obligatoria para el subtipo. El evento utiliza la cabecera efectiva de ese movimiento. |
| Contabilización de póliza | FK opcional a C22, obligatoria para el subtipo. |
| Asociación de evidencia anterior | FK a C47 y FK a C41 para el evento fuente. No se modifica el evento fuente. |
| Acción en el contexto de un incidente | FK contextual a C47 cuando corresponde, además del origen operativo aplicable. |

El origen operativo admite como máximo una FK de operación y la exige para los tipos anteriores que la necesitan. El contexto C47 se comprueba por separado. C41 conserva la referencia a la operación como evidencia y obtiene los datos del sujeto o de los registros operativos desde su origen. La autenticación y sus intentos se registran en C37, y el acceso rutinario a recursos en C40. Ampliar los tipos exige referencias verificables y reglas de retención. Falta definir si cada evento C42 se limita a cambios de un registro o si debe identificar varios registros dentro de la misma operación. No se consideran listos los campos de historial que dependan de esa decisión.

## Escenarios de aceptación

| Escenario | Resultado propuesto |
|---|---|
| Dos pedidos comparten vehículo, conductor y ruta en una asignación. | Dos B33 pueden identificar una B39. La asignación conserva su intervalo. |
| Se intenta confirmar un despacho con una asignación vencida. | El acto se rechaza y el despacho permanece sin confirmar. |
| Una revisión de recepción consulta una partida de otra entrega del mismo proveedor. | B42 se rechaza por pertenencia. |
| Una revisión de calidad detecta daño. | B42 conserva el resultado. B43 documenta la incidencia cuando se abre un caso y la aceptación se conserva en B17 o A47. |
| Un evento de contabilización intenta referenciar un movimiento de inventario. | La ruta se rechaza y se exige la póliza C22. |
| Se asocia un evento previo a un incidente. | Se registra el acto de asociación y el evento original se conserva. |

El bloque documenta cardinalidades y procedencia para las rutas iniciales. Queda por aprobar el alcance de transporte propio en un solo tramo, las fuentes de inspección y los tipos auditables. La verificación es documental. Las pruebas en SQL Server y PostgreSQL se harán después de aprobar el diseño.

## Reglas consolidadas para revisión de D10

| Cruce | Regla del borrador | Candidata y control |
|---|---|---|
| B35–B36–B39 | Cada B35 representa una edición de una ruta. B39 identifica esa edición. Desde que una asignación está vinculada a un despacho confirmado, se preservan la edición y sus paradas. Para otro itinerario, se crea una nueva edición y nuevas paradas. | B35 usa la PK técnica y UNIQUE por código de ruta y número de edición. B36 conserva UNIQUE por edición y ordinal. Cada edición utilizada tiene al menos una parada. B33 obtiene el itinerario histórico desde B39. |
| B41–B42 | Una inspección registra un resultado consolidado por partida de recepción o devolución. En almacén registra un solo resultado para la posición de su cabecera. Una reinspección crea una nueva B41 y conserva los resultados anteriores. | B42 conserva la candidata por inspección y número de línea. Las rutas de partida añaden unicidad condicional por inspección y partida aplicable. En almacén, la inspección identifica su único resultado. La aceptación definitiva sigue en B17 o A47. |
| C41–C42 | C42 describe cambios de campos del único registro operativo identificado por la FK de su evento C41. Se limita a los campos permitidos de B13, B26 o C22. Un evento de asociación de evidencia conserva sus referencias en C41. | C42 usa PK técnica y UNIQUE por evento y número de cambio. El registro afectado se obtiene desde C41. El borrador cubre campos de la cabecera auditada. Auditar cambios de renglones u otros registros exige definir sus propios subtipos y referencias antes de ampliar C42. |

**Dependencias.** En B35, el par código–edición determina nombre y datos de la edición. El código por sí solo puede repetirse y el nombre se propone propio de la edición. Si el nombre se fija para toda la familia, habrá que revisar esa dependencia. En B42, cada candidata condicional identifica cantidad y resultado dentro de su ruta. La variante se obtiene del origen. En C42, el par evento–número de cambio identifica el campo y sus valores. El registro afectado se recupera del evento y no se repite en cada cambio. Las demostraciones son preliminares y dependen de confirmar estos granos.

| Escenario adicional | Resultado esperado |
|---|---|
| Después de despachar se cambia el orden de las paradas. | Los despachos anteriores conservan su edición. La nueva asignación puede usar la edición nueva. |
| Se reinspecciona una partida de recepción. | Se registra una nueva inspección. El resultado anterior se conserva y la aceptación definitiva se decide en su propio flujo. |
| Se intenta guardar en C42 un cambio de una partida B14 bajo un evento que identifica la cabecera B13. | Se rechaza bajo el alcance propuesto. Se debe definir el origen auditable de la partida para ampliar la cobertura. |
