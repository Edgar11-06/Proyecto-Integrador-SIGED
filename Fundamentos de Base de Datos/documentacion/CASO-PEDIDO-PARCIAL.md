# Pedido en línea con entrega parcial

Borrador de diseño para revisión. Los IDs A y B remiten al [inventario maestro](TABLAS.md).

## Caso de uso CU-01

**Objetivo.** Confirmar un pedido, despachar sus unidades en uno o más envíos y comunicar cuánto queda pendiente de entrega.

**Actores.** Cliente, operador de almacén y repartidor. La pasarela de pago simulada comunica el resultado de cada operación de pago.

**Precondiciones.** Para este caso, el cliente tiene una cuenta y una dirección de entrega válida. Las variantes están disponibles para el canal en línea y se puede comprobar la existencia. El almacén y el repartidor operan con permisos asignados.

**Poscondiciones.** Cada unidad despachada se vincula con su partida. Cada paquete puede consultarse junto con el estado de su envío. El pedido queda completado cuando todas las cantidades comprometidas se entregan. Si queda un remanente cancelado y hubo una entrega, el cierre conserva tanto lo entregado como lo cancelado.

### Flujo principal

1. El cliente confirma la compra. El sistema registra el pedido A33 con sus partidas A34 y conserva el destino confirmado para que una edición posterior de la libreta A02 no cambie el envío.
2. El sistema comprueba disponibilidad y reserva las cantidades por partida en A36–A37. Registra el intento de pago en A38.
3. Para esta revisión se propone que, tras confirmar la captura simulada del pago, el sistema confirme una sola venta A23 para el pedido, con sus partidas A24 y aplicaciones de pago A25. Los envíos parciales continúan a partir del mismo pedido.
4. Almacén prepara un envío B33 y asigna cantidades de las partidas a uno o más paquetes B34. Al confirmar el despacho, el sistema consume la cantidad reservada correspondiente, registra la salida B26–B27 y conserva el seguimiento B40. El resto continúa reservado según la política de vigencia que se acuerde.
5. Reparto registra en B40 el resultado del intento de entrega del paquete. En este caso la unidad de confirmación es el paquete completo. Cuando se entrega el primer paquete, el cliente puede consultar las cantidades entregadas y las pendientes.
6. Almacén y reparto repiten el despacho y la entrega del remanente. A35 registra las transiciones del pedido cuando cambia su situación global.

### Flujos alternos

| Situación | Resultado esperado |
|---|---|
| Existencia insuficiente al reservar | Informar la cantidad disponible y permitir corregir el pedido. El flujo de confirmación se detiene antes del cobro. |
| Pago rechazado | Guardar el intento en A38. Permitir reintentar mientras la reserva esté vigente. Si vence o se abandona el pedido, liberar las unidades aún reservadas conforme a RN-19. |
| Vencimiento con pago en curso | Conciliar el resultado antes de confirmar o reintentar una captura. Si se confirma una captura tardía y el pedido ya no puede surtirse, registrar una restitución simulada según el flujo financiero aprobado. |
| Intento de entrega fallido | Registrar el resultado en B40 y programar otro intento sobre el mismo paquete. La cantidad sigue despachada hasta que se confirme entrega o retorno y se resuelva su efecto en inventario. |
| Cancelación previa al despacho | Liberar las unidades reservadas que se cancelan. Si hubo captura, registrar la restitución correspondiente en A48 ligada al pago A25. |
| Cancelación después de una entrega parcial | Para el alcance inicial, exigir que ya se entregó todo lo despachado y cancelar todo el remanente que nunca salió. A35 registra el cierre terminal y se obtiene lo cancelado por partida desde lo pedido menos lo entregado. Si procede una restitución, se vincula al cierre y al pago original conforme a RN-09. Cancelar con unidades en tránsito o solo parte del remanente requiere ampliar el diseño. |

## Borrador de relaciones

