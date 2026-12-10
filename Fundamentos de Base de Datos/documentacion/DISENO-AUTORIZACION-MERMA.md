# C43 y C44 — Autorización de una pérdida en tránsito

Propuesta de Fundamentos de Base de Datos para [B44](DISENO-MERMA-TRANSITO.md). Se mantienen los IDs y el reparto del inventario. Los atributos de pérdida se detallan para este flujo. Otros tipos de autorización requieren ampliar las fichas.

## Flujo y fuente de los datos

1. Logística registra una solicitud C43 con el tramo de salida B27, la cantidad y el motivo. A partir de su presentación se preservan esos datos. Una corrección se presenta como nueva solicitud y la anterior queda cerrada o sustituida según corresponda.
2. El aprobador verifica su permiso y registra en C44 la decisión sobre esa solicitud exacta. Para este flujo se propone una decisión final por solicitud y que el aprobador sea distinto del solicitante. Una decisión aprobatoria habilita confirmar hasta la cantidad pedida en esa solicitud. Cambiar la cantidad requiere una nueva solicitud.
3. Al confirmar, SIGED verifica que la decisión sea aprobatoria, vigente según el estado de la solicitud y aplicable al tramo. Bajo el mismo control de concurrencia que la recepción y el retorno, comprueba que la cantidad autorizada completa cabe en el saldo. Si cabe, registra B44. Si el saldo cambió, la confirmación se rechaza y se puede presentar una solicitud corregida.
4. Una repetición de la confirmación con la misma aprobación devuelve el B44 registrado. La póliza y las recuperaciones posteriores conservan su referencia a la pérdida confirmada B44.

| Entidad | Qué registra |
|---|---|
| C43 | Lo que se presentó para aprobación, incluidos tramo, cantidad y motivo. |
| C44 | Quién decidió, cuándo y cuál fue el resultado final. |
| B44 | Que la pérdida autorizada quedó confirmada, con su instante y vínculo a C44. |

En el subtipo de pérdida en tránsito, B44 recupera tramo, cantidad y motivo mediante C44 → C43. Así se hacen coincidir solicitud, autorización y ejecución sin una referencia circular: C43 puede crearse antes de B44 y C44 autoriza la solicitud. El acto confirmado se crea al final. Para contabilización y recuperación, B44 sigue siendo el identificador del hecho confirmado.

## C43 — solicitudes_autorizacion

Integrante asignado 3. Una fila representa una solicitud sobre un hecho por autorizar. Cada solicitud identifica un solicitante C31. En el subtipo de pérdida, cada solicitud referencia un tramo B27 confirmado y un tramo admite varias solicitudes.

| Atributo | Dominio lógico y tipo SQL Server / PostgreSQL | Nulabilidad y restricción |
|---|---|---|
| id_solicitud | Identificador positivo, BIGINT / BIGINT | Obligatorio, PK. |
| id_solicitante | Usuario, BIGINT / BIGINT | Obligatorio, FK a C31. |
| tipo_solicitud | Código de operación, VARCHAR(24) / VARCHAR(24) | Obligatorio. Dominio pendiente de los demás tipos. |
| presentada_en | Instante, DATETIMEOFFSET(6) / TIMESTAMP(6) WITH TIME ZONE | Obligatorio. Convención UTC. |
| id_tramo_salida | Tramo de despacho, BIGINT / BIGINT | FK a B27. Obligatorio para pérdida en tránsito, nulo fuera del subtipo. |
| cantidad_solicitada | Unidades enteras positivas, INTEGER / INTEGER | CHECK positivo. Obligatorio para pérdida en tránsito, nulo fuera del subtipo. |
| motivo | Descripción, NVARCHAR(250) / VARCHAR(250) | Obligatorio para pérdida en tránsito. Acordar equivalencia de longitud Unicode. |

Sin valores por defecto en esta propuesta. Clave candidata identificada: `id_solicitud`. El tipo exige las referencias aplicables. Una FK garantiza que el tramo existe. La operación valida además que sea una salida confirmada que abrió tránsito. Los estados de cierre o sustitución requieren acordar transiciones con los demás tipos.

