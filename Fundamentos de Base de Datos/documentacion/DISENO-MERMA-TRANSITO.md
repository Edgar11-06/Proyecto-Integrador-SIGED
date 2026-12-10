# B44 — Pérdida en tránsito, recuperación y efecto contable

Propuesta de diseño de Fundamentos de Base de Datos para el [CU-04](CASO-TRANSFERENCIA.md). Complementa el [libro de inventario](DISENO-LIBRO-INVENTARIO.md#transferencias-y-resoluciones-en-tránsito). B44 sigue siendo la tabla de mermas del integrante 2. Esta ficha desarrolla el subtipo de pérdida en tránsito y deja por especificar la merma física dentro de un almacén.

## Ficha de B44 para pérdidas en tránsito

La [propuesta C43–C44](DISENO-AUTORIZACION-MERMA.md) refina la ficha inicial de esta sección. Si se aprueba, para una pérdida en tránsito B44 conserva `id_merma`, `id_aprobacion` como FK obligatoria y única del subtipo, y `confirmada_en`. Tramo, cantidad y motivo se recuperan desde C43. La aprobación aplicada identifica el reintento de confirmación. El cuadro siguiente conserva los campos de la primera propuesta para comparar el cambio de procedencia.

Una fila representa una resolución confirmada de pérdida, total o parcial, de un tramo de salida. Las diferencias sin resolución se registran como incidencias B43. Para el tramo documentado todos los atributos son obligatorios y carecen de valores por defecto.

| Atributo | Dominio lógico y tipo SQL Server / PostgreSQL | Restricción |
|---|---|---|
| id_merma | Identificador entero positivo, BIGINT / BIGINT | PK. |
| id_tramo_salida | Identificador entero positivo, BIGINT / BIGINT | FK a B27. Debe identificar un despacho confirmado. |
| referencia_resolucion | Código estable, VARCHAR(64) / VARCHAR(64) | UNIQUE con id_tramo_salida. Acordar dominio y equivalencia de comparación entre gestores. |
| cantidad_perdida | Unidades enteras, INTEGER / INTEGER | CHECK mayor que cero. |
| motivo | Descripción breve, NVARCHAR(250) / VARCHAR(250) | Obligatorio. Acordar longitud Unicode equivalente. |
| id_aprobacion | Identificador entero positivo, BIGINT / BIGINT | FK propuesta a C44. Debe identificar una resolución que autorice este tramo y esta cantidad. |
| confirmada_en | Instante, DATETIMEOFFSET(6) / TIMESTAMP(6) WITH TIME ZONE | Convención UTC. |

Cada pérdida confirmada referencia un tramo de salida. Un tramo puede tener 0..N pérdidas parciales. Para esta propuesta, una aprobación C44 autoriza a lo sumo una pérdida en tránsito, con unicidad sobre su referencia dentro del subtipo. Sujeto a validar el flujo C43–C44. Si se acuerdan aprobaciones por lote de resoluciones, se revisará esa unicidad. La partida B32, el envío de transferencia, la variante y el lote se obtienen del tramo de salida y sus referencias.

**1FN a FNBC.** Cada atributo contiene un valor individual. Las candidatas propuestas `id_merma`, `(id_tramo_salida, referencia_resolucion)` y, bajo la regla de aprobación individual, `id_aprobacion` determinan toda la fila. Un tramo puede tener varias resoluciones y una referencia puede repetirse entre tramos, por lo que la candidata compuesta solo determina la fila en conjunto. La demostración de 3FN y FNBC queda condicionada a que C44 represente la autorización y B44 conserve el hecho confirmado. Si C44 almacena los valores aprobados de cantidad o motivo y estos deben mantenerse idénticos en B44, se debe elegir su fuente y evitar duplicarlos. La normalización global requiere validar el grano de las mermas en almacén.

## Confirmación, recuperación y contabilidad

1. **Confirmar la pérdida.** Coordinar la operación por tramo B27 con sus recepciones y retornos. Releer el saldo en tránsito y la autorización. Registrar B44 si la cantidad cabe en el remanente. Repetir la misma referencia con iguales datos recupera la resolución existente. La cantidad perdida consume tránsito. La salida física ya está registrada y el saldo del almacén no recibe otro descuento.
2. **Registrar el reconocimiento contable.** Proponer una FK explícita C22 → B44 condicionada al acto de reconocimiento de merma, con a lo sumo una póliza original contabilizada por pérdida. La cantidad explica las unidades retiradas del tránsito. El importe se determina mediante la política de valoración que se apruebe. Para un ejercicio académico, el asiento reconoce la pérdida y reduce el valor que se mantenía en inventario en tránsito, bajo el supuesto de que SIGED usa esa cuenta. La póliza se valida con C23 y un período abierto. La confirmación logística y la contabilización se pueden conciliar por B44 si ocurren en momentos distintos.
3. **Registrar un hallazgo posterior.** Mantener la pérdida original. Proponer un tipo de entrada específico en B26 con FK a B44 y una referencia de confirmación única por merma. Cada cantidad se aplica a una posición B24 desde B27, con SKU y lote compatibles. Una pérdida puede tener varias recuperaciones parciales. La suma recuperada se verifica con el mismo control de concurrencia por merma y nunca excede la cantidad perdida. La recuperación se incorpora cuando se verifica y recibe físicamente la mercancía. El saldo de tránsito del despacho original permanece cerrado.
4. **Contabilizar la recuperación.** Si corresponde, proponer una póliza de reconocimiento con FK explícita C22 → B26 para esa entrada y una regla de unicidad por acto. El importe y la contrapartida quedan sujetos a la política contable, incluidas recuperaciones parciales en períodos distintos. La póliza original de pérdida se conserva para auditoría.

### Revisión contable de ejemplo

Si una pérdida se valora en 100 unidades monetarias, el ejemplo académico registra un cargo de 100 a pérdidas y un abono de 100 a inventario en tránsito. Si posteriormente se recupera la unidad y se aprueba la misma valoración, el hecho físico genera una entrada por una unidad y su reconocimiento recupera 100 de valor de inventario con la contrapartida que se acuerde. Estas cifras ilustran la trazabilidad desde B44 y B26. Las cuentas, la valoración y el tratamiento por período requieren validación de Finanzas.

## Escenarios de aceptación

| Escenario | Resultado esperado |
|---|---|
| Sale una unidad y se confirma su pérdida. | El remanente en tránsito llega a cero y se conserva una sola salida del almacén. |
| Se vuelve a enviar la confirmación de pérdida. | Se conserva una fila B44 y se devuelve el resultado anterior. |
| Aparece la unidad después de resolver la pérdida. | La entrada B26–B27 referencia B44 y el tránsito original sigue cerrado. |
| Se intenta recuperar dos veces la misma última unidad perdida. | Solo una confirmación aplica el saldo. |
| Se intenta contabilizar dos veces la misma pérdida o la misma recuperación. | La segunda contabilización original se rechaza o devuelve el resultado previo según su referencia. |
| El período está cerrado al registrar la póliza. | Se conserva el hecho logístico y la póliza queda sin contabilizar hasta resolver el período aplicable. |

Revisión documental. Quedan pendientes la autorización concreta de C43–C44, el criterio contable, la merma dentro del almacén y las pruebas en los dos gestores.
