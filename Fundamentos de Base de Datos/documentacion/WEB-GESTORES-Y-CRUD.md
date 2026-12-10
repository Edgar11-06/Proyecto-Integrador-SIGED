# SIGED · Panel administrativo y cambio de gestor en ejecución

Actualización del [diseño web MVC](DISENO-WEB-MVC.md) para AMSI y Fundamentos de Base de Datos.

## Cobertura administrativa

El panel **Tablas del sistema** ofrece listados y detalles de las 150 tablas A01–C50, con paginación, filtro de estado y auditoría. El inventario y el DDL suministran las columnas, claves y relaciones. Las credenciales protegidas, tokens y valores sensibles de las bitácoras quedan fuera de las consultas que alimentan el panel.

### Organización en Visual Studio

El proyecto tiene **un modelo, un controlador y una carpeta de vistas por tabla**. En el Explorador de soluciones, abre `Siged.Web` y busca la clase de la tabla en `Models/Tablas` y `Controllers/Tablas`. Sus vistas `List.cshtml`, `Details.cshtml` y `Editor.cshtml` están en `Views/<nombre de la clase sin Model ni Controller>`. Cada controlador recibe las peticiones en la ruta de su ID y entrega su modelo tipado a sus propias vistas.

Por ejemplo, Clientes (A01) usa [ClientesModel.cs](../backend/Siged.Web/Models/Tablas/ClientesModel.cs), [ClientesController.cs](../backend/Siged.Web/Controllers/Tablas/ClientesController.cs) y [Views/Clientes/List.cshtml](../backend/Siged.Web/Views/Clientes/List.cshtml). Categorías (A14) conserva su [modelo](../backend/Siged.Web/Models/Category.cs), [controlador](../backend/Siged.Web/Controllers/CategoriesController.cs) y [vistas](../backend/Siged.Web/Views/Categories/Index.cshtml).

Los 149 módulos incorporados reutilizan el acceso a datos, las reglas de auditoría y los elementos de interfaz comunes. Las vistas de edición existen por tabla y se habilitan según la cobertura de escritura. Para comprobar la correspondencia de los archivos con el DDL y el inventario, ejecuta `./backend/Generar-MvcPorTabla.ps1 -Verificar` desde la raíz.

| Acceso | Tablas |
|---|---|
| Alta, consulta, edición y baja lógica desde formularios | 64 tablas habilitadas en [TableRegistry](../backend/Siged.Web/Data/TableRegistry.cs), incluidas las evaluaciones de proveedor B08 y las asignaciones de puesto C05. |
| Alta, consulta, edición y baja durante la preparación | 21 tablas. B11, B12, B13, B14, B18, B19, B28, B29, B45, B46, B47, B48, C16, C17, C18, C20, C22, C23, C29, C30 y C46. Se conserva el documento de origen en las partidas. C22 cubre borradores manuales. |
| Operación desde un flujo | 40 tablas, incluidas A08 y A20. Los cambios se aplican desde operaciones como privacidad, alta de administradores, compras, despacho, devoluciones, precios y transferencias. |
| Consulta y auditoría | 25 tablas consultables desde el directorio. Las operaciones correspondientes se describen en la matriz y en la revisión de pendientes. |

El directorio permite buscar por nombre, ID o grupo y filtrar por módulo. Los listados buscan por clave o por los campos de texto permitidos. **Mostrar todas las columnas y auditoría** amplía la consulta y conserva el filtro al paginar. Las categorías ofrecen la misma opción desde su pantalla propia. Las columnas protegidas continúan excluidas de las respuestas web.

El filtro **Operación disponible** usa la misma clasificación que las etiquetas de cada tabla. Las tablas con flujo muestran esa modalidad aunque también estén disponibles desde el directorio para consulta.

Para una base PostgreSQL que venía de una preparación parcial, el [script 11 de permisos](../base-datos/postgresql/11_permisos_operaciones_administrativas.sql) incluye los permisos de escritura para los 22 formularios que se identificaron sin acceso. Entre ellos están promociones, cotizaciones, facturas de proveedor, conteos y recibos de nómina.

## Pendientes por tabla

Las 25 tablas de **Consulta y auditoría** tienen estas acciones candidatas. Para definir validaciones, permisos y pruebas de cada operación, consulta la [matriz CRUD](MATRIZ-CRUD-WEB.md).

