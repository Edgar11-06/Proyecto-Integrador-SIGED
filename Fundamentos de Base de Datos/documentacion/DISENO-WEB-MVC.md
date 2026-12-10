# SIGED · Diseño MVC del inicio de sesión y panel administrativo

Diseño de interfaces y casos de aceptación para **Análisis y Modelado de Sistemas de Información (AMSI)**. Cubre el inicio de sesión, el panel y el piloto de categorías de producto. La [matriz CRUD](MATRIZ-CRUD-WEB.md) recoge las 150 tablas. Se reutilizan las cuentas de demostración aprovisionadas en SQL Server. El [piloto implementado](#implementación-del-piloto) usa ASP.NET Core MVC y EF Core sobre .NET 10.

## Responsabilidades de MVC

~~~mermaid
flowchart LR
    U["Cliente o administrador"] --> V["Vista · acceso, tienda o panel"]
    V --> C["Controlador · sesión, permisos y petición"]
    C --> M["Modelo · validaciones, reglas y auditoría"]
    M --> R["Repositorio · consultas parametrizadas y transacciones"]
    R --> DB[("tienda_departamental")]
    M --> C
    C --> V
~~~

| Parte | Responsabilidad |
|---|---|
| Modelo | Representar cada recurso A01–C50, aplicar validaciones de negocio y ejecutar altas, cambios y bajas con el actor y el instante de auditoría. Las operaciones que afectan varias filas se confirman en una transacción. |
| Vista | Mostrar formularios, listados, detalles y mensajes cerca del campo que requiere corrección. Los filtros admiten registros activos e inactivos para el administrador. La tienda muestra el catálogo publicado y las operaciones propias del cliente. |
| Controlador | Resolver el recurso por su ID dentro de la matriz, comprobar sesión y permiso en el servidor en cada petición, validar el formulario y llamar al modelo. Los formularios de escritura requieren protección contra CSRF. |
| Repositorio | Ejecutar consultas parametrizadas con columnas y tablas predefinidas. La primera integración leerá `dbo` en SQL Server. El repositorio de PostgreSQL usará `siged` y se verificará con la misma matriz de aceptación. |

## Acceso y autorización

1. El controlador recibe identificador y contraseña por un canal protegido. Busca C31 y verifica `activa` y `aud_activo`. Se reutiliza el formato PBKDF2-HMAC-SHA256 de las cuentas existentes y la comparación de tiempo constante. Los errores se muestran con un mensaje genérico y se aplica un límite de intentos según CU-05.
2. Al validar la cuenta, registra el intento en C37 y emite una nueva sesión vinculada a C36. La cookie se configura con `HttpOnly`, `Secure` bajo HTTPS y `SameSite`. La sesión queda revocada al cerrar sesión y se verifica cada vez que se accede a una pantalla protegida.
3. El servidor comprueba que C31–C35, la asignación vigente y la sesión autorizan la acción solicitada. `admin.demo` entra al panel. `cliente.demo` llega a la tienda, donde sus carritos, pedidos y devoluciones se limitan al cliente asociado a su sesión.
4. Se propone agregar el permiso de aplicación `WEB_GESTIONAR_TABLAS` a `WEB_ADMIN` como acceso general al panel, con validación de operación y estado según cada recurso. Las cinco autorizaciones actuales del administrador siguen respaldando sus flujos específicos. El permiso general necesita aprovisionamiento y comprobación al implementar.
5. La sesión ausente lleva a Inicio de sesión. Un cliente autenticado que solicita una pantalla administrativa recibe acceso denegado, incluso si escribe la ruta directamente. Al revocar el rol efectivo o finalizar la sesión, se rechaza la siguiente solicitud protegida.

[Caso CU-05 con secuencia de autenticación](CASO-AUTENTICACION.md) · [Cuentas y permisos](PERMISOS-WEB.md).

## Bocetos de las pantallas

**Inicio de sesión**

~~~text
SIGED
Iniciar sesión

Usuario       [__________________________]
Contraseña    [__________________________] [Mostrar]

              [Entrar]
~~~

Los campos llevan etiqueta visible. La contraseña se oculta al abrir la pantalla. En caso de rechazo, se conserva el identificador y se limpia el campo de contraseña. Mensaje previsto: «No se pudo iniciar sesión. Verifica tus datos e inténtalo de nuevo». La navegación con teclado sigue el orden de lectura.

**Panel administrativo · Comercio / Productos y precios / Categorías**

~~~text
SIGED  /  Administración                        admin.demo  [Cerrar sesión]

Comercio              Categorías de producto                     [Nueva categoría]
  Clientes y cuentas  Buscar por código o nombre [________]  Estado [Activas v]
  Productos y precios
    Categorías        Código        Nombre             Categoría padre   Acciones
  Ventas físicas      ELECTRONICA   Electrónica        —                 [Ver] [Editar] [Dar de baja]
  Comercio electrónico
  Promociones y       AUDIO         Audio              Electrónica       [Ver] [Editar] [Dar de baja]
  posventa
Logística
Administración
~~~

El menú lateral reproduce los submódulos de la matriz. El filtro Estado ofrece Activas, Inactivas y Todas. La tabla vacía indica que no hay resultados y permite limpiar filtros. El detalle muestra auditoría y explica si la baja está bloqueada. Los mensajes de confirmación y error se anuncian al lector de pantalla.

**Formulario A14**

~~~text
Nueva categoría

Código *           [__________________________]
Nombre *           [__________________________]
Categoría padre    [Sin categoría padre     v]

                   [Cancelar]  [Guardar]
~~~

El formulario de edición reutiliza esos campos. La confirmación de baja muestra el nombre y el código de la categoría y pide confirmación. Si se detecta una dependencia activa, la pantalla identifica si se trata de productos o subcategorías y permite volver al listado.

## Piloto A14 · Categorías de producto

| Campo | Regla de interfaz y servidor |
|---|---|
| `id` | Identificador generado. Se usa internamente para cargar una fila. |
| `codigo` | Obligatorio, máximo 40 según el dominio físico y único, incluidas las filas inactivas. El modelo valida el código antes de persistir y traduce la restricción de unicidad a un error de campo. |
| `nombre` | Obligatorio, máximo 120 según el dominio físico. Se conserva el texto en Unicode. |
| `padre` | Opcional. El selector ofrece categorías activas por nombre y código. El modelo impide seleccionar la propia categoría o una descendiente. |
| Auditoría | Se presenta en el detalle como datos de solo lectura. La aplicación toma el actor de la sesión, usa UTC y guarda actor e instante al crear, editar o dar de baja. |

| Acción | Ruta provisional | Resultado |
|---|---|---|
| Consultar | `GET /admin/categorias` y `GET /admin/categorias/{id}` | Lista paginada y detalle con filtro de estado. |
| Crear | `GET /admin/categorias/nueva` y `POST /admin/categorias` | Crea categoría activa. Registra actor e instante de creación. |
| Modificar | `GET /admin/categorias/{id}/editar` y `POST /admin/categorias/{id}/editar` | Guarda el cambio y su auditoría. Si otro usuario modificó la fila desde que se abrió, pide recargar. |
| Dar de baja | `POST /admin/categorias/{id}/baja` | Actualiza auditoría de modificación y de baja, y pone `aud_activo` en falso. Si ya estaba inactiva, informa su estado y conserva la auditoría previa. |

Se propone bloquear la baja si existen subcategorías activas A14 o productos activos A11 vinculados. Verificar dependencia, estado y concurrencia dentro de la transacción de escritura. Para prevenir ciclos jerárquicos concurrentes se validará el recorrido de ancestros con control de concurrencia en el repositorio. La política evita dejar un producto visible con categoría inactiva y requiere aprobación como regla de la aplicación.

## Criterios de aceptación previstos

| Caso | Acción y resultado esperado |
|---|---|
| MVC-01 | Iniciar sesión con ambas cuentas. El administrador llega al panel y el cliente a la tienda. |
| MVC-02 | Intentar abrir la lista y enviar solicitudes de escritura como cliente. El servidor deniega las cuatro operaciones y los datos conservan su estado anterior. |
| MVC-03 | Usar contraseña incorrecta, sesión revocada o sesión vencida. El servidor mantiene protegidas las rutas y registra el resultado de autenticación cuando corresponda. |
| A14-01 | Crear una categoría de prueba con una categoría padre activa y abrir su detalle. Se muestran código, nombre, padre y auditoría de creación. |
| A14-02 | Cambiar el nombre. Se conserva la creación y se registran usuario e instante de modificación. Una edición simultánea detecta el conflicto. |
| A14-03 | Intentar duplicar código, seleccionar un padre inexistente o formar un ciclo. Cada envío falla y el formulario muestra el motivo aplicable. |
| A14-04 | Dar de baja una categoría sin dependencias activas. Desaparece del listado Activas, aparece en Inactivas y conserva identidad y auditoría. |
| A14-05 | Intentar dar de baja una categoría con producto o subcategoría activos. El servidor explica el bloqueo y conserva el registro activo. |
| A14-06 | Repetir la baja sobre una categoría inactiva. Se conserva la primera marca de baja. |

Para aprobar el piloto, los casos anteriores deben ejecutarse con datos de prueba y registrar evidencias. Para extenderlo, cada ID de la matriz debe probar sus cuatro acciones y la denegación al cliente. Los casos de reversión, corrección o revocación requieren pruebas del flujo particular.

## Implementación del piloto

- [Solución de Visual Studio](../SIGED.sln). El proyecto `Siged.Web` permite iniciar y cerrar sesión, consultar el catálogo como cliente y crear, listar, consultar, editar y dar de baja categorías como administrador. Para A14 usa el permiso existente `WEB_GESTIONAR_CATALOGO` asignado a `WEB_ADMIN`. El permiso general `WEB_GESTIONAR_TABLAS` sigue como propuesta para la ampliación.
- C36 guarda un resumen SHA-256 de la credencial aleatoria de sesión. El navegador recibe la credencial en una cookie segura, con vigencia de ocho horas. El servidor revisa la sesión, la vigencia de la asignación y el permiso efectivo en cada petición protegida. C37 registra éxito o rechazo. El formulario limita los intentos a diez por minuto e IP en el proceso local.
- A14 usa transacciones serializables y un bloqueo de aplicación por jerarquía. El control de edición compara el instante de la última modificación. La baja exige confirmar y valida productos publicados y subcategorías activas. Las marcas de auditoría se guardan en UTC.
- El catálogo del piloto es de consulta e incluye precios vigentes de listas activas en MXN. El carrito, pedidos, devoluciones, segundo factor, el resto de los CRUD y el acceso a PostgreSQL desde la web quedan para los incrementos siguientes.

La solución compiló sin advertencias. El [ensayo de integración](../pruebas/Probar-PilotoWeb.ps1) pasó 27 comprobaciones por HTTPS contra la base aislada `siged_web_pruebas`, cargada con el DDL y DML del proyecto. Se verificaron el inicio de sesión de ambos roles, la credencial incorrecta, las rutas administrativas y el formulario sin token. Para A14 se probaron alta, consulta, edición, conflicto de edición, unicidad, padre inválido, ciclo y baja con auditoría, incluidos los bloqueos por dependencias y la baja repetida. Se comprobó el rechazo de una cookie reutilizada después del cierre de sesión. Quedan por probar por separado el vencimiento por tiempo de sesión y el cambio de gestor.

La ampliación posterior incorporó el [panel de 150 tablas y el cambio de gestor en ejecución](WEB-GESTORES-Y-CRUD.md), con pruebas en SQL Server y PostgreSQL.
