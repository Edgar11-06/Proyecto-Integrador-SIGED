# Normalización de Administración

[Método y demostraciones de descomposición](NORMALIZACION.md) · [Diccionario definitivo](DICCIONARIO-C.md)

El cierre de atributos se calcula con las dependencias globales de identificación del DDL. La revisión semántica de cada ficha amplía ese resultado con el grano y el alcance de negocio. La FK por sí sola no impone una dependencia entre dos atributos de la hija.

## C01 sucursales

**Grano.** Un establecimiento.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio, `(codigo)` → todos los atributos de negocio. Atributos primos `id`, `codigo`.

**1FN.** Cada fila representa el hecho indicado. Los 4 campos de negocio son escalares del DDL. Todos los atributos de negocio son obligatorios.

**2FN.** Las candidatas globales son simples. En la cobertura de identificación no hay dependencia de un atributo no primo sobre parte de una candidata. **Contraste de negocio.** Código determina nombre y tipo.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** Validar tiendas, centros de distribución y oficinas. El tipo no fija por sí solo el nombre.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-C.md#c01-sucursales)

## C02 departamentos_organizacionales

**Grano.** Un departamento organizacional.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio, `(codigo)` → todos los atributos de negocio. Atributos primos `id`, `codigo`.

**1FN.** Cada fila representa el hecho indicado. Los 3 campos de negocio son escalares del DDL. Todos los atributos de negocio son obligatorios.

**2FN.** Las candidatas globales son simples. En la cobertura de identificación no hay dependencia de un atributo no primo sobre parte de una candidata. **Contraste de negocio.** Código determina nombre.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** Las áreas por establecimiento se representan en C03. Confirmar si nombre normalizado también identifica al departamento.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-C.md#c02-departamentos_organizacionales)

## C03 areas_sucursal

**Grano.** Un área de un establecimiento.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio, `(establecimiento, codigo)` → todos los atributos de negocio. Atributos primos `id`, `establecimiento`, `codigo`.

**1FN.** Cada fila representa el hecho indicado. Los 5 campos de negocio son escalares del DDL. Todos los atributos de negocio son obligatorios.

**2FN.** Se comprobaron 3 subconjuntos propios distintos de las candidatas para la cobertura de identificación, incluidas las compuestas `(establecimiento, codigo)`. Ningún subconjunto propio determina un atributo no primo en esa cobertura. **Contraste de negocio.** (establecimiento,código) determina departamento y nombre. Cada componente se repite.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** Si cada establecimiento solo admite un área por departamento, comprobar esa candidata adicional.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-C.md#c03-areas_sucursal)

## C04 puestos_trabajo

**Grano.** Un puesto laboral.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio, `(codigo)` → todos los atributos de negocio. Atributos primos `id`, `codigo`.

**1FN.** Cada fila representa el hecho indicado. Los 4 campos de negocio son escalares del DDL. Atributos de negocio opcionales `descripcion`.

**2FN.** Las candidatas globales son simples. En la cobertura de identificación no hay dependencia de un atributo no primo sobre parte de una candidata. **Contraste de negocio.** Código determina nombre y descripción.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** Los datos de personas y vigencias corresponden a C05. Validar si nombre es candidato.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-C.md#c04-puestos_trabajo)

## C05 asignaciones_puesto

**Grano.** Una asignación de puesto y área durante un intervalo.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio, `(empleado, puesto, area, desde)` → todos los atributos de negocio. Atributos primos `id`, `empleado`, `puesto`, `area`, `desde`.

**1FN.** Cada fila representa el hecho indicado. Los 6 campos de negocio son escalares del DDL. Atributos de negocio opcionales `hasta`.

**2FN.** Se comprobaron 15 subconjuntos propios distintos de las candidatas para la cobertura de identificación, incluidas las compuestas `(empleado, puesto, area, desde)`. Ningún subconjunto propio determina un atributo no primo en esa cobertura. **Contraste de negocio.** (empleado,puesto,área,desde) determina fin bajo la regla propuesta.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** Si empleado e inicio identifican toda asignación, reducir la candidata. Validar concurrencia y solapamientos.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-C.md#c05-asignaciones_puesto)

## C06 horarios_sucursal

**Grano.** Un tramo operativo en un día semanal.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio, `(establecimiento, dia_semana, ordinal)` → todos los atributos de negocio. Atributos primos `id`, `establecimiento`, `dia_semana`, `ordinal`.

**1FN.** Cada fila representa el hecho indicado. Los 6 campos de negocio son escalares del DDL. Todos los atributos de negocio son obligatorios.

**2FN.** Se comprobaron 7 subconjuntos propios distintos de las candidatas para la cobertura de identificación, incluidas las compuestas `(establecimiento, dia_semana, ordinal)`. Ningún subconjunto propio determina un atributo no primo en esa cobertura. **Contraste de negocio.** (establecimiento,día,ordinal) determina apertura y cierre.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** Confirmar múltiples tramos por día. Si la hora de apertura identifica el tramo, revisar candidata alternativa.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-C.md#c06-horarios_sucursal)

