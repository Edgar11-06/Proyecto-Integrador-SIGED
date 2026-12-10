# Revisión para aprobar el modelo de datos de SIGED

El [cotejo posterior de Fundamentos](fundamentos/README.md) contiene el E-R completo, las fichas definitivas del esquema físico, el análisis individual de normalización y sus excepciones. Esta revisión conserva los antecedentes y las condiciones discutidas para pasar a SQL.

Base de revisión para Fundamentos de Base de Datos. El modelo comparte un inventario de 150 tablas, con 50 asignadas a cada integrante. Los diccionarios y la revisión de dependencias cubren los 150 IDs. El usuario aprobó pasar a SQL con el alcance inicial. Los [scripts estructurales](../base-datos/README.md) se prepararon con los diccionarios actuales. Este registro conserva las decisiones y comprobaciones que siguen pendientes para cerrar el diseño y validar la implementación completa.

## Evidencia disponible

| Evidencia | Alcance comprobado |
|---|---|
| [Inventario maestro](TABLAS.md) y [CSV](tablas.csv) | 150 IDs únicos distribuidos 50/50/50. |
| [E-R de integración](MODELO-ER-GLOBAL.md) | Vista de cruces y matriz de participación. Los enlaces derivados se distinguen de las FK. El diagrama detallado por módulo requiere revisar los mínimos y máximos de todos los enlaces. |
| [Comercio](DICCIONARIO-COMERCIO.md), [Logística](DICCIONARIO-LOGISTICA.md) y [Administración](DICCIONARIO-ADMINISTRACION.md) | Ficha preliminar para cada tabla con tipos, referencias, nulabilidad y restricciones propuestas. |
| Revisión de [Comercio](REVISION-NORMALIZACION-COMERCIO.md), [Logística](REVISION-NORMALIZACION-LOGISTICA.md) y [Administración](REVISION-NORMALIZACION-ADMINISTRACION.md) | Candidatas y dependencias revisadas preliminarmente por ID. Los casos condicionados requieren confirmar el alcance. |

### Comprobación de dependencias del borrador

Se cotejaron las 150 fichas con el inventario por ID y nombre. Tras incorporar la autorización de correcciones de entrega, las fichas por módulo declaran **250 referencias propuestas**. De ellas, 150 se marcan obligatorias y 100 admiten nulos en al menos una ruta. Se comprobó que el grafo no dirigido de esas referencias conecta los 150 IDs. La revisión previa pudo ordenar las 150 tablas por sus dependencias obligatorias. La corrección de entrega cambia referencias opcionales. Los campos que se vuelven obligatorios por tipo se deben revisar con secuencias de registro por caso de uso.

Las referencias opcionales sí pueden formar ciclos. Por ejemplo, A48 referencia la captura A38 y A38 referencia A48 para los intentos posteriores de restitución. El diseño prevé registrar primero la captura, luego la restitución y al final los intentos. Para la creación del esquema, se propone instalar las FK después de crear las tablas, con un orden de carga que respete el flujo. La comprobación documental no valida todavía columnas compatibles, claves de destino definitivas ni restricciones ejecutadas en los motores.

## Decisiones que cambian el esquema

| ID de decisión | Alcance inicial propuesto | Impacto si se amplía | Referencia de diseño |
|---|---|---|---|
| D01 · Venta digital | Una venta por pedido, una línea de venta por partida y SKU derivado. Permitir cerrar todo el remanente solo después de entregar lo despachado. | Reconocimiento parcial, sustitución de SKU o cancelación durante el tránsito cambian claves y requieren conservar cantidades por acto. | [Estados y cancelaciones](DISENO-ESTADOS-VENTAS-PEDIDOS.md) |
| D02 · Aplicación de pagos | Permitir varios pagos por venta. Cada captura digital puede aplicarse íntegramente una vez. A25 obtiene el medio y el importe de A38. | Repartir capturas, aceptar moneda múltiple o restituir capturas sin aplicar requiere revisar orígenes y límites. | [Captura y aplicación](DISENO-CAPTURA-APLICACION-PAGO.md) |
| D03 · Identidad y fidelización | Una cuenta interactiva por titular y perfiles separados para cliente y empleado. Una cuenta comercial puede tener un programa y conservar la afiliación al existir movimientos. | Identidades técnicas, doble perfil o varias afiliaciones requieren reglas de titularidad y vigencia diferentes. | [Cruces prioritarios](ER-CRUCES-PRIORITARIOS.md) |
| D04 · Solicitud y orden | Una partida de orden puede referenciar una sola partida de solicitud o comprar directamente. Cuando hay solicitud, se propone conservar el mismo SKU. | Consolidar o sustituir SKU exige ajustar el grano y verificar el cupo de cada solicitud. | [Cruces prioritarios](ER-CRUCES-PRIORITARIOS.md), [diccionario operativo](ER-DICCIONARIO-OPERATIVO.md) |
| D05 · Aprobación y sustitución | Una política general versionada, uno o dos niveles y umbral de demostración de 100,000 MXN antes de impuestos. Un solo sucesor directo de una orden emitida. | Políticas por ámbito o varios sucesores cambian la selección de política, deduplicación y control del remanente. El importe sigue sujeto a confirmación. | [Política de compras](DISENO-APROBACIONES-COMPRAS.md), [orden emitida](DISENO-ORDEN-EMITIDA.md) |
| D06 · Inventario | Lote obligatorio para los SKU marcados. Saldo derivado. Reversión total única para los ajustes simples habilitados. | Saldo materializado, cambios de control por lote o reversiones parciales exigen nuevas reglas de integridad y claves. | [Normalización de inventario](REVISION-NORMALIZACION-INVENTARIO.md), [ajustes y mermas](DISENO-AJUSTES-MERMAS.md) |
| D07 · Facturas y tesorería | Documentos simulados en MXN. Una obligación original por factura. Un movimiento bancario se aplica a una obligación o derecho. El vencimiento pactado proviene de B19. | Pagos agrupados, moneda extranjera o cambios posteriores de vencimiento requieren representar sus aplicaciones o actos. | [Cuentas por pagar](DISENO-CUENTAS-POR-PAGAR.md), [revisión financiera](REVISION-NORMALIZACION-FINANZAS.md) |
| D08 · Devolución y crédito | Una línea de crédito por devolución referencia un B46. C28 conserva el excedente cuando hay un derecho de recuperación confirmado. | Un crédito agrupado o una compensación con varias facturas requiere definir las asignaciones y sus límites. | [Cuentas por pagar y cobrar](DISENO-CUENTAS-POR-PAGAR.md) |
| D09 · Contabilidad | Un calendario sin solapamientos y período derivado de la fecha contable. Cada origen de C22 identifica un acto conocido. | Varios calendarios u otras fuentes de póliza cambian las referencias y las reglas de reconocimiento. | [Períodos contables](DISENO-PERIODOS-TRANSFERENCIAS.md), [E-R operativo](ER-DICCIONARIO-OPERATIVO.md) |
| D10 · Organización, logística y auditoría | C01 abarca establecimientos. Se propone una asignación de transporte al despachar, un origen por inspección y una FK operativa verificable para cada subtipo auditable definido. | Transporte multietapa, inspecciones con varios orígenes y eventos con varios registros requieren precisar su historial y grano. | [Transporte, calidad y auditoría](DISENO-TRANSPORTE-CALIDAD-AUDITORIA.md) |