**Normalización del tramo.** Los atributos son individuales (1FN). La candidata es simple (2FN) y determina solicitante, tipo, instante y datos presentados. El tramo admite distintas cantidades o motivos a lo largo de solicitudes legítimas. Para el subtipo, el valor constante del tipo es un discriminador compartido con las demás solicitudes. Las dependencias identificadas en esta ficha tienen como determinante la clave. La revisión de 3FN y FNBC global queda abierta hasta especificar los demás subtipos.

## C44 — aprobaciones_administrativas

Integrante asignado 3. Una fila representa una decisión registrada sobre una solicitud. Cada decisión pertenece a una solicitud y un aprobador C31. Para el subtipo de pérdida, la solicitud tiene 0..1 decisiones finales. La cardinalidad de otros tipos se definirá por su proceso.

| Atributo | Dominio lógico y tipo SQL Server / PostgreSQL | Nulabilidad y restricción |
|---|---|---|
| id_aprobacion | Identificador positivo, BIGINT / BIGINT | Obligatorio, PK. |
| id_solicitud | Solicitud decidida, BIGINT / BIGINT | Obligatorio, FK a C43. Único para la decisión final de pérdida. |
| id_aprobador | Usuario, BIGINT / BIGINT | Obligatorio, FK a C31. |
| decision | Aprobada o rechazada, CHAR(1) / CHAR(1) | Obligatorio, CHECK A/R. |
| decidida_en | Instante, DATETIMEOFFSET(6) / TIMESTAMP(6) WITH TIME ZONE | Obligatorio. Convención UTC. |
| observacion | Texto de la decisión, NVARCHAR(250) / VARCHAR(250) | Opcional. Acordar el requisito de motivo para rechazo. |

Sin valores por defecto en esta propuesta. La PK determina toda la decisión. En el flujo de pérdida, la solicitud también identifica la única decisión final. Para un modelo con varios tipos, la unicidad condicionada deberá garantizarse consultando el tipo de C43 y coordinando el registro por solicitud. Una FK por sí sola no garantiza la separación de funciones, ni que la decisión exista y sea aprobatoria cuando se confirma B44.

**Normalización del tramo.** Cada atributo contiene un solo valor (1FN). Las candidatas identificadas son simples en el ámbito donde aplican (2FN). C44 obtiene el solicitante, tramo, cantidad y motivo desde C43. Bajo las reglas de este flujo, las dependencias de la decisión tienen como determinantes las candidatas. La 3FN y FNBC global dependen de revisar decisiones multinivel y otros tipos.

## Controles y criterios de aceptación

| Situación | Resultado esperado |
|---|---|
| El solicitante intenta aprobar su propia solicitud. | Rechazo por separación de funciones. |
| Se intenta cambiar de dos a tres las unidades después de presentar la solicitud. | Los datos presentados se conservan. El cambio requiere otra solicitud con su propia decisión. |
| La decisión es de rechazo o la solicitud está sustituida. | No se genera una pérdida B44. |
| Se aprobaron dos unidades, pero una recepción concurrente deja solo una en tránsito. | La pérdida no se confirma. Se puede presentar una nueva solicitud por la cantidad vigente. |
| Se reenvía una confirmación con la misma decisión aprobatoria. | Una sola pérdida B44. La unicidad de la aprobación aplicada protege el vínculo. |

## Ampliación propuesta a ajustes, apertura y merma física

Se mantiene la separación entre solicitud, decisión y aplicación. **C43 conserva los datos propuestos**, **C44 registra la decisión final** y **B30 o B44 registra su aplicación confirmada**. Para estos cinco subtipos se propone una decisión final por solicitud y un aprobador autorizado distinto del solicitante. Una corrección a los datos presentados requiere nueva solicitud.

| Tipo de solicitud C43 | Referencia obligatoria | Cantidad o variación que se autoriza | Aplicación |
|---|---|---|---|
| Ajuste directo | Posición B24 | Variación entera distinta de cero. | B30 referencia C44. |
| Ajuste por conteo | Resultado B29 | Variación entera distinta de cero. Describe el cambio autorizado y puede diferir del resultado observado. | B30 referencia C44. La posición se obtiene desde B29. |
| Apertura | Resultado B29 | La cantidad se obtiene del conteo preservado. Debe ser positiva al confirmar. | B30 referencia C44. Verificar que la posición siga sin movimientos previos. |
| Merma física | Posición B24 | Cantidad perdida positiva. | B44 referencia C44. B30 referencia B44 y aplica la salida. |
| Pérdida en tránsito | Tramo de salida B27 | Cantidad perdida positiva. | B44 referencia C44. Se reduce el remanente en tránsito. |