## C07 calendarios_operativos

**Grano.** Una excepción de calendario en un día.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio, `(establecimiento, fecha)` → todos los atributos de negocio. Atributos primos `id`, `establecimiento`, `fecha`.

**1FN.** Cada fila representa el hecho indicado. Los 5 campos de negocio son escalares del DDL. Atributos de negocio opcionales `motivo`.

**2FN.** Se comprobaron 3 subconjuntos propios distintos de las candidatas para la cobertura de identificación, incluidas las compuestas `(establecimiento, fecha)`. Ningún subconjunto propio determina un atributo no primo en esa cobertura. **Contraste de negocio.** (establecimiento,fecha) determina tipo y motivo si hay una sola excepción diaria.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** Si se permiten varias por día, revisar el grano y el orden frente a C06.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-C.md#c07-calendarios_operativos)

## C08 centros_costo

**Grano.** Un centro de costo.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio, `(codigo)` → todos los atributos de negocio. Atributos primos `id`, `codigo`.

**1FN.** Cada fila representa el hecho indicado. Los 4 campos de negocio son escalares del DDL. Todos los atributos de negocio son obligatorios.

**2FN.** Las candidatas globales son simples. En la cobertura de identificación no hay dependencia de un atributo no primo sobre parte de una candidata. **Contraste de negocio.** Código determina nombre y estado.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** La asignación de centros a áreas se obtiene de C09. El nombre puede repetirse si la política lo admite.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-C.md#c08-centros_costo)

## C09 asignaciones_centro_costo

**Grano.** Una asignación de centro a área con vigencia.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio, `(centro, area, desde)` → todos los atributos de negocio. Atributos primos `id`, `centro`, `area`, `desde`.

**1FN.** Cada fila representa el hecho indicado. Los 5 campos de negocio son escalares del DDL. Atributos de negocio opcionales `hasta`.

**2FN.** Se comprobaron 7 subconjuntos propios distintos de las candidatas para la cobertura de identificación, incluidas las compuestas `(centro, area, desde)`. Ningún subconjunto propio determina un atributo no primo en esa cobertura. **Contraste de negocio.** (centro,área,desde) determina fin. Se permiten varios intervalos por par.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** Si centro y área tienen relación exclusiva, revisar la minimalidad. Controlar traslapes entre filas.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-C.md#c09-asignaciones_centro_costo)

## C10 activos_sucursal

**Grano.** Un activo patrimonial identificado.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio, `(codigo)` → todos los atributos de negocio. Atributos primos `id`, `codigo`.

**1FN.** Cada fila representa el hecho indicado. Los 6 campos de negocio son escalares del DDL. Atributos de negocio opcionales `baja_el`.

**2FN.** Las candidatas globales son simples. En la cobertura de identificación no hay dependencia de un atributo no primo sobre parte de una candidata. **Contraste de negocio.** Código determina establecimiento, nombre y fechas.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** Si se preserva historial de traslados, distinguir adscripción actual y acto histórico. Validar procedencia de la relación con B37.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-C.md#c10-activos_sucursal)

## C11 empleados

**Grano.** Una persona empleada identificada en el proyecto.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio, `(numero_empleado)` → todos los atributos de negocio. Atributos primos `id`, `numero_empleado`.

**1FN.** Cada fila representa el hecho indicado. Los 5 campos de negocio son escalares del DDL. Atributos de negocio opcionales `baja_el`.

**2FN.** Las candidatas globales son simples. En la cobertura de identificación no hay dependencia de un atributo no primo sobre parte de una candidata. **Contraste de negocio.** Número de empleado determina nombre y altas y bajas.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** Contratos, turnos y nómina tienen sus propias filas. Revisar si la baja se obtiene de un acto laboral separado.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-C.md#c11-empleados)

## C12 contratos_laborales

**Grano.** Un contrato laboral.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio, `(folio)` → todos los atributos de negocio. Atributos primos `id`, `folio`.

**1FN.** Cada fila representa el hecho indicado. Los 6 campos de negocio son escalares del DDL. Atributos de negocio opcionales `fin`.

**2FN.** Las candidatas globales son simples. En la cobertura de identificación no hay dependencia de un atributo no primo sobre parte de una candidata. **Contraste de negocio.** Folio determina empleado, tipo y fechas si el folio es global.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** El estado laboral no se duplica en esta ficha. Validar si el tipo determina la duración o si cada contrato puede fijar otra.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-C.md#c12-contratos_laborales)

## C13 turnos_empleado

**Grano.** Un turno asignado a un empleado.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio, `(empleado, inicio)` → todos los atributos de negocio. Atributos primos `id`, `empleado`, `inicio`.

**1FN.** Cada fila representa el hecho indicado. Los 5 campos de negocio son escalares del DDL. Todos los atributos de negocio son obligatorios.

