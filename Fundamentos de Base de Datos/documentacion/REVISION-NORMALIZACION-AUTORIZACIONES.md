# Revisión de normalización y vigencia de autorizaciones

Primer bloque de revisión individual de Fundamentos de Base de Datos. Se aplica al [flujo de autorizaciones de inventario](DISENO-AUTORIZACION-MERMA.md) y a las [fichas de ajustes y mermas](DISENO-AJUSTES-MERMAS.md). Las dependencias se evalúan sobre el grano propuesto y distinguen las candidatas generales de las que solo existen en un subtipo.

## Revisión individual de las cuatro tablas

| ID | Dependencias funcionales identificadas | 1FN y 2FN | 3FN y FNBC |
|---|---|---|---|
| C43 | `id_solicitud → solicitante, tipo, presentada_en, procedencia, cantidad, variacion, motivo`. Procedencia representa las FK individuales por ruta, de las cuales se exige solo la aplicable. | Una fila registra una sola solicitud. Cantidad y variación son valores individuales y se usan según el tipo. La candidata identificada es simple. | Una posición o un conteo pueden originar varias solicitudes. El tipo limita qué campos se informan, pero no determina sus valores en general. Con los determinantes identificados, el tramo tiene una justificación preliminar de 3FN y FNBC. Revisar otros subtipos y nuevos campos de vigencia. |
| C44 | `id_aprobacion → solicitud, aprobador, decision, decidida_en, observacion`. En el subconjunto de decisión final única, `id_solicitud` también determina la fila. | Una decisión por fila. Las claves identificadas son simples en el ámbito donde aplican. | C44 obtiene solicitante y parámetros desde C43. El resultado no se deduce del aprobador ni del tipo de solicitud. Las dependencias identificadas tienen como determinantes las candidatas. La unicidad por solicitud se restringe al subconjunto acordado. |
| B30 | `id_ajuste → aprobacion, merma, confirmada_en`. La aprobación directa determina el acto de ajuste o apertura en su ruta. La merma física determina el acto de su propia ruta. | Una aplicación por fila, con una referencia de origen y un instante. Las candidatas son simples, incluidas las condicionales. | La posición y la variación se obtienen de la autorización o de la merma. El instante de aplicación pertenece al acto. Las dependencias identificadas tienen determinantes que son superclaves en su alcance. |
| B44 | `id_merma → aprobacion, confirmada_en` e `id_aprobacion → id_merma, confirmada_en`. | Una pérdida confirmada por fila. Dos candidatas simples y atributos individuales. | La solicitud fija tipo, tramo o posición, cantidad y motivo. B44 conserva el instante en que se aplicó. La justificación preliminar cumple FNBC si una aprobación identifica como máximo una pérdida confirmada. |

En esta revisión, un campo que siempre queda nulo o constante dentro de una ruta es parte de su regla de pertenencia. La demostración del esquema completo debe revisar las dependencias del conjunto de filas, además de las unicidades que solo se aplican por subtipo. Los controles de permiso, estado, saldo y compatibilidad con la operación son restricciones adicionales de integridad.

## Permiso, vigencia y consumo propuestos

1. **Al decidir.** C44 registra el usuario, el resultado y el instante. La persona debe tener permiso para ese tipo y ámbito de operación y ser distinta de quien presentó C43. Se conserva la decisión junto con la solicitud exacta que revisó.
2. **Al aplicar.** La solicitud debe seguir vigente y la decisión debe ser aprobatoria y corresponder al subtipo. Para el alcance inicial se propone sin vencimiento automático. Retirar o sustituir una solicitud pendiente bloquea su aplicación. Queda por definir en la ficha C43 cómo se conservan las transiciones de estado, su responsable y el instante.
3. **Si se revoca un permiso.** Para una orden pendiente de aplicar, se propone bloquear una decisión cuyo aprobador perdió el permiso aplicable y remitir una nueva solicitud. La regla preserva la decisión histórica. Una aprobación ya aplicada conserva su efecto en el historial. Esta política requiere confirmar qué ocurre si el permiso se concede de nuevo y si se admiten excepciones.
4. **Al consumir.** Coordinar la aplicación por solicitud o decisión y por posición o tramo. Revalidar saldo, reservas y estado antes de confirmar. El resultado queda registrado en B30 o B44 según el tipo. Si ya se aplicó, se recupera el resultado previo.

La merma física aplica primero B44 como hecho autorizado y B30 como salida derivada en la misma confirmación. Esta cadena no habilita un ajuste directo adicional con la misma decisión. La pérdida en tránsito se aplica en B44 y consume el remanente del tramo. El importe contable se mantiene fuera de esta autorización física.

### Criterios de revisión

| Situación | Resultado esperado |
|---|---|
| Quien presentó C43 intenta decidir sobre ella. | Rechazo por separación de funciones. |
| Se retira la solicitud y llega después una confirmación de inventario. | No se registra ajuste ni pérdida. |
| Se revoca el permiso del aprobador después de que se aplicó una merma. | Se mantiene su historial y el movimiento ya confirmado. |
| Se revoca el permiso antes de aplicar, bajo la política propuesta. | La aprobación se conserva y la aplicación queda bloqueada. |
| Se intenta aplicar dos veces una autorización o usarla para una operación de otro tipo. | Una sola aplicación válida. Las incompatibles se rechazan. |

## Avance hacia la aprobación

Cuatro de las 150 tablas cuentan aquí con una revisión individual del tramo de autorizaciones. La [revisión de B24, B26 y B27](REVISION-NORMALIZACION-INVENTARIO.md) desarrolla los tipos, orígenes y cabeceras derivadas del libro. Para cada ficha que pase a aprobación se registrarán sus candidatas, determinantes, excepciones de subtipo y restricciones verificables.

La validación fue documental. No se han ejecutado pruebas en SQL Server ni PostgreSQL.
