# Revisión individual de normalización de Administración

Complementa el [diccionario de Administración](DICCIONARIO-ADMINISTRACION.md). Cada fila identifica el grano que sustenta 1FN, las candidatas y dependencias para revisar 2FN y los supuestos que afectan 3FN y FNBC. En cada ficha la PK técnica determina los atributos almacenados. El análisis de candidatas de negocio se mantiene condicionado al alcance indicado.

## C01–C10 — Organización empresarial

| ID | Grano y 1FN | Candidatas y 2FN | Revisión de 3FN y FNBC |
|---|---|---|---|
| C01 | Un establecimiento. | Código determina nombre y tipo. | Validar tiendas, centros de distribución y oficinas. El tipo no fija por sí solo el nombre. |
| C02 | Un departamento organizacional. | Código determina nombre. | Las áreas por establecimiento se representan en C03. Confirmar si nombre normalizado también identifica al departamento. |
| C03 | Un área de un establecimiento. | (establecimiento,código) determina departamento y nombre. Cada componente se repite. | Si cada establecimiento solo admite un área por departamento, comprobar esa candidata adicional. |
| C04 | Un puesto laboral. | Código determina nombre y descripción. | Los datos de personas y vigencias corresponden a C05. Validar si nombre es candidato. |
| C05 | Una asignación de puesto y área durante un intervalo. | (empleado,puesto,área,desde) determina fin bajo la regla propuesta. | Si empleado e inicio identifican toda asignación, reducir la candidata. Validar concurrencia y solapamientos. |
| C06 | Un tramo operativo en un día semanal. | (establecimiento,día,ordinal) determina apertura y cierre. | Confirmar múltiples tramos por día. Si la hora de apertura identifica el tramo, revisar candidata alternativa. |
| C07 | Una excepción de calendario en un día. | (establecimiento,fecha) determina tipo y motivo si hay una sola excepción diaria. | Si se permiten varias por día, revisar el grano y el orden frente a C06. |
| C08 | Un centro de costo. | Código determina nombre y estado. | La asignación de centros a áreas se obtiene de C09. El nombre puede repetirse si la política lo admite. |
| C09 | Una asignación de centro a área con vigencia. | (centro,área,desde) determina fin. Se permiten varios intervalos por par. | Si centro y área tienen relación exclusiva, revisar la minimalidad. Controlar traslapes entre filas. |
| C10 | Un activo patrimonial identificado. | Código determina establecimiento, nombre y fechas. | Si se preserva historial de traslados, distinguir adscripción actual y acto histórico. Validar procedencia de la relación con B37. |

## C11–C20 — Recursos humanos

| ID | Grano y 1FN | Candidatas y 2FN | Revisión de 3FN y FNBC |
|---|---|---|---|
| C11 | Una persona empleada identificada en el proyecto. | Número de empleado determina nombre y altas y bajas. | Contratos, turnos y nómina tienen sus propias filas. Revisar si la baja se obtiene de un acto laboral separado. |
| C12 | Un contrato laboral. | Folio determina empleado, tipo y fechas si el folio es global. | El estado laboral no se duplica en esta ficha. Validar si el tipo determina la duración o si cada contrato puede fijar otra. |
| C13 | Un turno asignado a un empleado. | (empleado,inicio) determina área y fin si se admite un solo turno con ese inicio. | El establecimiento se obtiene desde el área. Acordar múltiples turnos y solapamientos. |
| C14 | Un evento de asistencia. | Referencia global determina turno, tipo e instante. | Empleado se obtiene de C13. Si se admiten eventos sin turno, definir una procedencia alternativa. |
| C15 | Una ausencia con intervalo. | PK determina empleado, fechas y tipo. Candidata de negocio pendiente. | Confirmar si tipo e inicio identifican cada ausencia por empleado y si se guarda relación con C16. |
| C16 | Una solicitud de vacaciones. | Folio determina empleado, intervalo y estado. | Saldo y solapamientos son controles adicionales. Si el estado se deduce de C44, revisar su almacenamiento. |
| C17 | Un período de nómina. | Código determina fechas y estado. | Acordar si existe un solo calendario por fecha o se requieren frecuencias y calendarios distintos. |
| C18 | Un recibo de nómina. | Folio determina empleado, período y emisión. (empleado,período) solo identifica el original si hay uno. | Correcciones requieren un origen propio. El total se obtiene de las líneas C20, sujeto a reglas de cálculo. |
| C19 | Un concepto de nómina. | Código determina tipo y descripción. | El tipo limita la aplicación. Definir si un concepto puede cambiar su naturaleza entre períodos. |
| C20 | Una línea de un recibo. | (recibo,número de línea) determina concepto e importe. Ambos componentes se repiten. | El efecto de percepción o deducción se consulta desde C19. Revisar si se admite repetir concepto en un recibo. |

