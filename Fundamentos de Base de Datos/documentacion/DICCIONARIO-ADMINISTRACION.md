# Diccionario preliminar de Administración — C01–C50

Asignación documental: integrante 3. Reúne propósitos, atributos, nulabilidad, claves y restricciones de las 50 tablas. El grano y las reglas se mantienen como propuestas hasta revisarlos con los casos de AMSI y los otros módulos.

## Convenciones

Todas las fichas C01–C50 incluyen los siete [atributos comunes de auditoría y baja lógica](AUDITORIA-TRANSVERSAL.md), además de los campos particulares que se enumeran en cada fila.

Se usan los [dominios de Comercio](DICCIONARIO-COMERCIO.md#lectura-de-los-atributos), con `dt` para DATE y `h` para TIME(0), sin zona horaria, en ambos gestores. Cada ficha propone PK técnica del dominio identificador. `UK` señala una unicidad candidata y `f<ID>` una FK. Los campos sin `?` se proponen obligatorios y sin valor por defecto. Una FK obligatoria identifica un solo padre, y una opcional identifica cero o uno. El padre admite 0..N hijos salvo unicidad u otra regla indicada. Cuando una referencia aplica por subtipo, se exige en ese subconjunto. Los datos personales y financieros se manejarán con datos ficticios durante las pruebas.

## Fichas por submódulo

### Organización empresarial

| ID y tabla | Propósito | Atributos además de la PK | Candidatas y controles |
|---|---|---|---|
| C01 `sucursales` | Identifica un establecimiento | `codigo:c40`, `nombre:t160`, `tipo:c24` | UK código. Confirmar tiendas, centros de distribución y oficinas. |
| C02 `departamentos_organizacionales` | Identifica un departamento organizacional | `codigo:c40`, `nombre:t120` | UK código. Un departamento puede tener varias áreas C03. |
| C03 `areas_sucursal` | Representa un área de un establecimiento | `establecimiento:fC01`, `departamento:fC02`, `codigo:c40`, `nombre:t120` | UK(establecimiento,codigo). Revisar si cada departamento puede tener varias áreas en un establecimiento. |
| C04 `puestos_trabajo` | Define un puesto de trabajo | `codigo:c40`, `nombre:t120`, `descripcion:t250?` | UK código. Puesto 0..N asignaciones. |
| C05 `asignaciones_puesto` | Conserva una asignación histórica de puesto | `empleado:fC11`, `puesto:fC04`, `area:fC03`, `desde:dt`, `hasta:dt?` | UK(empleado,puesto,area,desde). Fin posterior al inicio. Definir simultaneidad. |
| C06 `horarios_sucursal` | Registra un intervalo de horario operativo | `establecimiento:fC01`, `dia_semana:n`, `ordinal:n`, `abre:h`, `cierra:h` | UK(establecimiento,dia_semana,ordinal). Día 1 a 7. Definir tramos nocturnos y solapamientos. |
| C07 `calendarios_operativos` | Registra una excepción de calendario operativo | `establecimiento:fC01`, `fecha:dt`, `tipo:c24`, `motivo:t160?` | UK(establecimiento,fecha) si existe una sola excepción diaria. Precisar prevalencia sobre C06. |
| C08 `centros_costo` | Identifica un centro de costo | `codigo:c40`, `nombre:t120`, `activo:bool` | UK código. Un centro puede tener varias asignaciones. |
| C09 `asignaciones_centro_costo` | Asigna un centro de costo a un área | `centro:fC08`, `area:fC03`, `desde:dt`, `hasta:dt?` | UK(centro,area,desde). Validar vigencia y política de asignaciones simultáneas. |
| C10 `activos_sucursal` | Identifica un activo adscrito a un establecimiento | `establecimiento:fC01`, `codigo:c40`, `nombre:t160`, `alta_el:dt`, `baja_el:dt?` | UK código patrimonial. Baja posterior al alta. Definir si se conserva historial de traslados y asociación con vehículos. |

### Recursos humanos

| ID y tabla | Propósito | Atributos además de la PK | Candidatas y controles |
|---|---|---|---|
| C11 `empleados` | Identifica a una persona empleada | `numero_empleado:c40`, `nombre:t160`, `alta_el:dt`, `baja_el:dt?` | UK número. Validar fechas. Los datos laborales se consultan desde sus registros de origen. |
| C12 `contratos_laborales` | Registra un contrato laboral | `empleado:fC11`, `folio:c40`, `tipo:c24`, `inicio:dt`, `fin:dt?` | UK folio. Validar intervalo y compatibilidad de contratos concurrentes. |
| C13 `turnos_empleado` | Identifica un turno asignado | `empleado:fC11`, `area:fC03`, `inicio:ts`, `fin:ts` | UK(empleado,inicio) si se admite un turno por inicio. Fin posterior. Revisar solapamientos. |
| C14 `asistencias` | Registra un evento de asistencia | `turno:fC13`, `tipo:c24`, `ocurrido_en:ts`, `referencia:c64` | UK referencia si es global. Se obtiene empleado desde el turno. Definir manejo de eventos sin turno previsto. |
| C15 `ausencias` | Registra una ausencia laboral | `empleado:fC11`, `desde:dt`, `hasta_exclusiva:dt`, `tipo:c24` | Fin posterior al inicio. Definir deduplicación, concurrencia y vínculo con turnos cuando aplique. |
| C16 `solicitudes_vacaciones` | Identifica una solicitud de vacaciones | `empleado:fC11`, `folio:c40`, `desde:dt`, `hasta_exclusiva:dt`, `estado:c24` | UK folio. Fin posterior. Validar saldo y solapamientos al autorizar. |
| C17 `periodos_nomina` | Identifica un período de nómina | `codigo:c40`, `inicio:dt`, `fin_exclusivo:dt`, `estado:c24` | UK código. Fin posterior. Definir calendario, frecuencia y solapamientos. |
| C18 `recibos_nomina` | Registra un recibo de nómina | `empleado:fC11`, `periodo:fC17`, `folio:c40`, `emitido_en:ts?` | UK folio. Revisar UK(empleado,periodo) si se emite un único recibo original. Correcciones por definir. |
| C19 `conceptos_nomina` | Define un concepto de nómina | `codigo:c40`, `descripcion:t120`, `tipo:c24` | UK código. Dominio de percepción y deducción. Evaluar clasificación académica por atributos finales. |
| C20 `detalles_recibo_nomina` | Registra un importe por concepto en el recibo | `recibo:fC18`, `numero_linea:n`, `concepto:fC19`, `importe:m2` | UK(recibo,numero_linea). Importe positivo. El signo del efecto se obtiene según la regla del concepto. |

### Finanzas y contabilidad

| ID y tabla | Propósito | Atributos además de la PK | Candidatas y controles |
|---|---|---|---|
| C21 `cuentas_contables` | Identifica una cuenta del plan contable | `codigo:c40`, `nombre:t120`, `padre:fC21?`, `activa:bool` | UK código. Prohibir ciclos y autorizar movimientos solo en cuentas habilitadas. |
| C22 `polizas_contables` | Identifica una póliza y su origen | `folio:c40`, `fecha_contable:dt`, `tipo:c24`, `concepto:t250`, `venta:fA23?`, `factura:fB19?`, `poliza_original:fC22?`, `estado:c24` | UK folio. Origen según tipo. Período derivado de la fecha en el calendario único propuesto. Merma y recuperación se revisan como tipos adicionales. |
| C23 `movimientos_poliza` | Registra un cargo o abono de una póliza | `poliza:fC22`, `numero_linea:n`, `cuenta:fC21`, `lado:c1`, `importe:m4` | UK(poliza,numero_linea). Lado C/A e importe positivo. Balance agregado al confirmar. |
| C24 `periodos_contables` | Define un período contable | `fecha_inicio:dt`, `fecha_fin_exclusiva:dt`, `estado:c1` | UK de inicio y fin bajo calendario único sin solapamientos. Inicio anterior a fin. Estado A/C. |
| C25 `cuentas_bancarias_empresa` | Identifica una cuenta bancaria empresarial simulada | `institucion:c40`, `referencia_cuenta:c64`, `moneda:c3`, `activa:bool` | UK(institucion,referencia_cuenta). Usar identificadores ficticios. Revisar moneda y autorizaciones. |
| C26 `movimientos_bancarios` | Registra un acto bancario simulado | `cuenta:fC25?`, `referencia_acto:c64`, `tipo:c24`, `importe:m2?`, `estado:c24`, `por_pagar:fC27?`, `por_cobrar:fC28?`, `movimiento_original:fC26?` | UK global de referencia de acto. Pagos y cobros guardan cuenta e importe positivo. La reversión total única deriva cuenta, importe y destino desde su original. |
| C27 `cuentas_por_pagar` | Registra una obligación por pagar | `factura:fB19?`, `reconocida_en:ts` | UK condicional de factura original por obligación. Para ese subtipo la factura es obligatoria y aporta importe, moneda y vencimiento pactado. Otros orígenes pendientes. |
| C28 `cuentas_por_cobrar` | Registra un derecho por cobrar | `nota_credito:fB19?`, `reconocido_en:ts`, `importe_original:m2` | Importe positivo. UK condicional de nota original para excedente. Saldo derivado por cobros. Otros orígenes pendientes. |
| C29 `presupuestos` | Identifica un presupuesto de un período | `codigo:c40`, `periodo:fC24`, `moneda:c3`, `estado:c24` | UK código. Definir versiones y alcance presupuestal. |
| C30 `partidas_presupuesto` | Registra una partida presupuestal | `presupuesto:fC29`, `numero_linea:n`, `centro:fC08`, `cuenta:fC21`, `importe:m2` | UK(presupuesto,numero_linea). Importe no negativo. Revisar si centro y cuenta son únicos por presupuesto. |

### Seguridad y acceso

| ID y tabla | Propósito | Atributos además de la PK | Candidatas y controles |
|---|---|---|---|
| C31 `usuarios` | Identifica una cuenta de acceso | `identificador:c64`, `verificador:b512`, `cliente:fA01?`, `empleado:fC11?`, `activa:bool` | UK identificador. Titularidad interactiva excluyente y unicidad condicional por titular. Verificador protegido; formato y política por cerrar. |
| C32 `roles` | Define un rol del sistema | `codigo:c40`, `descripcion:t120` | UK código. Roles 0..N asignaciones y permisos. |
| C33 `permisos` | Define un permiso de operación | `codigo:c40`, `descripcion:t120` | UK código. Distinguir operaciones y ámbito si aplica. |
| C34 `usuarios_roles` | Asigna un rol a una cuenta | `usuario:fC31`, `rol:fC32`, `desde:ts`, `hasta:ts?` | UK(usuario,rol,desde). Fin posterior. Controlar vigencias simultáneas para el mismo par. |
| C35 `roles_permisos` | Concede a un rol un permiso | `rol:fC32`, `permiso:fC33` | UK(rol,permiso). Relación N:M. Si se necesita historial, revisar el grano y las fechas. |
| C36 `sesiones_usuario` | Registra una sesión de autenticación | `usuario:fC31`, `referencia_protegida:b512`, `iniciada_en:ts`, `vence_en:ts`, `revocada_en:ts?` | Vencimiento posterior. Validar unicidad de la representación protegida y política de revocación. |
| C37 `intentos_acceso` | Registra un intento de autenticación | `usuario:fC31?`, `referencia:c64`, `ocurrido_en:ts`, `resultado:c24` | UK referencia si es global. Permite intentos sin cuenta identificada. Conservar evidencia mínima sin credenciales. |
| C38 `factores_autenticacion` | Registra un factor adicional | `usuario:fC31`, `tipo:c24`, `referencia:c64`, `material_protegido:b512?`, `registrado_en:ts`, `revocado_en:ts?` | UK(usuario,referencia). Custodia por tipo y fechas compatibles. Revisar factores múltiples y recuperación. |
| C39 `tokens_recuperacion` | Registra una credencial temporal de recuperación | `usuario:fC31`, `referencia_protegida:b512`, `emitida_en:ts`, `vence_en:ts`, `usada_en:ts?` | Referencia protegida única si el mecanismo lo admite. Validar vigencia y consumo único; no guardar el valor original en claro. |
| C40 `bitacoras_acceso` | Registra un acceso a un recurso del sistema | `usuario:fC31?`, `recurso:c64`, `operacion:c40`, `ocurrido_en:ts`, `resultado:c24` | Definir clave de correlación, alcance de evidencia y retención. Separar de autenticación C37. |

### Auditoría y control administrativo

| ID y tabla | Propósito | Atributos además de la PK | Candidatas y controles |
|---|---|---|---|
| C41 `eventos_auditoria` | Registra un acto auditable | `referencia_acto:c64`, `actor:fC31?`, `tipo:c24`, `ocurrido_en:ts`, `incidente:fC47?`, `evidencia:fC41?`, `revision_compra:fB13?`, `movimiento_inventario:fB26?`, `poliza:fC22?` | UK referencia interna. Una FK operativa para los subtipos que la requieren. El contexto de incidente se valida por separado. Asociar una evidencia conserva el evento original. |
| C42 `cambios_datos_auditados` | Registra un cambio de campo del registro identificado por el evento | `evento:fC41`, `numero_cambio:n`, `campo:c64`, `valor_anterior:t250?`, `valor_nuevo:t250?` | UK(evento,numero_cambio). El evento identifica la cabecera afectada. Solo campos permitidos. Los registros adicionales requieren su propio origen auditable. |
| C43 `solicitudes_autorizacion` | Registra una solicitud administrativa | `solicitante:fC31`, `tipo:c24`, `presentada_en:ts`, `posicion:fB24?`, `detalle_conteo:fB29?`, `tramo_salida:fB27?`, `exito_entrega:fB40?`, `cantidad:n?`, `variacion:nz?`, `motivo:t250?` | Referencia y dominio según ruta. Para corregir una entrega exige el éxito original y el motivo. Los ajustes guardan variación, las pérdidas cantidad y apertura la deriva del conteo. Preservar la solicitud después de presentar. |
| C44 `aprobaciones_administrativas` | Registra una decisión administrativa | `solicitud:fC43`, `aprobador:fC31`, `decision:c1`, `decidida_en:ts`, `observacion:t250?` | Dominio A/R. Una decisión final por solicitud de ajuste, apertura, pérdida o corrección de entrega en el alcance propuesto. Validar permiso y solicitante distinto de aprobador. |
| C45 `documentos_corporativos` | Identifica un documento corporativo | `codigo:c40`, `titulo:t200`, `clase:c24` | UK código estable. Documento 0..N ediciones. Definir clases documentales. |
| C46 `versiones_documento` | Registra una edición de un documento | `documento:fC45`, `numero_version:n`, `publicador:fC31?`, `publicada_en:ts?`, `vigente_desde:ts?`, `moneda_umbral:c3?`, `umbral:m4?`, `formula:c40?` | UK(documento,numero_version). Publicador e instante se informan juntos al publicar. Vigencia única por política publicada e inmutabilidad. Para política, parámetros completos y umbral positivo. |
| C47 `incidentes_seguridad` | Identifica un incidente de seguridad | `referencia:c64`, `reportante:fC31?`, `abierto_en:ts`, `estado:c24` | UK referencia. Reportante obligatorio si se registró por usuario. Incidente 0..N acciones y eventos. |
| C48 `acciones_correctivas` | Registra una acción correctiva del incidente | `incidente:fC47`, `numero_accion:n`, `responsable:fC31`, `descripcion:t250`, `registrada_en:ts`, `completada_en:ts?` | UK(incidente,numero_accion). Cierre compatible con el registro. Definir obligatoriedad de evidencia. |
| C49 `notificaciones_sistema` | Identifica una notificación del sistema | `referencia:c64`, `tipo:c24`, `mensaje:t250`, `creada_en:ts` | UK referencia si es global. Una notificación enviada requiere destinatarios. Evitar incluir datos restringidos en mensajes genéricos. |
| C50 `destinatarios_notificacion` | Identifica un destinatario de una notificación | `notificacion:fC49`, `usuario:fC31`, `leida_en:ts?` | UK(notificacion,usuario). En este tramo representa un estado de lectura por usuario. Revisar si se requieren varios canales o reintentos. |

## Revisión inicial hasta FNBC

1. **1FN.** Cada asignación, línea, decisión o evento tiene su propia fila. Se revisará que las referencias o textos no contengan listas de valores que el negocio deba consultar por separado.
2. **2FN.** En C23, póliza y número de línea juntos identifican lado e importe. En C46, documento y número de edición juntos identifican los datos publicados. Cada participante por separado puede repetirse. Debe hacerse el mismo análisis para las demás candidatas compuestas.
3. **3FN y FNBC.** Revisar qué datos pertenecen al padre y cuáles al acto. Por ejemplo, C14 obtiene el empleado de C13, C27 recupera importe y moneda de la factura liberada y C26 recupera el derecho u obligación cuando revierte un acto anterior. C22 tiene pendiente validar el calendario único antes de derivar C24. La PK determina la fila, pero falta comprobar las demás dependencias por ficha.
4. **Integridad transaccional.** Balance contable, cierre de período, permisos, vigencias y saldos de pagos o cobros exigen reglas adicionales a las FK. La equivalencia en ambos gestores se probará después de aprobar el modelo.
5. **Privacidad.** C11–C20, C31 y registros de sesión y auditoría requieren clasificación por atributo, finalidad y acceso. Los verificadores, factores y tokens se documentarán con políticas de almacenamiento y revocación. Los registros de auditoría deben evitar credenciales o valores protegidos.

## Referencias de diseño

| Alcance | Detalle |
|---|---|
| C01 y C31, C41 y C47 | [Diccionario de cruces prioritarios](DICCIONARIO-CRUCES-PRIORITARIOS.md). |
| C21–C24 y C45–C46 | [E-R operativo](ER-DICCIONARIO-OPERATIVO.md), [períodos contables](DISENO-PERIODOS-TRANSFERENCIAS.md) y [política de compras](DISENO-APROBACIONES-COMPRAS.md). |
| C25–C28 | [Cuentas por pagar y cobrar](DISENO-CUENTAS-POR-PAGAR.md). |
| C31–C41 | [Autenticación y sesión](CASO-AUTENTICACION.md). |
| C43–C44 | [Autorización de mermas](DISENO-AUTORIZACION-MERMA.md). |

## Verificación de cobertura y conectividad

La [revisión individual de Administración](REVISION-NORMALIZACION-ADMINISTRACION.md) documenta las candidatas y dependencias identificadas de C01–C50. Los supuestos de esa revisión requieren validación antes de cerrar el diseño.

Se propone conservar el usuario que ejecutó la publicación mediante C46 → C31. Para el alcance inicial, un usuario autorizado publica cada edición. Su cuenta se conserva como identidad histórica aunque deje de estar activa. En borrador, la edición todavía carece de publicador e instante de publicación. Falta validar qué identidad usar si se incorporan publicaciones automáticas o importadas.

El contraste de los tres diccionarios verificó los 150 pares ID–nombre y los destinos de las FK propuestas. Antes del ajuste, un recorrido desde A01 alcanzaba 148 IDs. Con C46 → C31 alcanza los 150. La edición aplicable en B13 sigue siendo una relación derivada por vigencia. La comprobación corresponde al borrador documental. Las FK activas y los controles se verificarán al implementar.