| IDs | Operación por diseñar o habilitar |
|---|---|
| A09 | Vincular y revocar medios de pago simulados. |
| A22, A27, A28, A29 | Abrir y cerrar caja. Registrar y compensar movimientos. Preparar y conciliar cortes. Emitir y cancelar comprobantes simulados. |
| A45, A50 | Aplicar y revertir redenciones de cupones. Acumular y canjear puntos con movimientos compensatorios. |
| B20 | Conciliar las partidas de factura contra recepciones confirmadas y registrar sus correcciones. |
| B30, B44 | Autorizar y revertir ajustes de inventario. Confirmar mermas y documentar su resolución. |
| C14 | Corregir asistencias. |
| C24, C26, C27, C28 | Abrir y cerrar períodos contables. Registrar y revertir movimientos bancarios simulados. Aplicar y revertir pagos o cobros vinculados. |
| C32, C33, C35, C38 | Gestionar roles, permisos y asignaciones con protección del último acceso administrativo. Enrolar o revocar factores de autenticación. |
| C40, C42 | Generar bitácoras y detalles desde los actos auditados. Rectificar mediante un evento vinculado. |
| C43, C44 | Presentar solicitudes de autorización y registrar o revocar decisiones. |
| C49, C50 | Emitir notificaciones y actualizar su lectura por destinatario. |

Las 21 tablas de preparación conservan su límite de edición. Entre sus pendientes están la publicación autorizada de políticas C46 y el cierre operativo de períodos de nómina C17.

En **Tablas del sistema**, registra la factura simulada en MXN en B19 y agrega sus partidas en B18. Ambos formularios permiten editar borradores y darles de baja con auditoría. Da de baja las partidas activas antes de retirar la cabecera. La liberación de facturas y el registro de documentos correctivos conservan sus flujos pendientes. Para instalaciones existentes con PostgreSQL, aplica `Completar-PreparacionLocal.ps1 -SoloOperaciones` para actualizar permisos.

## Evaluaciones, asignaciones y privacidad

En **Tablas del sistema**, abre B08 para registrar evaluaciones de proveedor. El sistema guarda al administrador de la sesión como evaluador. C05 exige que la fecha de término, cuando se capture, sea posterior al inicio. En C17 puedes preparar períodos de nómina en borrador. El sistema valida el rango y rechaza cruces con períodos activos. Si existen recibos activos del período, protege su código y fechas.

El cliente entra en **Mi privacidad** para elegir un tipo de solicitud, recibir un folio, consultar su estado y cancelar solicitudes propias que siguen recibidas. Desde **Cuentas y configuración → Solicitudes de privacidad**, un administrador con permiso de gestionar cuentas puede registrarlas para clientes activos, pasarlas a revisión y después resolverlas o cancelarlas. La cancelación conserva el folio y cada cambio de estado queda en la bitácora C41.

## Inicio administrativo y publicación de productos

**Inicio** muestra los pedidos por despachar, devoluciones solicitadas, SKU con hasta cinco unidades disponibles y transferencias con piezas en tránsito. Cada contador abre la lista o la sección filtrada que corresponde y respeta los permisos del administrador. El menú se agrupa por Catálogo, Ventas y devoluciones, Inventario y compras, y Cuentas y configuración.

En **Catálogo → Publicar producto**, captura nombre, marca, categoría, SKU, precio y una foto opcional en JPG, PNG o WebP de hasta 4 MB. La operación guarda A11, A12, A18 si se adjuntó foto y A20 en una transacción. La foto se sirve desde `wwwroot/imagenes/catalogo`. Respalda esa carpeta junto con la base cuando uses imágenes propias. La ficha de estado indica si el SKU tiene precio y piezas disponibles. Las existencias se incorporan al confirmar la recepción que corresponda.

El ensayo por HTTPS en bases aisladas de ambos gestores verificó el tablero, los filtros, la publicación con foto, el rechazo a clientes y la reversión del alta por un precio inválido. La ficha pública del catálogo mostró la descripción, la imagen, el precio y el estado de existencias del SKU de prueba.

La modificación y la baja guardan actor y hora UTC. Los formularios validan campos, claves foráneas activas y ediciones obsoletas. La baja bloquea dependencias activas. La emisión, confirmación, contabilización, reversión y corrección histórica se documentan en la [matriz de operaciones](MATRIZ-CRUD-WEB.md) como flujos pendientes de implementación cuando se requieran.

La web convierte las marcas de auditoría, los vencimientos y los campos con fecha y hora a la zona horaria del equipo que ejecuta SIGED. En la instalación local se usa la zona configurada en Windows. Los formularios interpretan las horas capturadas en esa misma zona y las convierten a UTC para almacenarlas en ambos gestores. Los campos que contienen solo una fecha o solo una hora conservan su valor.