| Entidades | Cardinalidad propuesta y condición |
|---|---|
| A33 pedido → A34 partida | Cada partida pertenece a un pedido. Un pedido confirmado contiene 1..N partidas. Cada partida identifica exactamente una variante A12. |
| A33 pedido → A36 reserva → A37 detalle reservado | Un pedido puede tener 0..N reservas, por ejemplo tras un vencimiento y una nueva confirmación. Cada reserva tiene un pedido y 1..N detalles. Cada detalle reserva unidades de una partida A34 en un origen de inventario asociado a B24. Debe pertenecer al mismo pedido que la cabecera A36. |
| A33 pedido → A23 venta → A24 partida vendida | Un pedido tiene 0..1 venta bajo la regla propuesta. Una venta en línea corresponde a un pedido. Una venta física puede carecer de pedido. Para este flujo, cada partida vendida en línea corresponde a una partida del mismo pedido y cada partida pedida se vende como máximo una vez. |
| A33 pedido → A38 operación de pasarela | Un pedido puede registrar 0..N operaciones, incluidos rechazos. Cada operación digital de este flujo tiene un pedido. A25 registra la aplicación del pago a la venta y conserva el vínculo con la captura aprobada correspondiente. La referencia externa debe distinguir las operaciones repetidas de una misma notificación. |
| A33 pedido → B33 envío → B34 paquete | Un pedido puede tener 0..N envíos. Cada envío digital tiene un pedido. Cada paquete pertenece a un envío. Un envío despachado contiene 1..N paquetes. |
| A34 partida ↔ B34 paquete | Relación N:M que materializa B50 con una cantidad positiva por par. La partida y el paquete deben corresponder al mismo pedido. |
| B34 paquete → B40 evento de entrega | Un paquete puede tener 0..N intentos. Cada intento corresponde a un paquete. Solo un éxito vigente contabiliza la entrega. Un evento correctivo conserva la referencia al éxito anulado. |
| B33 envío → B40 evento de traslado | Un envío puede tener 0..N eventos directos de traslado. Cada evento de traslado se vincula directamente con un envío. |

B50 materializa la asignación paquete–partida. El [diseño del despacho](DISENO-DESPACHO-CU01.md) propone cómo vincularla con la reserva A37 y la salida B27.

## Reglas verificables y escenarios

La suma de cantidades despachadas de una partida y su remanente cancelado debe ser menor o igual que la cantidad pedida. Las cantidades de paquetes en preparación deberán reservar capacidad de la partida durante la preparación concurrente o revalidarse antes de confirmar el despacho. Una FK puede garantizar la pertenencia si se diseña con las claves adecuadas. La suma entre filas requiere una regla transaccional equivalente en ambos gestores.

| Escenario de diseño | Resultado esperado |
|---|---|
| Se piden tres unidades. Se despachan y entregan dos. | Dos entregadas y una pendiente. |
| Se despacha y entrega la unidad restante. | Tres entregadas y pedido completado. |
| Tras despachar dos de tres, se intenta despachar otras dos. | Confirmación rechazada. |
| Dos operadores intentan despachar simultáneamente la última unidad. | Solo un despacho se confirma. Se registra una sola salida para esa unidad. |
| Se intenta empacar una partida de otro pedido. | Asignación rechazada. |
| Falla una entrega y luego se registra un intento exitoso. | Dos intentos registrados. Las unidades del paquete se contabilizan una vez como entregadas. |
| Se duplica una notificación de captura. | Una sola aplicación de pago y una sola venta para el pedido. |
| Se entregan dos unidades y se cancela la restante. | Dos entregadas, una cancelada, reserva restante liberada y restitución simulada si procede. |

Estos escenarios son criterios de aceptación para la revisión. Las pruebas en gestores se realizarán en la etapa de implementación.

## Insumos de Redes y Legislación

- **Redes.** Identificar los flujos cliente → tienda web, aplicación → gestor de datos, almacén → aplicación y reparto → aplicación. La confirmación simulada de pago también pasa por la aplicación. Estos flujos sirven para definir el despliegue y las reglas de comunicación entre segmentos.
- **Legislación y privacidad.** Marcar en el diccionario los datos de contacto y entrega A01–A03 y su uso en el flujo de A33 y B40, así como las referencias protegidas de A09 y A38. Almacén requiere SKU, cantidades e identificador de paquete. Reparto requiere el destino y un medio de contacto para entregar. El acceso al historial de pagos queda limitado a los roles que lo necesitan.

## Decisiones para validar

