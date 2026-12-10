# E-R global — Cardinalidades de los cruces prioritarios

Propuestas para revisar el [modelo integrado](MODELO-ER-GLOBAL.md). Las cardinalidades describen un alcance inicial. Las claves foráneas aquí indicadas son de diseño. Las reglas que requieren un cambio de propósito o una ampliación del inventario se evaluarán antes de aplicarlas.

## 1. Identidad de clientes y empleados

| Desde | Hacia | Cardinalidad propuesta |
|---|---|---|
| C31 usuario | A01 cliente | Un usuario identifica 0..1 clientes. Un cliente puede tener 0..1 usuarios. El cero permite clientes sin cuenta digital. |
| C31 usuario | C11 empleado | Un usuario identifica 0..1 empleados. Un empleado puede tener 0..1 usuarios. El cero permite empleados sin acceso al sistema. |

Propuesta de FK: `C31.id_cliente → A01` y `C31.id_empleado → C11`, opcionales y únicas cuando tienen valor. Para el alcance inicial, una cuenta interactiva tiene un titular de esos dos tipos. El modelo debe confirmar si quien también es cliente usa dos cuentas, o si se admite vincular una cuenta a ambos perfiles separando sus contextos de autorización. Se propone empezar con cuentas separadas y exclusividad entre las dos referencias. Una cuenta inactiva conserva su titularidad histórica. Las identidades técnicas necesitan una política propia si se incluyen. C34 sigue asignando roles a C31.

**Verificación prevista.** Un cliente con cuenta duplicada se rechaza. Una cuenta comercial carece de permisos internos salvo que la política de autorización los conceda por su canal previsto. Revocar una cuenta no borra el historial comercial o laboral.

## 2. Establecimientos y almacenes

Cada B21 almacén pertenece a exactamente un C01 establecimiento mediante FK obligatoria. Un C01 puede albergar 0..N almacenes. Se propone que C01 abarque tienda, centro de distribución u oficina. Las zonas B22 y ubicaciones B23 dependen del almacén. Las restricciones específicas de cada tipo se deben acordar. Por ejemplo, una terminal A21 debe operar en un establecimiento habilitado para venta física, mientras que un centro de distribución puede tener almacenes sin terminal.

**Verificación prevista.** Crear un almacén sin establecimiento se rechaza. Una oficina puede existir con cero almacenes. Los vínculos y reglas específicos de un tipo se validan además de la FK.

## 3. Afiliación a fidelización

Se propone modelar en A06 una cuenta comercial por cliente con afiliación opcional para un **solo programa vigente por cuenta durante el alcance inicial**. Una cuenta A06 tiene un cliente A01. Un cliente puede tener 0..1 cuentas comerciales y A06 puede tener 0..1 programas A49. Un programa puede agrupar 0..N cuentas. Si A06 guarda una afiliación, se propone conservar la fecha de alta y evitar reasignar la cuenta a otro programa cuando existan puntos. Cada A50 registra un movimiento de una cuenta afiliada y conserva su procedencia. Una cuenta puede tener 0..N movimientos.

FK propuestas: A06 → A01, A06 → A49 opcional, y A50 → A06. Se propone unicidad del cliente en A06 si se confirma una sola cuenta comercial por cliente. El programa se consulta desde A06. La FK por sí sola permite una cuenta sin afiliación, por lo que registrar A50 exige comprobar que la cuenta esté afiliada y que el acto sea válido. Queda por confirmar si se requiere afiliación simultánea, cambio de programa, vigencias múltiples o transferencias de puntos. Si se necesita ese historial, se revisará el grano de A06 o la necesidad de una relación específica.

**Verificación prevista.** Se rechaza un movimiento para una cuenta sin programa. Un canje concurrente valida el saldo antes de confirmar. Cambiar de programa con movimientos previos pasa por una política explícita que conserve su procedencia.

## 4. Solicitudes y órdenes de compra

Para el primer alcance se propone que **una partida B14 identifique 0..1 partidas de solicitud B12**. Cero permite una compra iniciada directamente cuando se autorice. Una partida B12 puede dividirse entre 0..N partidas B14. La FK propuesta es `B14.id_partida_solicitud → B12`. El alcance permite dividir una solicitud entre órdenes, con seguimiento de cantidades, y deja la consolidación de varias solicitudes en un mismo renglón para aprobación futura.

Al emitir una revisión se comprueba que el SKU sea compatible, que la solicitud esté habilitada y que el total asignado en revisiones emitidas vigentes no supere lo autorizado. Para una orden sustituida, contar las unidades ya aceptadas y el remanente comprometido aún vigente. El remanente cerrado deja de consumir cupo. La sustitución conserva la trazabilidad original y su nueva imputación se revalida. Los borradores no consumen cupo bajo esta propuesta. Si la solicitud debe reservar cantidades antes de emitir, se requiere otra regla de compromiso.

**Verificación prevista.** Una solicitud autorizada por diez puede dividirse en órdenes de seis y cuatro. Una segunda emisión por cinco se rechaza si ya se comprometieron seis. Una revisión anterior de la misma orden se contabiliza según su vigencia y sus recepciones, evitando contar el remanente sustituido dos veces.

## 5. Incidentes y auditoría

Cada C41 evento de auditoría puede vincularse a 0..1 incidentes C47, y un incidente puede reunir 0..N eventos. Se propone FK opcional `C41.id_incidente → C47` en el flujo que genera eventos en el contexto de un incidente ya abierto. C42 conserva los cambios de datos asociados con su evento C41. C48 registra acciones correctivas y cada acción se vincula a un incidente.

Si un evento anterior abre un incidente, el alcance inicial puede revisarse para conservar evidencias previas. Se propone no modificar una fila de auditoría publicada para añadir el vínculo. Se puede registrar un nuevo evento de asociación con FK al incidente y, si se aprueba ese subtipo, una FK a C41 para identificar el evento anterior. Si varios incidentes necesitan compartir de forma directa una misma evidencia, se debe especificar la relación N:M y evaluar el impacto en las tablas. La evidencia histórica se conserva al cerrar el incidente.

**Verificación prevista.** Un evento de auditoría rutinario puede existir sin incidente. Un incidente con varias acciones conserva sus eventos. Asociar una evidencia posterior o previa no cambia el contenido del evento que la originó.

## Qué pasa al diccionario

| Cruce | Primera revisión de integridad y dependencias |
|---|---|
| C31 → A01/C11 | Unicidad condicional, exclusividad para cuentas interactivas y ausencia de duplicación de atributos del titular. |
| B21 → C01 | FK obligatoria. Revisar las restricciones de tipo y los vínculos de sucursal para A21. |
| A50 → A06 → A49 | El programa se recupera desde la cuenta. Proteger la afiliación histórica antes de permitir cambios. |
| B14 → B12 | Verificar SKU, cantidad asignada y revisiones vigentes al emitir. Revisar si almacenar variante en ambos registros representa un hecho pactado distinto o una dependencia derivable. |
| C41 → C47 | FK opcional y preservación de eventos publicados. Definir el evento de asociación si se necesita evidencia anterior. |

El alcance inicial preserva las 150 tablas. La multi-afiliación, la consolidación de solicitudes y las evidencias compartidas entre incidentes quedan como decisiones funcionales. La verificación de esta etapa es documental. Las pruebas en SQL Server y PostgreSQL siguen pendientes.

El [diccionario de cruces prioritarios](DICCIONARIO-CRUCES-PRIORITARIOS.md) desarrolla atributos, tipos, claves y dependencias para estos cinco vínculos.