La columna de alcance contiene propuestas para revisar. D02 deriva la venta digital de A25 desde la captura y separa la restitución A48 de los intentos externos A38. Falta validar los estados y el alcance para pagos aplicados. D10 propone rutas por edición, reinspecciones con historial y C42 limitado al registro de cabecera identificado por C41. Los tres diccionarios deben revisarse contra ese alcance antes de la aprobación integrada.

## Cierres concretos antes de fijar columnas y claves

| Prioridad | Decisión | Cierre verificable |
|---|---|---|
| Alta | D01–D02, venta y pagos | Fijar el precio y los descuentos acordados por partida A34 y su relación con el precio reconocido en A24. Cerrar los estados de A38 y el alcance de los intentos de restitución para pagos aplicados. Comprobar que una confirmación parcial, repetida o tardía conserve un solo efecto. |
| Alta | D04–D06, compras e inventario | Confirmar si se admite sustituir SKU, la política de aprobación y el límite de un sucesor. Definir dónde queda la referencia al remanente reemplazado. Validar el lote obligatorio, el saldo derivado y los actos habilitados para reversión. |
| Alta | D07–D09, finanzas | Fijar qué documentos y orígenes reconoce el alcance inicial de C26–C28 y C22. Confirmar cuándo se reconoce C28, las reglas de corrección y el calendario único. Documentar los orígenes excluidos antes de cerrar las rutas condicionales. |
| Media | D03, identidad y fidelización | Confirmar cuentas separadas para clientes y empleados y un programa por cuenta. Definir la referencia de la versión de aviso en A07 y la candidata protegida en A09. |
| Media | D10, operación y auditoría | Confirmar el transporte en un solo tramo, las ediciones de ruta, la reinspección por nueva sesión y la auditoría de una sola cabecera por evento. Cotejar las FK y los campos permitidos de C42. |

El [importe acordado del pedido](DISENO-IMPORTE-PEDIDO.md) define el cálculo propuesto para verificar capturas y distribuir centavos. A47 conserva el inicio del rango de devolución y A34 registra la cantidad cancelada al cerrar. La propuesta vincula la anulación B40 con una aprobación C44 y describe el tratamiento de devoluciones y reembolsos existentes. Quedan por aprobar la política monetaria, los permisos y el trámite financiero posterior a una discrepancia.

## Criterios para pasar a los scripts

1. Resolver las decisiones de la tabla anterior y cualquier supuesto abierto que cambie el grano, un atributo, una clave o una restricción. Anotar qué queda fuera del primer alcance.
2. Consolidar una especificación única de las 150 tablas. Para cada una, fijar nombres físicos, tipos y dominios equivalentes, nulabilidad, defaults, PK, candidatas, FK, cardinalidades, UNIQUE y CHECK. Consultar las fichas detalladas donde existan discrepancias.
3. Revisar los casos que aún condicionan 1FN a FNBC, incluidas las claves de negocio de cada subtipo. Verificar que el gráfico de FK propuestas sigue conectado, que cada FK tiene una clave de destino y que los vínculos obligatorios se pueden registrar en un orden válido.
4. Registrar la aprobación explícita del diseño integrado.
5. Preparar scripts separados para SQL Server y PostgreSQL. Ejecutar desde bases vacías y comprobar las 150 tablas, columnas y restricciones. Después probar integridad, concurrencia, recuperación y cambio de gestor con los escenarios acordados. Entregar los resultados efectivamente ejecutados.

Las 150 fichas y sus análisis conservan supuestos. El DDL inicial permite crear y revisar la estructura en una base nueva. El E-R detallado, el cierre de reglas de negocio y las pruebas completas siguen pendientes.