1. Confirmar el momento de registrar la venta y la regla propuesta de una venta por pedido.
2. Aplicar el ajuste de B40 y B50 al diseño. Validar los atributos de los eventos al revisar el diccionario integrado.
3. Acordar el destino histórico, la vigencia de la reserva tras el pago y el tratamiento financiero si se cancela el remanente.

## E-R del tramo pedido–paquete

```mermaid
erDiagram
    PEDIDO ||--|{ PARTIDA : contiene
    PEDIDO ||--o{ ENVIO : origina
    ENVIO ||--o{ PAQUETE : agrupa
    PARTIDA ||--o{ ASIGNACION : se_distribuye_en
    PAQUETE ||--o{ ASIGNACION : contiene
    PAQUETE o|--o{ EVENTO : tiene_eventos_de_entrega
    ENVIO o|--o{ EVENTO : tiene_eventos_de_traslado
```

El tramo representa un pedido confirmado y sus envíos en línea. Un envío despachado tiene al menos un paquete y cada paquete despachado tiene al menos una asignación B50. B40 contiene los resultados de entrega y los eventos de traslado. Cada evento referencia exactamente un envío directo o un paquete según su tipo. La cantidad entregada se obtiene del contenido del paquete y su evento exitoso.

## Fichas del tramo

Propuesta del subconjunto de atributos necesario para validar este caso. Los atributos de destino histórico, auditoría y estados completos se cerrarán en el diccionario integrado. Los identificadores usan `BIGINT` en ambos gestores y se proponen positivos. El número de partida y la cantidad usan `INTEGER` positivo en ambos. Los instantes usan `DATETIMEOFFSET(6)` en SQL Server y `TIMESTAMP(6) WITH TIME ZONE` en PostgreSQL, con UTC como convención de entrada y lectura. Los códigos de estado o resultado usan `VARCHAR(24)` con dominio cerrado por definir. Los atributos carecen de valor por defecto y son obligatorios salvo donde la ficha indique opcionalidad.

| ID y responsable asignado | Grano y atributos del tramo | PK, candidatas y FK |
|---|---|---|
| A33, integrante 1 | Un pedido digital. `id_pedido`, `id_cliente`, `creado_en`. | PK y candidata `id_pedido`. FK `id_cliente` → A01 para la modalidad con cuenta de CU-01. |
| A34, integrante 1 | Una línea numerada dentro de un pedido. `id_partida`, `id_pedido`, `numero_linea`, `id_variante`, `cantidad_pedida`. | PK `id_partida`. Candidatas `id_partida` y `(id_pedido, numero_linea)`, esta última con UNIQUE. FK a A33 y A12. CHECK de cantidades positivas. |
| B33, integrante 2 | Un envío digital. `id_envio`, `id_pedido`, `estado_envio`. | PK y candidata `id_envio`. FK a A33 obligatoria para los envíos de este caso. Los envíos de otros orígenes requieren una definición propia en el modelo integrado. |
| B34, integrante 2 | Un paquete de un envío. `id_paquete`, `id_envio`. | PK y candidata `id_paquete`. FK a B33. |
| B50, integrante 2 | Cantidad de una partida contenida en un paquete. `id`, `paquete`, `partida`, `cantidad_empacada`. | PK `id` y candidata `(paquete, partida)`. FKs a B34 y A34. CHECK `cantidad_empacada > 0`. |
| B40, integrante 2 | Un evento logístico. `id_evento`, `id_envio` y `id_paquete` opcionales según el tipo, `tipo_evento`, `ocurrido_en`, `origen`, `referencia_evento`. | PK `id_evento`. Candidata propuesta `(origen, referencia_evento)` mediante una referencia estable por evento real. FK a B33 o B34 y CHECK de exclusividad según el tipo. Máximo un evento exitoso por paquete. Los dos campos de origen usan códigos de texto obligatorios con longitud por acordar. |

### Por qué se eligieron estas claves