**2FN.** Se comprobaron 3 subconjuntos propios distintos de las candidatas para la cobertura de identificación, incluidas las compuestas `(empleado, inicio)`. Ningún subconjunto propio determina un atributo no primo en esa cobertura. **Contraste de negocio.** (empleado,inicio) determina área y fin si se admite un solo turno con ese inicio.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** El establecimiento se obtiene desde el área. Acordar múltiples turnos y solapamientos.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-C.md#c13-turnos_empleado)

## C14 asistencias

**Grano.** Un evento de asistencia.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio, `(referencia)` → todos los atributos de negocio. Atributos primos `id`, `referencia`.

**1FN.** Cada fila representa el hecho indicado. Los 5 campos de negocio son escalares del DDL. Todos los atributos de negocio son obligatorios.

**2FN.** Las candidatas globales son simples. En la cobertura de identificación no hay dependencia de un atributo no primo sobre parte de una candidata. **Contraste de negocio.** Referencia global determina turno, tipo e instante.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** Empleado se obtiene de C13. Si se admiten eventos sin turno, definir una procedencia alternativa.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-C.md#c14-asistencias)

## C15 ausencias

**Grano.** Una ausencia con intervalo.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio. Atributos primos `id`.

**1FN.** Cada fila representa el hecho indicado. Los 5 campos de negocio son escalares del DDL. Todos los atributos de negocio son obligatorios.

**2FN.** Las candidatas globales son simples. En la cobertura de identificación no hay dependencia de un atributo no primo sobre parte de una candidata. **Contraste de negocio.** PK determina empleado, fechas y tipo. Candidata de negocio pendiente.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** Confirmar si tipo e inicio identifican cada ausencia por empleado y si se guarda relación con C16.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-C.md#c15-ausencias)

## C16 solicitudes_vacaciones

**Grano.** Una solicitud de vacaciones.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio, `(folio)` → todos los atributos de negocio. Atributos primos `id`, `folio`.

**1FN.** Cada fila representa el hecho indicado. Los 6 campos de negocio son escalares del DDL. Todos los atributos de negocio son obligatorios.

**2FN.** Las candidatas globales son simples. En la cobertura de identificación no hay dependencia de un atributo no primo sobre parte de una candidata. **Contraste de negocio.** Folio determina empleado, intervalo y estado.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** Saldo y solapamientos son controles adicionales. Si el estado se deduce de C44, revisar su almacenamiento.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-C.md#c16-solicitudes_vacaciones)

## C17 periodos_nomina

**Grano.** Un período de nómina.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio, `(codigo)` → todos los atributos de negocio. Atributos primos `id`, `codigo`.

**1FN.** Cada fila representa el hecho indicado. Los 5 campos de negocio son escalares del DDL. Todos los atributos de negocio son obligatorios.

**2FN.** Las candidatas globales son simples. En la cobertura de identificación no hay dependencia de un atributo no primo sobre parte de una candidata. **Contraste de negocio.** Código determina fechas y estado.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** Acordar si existe un solo calendario por fecha o se requieren frecuencias y calendarios distintos.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-C.md#c17-periodos_nomina)

## C18 recibos_nomina

**Grano.** Un recibo de nómina.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio, `(folio)` → todos los atributos de negocio, `(empleado, periodo)` → todos los atributos de negocio. Atributos primos `id`, `empleado`, `periodo`, `folio`.

**1FN.** Cada fila representa el hecho indicado. Los 5 campos de negocio son escalares del DDL. Atributos de negocio opcionales `emitido_en`.

**2FN.** Se comprobaron 3 subconjuntos propios distintos de las candidatas para la cobertura de identificación, incluidas las compuestas `(empleado, periodo)`. Ningún subconjunto propio determina un atributo no primo en esa cobertura. **Contraste de negocio.** Folio determina empleado, período y emisión. (empleado,período) solo identifica el original si hay uno.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** Correcciones requieren un origen propio. El total se obtiene de las líneas C20, sujeto a reglas de cálculo.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-C.md#c18-recibos_nomina)

## C19 conceptos_nomina

**Grano.** Un concepto de nómina.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio, `(codigo)` → todos los atributos de negocio. Atributos primos `id`, `codigo`.

**1FN.** Cada fila representa el hecho indicado. Los 4 campos de negocio son escalares del DDL. Todos los atributos de negocio son obligatorios.

**2FN.** Las candidatas globales son simples. En la cobertura de identificación no hay dependencia de un atributo no primo sobre parte de una candidata. **Contraste de negocio.** Código determina tipo y descripción.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** El tipo limita la aplicación. Definir si un concepto puede cambiar su naturaleza entre períodos.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-C.md#c19-conceptos_nomina)

## C20 detalles_recibo_nomina

**Grano.** Una línea de un recibo.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio, `(recibo, numero_linea)` → todos los atributos de negocio. Atributos primos `id`, `recibo`, `numero_linea`.

**1FN.** Cada fila representa el hecho indicado. Los 5 campos de negocio son escalares del DDL. Todos los atributos de negocio son obligatorios.

