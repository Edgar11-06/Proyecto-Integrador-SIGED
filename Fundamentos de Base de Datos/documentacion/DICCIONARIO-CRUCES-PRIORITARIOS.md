# Diccionario de los cruces prioritarios

Fichas parciales para revisión de Fundamentos de Base de Datos. Desarrollan los [cinco cruces del E-R global](ER-CRUCES-PRIORITARIOS.md). Los campos corresponden a estos cruces. La aprobación requiere cotejarlos con los demás procesos que usan cada tabla.

## Convenciones de tipos

| Dominio | SQL Server | PostgreSQL | Restricción propuesta |
|---|---|---|---|
| Identificador | BIGINT | BIGINT | Entero positivo. Generación pendiente. |
| Ordinal o cantidad de unidades | INTEGER | INTEGER | Entero positivo, salvo donde se indique otro dominio. |
| Instante UTC | DATETIMEOFFSET(6) | TIMESTAMP(6) WITH TIME ZONE | Registrar y consultar en UTC. |
| Código de negocio | VARCHAR(40) | VARCHAR(40) | Definir alfabeto y comparación equivalentes antes de aplicar UNIQUE. |
| Texto breve | NVARCHAR(200) | VARCHAR(200) | Acordar cómo aplicar el mismo límite Unicode. |

Los atributos listados son obligatorios y carecen de valor por defecto, salvo los marcados como opcionales. Las candidatas propuestas requieren comprobarse con datos y reglas del caso. Las referencias opcionales con unicidad se verificarán por subconjunto en ambos gestores.

## Identidad y establecimientos

### C31 — usuarios

Asignación 3. Identidad de acceso. `id_usuario` es la PK. Para este tramo, `id_cliente` y `id_empleado` son identificadores opcionales con FK a A01 y C11. Cada uno es único en su subconjunto con valor. Un cliente o empleado puede carecer de cuenta. La propuesta de cuentas interactivas separadas exige exactamente uno de los dos vínculos. Queda por acordar si se incluyen identidades técnicas o cuentas con doble contexto. La [ficha de autenticación](CASO-AUTENTICACION.md) describe los atributos de credenciales a desarrollar.

Los campos de titularidad son individuales y las claves de sus subconjuntos son simples (1FN y 2FN). La PK y, según el subtipo, la referencia única al titular determinan la cuenta. Los datos del cliente y empleado se consultan desde su origen. La justificación de 3FN y FNBC global deberá incluir el identificador de inicio de sesión y las reglas definitivas de identidad.

### C01 — sucursales

Asignación 3. Establecimiento corporativo, sujeto a confirmar que el alcance incluya tiendas, centros de distribución y oficinas. `id_establecimiento` es la PK. `codigo_establecimiento` es candidato UNIQUE. `nombre` es texto breve y `tipo_establecimiento` es código de dominio cerrado cuando se confirme la clasificación. Un establecimiento puede tener 0..N almacenes B21. La habilitación para POS se valida con los tipos permitidos cuando A21 referencia el establecimiento.

Los atributos son individuales (1FN). Ambas candidatas son simples y determinan nombre y tipo (2FN). Varios establecimientos pueden compartir nombre o tipo, y el tipo no fija el nombre. Bajo el grano propuesto no se identifican otros determinantes (3FN y FNBC preliminares).

### B21 — almacenes

Asignación 2. Almacén de un establecimiento. `id_almacen` es la PK. `id_establecimiento` es FK obligatoria a C01. `codigo_almacen` es código de negocio y `nombre` es texto breve. Se propone UNIQUE para `(id_establecimiento, codigo_almacen)`. Cada almacén tiene un establecimiento y puede tener 0..N zonas B22.

Los datos describen un almacén y tienen valores individuales (1FN). El código puede repetirse entre establecimientos y un establecimiento puede tener varios almacenes. El par determina el almacén completo (2FN). La denominación y el tipo de establecimiento se obtienen desde C01. La revisión preliminar no identifica dependencias con determinante distinto de una candidata (3FN y FNBC), bajo la regla de código local propuesta.

## Cuenta comercial y movimientos de puntos

### A06 — cuentas_cliente

Asignación 1. Una cuenta comercial por cliente en el alcance propuesto. `id_cuenta_comercial` es PK y `id_cliente` es FK a A01 y UNIQUE. `id_programa` es identificador opcional y FK a A49. `afiliada_en` es instante opcional y se exige exactamente cuando existe programa. Una cuenta tiene 0..1 programas y un programa puede reunir 0..N cuentas. Se debe confirmar si A06 puede existir antes de la afiliación y si se permiten bajas o cambios con historial.

Los atributos son individuales y ambas candidatas son simples (1FN y 2FN). La cuenta o el cliente determinan su afiliación. Un programa abarca distintas fechas de afiliación. No se identificaron dependencias transitivas dentro del tramo (3FN y FNBC preliminares). Si se acuerdan varias afiliaciones por cuenta, esta demostración se revisa junto con el grano.

### A50 — movimientos_puntos

Asignación 1. Un acto de acumulación, canje o ajuste de puntos. `id_movimiento_puntos` es PK. `id_cuenta_comercial` es FK obligatoria a A06. `tipo_movimiento` es código con dominio pendiente. `variacion_puntos` es INTEGER en ambos motores, distinta de cero y con signo compatible con el tipo, y `confirmado_en` es instante. Se propone `referencia_acto` como código UNIQUE para deduplicar confirmaciones. Cada cuenta puede tener 0..N movimientos y debe estar afiliada cuando se confirma el acto. Las FK de origen por tipo se precisarán al especificar promociones y posventa.