## C21–C30 — Finanzas y contabilidad

| ID | Grano y 1FN | Candidatas y 2FN | Revisión de 3FN y FNBC |
|---|---|---|---|
| C21 | Una cuenta del plan contable. | Código determina nombre, padre y estado. | Una cuenta padre tiene varias hijas. Prohibir ciclos y acordar qué cuentas son imputables. |
| C22 | Un asiento contable. | Folio y PK identifican la póliza. Venta o factura es candidata del reconocimiento original bajo sus rutas. | Período derivado bajo calendario único. Revisar origen y unicidad de los otros actos contables y de las reversiones. |
| C23 | Un cargo o abono de una póliza. | (póliza,número de línea) determina cuenta, lado e importe. | La cuenta no determina el lado. El balance entre filas se valida al confirmar y no es una dependencia funcional. |
| C24 | Un intervalo contable. | PK e inicio y fin exclusivos identifican el período bajo calendario único sin solapamiento. | Las candidatas de fecha son simples en ese alcance. Si hay calendarios múltiples, revisar los determinantes y la clave. |
| C25 | Una cuenta bancaria simulada. | (institución,referencia de cuenta) determina moneda y estado si la referencia se puede repetir entre instituciones. | Confirmar si la moneda es propia de la cuenta o una regla global del ejercicio. |
| C26 | Un pago, cobro o reversión simulados. | Referencia interna global y PK identifican un acto. El original identifica su única reversión total. | En reversión se obtienen cuenta, importe y destino desde el acto original. Si se admiten pagos agrupados, revisar su grano. |
| C27 | Una obligación por pagar. | PK y factura única para el subtipo de obligación original. | En ese subtipo, factura determina importe, moneda y vencimiento. Saldo derivado. Revisar otros orígenes. |
| C28 | Un derecho por cobrar. | PK y nota de crédito única para el subtipo de excedente. | El importe original pertenece al reconocimiento y se preserva. El saldo cambia con cobros y ajustes. Revisar otros derechos. |
| C29 | Un presupuesto de un período. | Código determina período, moneda y estado si existe una edición por código. | Si se admiten revisiones, separar identidad lógica y edición o revisar su candidata. |
| C30 | Una línea presupuestal. | (presupuesto,número de línea) determina centro, cuenta e importe. | Si centro y cuenta son únicos por presupuesto, comprobar (presupuesto,centro,cuenta) como candidata adicional. |

## C31–C40 — Seguridad y acceso

| ID | Grano y 1FN | Candidatas y 2FN | Revisión de 3FN y FNBC |
|---|---|---|---|
| C31 | Una cuenta de acceso. | Identificador único y PK. Cliente o empleado identifica una cuenta dentro de su ruta si se confirma exclusividad. | No copiar atributos del titular. Validar cuentas técnicas, doble perfil y normalización del identificador. |
| C32 | Un rol del sistema. | Código determina descripción. | Los permisos se representan en C35. El código puede requerir un ámbito si se permite reutilizarlo. |
| C33 | Un permiso de operación. | Código determina descripción. | Validar si distintas operaciones o ámbitos comparten código. El permiso se asigna desde C35. |
| C34 | Una asignación temporal de rol. | (usuario,rol,desde) determina fin. El par admite asignaciones históricas. | La superposición de vigencias es una regla adicional. Confirmar si asignaciones de distinto ámbito requieren ampliar el grano. |
| C35 | Una concesión de permiso a un rol. | (rol,permiso) identifica la fila. Ambos pueden repetirse. | Si se necesita historial, la pareja ya no identifica toda edición. Revisar el nuevo grano. |
| C36 | Una sesión de acceso. | PK determina usuario, instantes y referencia protegida. Si la referencia protegida identifica una sesión, es candidata. | Validar si el vencimiento se fija como hecho o se deriva de una política histórica, y cómo se revoca. |
| C37 | Un intento de autenticación. | Referencia global y PK determinan cuenta opcional, instante y resultado. | El resultado no se deduce del usuario. Precisar evidencia mínima y retención sin credenciales. |
| C38 | Un factor adicional de una cuenta. | (usuario,referencia) determina tipo, material protegido y vigencia si la referencia es local. | El tipo condiciona el material que hace falta. Verificar si la referencia global ya identifica al factor. |
| C39 | Una credencial temporal de recuperación. | PK determina usuario, instantes y referencia protegida. Confirmar si la referencia es una candidata segura. | El estado de uso se obtiene del acto de consumo o de su instante según la regla que se apruebe. |
| C40 | Un acceso a un recurso. | PK determina actor, recurso, operación, instante y resultado. Candidata de correlación pendiente. | Validar si un acceso comparte hechos con C37 o C41 y distinguir el grano. Definir retención. |