- El número de línea se repite entre pedidos. Su combinación con el pedido evita duplicar un renglón dentro del mismo pedido, mientras que `id_partida` da a logística una referencia estable.
- La clave candidata de la asignación permite un único total para cada par paquete–partida. Cada componente por sí solo puede repetirse. La variante se consulta en A34 y el pedido se puede consultar por ambos caminos del E-R.
- Las FK garantizan que existan paquete y partida. La coincidencia entre sus pedidos requiere una regla adicional. Se propone verificarla al guardar la asignación y preservar el vínculo al modificar los padres. Una vez confirmada la preparación, cualquier reasignación de pedido debe rechazarse o pasar por una operación explícita que revalide el conjunto.
- La referencia de origen identifica las notificaciones repetidas del mismo intento. Solo se admite un éxito vigente por paquete. El [diseño de corrección](DISENO-IMPORTE-PEDIDO.md#corrección-de-una-entrega-después-del-cierre) define cómo preservar el éxito anterior y el importe ya autorizado.

### Normalización del subconjunto

1FN. Cada campo representa un valor individual. Los paquetes y las partidas se relacionan mediante filas de asignación y cada intento se registra en su propia fila.

2FN. En A34, pedido y número de línea determinan la línea completa. En B50, paquete y partida determinan la cantidad empacada. En B40 se propone que el origen y la referencia identifiquen juntos el evento, y que ninguno de esos campos determine por sí solo atributos no clave.

3FN. B50 conserva la cantidad del par. B40 recupera el envío de un evento de entrega desde B34. El tramo no identifica dependencias transitivas entre atributos no clave bajo los granos propuestos.

FNBC. Las dependencias identificadas tienen como determinantes `id_pedido` en A33, las dos candidatas de A34, `id_envio` en B33, `id_paquete` en B34, `(id_paquete, id_partida)` en B50 y cada candidata de B40. Son superclaves bajo las reglas propuestas. La unicidad del éxito en B40 está restringida al subconjunto de eventos exitosos. La revisión depende de confirmar los granos, las referencias de origen y los atributos restantes.

### Confirmación de despacho y concurrencia

La preparación puede repartir unidades entre varios paquetes. La confirmación del despacho es el punto donde se consume inventario. Dos operadores podrían leer el mismo saldo pendiente y considerar válido su despacho por separado. Por eso se propone que el despacho y la cancelación se serialicen sobre las partidas afectadas, en un orden estable de IDs cuando haya varias.

Dentro de una transacción, se vuelve a leer el total ya despachado y el remanente cancelado y se comprueba que la nueva cantidad cabe en la partida y en la reserva vigente. En esa misma operación se confirma el envío, se consume la reserva y se registra la salida B26–B27. Las modificaciones de paquetes preparados que intervienen en un despacho deben coordinarse con su confirmación. La confirmación repetida del mismo envío conserva el resultado anterior. Con tres unidades pedidas y dos despachadas, el primer operador puede confirmar la última unidad. El segundo comprueba el saldo actualizado y su despacho se rechaza.

## Impacto en las 150 asignaciones

El ajuste conserva las 150 tablas y las 50 de Logística. Se aplicó al diseño a partir del asentimiento del usuario a continuar después de presentar la aprobación de B40 y B50 como siguiente punto.

### Criterios del ajuste en Logística

B40 evita almacenar el envío de un evento de paquete en una segunda columna. Guardar ambos identificadores en esa fila introduciría una dependencia adicional de paquete a envío. Para B50 la cantidad depende del par completo. El análisis de B40 queda condicionado a confirmar los campos que exige cada tipo de evento. Si los intentos necesitan una firma, comprobante, geolocalización, múltiples resultados u otro ciclo de vida propio, se revisará si requieren conservar una tabla separada y buscar otro ajuste de inventario.

**Ejemplo de revisión.** Para la partida 101 de tres unidades se registra `(paquete 201, partida 101, 2)` en B50. B40 registra un intento fallido y luego el intento exitoso del paquete 201. El resultado es dos unidades entregadas. La última unidad se vincula al paquete 202 y se contabiliza como entregada cuando dicho paquete tiene su propio evento exitoso.

| Prueba de aceptación | Resultado esperado |
|---|---|
| Evento de traslado con un envío válido | Aparece en el historial del envío. |
| Evento de entrega con paquete y envío capturados juntos | La regla de dominio rechaza la fila. El envío se recupera mediante el paquete. |
| Duplicar la notificación de un intento fallido | Se conserva un solo evento para ese intento y sigue disponible un intento posterior. |
| Dos confirmaciones exitosas para el mismo paquete | Solo una contabiliza la entrega. |
| Revisar historial completo de un envío | Integra eventos directos de traslado y eventos de sus paquetes, en orden temporal. |

Los escenarios de concurrencia y equivalencia siguen pendientes de ejecutar en ambos gestores.

## Secuencia transaccional para AMSI

Primera secuencia crítica del proyecto, centrada en CU-01. Se usa el caso de tres unidades y dos paquetes para precisar qué confirma cada actor. Los contenidos del paquete corresponden a B50 y los eventos de entrega a B40.

```mermaid
sequenceDiagram
    actor C as Cliente
    participant S as SIGED
    participant D as Base de datos
    participant P as Pasarela simulada
    actor A as Operador de almacén
    actor R as Repartidor

    C->>S: Confirmar pedido de tres unidades
    S->>D: Registrar pedido y comprobar disponibilidad
    alt Existencia insuficiente
        D-->>S: Indicar unidades disponibles
        S-->>C: Solicitar corrección del pedido
    else Existencia suficiente
        D-->>S: Pedido y reserva registrados
        S->>P: Solicitar captura simulada
        P-->>S: Resultado con referencia de operación
        alt Pago rechazado
            S->>D: Registrar intento rechazado
            S-->>C: Permitir reintento mientras la reserva siga vigente
        else Pago aprobado y reserva vigente
            S->>D: Registrar captura una vez y confirmar la venta propuesta
            S-->>C: Confirmar pedido
            A->>S: Preparar y confirmar paquete con dos unidades
            S->>D: Validar saldo y reserva, confirmar despacho y registrar salida
            D-->>S: Dos unidades despachadas
            R->>S: Reportar intento fallido del primer paquete
            S->>D: Registrar intento fallido
            R->>S: Confirmar entrega del primer paquete
            S->>D: Registrar un único éxito para el paquete
            C->>S: Consultar estado del pedido
            S->>D: Consultar entregas y remanente
            D-->>S: Dos entregadas y una pendiente
            S-->>C: Mostrar entrega parcial
            alt Despacho del remanente
                A->>S: Confirmar segundo paquete con una unidad
                S->>D: Validar y registrar la salida de la última unidad
                R->>S: Confirmar entrega del segundo paquete
                S->>D: Registrar éxito y completar pedido
            else Cancelación del remanente
                C->>S: Solicitar cancelación de la unidad pendiente
                S->>D: Validar saldo sin despachar y liberar la reserva
                S->>D: Registrar restitución pendiente si procede
            end
        else Captura aprobada con reserva vencida
            S->>D: Registrar resultado pendiente de conciliación
            S-->>C: Informar que la confirmación está pendiente
        end
    end
```

| Interacción | Regla que debe demostrar |
|---|---|
| Confirmar pedido y reservar | A33–A37 preservan la partida y la cantidad reservada. El cobro se solicita una vez que existe una reserva. |
| Procesar resultado de pago | A38 conserva la referencia. Repetir un resultado aprobado no crea otra venta ni otra aplicación del pago. A23–A25 registran la venta según la regla propuesta. |
| Confirmar despacho | Paquete, partidas, reserva y salida de inventario corresponden a la misma operación. Si el saldo cambió por otro despacho o por cancelación, se rechaza la confirmación sin registrar una salida adicional. |
| Registrar intentos y entrega | El intento fallido conserva evidencia. El primer éxito del paquete cuenta sus unidades como entregadas. Una notificación repetida conserva el resultado previo. |
| Cancelar la unidad restante | Se valida que siga sin despachar, se libera la reserva y se conserva el vínculo del importe a restituir con el pago original si corresponde. La confirmación de la restitución es un flujo financiero posterior. |

El [flujo web del CU-01](WEB-DESPACHOS.md) documenta las comprobaciones de despacho, intentos de entrega y cierre parcial. La implementación web usa la acción administrativa para cancelar el remanente y una confirmación posterior de posventa para simular la restitución vinculada al pago. Sigue pendiente la prueba de despacho y cancelación simultáneos.