**2FN.** Se comprobaron 3 subconjuntos propios distintos de las candidatas para la cobertura de identificación, incluidas las compuestas `(recibo, numero_linea)`. Ningún subconjunto propio determina un atributo no primo en esa cobertura. **Contraste de negocio.** (recibo,número de línea) determina concepto e importe. Ambos componentes se repiten.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** El efecto de percepción o deducción se consulta desde C19. Revisar si se admite repetir concepto en un recibo.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-C.md#c20-detalles_recibo_nomina)

## C21 cuentas_contables

**Grano.** Una cuenta del plan contable.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio, `(codigo)` → todos los atributos de negocio. Atributos primos `id`, `codigo`.

**1FN.** Cada fila representa el hecho indicado. Los 5 campos de negocio son escalares del DDL. Atributos de negocio opcionales `padre`.

**2FN.** Las candidatas globales son simples. En la cobertura de identificación no hay dependencia de un atributo no primo sobre parte de una candidata. **Contraste de negocio.** Código determina nombre, padre y estado.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** Una cuenta padre tiene varias hijas. Prohibir ciclos y acordar qué cuentas son imputables.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-C.md#c21-cuentas_contables)

## C22 polizas_contables

**Grano.** Un asiento contable.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio, `(folio)` → todos los atributos de negocio. Atributos primos `id`, `folio`.

**1FN.** Cada fila representa el hecho indicado. Los 9 campos de negocio son escalares del DDL. Atributos de negocio opcionales `venta`, `factura`, `poliza_original`.

**2FN.** Las candidatas globales son simples. En la cobertura de identificación no hay dependencia de un atributo no primo sobre parte de una candidata. **Contraste de negocio.** Folio y PK identifican la póliza. Venta o factura es candidata del reconocimiento original bajo sus rutas.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** La fecha contable permite identificar un período si el calendario no tiene solapamientos. La póliza no almacena una copia del período contable. El balance se comprueba sobre C23.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-C.md#c22-polizas_contables)

## C23 movimientos_poliza

**Grano.** Un cargo o abono de una póliza.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio, `(poliza, numero_linea)` → todos los atributos de negocio. Atributos primos `id`, `poliza`, `numero_linea`.

**1FN.** Cada fila representa el hecho indicado. Los 6 campos de negocio son escalares del DDL. Todos los atributos de negocio son obligatorios.

**2FN.** Se comprobaron 3 subconjuntos propios distintos de las candidatas para la cobertura de identificación, incluidas las compuestas `(poliza, numero_linea)`. Ningún subconjunto propio determina un atributo no primo en esa cobertura. **Contraste de negocio.** (póliza,número de línea) determina cuenta, lado e importe.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** La cuenta no determina el lado. El balance entre filas se valida al confirmar y no es una dependencia funcional.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-C.md#c23-movimientos_poliza)

## C24 periodos_contables

**Grano.** Un intervalo contable.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio, `(fecha_inicio)` → todos los atributos de negocio, `(fecha_fin_exclusiva)` → todos los atributos de negocio. Atributos primos `id`, `fecha_inicio`, `fecha_fin_exclusiva`.

**1FN.** Cada fila representa el hecho indicado. Los 4 campos de negocio son escalares del DDL. Todos los atributos de negocio son obligatorios.

**2FN.** Las candidatas globales son simples. En la cobertura de identificación no hay dependencia de un atributo no primo sobre parte de una candidata. **Contraste de negocio.** PK e inicio y fin exclusivos identifican el período bajo calendario único sin solapamiento.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** Las candidatas de fecha son simples en ese alcance. Si hay calendarios múltiples, revisar los determinantes y la clave.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-C.md#c24-periodos_contables)

## C25 cuentas_bancarias_empresa

**Grano.** Una cuenta bancaria simulada.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio, `(institucion, referencia_cuenta)` → todos los atributos de negocio. Atributos primos `id`, `institucion`, `referencia_cuenta`.

**1FN.** Cada fila representa el hecho indicado. Los 5 campos de negocio son escalares del DDL. Todos los atributos de negocio son obligatorios.

**2FN.** Se comprobaron 3 subconjuntos propios distintos de las candidatas para la cobertura de identificación, incluidas las compuestas `(institucion, referencia_cuenta)`. Ningún subconjunto propio determina un atributo no primo en esa cobertura. **Contraste de negocio.** (institución,referencia de cuenta) determina moneda y estado si la referencia se puede repetir entre instituciones.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** Confirmar si la moneda es propia de la cuenta o una regla global del ejercicio.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-C.md#c25-cuentas_bancarias_empresa)

## C26 movimientos_bancarios

**Grano.** Un pago, cobro o reversión simulados.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio, `(referencia_acto)` → todos los atributos de negocio. Atributos primos `id`, `referencia_acto`.

**1FN.** Cada fila representa el hecho indicado. Los 9 campos de negocio son escalares del DDL. Atributos de negocio opcionales `cuenta`, `importe`, `por_pagar`, `por_cobrar`, `movimiento_original`.