### Cambios a las fichas

- **C43.** Para estas rutas, se propone añadir `id_posicion` y `id_detalle_conteo`, FKs BIGINT opcionales a B24 y B29, junto con la FK existente al tramo B27. Un CHECK por tipo exige exactamente la referencia indicada y un motivo. `variacion_propuesta` es INTEGER distinto de cero, obligatorio para ambos ajustes y nulo en las otras rutas. La `cantidad_solicitada` positiva se exige para mermas y queda nula en las demás rutas. Para apertura y ajuste por conteo, el resultado B29 que respalda la solicitud se preserva desde la presentación. Cada posición, conteo o tramo puede originar varias solicitudes.
- **C44.** La PK y las FK a C43 y C31 se mantienen. En estos flujos, la solicitud determina a lo sumo una decisión final. La unicidad se verifica por solicitud junto con el tipo de C43. Una aprobación preserva el usuario, el momento y el resultado. El permiso y la separación de funciones se comprueban al decidir.
- **B30 y B44.** B30 conserva una FK única a C44 para ajuste o apertura; para una merma física conserva en su lugar una FK única a B44. B44 conserva una FK única a C44 para ambas pérdidas. En el primer alcance la aprobación autoriza un acto por su tipo. La unicidad por tabla y la exclusividad por tipo impiden aplicar una misma decisión directamente en B30 y en B44. El ajuste B30 de merma se enlaza al hecho B44, del cual obtiene la aprobación. No se repiten posición, tramo, variación o cantidad de C43 en el acto aplicado.

Cada campo describe un valor individual. Las PK determinan los atributos de su fila. En C44, la solicitud determina la decisión en el subconjunto de decisión final única. En B30 y B44, las candidatas únicas de origen identifican la aplicación dentro de su ruta. Recuperar posición y cantidad desde lo autorizado evita dependencias redundantes. Para cerrar 3FN y FNBC se deben revisar los demás tipos de solicitud y comprobar que los códigos de tipo no repitan una categoría ya determinada en cada fila.

### Confirmación y verificación

1. Comprobar la decisión, el tipo de solicitud y que siga vigente. Coordinar el consumo de la aprobación con la posición o el tramo afectado.
2. Releer el estado necesario. Para un ajuste negativo o merma física, comprobar saldo y reservas. Para apertura, comprobar que sea el primer acto de la posición. Para pérdida en tránsito, comprobar el saldo del tramo.
3. Registrar la aplicación y sus efectos conjuntamente. Un reintento con la misma aprobación recupera el acto registrado. Si el saldo cambió y la solicitud ya no aplica, se presenta otra solicitud. La decisión histórica se conserva.

| Escenario | Resultado esperado |
|---|---|
| Se autoriza un ajuste de −2 unidades por un conteo y se intenta confirmar −3. | Se rechaza el cambio. La autorización identifica la variación y B30 deriva el efecto autorizado. |
| Se presenta una apertura basada en un conteo y luego se intenta cambiar el resultado del conteo. | El resultado presentado se conserva. La corrección requiere un nuevo resultado trazable y otra solicitud. |
| Se intenta aplicar una aprobación de pérdida en tránsito como ajuste directo de almacén. | Se rechaza por tipo incompatible. |
| Se confirma dos veces una merma física. | Una resolución B44, un ajuste B30 y una sola salida. |
| Una recepción deja menos tránsito que la pérdida aprobada. | La pérdida no se aplica y se conserva la decisión. |

El [contraste con B15](DISENO-APROBACIONES-COMPRAS.md) distingue las decisiones de compra. Esta ampliación mantiene los IDs del inventario. Los permisos, vigencia y decisiones por tipo quedan sujetos a revisión. Las comprobaciones en ambos gestores siguen pendientes.

La [revisión individual de normalización](REVISION-NORMALIZACION-AUTORIZACIONES.md) documenta las dependencias de C43, C44, B30 y B44 y la política propuesta de vigencia y revocación.
