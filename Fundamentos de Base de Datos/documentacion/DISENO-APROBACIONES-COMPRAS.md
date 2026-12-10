# Aprobaciones de compra y autorizaciones administrativas

Propuesta para Fundamentos de Base de Datos y AMSI. Contrasta el [CU-12 de compras](AMSI-CASOS-OPERATIVOS.md#cu-12--aprobación-y-emisión-de-una-compra) con la [autorización de pérdida en tránsito](DISENO-AUTORIZACION-MERMA.md). Los IDs y el reparto del inventario se conservan.

## Comparación de los flujos

| Aspecto | B15 — Compra | C43–C44 — Pérdida en tránsito |
|---|---|---|
| Datos sometidos a revisión | B13 y B14 conservan la revisión exacta de la orden y sus partidas. | C43 conserva el tramo, la cantidad y el motivo presentados. |
| Decisión | B15 registra el resultado sobre una revisión B13 y referencia al aprobador C31. Una revisión puede requerir varias decisiones. | C44 registra la decisión sobre C43. Para la pérdida se propone una sola decisión final por solicitud. |
| Aplicación | Emitir la revisión que reúne las aprobaciones vigentes. Después, una recepción B16 referencia esa revisión. | Confirmar B44 al aplicar la aprobación de C44, tras comprobar cuánto queda en tránsito. |
| Cambio de datos | Una revisión nueva requiere sus propias decisiones. El historial de la anterior conserva su vínculo. | Cambiar la cantidad o el motivo requiere una nueva solicitud C43 y una nueva decisión. |

**Propuesta.** Mantener B15 como registro de decisiones de compra sobre B13. Mantener C43–C44 como registro de solicitudes administrativas y sus decisiones. En compra, B13 ya identifica los datos sometidos a revisión. Replicar una decisión en B15 y C44 generaría dos representaciones del mismo acto y exigiría conciliarlas. Una unificación podría justificarse si se confirma un flujo común con etapas, actores y datos propios compartidos. En ese caso se revisarán las dependencias y el impacto en la necesidad de B15 antes de cambiar el inventario.

## Controles compartidos

- Identificar al aprobador mediante C31 y verificar su permiso y ámbito al decidir. Registrar su identidad y el instante de la decisión. Si posteriormente pierde el permiso, conservar la decisión histórica y aplicar la política acordada para decisiones pendientes de ejecución.
- Preservar los datos sometidos a revisión y vincular cada decisión con esa versión. Registrar cambios posteriores mediante una revisión o solicitud nueva, según el proceso.
- Aplicar separación de funciones cuando lo exija la política del acto. Para pérdidas se propuso solicitante distinto de aprobador. En compras queda por acordar si el impedimento también aplica al preparador de la orden y si distintos niveles requieren personas distintas.
- Coordinar la decisión y su aplicación con el estado del registro. Una orden debe seguir elegible al emitir y una pérdida debe seguir cabiendo en el tránsito al confirmar. Una repetición conserva la aplicación ya registrada.

## B15 — Propuesta de aprobación por niveles

El nivel expresa qué etapa de autorización satisface la decisión. Si Compras requiere varias decisiones históricas por nivel dentro de una revisión, se necesitará una clave que distinga cada una. La política provisional de este documento asigna una sola decisión a cada par revisión–nivel y usa el propio nivel para indicar su orden.

Antes de emitir, SIGED debe conocer los niveles exigidos para las condiciones de la revisión y verificar si hay una decisión aprobatoria vigente para cada nivel. Los niveles, umbrales, secuencia y reglas para invalidar una decisión quedan pendientes. Si dependen de reglas que cambian con el tiempo, se debe registrar qué versión de política se aplicó o cómo se conservan sus requisitos históricos. Una referencia B15 a C44 solo tendría sentido si ambas registran actos distintos y se puede explicar su cardinalidad y procedencia.

### Trazabilidad del modelo

| Cruce | Cardinalidad y regla propuestas |
|---|---|
| B13 → B15 ← C31 | Una revisión puede tener 0..N decisiones y cada decisión referencia una revisión y un aprobador. Un usuario puede emitir varias decisiones si tiene permiso. |
| B13 → B16 | Una revisión emitida admite 0..N recepciones. Cada recepción corresponde a una revisión emitida. |
| C43 → C44 ← C31 | Cada decisión identifica una solicitud y un aprobador. Para pérdida, cada solicitud admite 0..1 decisiones finales. |
| C44 → B44 | La decisión aprobatoria de pérdida puede aplicarse a lo sumo una vez. Cada pérdida confirmada del subtipo identifica la decisión que la habilitó. |

## Escenarios de revisión

| Escenario | Resultado esperado |
|---|---|
| Se aprueba la revisión 1 y Compras modifica una cantidad en la revisión 2. | Las decisiones de la primera quedan en el historial. La revisión 2 se emite únicamente con sus aprobaciones aplicables. |
| Una revisión requiere dos niveles y solo tiene uno aprobado. | La orden sigue pendiente de emisión. |
| Un usuario registra una decisión fuera de su ámbito. | Se rechaza la decisión y se conserva la evidencia de intento conforme a la política de auditoría. |
| Queda una unidad en tránsito después de autorizar la pérdida de dos. | La aprobación histórica se conserva y la pérdida de dos no se confirma. |
| Se intenta confirmar la pérdida con una decisión B15 de compra. | La FK y la comprobación de subtipo solo admiten la decisión C44 aplicable a esa pérdida. |

## Política de compra propuesta para revisión

| Decisión | Regla propuesta |
|---|---|
| Niveles | Toda revisión requiere nivel 1. Si el importe total de la revisión alcanza o supera el umbral vigente al presentarla, también requiere nivel 2 y se revisa en ese orden. El monto del umbral y la base de cálculo, incluidos impuestos y descuentos y el tratamiento de moneda, quedan por definir. |
| Separación de funciones | Quien prepara la revisión no puede aprobarla. Cuando se requieren dos niveles, deben aprobar dos usuarios distintos, cada uno con permiso para su nivel. |
| Vigencia | Para el primer alcance se propone vigencia ligada a la revisión, sin plazo automático. Al sustituir, retirar o rechazar la revisión, sus decisiones se conservan para auditoría y dejan de habilitar su emisión. Los cambios a condiciones o partidas requieren una nueva revisión. |
| Rechazo | Una decisión de rechazo cierra la ruta de emisión de esa revisión. Si Compras corrige la orden, presenta una revisión nueva. |
| Cambio de política | Los requisitos de aprobación se fijan al presentar la revisión. Una modificación posterior del umbral se aplica a nuevas presentaciones. La decisión previa conserva el usuario que estaba autorizado al registrarla. El efecto de una revocación posterior sobre revisiones pendientes queda por acordar. |

### Aplicación a B13 y B15

- **B13.** Para implementar esta política, se propone conservar las referencias al preparador C31 y el instante de presentación, con nulabilidad durante el borrador cuando corresponda al instante. El nivel máximo requerido puede quedar registrado como resultado de la política aplicada a esa revisión, con dominio 1 o 2 y una referencia trazable a la política vigente. En diseño se debe distinguir el dato histórico capturado de una cifra derivable a partir de reglas y montos almacenados. La referencia, su persistencia y la revisión de dependencias siguen pendientes.
- **B15.** Cada decisión de esta política identifica revisión, nivel y aprobador. Dado que un rechazo cierra la revisión y una aprobación no se sustituye dentro de la misma revisión, se propone como candidata `(id_revision_orden, nivel_aprobacion)` para este alcance, además de la PK. Esta regla específica refina la alternativa anterior de conservar varias decisiones por nivel. Si el proceso requiere reconsiderar una decisión sin crear revisión nueva, se reabre la clave y su regla de vigencia.
- **Emisión.** Las operaciones de aprobar, retirar, sustituir y emitir se coordinan por revisión. Al emitir se verifica que siga vigente, que todas las decisiones exigidas sean aprobatorias y que correspondan a usuarios distintos cuando se requieren dos niveles. La revisión emitida conserva sus partidas para CU-02.

### Criterios de aceptación de la política

| Escenario | Resultado esperado |
|---|---|
| El importe de la revisión está por debajo del umbral. | Una aprobación válida de nivel 1 habilita la emisión. |
| El importe es igual al umbral. | Se requieren dos niveles. |
| El segundo aprobador intenta decidir antes del nivel 1. | Se rechaza la decisión fuera de secuencia. |
| El preparador intenta aprobar o un aprobador intenta cubrir ambos niveles. | Se rechaza por separación de funciones. |
| Se cambia el umbral después de presentar la revisión. | La revisión conserva los niveles definidos al presentarse. |
| Se retira la revisión mientras otra operación intenta emitirla. | Solo se aplica una transición compatible con el estado resultante. |

## Regla provisional para el diccionario

- **Umbral de demostración.** Se proponen **100,000.00 MXN** para los escenarios académicos de revisión. Una revisión con un importe menor exige un nivel. Si el importe es igual o mayor, exige dos. La cifra se elige para probar el límite y queda pendiente de aprobación.
- **Base propuesta.** Sumar los importes netos de las partidas antes de impuestos. Cada importe resulta de multiplicar la cantidad autorizada por el costo unitario neto pactado. Para este alcance, el costo unitario ya incorpora los descuentos aplicables a la partida. La evaluación se limita a órdenes en MXN y usa aritmética decimal sin redondeo intermedio. El formato de presentación a dos decimales no interviene en la comparación. Los descuentos globales y las órdenes en otra moneda requieren una regla propia antes de evaluarse.
- **Trazabilidad.** Al presentar, congelar las partidas y el instante oficial de presentación de B13. La versión aplicable de C46 se obtiene desde ese instante y su historial de vigencias. El nivel máximo se deriva de esa versión y las partidas congeladas.
- **Revocación.** La decisión histórica conserva su autor y resultado. Para una revisión pendiente de emisión, se propone volver a comprobar los permisos del aprobador para los niveles exigidos. Si perdió el permiso correspondiente, bloquear la emisión y cerrar esa revisión para su reemplazo. La revisión nueva solicita sus propias decisiones. Una orden ya emitida conserva su historial y se rige por su política de cancelación o modificación.

| Caso de borde | Resultado propuesto |
|---|---|
| Neto de 99,999.99 MXN antes de impuestos. | Un nivel aunque, al añadir impuestos, supere 100,000.00 MXN. |
| Neto de 100,000.00 MXN antes de impuestos. | Dos niveles. |
| Neto de 99,999.9999 MXN. | Un nivel según el valor decimal comparado, aunque se muestre redondeado como 100,000.00 MXN. |
| El nivel 1 fue aprobado y luego se revoca ese permiso antes de emitir. | La decisión queda en el historial. La revisión ya no se puede emitir y se prepara un reemplazo. |

## Versión de la política aplicada

Se propone reutilizar **C45, documentos corporativos**, para identificar una política general de aprobación de compras y **C46, versiones de documento**, para conservar cada edición publicada. B13 permite reconstruir la edición exacta desde su instante oficial de presentación. La política de 100,000 MXN permanece como propuesta de demostración.

| ID | Grano y claves propuestas para este cruce |
|---|---|
| C45 | Un documento corporativo identificado por `id_documento` (PK). Para este cruce representa la política de aprobación de compras. Una política admite 0..N versiones. |
| C46 | Una versión de un documento. `id_version_documento` (PK) y `(id_documento, numero_version)` (candidata con UNIQUE). FK obligatoria a C45. La versión publicada conserva su instante de entrada en vigor y la especificación inmutable. |
| B13 | Una revisión de compra. `presentada_en` es nulo en borrador y se fija al presentar. Su instante identifica la versión aplicable mediante una relación derivada. Cada versión puede aplicarse a 0..N revisiones. |

**Contenido requerido para reproducir la regla.** La [ficha de C46](ER-DICCIONARIO-OPERATIVO.md#c46--versiones_documento) propone guardar moneda, umbral decimal y código de fórmula en columnas. El código conserva la semántica, comparación, precisión y regla de redondeo de la fórmula. Las columnas alimentan el cálculo y pueden mostrarse en la edición legible.

Al presentar la revisión, SIGED fija el instante en UTC y selecciona la versión publicada de la política general cuyo inicio de vigencia sea el más reciente que sea igual o anterior a ese instante. Si no hay una versión aplicable, la presentación se rechaza. Se exige un inicio de vigencia único por política publicada. El código de C45 que identifica la política general se mantiene estable. Las versiones publicadas y sus parámetros se preservan, y B13 conserva el instante y sus partidas. La consulta para decidir o emitir usa ese mismo historial.

La publicación y la presentación se coordinan sobre la política. Una edición publicada debe iniciar su vigencia en un instante igual o posterior a su publicación y estrictamente posterior al último instante de presentación ya registrado para la política. Así se evita que una publicación posterior, incluso con la misma marca de tiempo, cambie el resultado histórico. Si la publicación se confirma primero y la revisión se presenta exactamente al inicio de vigencia, se aplica la nueva edición. Las versiones y sus fechas no se eliminan ni se modifican una vez publicadas. Los cambios se publican como ediciones nuevas.

**Por qué se deriva la versión.** Bajo la propuesta de una política general, `presentada_en → edición aplicable` se cumple para las revisiones presentadas, y varias revisiones pueden compartir el mismo instante. Guardar simultáneamente `presentada_en` e `id_version_politica` introduciría una dependencia de un atributo que no identifica la revisión y permitiría guardar una edición que no corresponde. Se propone retirar ese identificador almacenado de B13. Si más adelante se permiten políticas distintas por ámbito o excepciones manuales, se deberá definir qué identifica la política y revisar de nuevo las dependencias.

**Nivel requerido.** Se propone consultarlo a partir de la versión C46 y los importes netos de las partidas B14. B13 puede mostrar el resultado en una consulta, usando la fórmula histórica y todos sus datos de entrada. El nivel se retira como atributo almacenado en la ficha. Una referencia a una regla cuyo cálculo pueda cambiar sin conservar su semántica sería insuficiente para reconstruir la decisión. El uso de B15 y la verificación de permisos al emitir se mantienen.

| Escenario de aceptación | Resultado esperado |
|---|---|
| Una revisión de 90,000 MXN se presenta con un umbral de 100,000 MXN. Después se publica una versión con umbral de 80,000 MXN. | La revisión presentada conserva su versión y requiere un nivel. Una revisión nueva por el mismo importe requiere dos si se presenta con la nueva versión vigente. |
| No existe una edición publicada de la política de compras que aplique al instante de presentación. | Se rechaza la presentación. Un contrato de proveedor o un borrador no satisface el requisito. |
| Dos versiones de la misma política pretenden entrar en vigor en el mismo instante. | Una publicación se rechaza y la selección conserva un resultado único. |
| Se intenta cambiar el umbral en una versión publicada o alterar las partidas de una revisión presentada. | Se requiere publicar otra versión o presentar otra revisión, según el cambio. |
| Una revisión quedó presentada a las 10:00:00.000000 y después se intenta publicar una edición con inicio en ese mismo instante. | Se rechaza ese inicio. La edición aplicable a la revisión histórica sigue siendo la misma. |

La revisión es documental y conserva 150 tablas. Las fichas B13 y C45–C46 reflejan la derivación temporal propuesta. Quedan por aprobar el alcance de política única y las reglas de publicación, y por acordar el tratamiento de órdenes ya emitidas. Las pruebas en SQL Server y PostgreSQL quedan para después de aprobar el diseño.