Un movimiento tiene una sola variación (1FN). Ambas candidatas propuestas son simples (2FN). Cada candidata determina los datos del acto. El programa se obtiene desde A06, cuya afiliación histórica se protege cuando ya existen movimientos. El saldo se calcula con los movimientos confirmados. Así se evitan dependencias redundantes en esta ficha (3FN y FNBC preliminares). Los canjes concurrentes verifican el saldo dentro de la confirmación.

## Solicitud y partida de compra

### B12 — detalles_solicitud_compra

Asignación 2. Una línea solicitada de mercancía. `id_partida_solicitud` es PK. `id_solicitud` e `id_variante` son FKs obligatorias a B11 y A12. `numero_linea` es ordinal y forma una candidata UNIQUE con `id_solicitud`. `cantidad_solicitada` es cantidad positiva. Se revisará dónde se registra la cantidad autorizada cuando difiere de la solicitada. Cada línea puede originar 0..N partidas B14.

Los atributos describen una línea y tienen valores individuales (1FN). El ordinal se repite entre solicitudes y la solicitud puede tener varias líneas (2FN). Cada candidata determina variante y cantidad. Repetir un SKU en distintas líneas no fija los valores de una línea (3FN y FNBC preliminares). Si se acuerda una sola línea por SKU, revisar esa candidata adicional.

### B14 — ampliación del cruce con B12

Asignación 2. La [ficha B14](ER-DICCIONARIO-OPERATIVO.md#b14--detalles_orden_compra) conserva PK y candidata por revisión y ordinal. Se propone agregar `id_partida_solicitud` como identificador opcional y FK a B12. Representa una sola línea solicitada por partida de orden en el primer alcance. Varias partidas de orden válidas pueden repartir el cupo de una solicitud.

Si `id_partida_solicitud` determina obligatoriamente la variante en todas las líneas que lo referencian, conviene evitar duplicar esa variante en el subconjunto. Para revisión se propone una ruta con variante derivada de B12 y otra con FK directa a A12 para compra sin solicitud. Deben ser excluyentes. La alternativa de conservar la variante pactada en B14 requiere definir si representa un hecho distinto, por ejemplo si se permite una sustitución autorizada de SKU. La FNBC de este tramo se mantiene abierta hasta elegir la regla. El cupo por solicitud se comprueba al emitir y toma en cuenta las revisiones sustituidas y lo ya recibido.

## Incidentes y evidencias

### C47 — incidentes_seguridad

Asignación 3. Caso de seguridad registrado. `id_incidente` es PK. `referencia_incidente` es código UNIQUE, `id_reportante` es FK a C31 para incidentes reportados por un usuario, `abierto_en` es instante y `estado_incidente` es código de dominio por definir. Se propone un reportante obligatorio en este flujo. Los casos detectados automáticamente requieren otra regla de autoría. Un incidente puede tener 0..N eventos C41 y 0..N acciones C48.

Los valores son individuales y las candidatas son simples (1FN y 2FN). Ningún estado, usuario o instante identifica por sí solo el caso. Cada candidata determina los datos del incidente y no se identifican dependencias transitivas en el tramo (3FN y FNBC preliminares).

### C41 — eventos_auditoria

Asignación 3. Hecho auditable. `id_evento` es PK, `ocurrido_en` es instante y `tipo_evento` es código. `id_actor` es FK opcional a C31 cuando se identifica al usuario. `id_incidente` es FK opcional a C47 cuando el evento pertenece al contexto de un incidente. Para el subtipo que asocia evidencia previa se propone `id_evento_evidencia`, FK opcional a C41 y obligatoria en dicho subtipo, junto con la referencia al incidente. La evidencia debe existir, anteceder a la asociación y mantenerse inalterada. Un evento previo puede ser identificado por varios actos de asociación si se aprueba ese alcance. Queda por decidir si se admite repetir el mismo par incidente–evidencia.

Cada campo contiene una referencia o valor individual (1FN). La candidata general identificada es simple (2FN). El evento determina sus atributos. El estado del incidente y el contenido de la evidencia se consultan desde sus entidades. La revisión de 3FN y FNBC debe incorporar las claves de negocio de asociación y los demás tipos de evento.

## Criterios de validación

| Cruce | Comprobación prevista |
|---|---|
| C31–A01/C11 | Rechazar titular repetido en su subtipo y una cuenta interactiva con las dos referencias bajo la exclusividad propuesta. |
| C01–B21 | Rechazar un almacén sin establecimiento y admitir oficina con cero almacenes. |
| A06–A50 | Rechazar movimiento para una cuenta sin afiliación y comprobar que dos canjes no consuman los mismos puntos. |
| B12–B14 | Admitir seis y cuatro unidades contra una solicitud de diez. Rechazar exceso o revisar sustitución de SKU si se propone. |
| C47–C41 | Asociar evidencia anterior sin editarla y preservar la asociación al cerrar el incidente. |

La revisión es documental. El catálogo de identidades, los tipos de establecimiento, las vigencias de fidelización, la variante de origen y los tipos de evento requieren validación funcional. Las pruebas en ambos gestores se harán después de aprobar el diseño.
