# Cuentas y permisos web de SIGED

El usuario eligió la opción de dos roles. Los permisos siguientes se cargan en C31–C35 mediante el aprovisionamiento de SQL Server.

| Acción propuesta para la web | Cliente `WEB_CLIENTE` | Administrador `WEB_ADMIN` |
|---|---|---|
| Consultar catálogo publicado | Sí | Gestiona el catálogo desde el panel. |
| Gestionar carrito, crear pedidos y consultar compras | Sí, únicamente las propias | Gestiona pedidos desde el panel. |
| Devoluciones | Solicita la devolución de una compra propia. | Revisa las solicitudes. |
| Catálogo, variantes, precios e inventario | Consulta la información publicada. | Gestiona datos y operaciones autorizadas. |
| Cuenta web | Crea su cuenta desde el login o activa su ficha existente con el código entregado por el administrador. | Habilita o recupera el acceso de una ficha tras verificar la identidad del cliente. |
| Panel de las 150 tablas A01–C50 | — | Puede crear, consultar, modificar y dar de baja registros desde los formularios y flujos de cada tabla. |

La cuenta cliente referencia un perfil A01. La cuenta administradora referencia un perfil interno C11. Son cuentas de la aplicación. El servidor web deberá verificar el permiso y, para las operaciones propias, vincular el recurso con el cliente de la sesión. La carga de permisos prepara los datos. La validación de inicio de sesión y la autorización en cada operación se implementarán con la web.

## Alcance confirmado y diseño MVC

La página web se organizará con el patrón Modelo–Vista–Controlador (MVC). El modelo aplicará reglas de negocio, validará relaciones y registrará la auditoría. Las vistas mostrarán la tienda para el cliente y el panel para el administrador. Los controladores revisarán sesión y permisos en cada petición y coordinarán las operaciones del modelo.

La [matriz CRUD A01–C50](MATRIZ-CRUD-WEB.md) indica por tabla el menú, los campos de alta y edición, las referencias, las reglas de modificación y baja y las pruebas propuestas. El [diseño MVC](DISENO-WEB-MVC.md) describe el acceso, el panel y el piloto A14. Los catálogos podrán usar formularios reutilizables. Las ventas confirmadas, las pólizas contabilizadas y la auditoría requieren flujos de corrección, reversión o anulación que respeten el historial. La gestión de credenciales usará alta o restablecimiento mediante una nueva contraseña y mantendrá ocultos los verificadores y tokens.

La acción Eliminar se implementará como [baja lógica](AUDITORIA-TRANSVERSAL.md). Las altas, modificaciones y bajas tomarán el usuario de la sesión y registrarán fecha y hora. El acceso administrativo abarcará las 150 tablas desde la aplicación con los permisos de base de datos necesarios para esas operaciones.

## Registro y activación de clientes

- **Registro nuevo.** En el login, **Crear cuenta** pide nombre, usuario, correo y una contraseña de al menos 12 caracteres. En una sola transacción, la aplicación crea la ficha A01, el contacto A03, la cuenta C31 y la asignación C34 a `WEB_CLIENTE`. Si el correo está registrado como contacto activo, se debe solicitar la activación de la ficha. El correo nuevo queda pendiente de verificación y no se usa para entregar códigos.
- **Ficha existente.** En **Tablas del sistema → Clientes → Ver → Habilitar acceso web**, un administrador con `WEB_GESTIONAR_CUENTAS` verifica la identidad y genera un código. Si la ficha carece de cuenta, el administrador elige su usuario inicial. Si ya tiene cuenta, se conserva el usuario. El código se entrega al cliente identificado.
- **Activar o recuperar acceso.** El cliente escribe usuario, código y la contraseña nueva. El código vence en 30 minutos y se consume en una sola transacción. Generar otro invalida el anterior. El cambio de contraseña revoca las sesiones previas de la cuenta. Se conserva el ID de cliente y su historial.
- **Seguridad.** C39 guarda el SHA-256 de un código aleatorio de 32 bytes. C31 guarda el verificador PBKDF2-HMAC-SHA256. La aplicación limita los intentos de registro y activación, valida el rol y registra auditoría. La entrega del código es manual en esta versión.

