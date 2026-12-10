# Borrador relacional de caja, compras y pólizas

Propuestas de Fundamentos de Base de Datos para los [casos CU-08, CU-12 y CU-20](AMSI-CASOS-OPERATIVOS.md). Los nombres de atributos son de diseño. Se reutilizan las tablas del inventario vigente.

## CU-08 — Venta en caja y salida de inventario

| Relación | Clave y restricción propuestas |
|---|---|
| A21 terminal → A22 sesión | A22 tiene PK `id_sesion_caja` y FK obligatoria a A21. Proponer como máximo una sesión abierta por terminal, con unicidad condicionada al estado abierto. Si se acuerdan cajas compartidas o turnos simultáneos, reevaluar esta restricción. |
| A22 sesión → A23 venta | Una sesión puede tener 0..N ventas. Cada venta POS requiere una sesión. La venta en línea se vincula a su pedido según CU-01. La terminal de una venta POS se obtiene desde A22. |
| A23 venta → A24 partida | A24 tiene PK `id_partida_venta` y candidata `(id_venta, numero_linea)` con UNIQUE. FK a A23 y A12. La cantidad es positiva y la venta confirmada requiere al menos una partida. |
| A23 venta → A25 aplicación de pago | A25 tiene FK a la venta y a A26. Una referencia estable de confirmación permite reconocer repeticiones. La suma de aplicaciones válidas debe igualar el total que se cobra. En efectivo se aplica el importe neto después del cambio. |
| A23 venta POS → B26 salida | B26 tiene FK a A23 para la salida original de caja. La unicidad condicionada limita esa salida a una por venta POS. Las correcciones quedan como movimientos propios. |
| A24 partida y B24 posición → B27 tramo POS | B27 referencia A24 y B24. El par partida–posición identifica un único tramo original de esa combinación. Una partida puede surtirse desde varias posiciones. Para el tramo original POS, la cabecera B26 se obtiene desde la venta de A24. |

Derivar B26 para las líneas POS evita guardar una cabecera que ya se obtiene desde A24 → A23. La propuesta añade al [libro de inventario](DISENO-LIBRO-INVENTARIO.md) una ruta POS por revisar, con `id_partida_venta` e `id_posicion`. La variante de la posición debe coincidir con la partida y la suma de tramos debe igualar lo vendido. En la confirmación se comprueban conjuntamente la sesión abierta, los pagos aplicados, las posiciones disponibles y la inexistencia de una confirmación anterior. El cierre de caja se coordina con la confirmación de venta. Si existe un cobro simulado previo que no se puede aplicar, se conserva como pendiente de conciliación.

## CU-12 — Revisión de orden y decisión de aprobación

Se propone que **una fila B13 identifique una revisión de la orden**. Una orden lógica usa un folio estable y un número de revisión ascendente. Preparar otra revisión crea una cabecera B13 y nuevas partidas B14. Se propone congelar la revisión cuando se somete a aprobación. Una orden ya emitida sigue su política de modificación o cancelación, pendiente de definir.

| Relación | Clave y restricción propuestas |
|---|---|
| B13 revisión | PK `id_revision_orden` y candidata `(folio_orden, numero_revision)` con UNIQUE y número positivo. El folio se propone único dentro del proyecto como identificador de orden lógica. |
| B13 revisión → B14 partida | FK obligatoria a la revisión. Candidata `(id_revision_orden, numero_linea)`. Cantidad positiva y costo unitario no negativo, con moneda y precisión por acordar. |
| B13 revisión → B15 decisión | FK obligatoria a la revisión y FK del aprobador a C31. Se conserva decisión, instante y nivel si el proceso es multinivel. La clave de negocio de decisiones y la relación con C43–C44 quedan pendientes de la política de aprobación. |
| B13 revisión emitida → B16 recepción | B16 referencia la revisión emitida. B17 referencia la partida B14 de esa misma revisión. La confirmación rechaza referencias a borradores o a partidas de otra revisión. |

Si se cambia la cantidad después de aprobar la revisión 1, los cambios se plasman en la revisión 2. Las decisiones B15 de la primera siguen vinculadas a las condiciones que se revisaron. Para emitir se comprueban el estado y las aprobaciones vigentes de la revisión exacta. La propuesta inicial admite una sola revisión emitida por folio y requiere acordar primero cómo se reemplaza formalmente una orden ya emitida. Unicidad por folio emitido y transición de estados requieren verificaciones separadas.

## CU-20 — Póliza balanceada y origen verificable

| Relación | Clave y restricción propuestas |
|---|---|
| C24 período → C22 póliza | Cada póliza referencia un período. La fecha contable debe caer dentro de ese período y la contabilización exige que siga abierto. |
| C22 póliza → C23 movimiento → C21 cuenta | C23 tiene PK `id_movimiento_poliza` y candidata `(id_poliza, numero_linea)`. FKs obligatorias a C22 y C21. Se propone un lado obligatorio con dominio cargo o abono y un importe decimal positivo. La moneda y escala se acordarán para el modelo contable. |
| Operación origen → C22 póliza | Para el primer tramo se proponen FK explícitas a A23 para reconocimiento de venta, B19 para factura de proveedor y C22 para reversión de otra póliza. Un discriminador exige exactamente la FK correspondiente al tipo, o cero para un asiento manual que conserve justificación. Cada nueva familia debe definir su origen verificable. |

Las FK garantizan que exista el origen. La unicidad se debe fijar por acto contable. Para el primer tramo se propone un reconocimiento original por venta y otro por factura. Una reversión identifica su póliza original y queda separada del reconocimiento. Liquidaciones, ajustes y correcciones futuras requieren su propia regla de unicidad. Una referencia genérica de tipo e ID sin FK dejaría sin verificar si la operación de origen existe.

Al contabilizar se verifica que el período siga abierto, que las cuentas estén habilitadas, que existan al menos dos movimientos y que el total de cargos iguale el de abonos. El balance entre filas y la coordinación con el cierre del período deben quedar dentro de la misma transacción. Tras confirmar se protege el contenido de la póliza y se conserva un acto separado para cualquier reversión.

## Qué se puede exigir por fila y qué se verifica al confirmar

| Control | Forma propuesta | Escenario de revisión |
|---|---|---|
| Referencias válidas y cantidades o importes positivos | PK, UNIQUE, FK y CHECK de fila. Las unicidades por estado o tipo se revisarán con mecanismos equivalentes en cada gestor. | Caen referencias inexistentes y cantidades inválidas. |
| Una sola salida POS y vínculo con el SKU correcto | Unicidad del origen en B26, verificación de variante, saldo y totales dentro de la transacción de venta. | Un reintento conserva la salida previa y la posición de otro SKU se rechaza. |
| Emisión de la revisión que efectivamente se aprobó | FK de B15 a la revisión y verificación de estado bajo el mismo control que la emisión. | La revisión 1 aprobada no habilita emitir la revisión 2. |
| Balance y período de una póliza | Validación agregada y coordinación con el cierre de período al confirmar. | Cargos por 1,000 y abonos por 999.99 dejan el borrador pendiente. |

En este subconjunto, los números de línea identifican una fila solo junto con su cabecera. Se propone recuperar la terminal de A22, la cabecera POS de la venta y la orden de compra desde su revisión. Las dependencias funcionales se revisarán con las fichas completas, incluidas las candidatas que se apliquen solo a un subconjunto. Los escenarios se revisaron documentalmente. Las decisiones de diseño y las pruebas en SQL Server y PostgreSQL siguen pendientes.