**2FN.** Las candidatas globales son simples. En la cobertura de identificación no hay dependencia de un atributo no primo sobre parte de una candidata. **Contraste de negocio.** Referencia interna global y PK identifican un acto. El original identifica su única reversión total.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** En reversión se obtienen cuenta, importe y destino desde el acto original. Si se admiten pagos agrupados, revisar su grano.

**Unicidades de alcance restringido.** `(movimiento_original)` para `movimiento_original IS NOT NULL`. Cada conjunto identifica la fila en el ámbito señalado. Para la forma normal semántica del subtipo se revisan además los determinantes parciales propios de la ruta.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-C.md#c26-movimientos_bancarios)

## C27 cuentas_por_pagar

**Grano.** Una obligación por pagar.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio. Atributos primos `id`.

**1FN.** Cada fila representa el hecho indicado. Los 3 campos de negocio son escalares del DDL. Atributos de negocio opcionales `factura`.

**2FN.** Las candidatas globales son simples. En la cobertura de identificación no hay dependencia de un atributo no primo sobre parte de una candidata. **Contraste de negocio.** PK y factura única para el subtipo de obligación original.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** En ese subtipo, factura determina importe, moneda y vencimiento. Saldo derivado. Revisar otros orígenes.

**Unicidades de alcance restringido.** `(factura)` para `factura IS NOT NULL`. Cada conjunto identifica la fila en el ámbito señalado. Para la forma normal semántica del subtipo se revisan además los determinantes parciales propios de la ruta.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-C.md#c27-cuentas_por_pagar)

## C28 cuentas_por_cobrar

**Grano.** Un derecho por cobrar.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio. Atributos primos `id`.

**1FN.** Cada fila representa el hecho indicado. Los 4 campos de negocio son escalares del DDL. Atributos de negocio opcionales `nota_credito`.

**2FN.** Las candidatas globales son simples. En la cobertura de identificación no hay dependencia de un atributo no primo sobre parte de una candidata. **Contraste de negocio.** PK y nota de crédito única para el subtipo de excedente.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** El importe original pertenece al reconocimiento y se preserva. El saldo cambia con cobros y ajustes. Revisar otros derechos.

**Unicidades de alcance restringido.** `(nota_credito)` para `nota_credito IS NOT NULL`. Cada conjunto identifica la fila en el ámbito señalado. Para la forma normal semántica del subtipo se revisan además los determinantes parciales propios de la ruta.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-C.md#c28-cuentas_por_cobrar)

## C29 presupuestos

**Grano.** Un presupuesto de un período.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio, `(codigo)` → todos los atributos de negocio. Atributos primos `id`, `codigo`.

**1FN.** Cada fila representa el hecho indicado. Los 5 campos de negocio son escalares del DDL. Todos los atributos de negocio son obligatorios.

**2FN.** Las candidatas globales son simples. En la cobertura de identificación no hay dependencia de un atributo no primo sobre parte de una candidata. **Contraste de negocio.** Código determina período, moneda y estado si existe una edición por código.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** Si se admiten revisiones, separar identidad lógica y edición o revisar su candidata.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-C.md#c29-presupuestos)

## C30 partidas_presupuesto

**Grano.** Una línea presupuestal.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio, `(presupuesto, numero_linea)` → todos los atributos de negocio. Atributos primos `id`, `presupuesto`, `numero_linea`.

**1FN.** Cada fila representa el hecho indicado. Los 6 campos de negocio son escalares del DDL. Todos los atributos de negocio son obligatorios.

**2FN.** Se comprobaron 3 subconjuntos propios distintos de las candidatas para la cobertura de identificación, incluidas las compuestas `(presupuesto, numero_linea)`. Ningún subconjunto propio determina un atributo no primo en esa cobertura. **Contraste de negocio.** (presupuesto,número de línea) determina centro, cuenta e importe.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** Si centro y cuenta son únicos por presupuesto, comprobar (presupuesto,centro,cuenta) como candidata adicional.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-C.md#c30-partidas_presupuesto)

## C31 usuarios

**Grano.** Una cuenta de acceso.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio, `(identificador)` → todos los atributos de negocio. Atributos primos `id`, `identificador`.

**1FN.** Cada fila representa el hecho indicado. Los 6 campos de negocio son escalares del DDL. Atributos de negocio opcionales `cliente`, `empleado`.

**2FN.** Las candidatas globales son simples. En la cobertura de identificación no hay dependencia de un atributo no primo sobre parte de una candidata. **Contraste de negocio.** Identificador único y PK. Cliente o empleado identifica una cuenta dentro de su ruta si se confirma exclusividad.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** El CHECK distingue cuentas técnicas inhabilitadas y cuentas humanas con titular exclusivo. Cada cliente y cada empleado tiene como máximo una cuenta en su subconjunto mediante índices filtrados. Los atributos personales pertenecen a A01 o C11. Los roles se asignan mediante C34.

**Unicidades de alcance restringido.** `(cliente)` para `cliente IS NOT NULL`; `(empleado)` para `empleado IS NOT NULL`. Cada conjunto identifica la fila en el ámbito señalado. Para la forma normal semántica del subtipo se revisan además los determinantes parciales propios de la ruta.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-C.md#c31-usuarios)