## C41–C50 — Auditoría y control administrativo

| ID | Grano y 1FN | Candidatas y 2FN | Revisión de 3FN y FNBC |
|---|---|---|---|
| C41 | Un evento auditable. | PK determina actor, tipo, instante, incidente y evidencia cuando corresponda. | Si se admite una asociación por par incidente–evidencia, comprobar la candidata de ese subtipo. Preservar el evento fuente. |
| C42 | Un cambio de campo asociado a un evento. | (evento,número de cambio) determina campo y valores. Cada componente puede repetirse. | Si un campo solo se cambia una vez por evento y registro, revisar una candidata alternativa. Excluir secretos y datos restringidos. |
| C43 | Una solicitud de autorización. | PK determina solicitante, tipo, instante y datos de la ruta. | Tipo exige la procedencia y cantidad o variación aplicables. Una posición puede originar varias solicitudes. Validar estados y otros subtipos. |
| C44 | Una decisión administrativa. | PK y solicitud, en el subconjunto de decisión final única, identifican el resultado. | Recupera motivo y cantidad de C43. Si hay niveles, la solicitud ya no determina una sola decisión. |
| C45 | Un documento corporativo. | Código determina título y clase. | La clase puede agrupar varios documentos. Las publicaciones y su historial se mantienen en C46. |
| C46 | Una edición de documento. | (documento,número de versión) determina publicación, publicador y parámetros. Para política publicada, (documento,vigente desde) también identifica la edición. | La fórmula no determina umbral ni moneda. Mantener fechas inmutables. La política de compras aplicable se obtiene por vigencia. |
| C47 | Un incidente de seguridad. | Referencia determina reportante, apertura y estado. | Eventos y acciones pertenecen a C41 y C48. Validar origen automático y cómo se preserva el historial de estado. |
| C48 | Una acción correctiva de un incidente. | (incidente,número de acción) determina responsable, descripción y fechas. | El incidente no identifica cada acción. Validar las reglas de evidencia y cierre. |
| C49 | Una notificación del sistema. | Referencia global y PK determinan tipo, mensaje e instante. | Los destinatarios pertenecen a C50. Revisar si existe una plantilla de la cual se derive el texto o si se preserva el mensaje enviado. |
| C50 | Un destinatario de una notificación. | (notificación,usuario) determina la fecha de lectura en el alcance inicial. | Canales, intentos o lecturas múltiples cambian el grano. Usuario y notificación por separado pueden repetirse. |

## Decisiones que afectan el cierre

- **Organización y personal.** Confirmar intervalos, claves de referencia y alcance de nómina. Distinguir datos históricos de los que se obtienen de contratos, turnos o períodos.
- **Finanzas.** Confirmar calendario único, alcance de pagos y cobros por acto, y los orígenes restantes de pólizas y derechos. Se conserva la [revisión financiera](REVISION-NORMALIZACION-FINANZAS.md) para el tramo de factura.
- **Identidad y auditoría.** Validar cuentas interactivas por titular, claves de correlación, retención de evidencias y datos que deben excluirse de bitácoras. Completar la política de vigencia de [autorizaciones](REVISION-NORMALIZACION-AUTORIZACIONES.md).

Con Comercio y Logística, las 150 tablas tienen una revisión individual preliminar. El siguiente trabajo es contrastar las decisiones entre módulos y reunirlas en una lista de aprobación. Las comprobaciones en ambos gestores se ejecutarán después de aprobar el modelo integrado.