El perfil de SQL Server usa la conexión del proyecto. Para habilitar estas escrituras en PostgreSQL local, vuelve a ejecutar el [configurador de PostgreSQL](../README.md#abrir-la-web-en-visual-studio) y reinicia la depuración.

El ensayo HTTPS completó **31 comprobaciones** con bases aisladas de SQL Server y PostgreSQL. Probó el inicio de sesión tras registrarse, la vinculación con una ficha existente, la restricción administrativa, el uso único del código y la permanencia del ID del cliente. En SQL Server también se comprobó el restablecimiento de una cuenta activa y el rechazo de la contraseña y la sesión anteriores. [Reporte de pruebas](../evidencias/web/cuentas-clientes-20261129.txt).

También pasaron las 79 comprobaciones previas del panel, Compras y cambio de gestor tras separar el límite de intentos del login y el del selector. Se verificaron en solo lectura los permisos de escritura necesarios en la instalación local de PostgreSQL.

## Crear las dos cuentas de demostración

Desde la raíz del proyecto, con Windows PowerShell y autenticación integrada de Windows, ejecuta:

```powershell
& ".\base-datos\sqlserver\Crear-CuentasWeb.ps1" -Servidor "TU_INSTANCIA" -BaseDatos "tienda_departamental"
```

Sustituye `TU_INSTANCIA` por el nombre de servidor que usas en SSMS. Para una instancia local de pruebas con certificado autofirmado que hayas verificado, se puede pasar `-ConfiarCertificadoServidor`. La cuenta de Windows que conecta debe tener permiso para insertar los perfiles, las cuentas y sus asignaciones. Las tablas en `dbo` y sus campos de auditoría deben existir en `tienda_departamental`.

El script pide y confirma dos contraseñas distintas mediante entrada oculta. Los identificadores predeterminados son `cliente.demo` y `admin.demo`. Se pueden cambiar mediante `-Cliente` y `-Administrador`. No se escribe la contraseña en el repositorio. Cada verificador usa PBKDF2-HMAC-SHA256, 600,000 iteraciones, una sal aleatoria de 16 bytes y una clave derivada de 32 bytes. C31 guarda los bytes ASCII en formato `pbkdf2-sha256$iteraciones$salBase64$verificadorBase64`. El servidor lee ese formato y verifica el valor con una comparación de tiempo constante. El registro y el restablecimiento generan verificadores con los mismos parámetros. Las cuentas de la carga general que están inactivas siguen su propio propósito de prueba.

El archivo `05_credenciales_web.sql` recibe parámetros desde el script y crea las dos cuentas, dos roles y diez permisos en una transacción. Al terminar muestra cada cuenta, su rol y el número de permisos. Si ya existe alguna cuenta o alguno de los roles web, aborta la operación sin sobrescribir las contraseñas existentes.

## Documentos legales en el registro

La edición web `2026-12-02` toma el aviso de privacidad integral del apartado 6.1.1 y los términos y la EULA del apartado 6.4 de [SIGED Legislación](../../Taller de Legislación Informática/Documentación_SIGED_Legislacion.pdf). El aviso de términos de uso muestra la cláusula «Aceptación y uso de la tienda» de ese mismo apartado. Antes de los campos de registro, **Leer los cuatro documentos en otra pestaña** abre la página pública `/legal/2026-12-02/documentos`, con un índice y los textos completos. También se puede abrir desde **Información legal**, al pie del portal. La implementación de esas páginas pertenece al código del proyecto SIGED, no a los entregables de esta materia.

El servidor requiere cuatro casillas y coteja la versión mostrada. Una versión desactualizada obliga a leer y volver a marcar las casillas. A07 registra dos aceptaciones de términos y dos acuses de lectura, con la versión, la cuenta y la fecha y hora. Los insertos forman parte de la misma transacción que crea la cuenta. El acuse de EULA es una lectura informativa. El documento reserva su aceptación empresarial al representante autorizado. El aviso de privacidad contempla promociones voluntarias y el registro no incorpora un consentimiento promocional.

Las cuentas existentes pueden consultar los documentos en la tienda. La aceptación se registra al completar el formulario de alta pública. Para actualizar los textos, conserva el directorio de la edición anterior y publica una nueva versión con su ruta propia. A07 conserva la versión que vio cada cliente.

En una instalación PostgreSQL ya configurada, actualiza los permisos con el [configurador del README](../README.md#abrir-la-web-en-visual-studio) o concede `INSERT` a `siged_web` sobre `siged.consentimientos_cliente` con un usuario autorizado. La actualización utiliza la tabla A07 existente.

El ensayo por HTTPS del 2 de diciembre de 2026 verificó en ambos gestores aislados que faltar una casilla o enviar una versión anterior impide el alta. El registro válido creó los cuatro actos de A07. Se usó la misma contraseña en dos cuentas de ensayo y se verificó que sus sales fueran distintas y que ambas cuentas pudieran iniciar sesión. La revisión de formato de la instalación local se hizo con conteos, sin extraer valores de verificadores.

## Alta de administradores desde el panel

En **Administración → Crear administrador**, un usuario con rol `WEB_ADMIN` y permiso `WEB_GESTIONAR_CUENTAS` captura el nombre, usuario y contraseña de la cuenta nueva. El servidor vuelve a verificar la contraseña de quien autoriza el alta y asigna el rol `WEB_ADMIN`. El sistema genera automáticamente la ficha interna con un número `ADM-WEB-` para cumplir la relación entre C31 y C11.

La ficha interna, el alta, la asignación del rol y el evento `ALTA_ADMIN_WEB` se guardan juntos en el gestor activo. El alta utiliza C11, C31, C34 y C41, y la contraseña nueva conserva el verificador PBKDF2 del resto de las cuentas. La ficha de cliente y el registro público mantienen su flujo propio. Cada gestor conserva sus cuentas administrativas locales.

El registro web guarda los nombres de usuario en minúsculas. Al iniciar sesión se admite la escritura con mayúsculas para esos nombres. Si una cuenta anterior conserva una escritura exacta específica, el inicio de sesión da prioridad a esa coincidencia.

En **Tablas del sistema → Usuarios (C31)**, usa **Crear administrador** para el alta o **Gestionar cuenta** en la fila de un usuario para cambiar su nombre o darlo de baja. Ambas acciones de gestión requieren el permiso de gestión de cuentas y la contraseña administrativa actual. La baja es lógica, revoca sesiones y códigos pendientes, y excluye la propia cuenta del administrador en sesión. El cambio de nombre invalida los códigos pendientes y conserva los vínculos de la cuenta. Los cambios registran actor y fecha en el gestor activo.

El ensayo por HTTPS verificó en SQL Server y PostgreSQL que el visitante es enviado al inicio de sesión, el cliente recibe HTTP 403, una contraseña administrativa incorrecta impide el alta y un reenvío conserva una sola cuenta. La cuenta nueva pudo iniciar sesión y abrir el formulario de administración. Se usaron bases aisladas.