## C32 roles

**Grano.** Un rol del sistema.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio, `(codigo)` → todos los atributos de negocio. Atributos primos `id`, `codigo`.

**1FN.** Cada fila representa el hecho indicado. Los 3 campos de negocio son escalares del DDL. Todos los atributos de negocio son obligatorios.

**2FN.** Las candidatas globales son simples. En la cobertura de identificación no hay dependencia de un atributo no primo sobre parte de una candidata. **Contraste de negocio.** Código determina descripción.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** Los permisos se representan en C35. El código puede requerir un ámbito si se permite reutilizarlo.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-C.md#c32-roles)

## C33 permisos

**Grano.** Un permiso de operación.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio, `(codigo)` → todos los atributos de negocio. Atributos primos `id`, `codigo`.

**1FN.** Cada fila representa el hecho indicado. Los 3 campos de negocio son escalares del DDL. Todos los atributos de negocio son obligatorios.

**2FN.** Las candidatas globales son simples. En la cobertura de identificación no hay dependencia de un atributo no primo sobre parte de una candidata. **Contraste de negocio.** Código determina descripción.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** Validar si distintas operaciones o ámbitos comparten código. El permiso se asigna desde C35.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-C.md#c33-permisos)

## C34 usuarios_roles

**Grano.** Una asignación temporal de rol.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio, `(usuario, rol, desde)` → todos los atributos de negocio. Atributos primos `id`, `usuario`, `rol`, `desde`.

**1FN.** Cada fila representa el hecho indicado. Los 5 campos de negocio son escalares del DDL. Atributos de negocio opcionales `hasta`.

**2FN.** Se comprobaron 7 subconjuntos propios distintos de las candidatas para la cobertura de identificación, incluidas las compuestas `(usuario, rol, desde)`. Ningún subconjunto propio determina un atributo no primo en esa cobertura. **Contraste de negocio.** (usuario,rol,desde) determina fin. El par admite asignaciones históricas.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** La asignación histórica se distingue por usuario, rol e inicio. Los nombres de usuario y rol se obtienen de sus tablas. Una regla de una asignación vigente por par requiere controlar solapamientos sin convertir el par en clave de todo el historial.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-C.md#c34-usuarios_roles)

## C35 roles_permisos

**Grano.** Una concesión de permiso a un rol.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio, `(rol, permiso)` → todos los atributos de negocio. Atributos primos `id`, `rol`, `permiso`.

**1FN.** Cada fila representa el hecho indicado. Los 3 campos de negocio son escalares del DDL. Todos los atributos de negocio son obligatorios.

**2FN.** Se comprobaron 3 subconjuntos propios distintos de las candidatas para la cobertura de identificación, incluidas las compuestas `(rol, permiso)`. Ningún subconjunto propio determina un atributo no primo en esa cobertura. **Contraste de negocio.** (rol,permiso) identifica la fila. Ambos pueden repetirse.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** Si se necesita historial, la pareja ya no identifica toda edición. Revisar el nuevo grano.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-C.md#c35-roles_permisos)

## C36 sesiones_usuario

**Grano.** Una sesión de acceso.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio. Atributos primos `id`.

**1FN.** Cada fila representa el hecho indicado. Los 6 campos de negocio son escalares del DDL. Atributos de negocio opcionales `revocada_en`.

**2FN.** Las candidatas globales son simples. En la cobertura de identificación no hay dependencia de un atributo no primo sobre parte de una candidata. **Contraste de negocio.** PK determina usuario, instantes y referencia protegida. Si la referencia protegida identifica una sesión, es candidata.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** Validar si el vencimiento se fija como hecho o se deriva de una política histórica, y cómo se revoca.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-C.md#c36-sesiones_usuario)

## C37 intentos_acceso

**Grano.** Un intento de autenticación.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio, `(referencia)` → todos los atributos de negocio. Atributos primos `id`, `referencia`.

**1FN.** Cada fila representa el hecho indicado. Los 5 campos de negocio son escalares del DDL. Atributos de negocio opcionales `usuario`.

**2FN.** Las candidatas globales son simples. En la cobertura de identificación no hay dependencia de un atributo no primo sobre parte de una candidata. **Contraste de negocio.** Referencia global y PK determinan cuenta opcional, instante y resultado.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** El resultado no se deduce del usuario. Precisar evidencia mínima y retención sin credenciales.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-C.md#c37-intentos_acceso)

## C38 factores_autenticacion

**Grano.** Un factor adicional de una cuenta.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio, `(usuario, referencia)` → todos los atributos de negocio. Atributos primos `id`, `usuario`, `referencia`.

**1FN.** Cada fila representa el hecho indicado. Los 7 campos de negocio son escalares del DDL. Atributos de negocio opcionales `material_protegido`, `revocado_en`.

