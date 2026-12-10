# Ajustes, mermas y reversión simple de inventario

Propuesta de Fundamentos de Base de Datos para cerrar los cruces de B30, B44 y B26–B27. Complementa el [libro de inventario](DISENO-LIBRO-INVENTARIO.md) y las [autorizaciones C43–C44](DISENO-AUTORIZACION-MERMA.md). El inventario conserva sus 150 tablas.

## B30 — ajustes_inventario

Integrante asignado 2. Cada fila identifica un ajuste autorizado de una sola posición. PK propuesta `id_ajuste`, BIGINT en ambos gestores. `confirmada_en` conserva el instante. El tipo se obtiene de [C43–C44](DISENO-AUTORIZACION-MERMA.md#ampliación-propuesta-a-ajustes-apertura-y-merma-física). Los tipos físicos siguen los [dominios del módulo](DICCIONARIO-LOGISTICA.md#convenciones).

| Ruta | Referencias y datos almacenados | Posición y efecto |
|---|---|---|
| Ajuste directo | FK única a C44. | Posición y variación autorizada desde C43. |
| Ajuste por conteo | FK única a C44. | Posición desde el conteo B29 y variación autorizada desde C43. |
| Apertura | FK única a C44. | Posición y cantidad inicial desde el conteo aprobado. Solo se confirma una apertura positiva, como primer acto de la posición. |
| Merma física | FK única a B44. | Posición y unidades perdidas desde la merma confirmada. El ajuste aplica una salida. La autorización se recupera desde B44. |

Cada fila exige los campos de su ruta y deja nulos los demás, sin valores por defecto. C44 autoriza a lo sumo un ajuste en cada ruta de autorización directa bajo el alcance propuesto. Una merma física B44 origina 0..1 ajustes B30 y un ajuste de esa ruta pertenece a una sola merma. El ajuste confirmado tiene una cabecera B26 original y un tramo B27. Confirmarlos conjuntamente.

**Dependencias.** La PK determina los atributos del acto. C44 identifica el ajuste en el subconjunto propuesto de autorizaciones directas y B44 identifica el ajuste en la ruta de merma. Son candidatas simples. Los campos representan valores individuales (1FN) y las candidatas simples satisfacen 2FN. La posición y el efecto se obtienen de la autorización o la merma. La revisión preliminar de 3FN y FNBC se basa en estas dos rutas y su unicidad.

## B44 — mermas_inventario

Integrante asignado 2. Una fila registra una pérdida confirmada con autorización verificable. Se propone `id_merma` como PK BIGINT, `id_aprobacion` como FK obligatoria y UNIQUE a C44 y `confirmada_en` como instante obligatorio. Los campos carecen de valor por defecto. Cada aprobación aplicable habilita a lo sumo una merma. Varias mermas parciales pueden afectar la misma posición o tramo si cada una tiene su propia autorización.

| Ruta | Datos que conserva C43 por autorización | Efecto de la confirmación |
|---|---|---|
| Merma en almacén | FK a la posición B24, cantidad positiva y motivo. | B44 registra la pérdida. B30, B26 y B27 se confirman de forma transaccional con la resolución para aplicar una sola salida. Se valida el saldo disponible. |
| Pérdida en tránsito | FK al tramo de salida B27, cantidad positiva y motivo. | B44 consume tránsito. El saldo de la posición ya cambió al despachar. Una recuperación posterior tiene su propia entrada. |

C43 debe distinguir los dos tipos y exigir la referencia que corresponda. Se propone usar la aprobación única como identificador estable de confirmación. Se comprueba que la decisión sea aprobatoria, que siga vigente y que la cantidad quepa en la posición o tramo. Las reglas de permisos y separación de funciones siguen la propuesta de C43–C44. La clasificación y los datos de reporte en B43 se conservan en ese proceso.

**Dependencias.** `id_merma` e `id_aprobacion` determinan el instante de confirmación y el acto completo. El subtipo, la posición o el tramo, la cantidad y el motivo se obtienen desde C44 → C43. Los campos son individuales y las candidatas simples. Las dependencias identificadas tienen como determinantes las candidatas, lo que sustenta la revisión preliminar de 1FN a FNBC. La aprobación individual, los subtipos y su autorización requieren validación.

## Cabecera derivada de reversión en B27

En una reversión simple, B26 conserva una FK única al movimiento B26 original. Cada tramo inverso conserva una FK única al tramo B27 original. Como el alcance admite una sola reversión total por movimiento, desde el tramo original se obtiene la cabecera original y luego su única reversión. Se propone dejar nulos en B27 inverso la cabecera directa, la posición y la cantidad. La contabilización exige que la cabecera inversa exista y que se creen en la misma transacción todos sus tramos, con el efecto contrario.

Guardar también la cabecera en la fila inversa obligaría a comprobar un dato derivable. Al consultar el libro, la cabecera, posición y cantidad se obtienen por el recorrido de origen. La comprobación transaccional evita que un tramo inverso quede sin cabecera efectiva. El movimiento original debe pertenecer a un tipo habilitado y queda protegido mientras se derive su reversión. Se excluye revertir una reversión por esta ruta. Si se autorizan reversiones parciales o varios actos por movimiento, se debe revisar la dependencia antes de reutilizar este diseño.

## Escenarios de revisión

| Escenario | Resultado esperado |
|---|---|
| Se confirma dos veces la misma merma física aprobada de dos unidades. | Una merma B44, un ajuste B30 y una sola salida de dos. |
| Se confirma una pérdida en tránsito. | Consume el tránsito de ese tramo. No se crea un ajuste de almacén. |
| Se intenta abrir una posición que ya tiene un movimiento. | Se rechaza la apertura. |
| Se intenta confirmar una reversión con faltantes o tramos de otro movimiento. | Se rechaza la confirmación completa. |
| Se solicita una reversión cuando el ajuste original ya fue revertido. | La referencia recupera el resultado previo o rechaza una segunda reversión. |

Verificación documental. Los tipos habilitados, las autorizaciones y las reglas de simultaneidad requieren validación funcional. La ejecución en SQL Server y PostgreSQL queda pendiente.