Los listados y fichas consultan las claves foráneas en el gestor activo y muestran el nombre, folio o código disponible junto al ID. En A24, **Producto vendido** reúne las líneas de caja y de pedidos web con el nombre y SKU de A11–A12. El detalle conserva la referencia de origen. Cuando la tabla relacionada carece de una etiqueta descriptiva, la web presenta el identificador.

## Selector y sesión

1. El administrador abre **Gestor de base de datos**. El servidor exige el rol `WEB_ADMIN` y el permiso vigente `WEB_GESTIONAR_CUENTAS`. El cliente recibe un rechazo en la página y en el envío directo de la acción.
2. El administrador elige el destino, confirma y escribe su contraseña web de ese gestor. La app deja terminar las peticiones en curso y verifica la conexión, las 150 tablas, la cuenta y su permiso administrativo en el destino.
3. Si todo coincide, el servidor registra `CAMBIO_GESTOR` en C41, activa el destino y entrega al administrador una sesión válida allí. Las otras sesiones vuelven al inicio de sesión y los formularios abiertos con el gestor anterior caducan. Si falla la validación, se mantiene el gestor actual.

El cambio reapunta las peticiones del proceso web en ejecución. SQL Server y PostgreSQL conservan sus datos y sus propias credenciales. El proceso vuelve a iniciar con SQL Server al reiniciar. La demostración con datos ya cargados cubre el cambio de conexión. El traslado y la sincronización de los datos del negocio, así como los objetivos de continuidad de la guía, se tratan en el [informe comparativo](COMPARATIVO-SQLSERVER-POSTGRESQL.md).

La preparación local usa la contraseña de `postgres` solo durante el aprovisionamiento. Crea la cuenta de conexión `siged_web` con lectura de las tablas y permisos de escritura sobre los recursos habilitados. Guarda su conexión en los secretos de usuario de .NET. Conserva las contraseñas web existentes de PostgreSQL y reutiliza los verificadores del SQL Server para las cuentas de demostración nuevas bajo el mismo procedimiento.

## Contraseñas y rúbrica

La guía del integrador §2.2 admite algoritmos de derivación robusta como PBKDF2 y §4.2 pide contraseñas hasheadas en los datos de SQL Server. SIGED usa **PBKDF2-HMAC-SHA256 con 600,000 iteraciones y una sal aleatoria por cuenta**. Guarda el verificador en C31 y compara en tiempo constante. La conexión web usa HTTPS. La guía trata por separado las contraseñas de consola y VTY de los conmutadores en §4.3. [Guía original](rubrica/Proyecto-Integrador-V-Semestre-corregido.pdf).

## Validación ejecutada

La solución compiló sin avisos. El [ensayo HTTPS](../pruebas/Probar-PilotoWeb.ps1) pasó 56 comprobaciones. Abrió los 150 listados en ambos motores, probó el CRUD genérico con marcas en ambos, probó categorías en ambos y verificó el alta de una solicitud con partida en borrador en SQL Server. También comprobó el rechazo al cliente, la protección de una póliza contabilizada y el viaje SQL Server → PostgreSQL → SQL Server, incluido un intento fallido que conservó el gestor activo. Se usaron bases aisladas con datos de prueba. [Reporte de ejecución](../evidencias/web/cambio-gestor-20261129.txt).

En la revisión con MVC por tabla se verificaron los 150 conjuntos de archivos y se compiló en Debug y Release sin errores ni advertencias. El primer arranque quedó bloqueado por el Control de aplicaciones de Windows con `0x800711C7`. La compilación posterior arrancó normalmente y el ensayo HTTPS de Compras y Recepción abrió el listado y detalle de las 150 tablas en ambos motores. [Evidencia inicial de estructura](../evidencias/web/mvc-estructura-20261129.txt) · [Ensayo posterior](../evidencias/web/compras-recepcion-20261129.txt).

El ensayo HTTPS `-ProbarPrecios` verificó en SQL Server y PostgreSQL el alta, búsqueda, edición y baja lógica de listas de precios, la vista completa con auditoría, el filtro del directorio, la creación de un borrador C46 y la protección de versiones publicadas. También cotejó que A20 conserva el precio anterior al reemplazarlo y que cerrar la vigencia retira el importe del catálogo.

El ensayo HTTPS `-ProbarCrudAmpliado -ProbarPostgreSql` verificó ambos gestores en bases aisladas. Probó alta, consulta, edición, baja lógica y conservación del registro de B08, C05 y C17, el rechazo de períodos superpuestos y los permisos administrativos. En A08 comprobó la creación desde una cuenta de cliente, la revisión y resolución desde administración, el registro de los tres eventos en C41 y el bloqueo de consulta y cancelación de solicitudes ajenas.