**2FN.** Se comprobaron 3 subconjuntos propios distintos de las candidatas para la cobertura de identificación, incluidas las compuestas `(usuario, referencia)`. Ningún subconjunto propio determina un atributo no primo en esa cobertura. **Contraste de negocio.** (usuario,referencia) determina tipo, material protegido y vigencia si la referencia es local.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** El tipo condiciona el material que hace falta. Verificar si la referencia global ya identifica al factor.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-C.md#c38-factores_autenticacion)

## C39 tokens_recuperacion

**Grano.** Una credencial temporal de recuperación.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio. Atributos primos `id`.

**1FN.** Cada fila representa el hecho indicado. Los 6 campos de negocio son escalares del DDL. Atributos de negocio opcionales `usada_en`.

**2FN.** Las candidatas globales son simples. En la cobertura de identificación no hay dependencia de un atributo no primo sobre parte de una candidata. **Contraste de negocio.** PK determina usuario, instantes y referencia protegida. Confirmar si la referencia es una candidata segura.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** El estado de uso se obtiene del acto de consumo o de su instante según la regla que se apruebe.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-C.md#c39-tokens_recuperacion)

## C40 bitacoras_acceso

**Grano.** Un acceso a un recurso.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio. Atributos primos `id`.

**1FN.** Cada fila representa el hecho indicado. Los 6 campos de negocio son escalares del DDL. Atributos de negocio opcionales `usuario`.

**2FN.** Las candidatas globales son simples. En la cobertura de identificación no hay dependencia de un atributo no primo sobre parte de una candidata. **Contraste de negocio.** PK determina actor, recurso, operación, instante y resultado. Candidata de correlación pendiente.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** Validar si un acceso comparte hechos con C37 o C41 y distinguir el grano. Definir retención.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-C.md#c40-bitacoras_acceso)

## C41 eventos_auditoria

**Grano.** Un evento auditable.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio, `(referencia_acto)` → todos los atributos de negocio. Atributos primos `id`, `referencia_acto`.

**1FN.** Cada fila representa el hecho indicado. Los 10 campos de negocio son escalares del DDL. Atributos de negocio opcionales `actor`, `incidente`, `evidencia`, `revision_compra`, `movimiento_inventario`, `poliza`.

**2FN.** Las candidatas globales son simples. En la cobertura de identificación no hay dependencia de un atributo no primo sobre parte de una candidata. **Contraste de negocio.** PK determina actor, tipo, instante, incidente y evidencia cuando corresponda.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** Si se admite una asociación por par incidente–evidencia, comprobar la candidata de ese subtipo. Preservar el evento fuente.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-C.md#c41-eventos_auditoria)

## C42 cambios_datos_auditados

**Grano.** Un cambio de campo asociado a un evento.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio, `(evento, numero_cambio)` → todos los atributos de negocio. Atributos primos `id`, `evento`, `numero_cambio`.

**1FN.** Cada fila representa el hecho indicado. Los 6 campos de negocio son escalares del DDL. Atributos de negocio opcionales `valor_anterior`, `valor_nuevo`.

**2FN.** Se comprobaron 3 subconjuntos propios distintos de las candidatas para la cobertura de identificación, incluidas las compuestas `(evento, numero_cambio)`. Ningún subconjunto propio determina un atributo no primo en esa cobertura. **Contraste de negocio.** (evento,número de cambio) determina campo y valores. Cada componente puede repetirse.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** Si un campo solo se cambia una vez por evento y registro, revisar una candidata alternativa. Excluir secretos y datos restringidos.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-C.md#c42-cambios_datos_auditados)

## C43 solicitudes_autorizacion

**Grano.** Una solicitud de autorización.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio. Atributos primos `id`.

**1FN.** Cada fila representa el hecho indicado. Los 11 campos de negocio son escalares del DDL. Atributos de negocio opcionales `posicion`, `detalle_conteo`, `tramo_salida`, `exito_entrega`, `cantidad`, `variacion`, `motivo`.

**2FN.** Las candidatas globales son simples. En la cobertura de identificación no hay dependencia de un atributo no primo sobre parte de una candidata. **Contraste de negocio.** PK determina solicitante, tipo, instante y datos de la ruta.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** Tipo exige la procedencia y cantidad o variación aplicables. Una posición puede originar varias solicitudes. Validar estados y otros subtipos.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-C.md#c43-solicitudes_autorizacion)

## C44 aprobaciones_administrativas

**Grano.** Una decisión administrativa.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio. Atributos primos `id`.

**1FN.** Cada fila representa el hecho indicado. Los 6 campos de negocio son escalares del DDL. Atributos de negocio opcionales `observacion`.

**2FN.** Las candidatas globales son simples. En la cobertura de identificación no hay dependencia de un atributo no primo sobre parte de una candidata. **Contraste de negocio.** PK y solicitud, en el subconjunto de decisión final única, identifican el resultado.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** Recupera motivo y cantidad de C43. Si hay niveles, la solicitud ya no determina una sola decisión.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-C.md#c44-aprobaciones_administrativas)

## C45 documentos_corporativos

**Grano.** Un documento corporativo.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio, `(codigo)` → todos los atributos de negocio. Atributos primos `id`, `codigo`.

**1FN.** Cada fila representa el hecho indicado. Los 4 campos de negocio son escalares del DDL. Todos los atributos de negocio son obligatorios.

**2FN.** Las candidatas globales son simples. En la cobertura de identificación no hay dependencia de un atributo no primo sobre parte de una candidata. **Contraste de negocio.** Código determina título y clase.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** La clase puede agrupar varios documentos. Las publicaciones y su historial se mantienen en C46.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-C.md#c45-documentos_corporativos)

## C46 versiones_documento

**Grano.** Una edición de documento.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio, `(documento, numero_version)` → todos los atributos de negocio. Atributos primos `id`, `documento`, `numero_version`.

**1FN.** Cada fila representa el hecho indicado. Los 9 campos de negocio son escalares del DDL. Atributos de negocio opcionales `publicador`, `publicada_en`, `vigente_desde`, `moneda_umbral`, `umbral`, `formula`.

**2FN.** Se comprobaron 3 subconjuntos propios distintos de las candidatas para la cobertura de identificación, incluidas las compuestas `(documento, numero_version)`. Ningún subconjunto propio determina un atributo no primo en esa cobertura. **Contraste de negocio.** (documento,número de versión) determina publicación, publicador y parámetros. Para política publicada, (documento,vigente desde) también identifica la edición.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** La fórmula no determina umbral ni moneda. Mantener fechas inmutables. La política de compras aplicable se obtiene por vigencia.

**Unicidades de alcance restringido.** `(documento, vigente_desde)` para `publicada_en IS NOT NULL AND vigente_desde IS NOT NULL`. Cada conjunto identifica la fila en el ámbito señalado. Para la forma normal semántica del subtipo se revisan además los determinantes parciales propios de la ruta.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-C.md#c46-versiones_documento)

## C47 incidentes_seguridad

**Grano.** Un incidente de seguridad.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio, `(referencia)` → todos los atributos de negocio. Atributos primos `id`, `referencia`.

**1FN.** Cada fila representa el hecho indicado. Los 5 campos de negocio son escalares del DDL. Atributos de negocio opcionales `reportante`.

**2FN.** Las candidatas globales son simples. En la cobertura de identificación no hay dependencia de un atributo no primo sobre parte de una candidata. **Contraste de negocio.** Referencia determina reportante, apertura y estado.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** Eventos y acciones pertenecen a C41 y C48. Validar origen automático y cómo se preserva el historial de estado.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-C.md#c47-incidentes_seguridad)

## C48 acciones_correctivas

**Grano.** Una acción correctiva de un incidente.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio, `(incidente, numero_accion)` → todos los atributos de negocio. Atributos primos `id`, `incidente`, `numero_accion`.

**1FN.** Cada fila representa el hecho indicado. Los 7 campos de negocio son escalares del DDL. Atributos de negocio opcionales `completada_en`.

**2FN.** Se comprobaron 3 subconjuntos propios distintos de las candidatas para la cobertura de identificación, incluidas las compuestas `(incidente, numero_accion)`. Ningún subconjunto propio determina un atributo no primo en esa cobertura. **Contraste de negocio.** (incidente,número de acción) determina responsable, descripción y fechas.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** El incidente no identifica cada acción. Validar las reglas de evidencia y cierre.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-C.md#c48-acciones_correctivas)

## C49 notificaciones_sistema

**Grano.** Una notificación del sistema.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio, `(referencia)` → todos los atributos de negocio. Atributos primos `id`, `referencia`.

**1FN.** Cada fila representa el hecho indicado. Los 5 campos de negocio son escalares del DDL. Todos los atributos de negocio son obligatorios.

**2FN.** Las candidatas globales son simples. En la cobertura de identificación no hay dependencia de un atributo no primo sobre parte de una candidata. **Contraste de negocio.** Referencia global y PK determinan tipo, mensaje e instante.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** Los destinatarios pertenecen a C50. Revisar si existe una plantilla de la cual se derive el texto o si se preserva el mensaje enviado.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-C.md#c49-notificaciones_sistema)

## C50 destinatarios_notificacion

**Grano.** Un destinatario de una notificación.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio, `(notificacion, usuario)` → todos los atributos de negocio. Atributos primos `id`, `notificacion`, `usuario`.

**1FN.** Cada fila representa el hecho indicado. Los 4 campos de negocio son escalares del DDL. Atributos de negocio opcionales `leida_en`.

**2FN.** Se comprobaron 3 subconjuntos propios distintos de las candidatas para la cobertura de identificación, incluidas las compuestas `(notificacion, usuario)`. Ningún subconjunto propio determina un atributo no primo en esa cobertura. **Contraste de negocio.** (notificación,usuario) determina la fecha de lectura en el alcance inicial.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** Canales, intentos o lecturas múltiples cambian el grano. Usuario y notificación por separado pueden repetirse.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-C.md#c50-destinatarios_notificacion)
