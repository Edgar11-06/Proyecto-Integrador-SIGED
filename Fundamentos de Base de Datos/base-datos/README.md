# SIGED — Scripts de base de datos

Los dos conjuntos crean las 150 tablas A01–C50. En SQL Server se crean en `dbo` y en PostgreSQL en `siged`. Los archivos de cada conjunto se ejecutan en orden sobre una **base de pruebas nueva y vacía** cuyo nombre elijas. La creación no borra objetos ni crea la base que contiene el esquema.

| Archivo | Contenido |
|---|---|
| `01_esquema_SIGED.sql` | 150 tablas, cada una con `id` como primera columna y única PK, seis columnas almacenadas de auditoría y una de vigencia calculada, 700 FK y 172 índices únicos. Incluye protección contra `DELETE` físico. La vigencia virtual requiere PostgreSQL 18 o posterior. |
| `02_muestra_SIGED.sql` | Cinco filas ficticias para cada una de diez tablas de catálogo y ubicación, 50 filas en total. |
| `02_carga_completa_SIGED.sql` | Carga académica alternativa con 907 filas, al menos cinco en cada una de las 150 tablas. Los modelos del catálogo se verificaron en fuentes oficiales. |
| `03_verificar_SIGED.sql` | Comprueba tablas, FK, columnas de auditoría, muestra, rechazos de integridad y una baja lógica de prueba que se revierte. |
| `04_migrar_auditoria.sql` | Migración histórica para bases anteriores a la auditoría. Agrega los campos en el formato de la versión intermedia. |
| `12_migrar_identidad_auditoria.sql` | Convierte la auditoría de texto en referencias a C31 y cambia la clave primaria de B50. Consulta el procedimiento de respaldo y migración. |
| `13_probar_identidad_auditoria.sql` | Comprueba las 150 PK, la vigencia calculada y que cada una de las 450 FK de auditoría rechace un usuario inexistente. Se ejecuta sobre una copia cargada. |
| `14_migrar_vigencia_calculada.sql` | Convierte la vigencia almacenada en calculada en las 150 tablas de bases existentes con auditoría relacional. Comprueba la equivalencia de los valores previos y revierte toda la migración ante un error. |

Consulta [auditoría y baja lógica](../documentacion/AUDITORIA-TRANSVERSAL.md) para ver los siete campos, las identidades técnicas y la conversión de los datos anteriores.

## Actualizar la vigencia en una base existente

Verifica que los dos destinos tengan la migración 12, detén la aplicación y respalda ambos gestores. Aplica el script 14 de cada motor con acceso administrativo y ejecuta el script 13 sobre copias de prueba cargadas. En PostgreSQL aplica también el [script 11](postgresql/11_permisos_operaciones_administrativas.sql) con el propietario del esquema para habilitar en `siged_web` los formularios administrativos autorizados. Arranca la versión web compilada con soporte para la vigencia calculada una vez actualizados los dos destinos. En los UPDATE de baja registra actor y fecha de baja y de modificación. La aplicación puede seguir consultando `aud_activo`.

## Carga completa con productos reales

Después de crear el esquema, ejecuta `02_carga_completa_SIGED.sql` del motor que uses. Se recomienda una base de pruebas vacía con el esquema actualizado. Para SQL Server, las tablas deben estar en `dbo`. Esta carga sustituye la muestra reducida y comprueba su propia cobertura. `03_verificar_SIGED.sql` se diseñó para los códigos y cantidades de la muestra reducida.

El script inserta en una transacción y utiliza los identificadores generados por el motor. Si ocurre un error, se revierte la carga. Al completar muestra las filas insertadas por cada ID A01–C50. Ejecuta esta carga una sola vez por base de pruebas.

### Verificar la carga completa y las cuentas en SQL Server

Abre [06_verificar_carga_completa.sql](sqlserver/06_verificar_carga_completa.sql) en una pestaña nueva de SSMS, selecciona `tienda_departamental` y ejecútalo después de cargar los datos y crear las cuentas con sus identificadores predeterminados. Incluye la cobertura por tabla y comprueba que `cliente.demo` y `admin.demo` tengan los cinco permisos previstos cada uno. Los conteos pueden superar las 907 filas si también existen las cuentas web u otros datos. La comprobación combina mínimos por tabla con marcadores de la carga.

Captura los resultados de estructura, cobertura, catálogo y permisos. La última cuadrícula muestra los rechazos por código duplicado, clave foránea inválida, borrado físico y la baja lógica revertida. Los datos se conservan. Los intentos de inserción rechazados pueden dejar saltos en los identificadores de tipo IDENTITY. Ver la lista de permisos comprueba la configuración almacenada. La autorización desde la web requiere sus propias pruebas.

Para el entregable de consultas, ejecuta [07_consultas_integrador.sql de SQL Server](sqlserver/07_consultas_integrador.sql) en SSMS con `tienda_departamental` seleccionada. Se obtienen diez cuadrículas, en orden Q01–Q10. PostgreSQL tiene un [archivo equivalente](postgresql/07_consultas_integrador.sql). El [documento de álgebra relacional](../documentacion/CONSULTAS-ALGEBRA-SIGED.md) describe cada pregunta y su interpretación.

El catálogo usa modelos, marcas y variantes públicas. Los precios en MXN son ejemplos. Los SKU internos, lotes, ventas, reseñas, facturas, pagos, personas y proveedores se simulan. Las cuentas de acceso están deshabilitadas y sus valores binarios de prueba no sirven como credenciales. Las referencias A18 del conjunto enlazan a la ficha oficial del producto.

| Producto cargado | Variante de referencia | Fuente |
|---|---|---|
| Apple iPhone 16 | 128 GB, negro | [Apple México](https://support.apple.com/es-mx/121029) |
| Samsung Galaxy Tab S10 Ultra | Wi-Fi, gris, 256 GB | [Samsung México](https://www.samsung.com/mx/tablets/galaxy-tab-s/galaxy-tab-s10-ultra-gray-256gb-sm-x920nzaamxo/buy/) |
| Sony WH-1000XM5 | Negro | [Sony México](https://www.sony.com.mx/electronics/diadema-auriculares/wh-1000xm5/specifications) |
| Nintendo Switch – Modelo OLED | Blanco | [Nintendo México](https://www.nintendo.com/es-mx/store/products/nintendo-switch-oled-model-white-set/) |
| Logitech MX Master 3S | Grafito | [Logitech México](https://www.logitech.com/es-mx/shop/p/mx-master-3s.910-006561) |

## Catálogo adicional para la demostración web

Después de la carga completa, ejecuta `08_catalogo_demo.sql` en la base del gestor que vaya a usar la web. Hay una versión para [SQL Server](sqlserver/08_catalogo_demo.sql) y otra para [PostgreSQL](postgresql/08_catalogo_demo.sql). Ambas requieren la orden de prueba `CARGA-OC-1` y la ubicación operativa `CARGA-UBI-1`.

La ampliación agrega 16 productos con precios de muestra en MXN, 4 categorías y 4 marcas ficticias. La recepción `DEMO-CAT-REC-1` registra 255 piezas en 15 SKU, 4 de ellos con control por lote. La cuerda para saltar empieza con 2 piezas y la linterna frontal empieza agotada. Esto permite probar la cantidad máxima del carrito y la presentación de un artículo sin existencias.

Desde la raíz del proyecto, con permisos de escritura en la base de destino:

```powershell
sqlcmd -S "localhost\SQLEXPRESS" -E -C -d "tienda_departamental" -b -f 65001 -i "base-datos/sqlserver/08_catalogo_demo.sql"
psql -X -h 127.0.0.1 -p 5432 -U postgres -d tienda_departamental -v ON_ERROR_STOP=1 -f "base-datos/postgresql/08_catalogo_demo.sql"
```

En el portal de cliente, abre **Catálogo**. En administración, busca los SKU con `DEMO-CAT-` en **Inventario** y el folio `DEMO-CAT-OC-1` en **Compras y recepción**. El script muestra la carga inicial. El portal calcula las existencias actuales a partir de movimientos y reservas. Si vuelves a ejecutar el script, los datos de la demostración conservan los cambios hechos durante el uso del sistema y la recepción inicial no se duplica.

La [lámina de fotos ilustrativas](../backend/Siged.Web/wwwroot/catalogo-demo.png) se generó con ImageGen en modo integrado. El encargo fue fotografiar los 16 artículos de la carga en una cuadrícula de 4 × 4 con iluminación de estudio, fondo claro y sin marcas ni texto, siguiendo el orden de los SKU del script. Para productos propios, A18 admite imágenes servidas por la aplicación bajo `/imagenes/`.

La [lámina de electrónica](../backend/Siged.Web/wwwroot/catalogo-electronica.png) se generó con ImageGen integrado como una cuadrícula de 3 × 2 de estilo fotográfico, con fondo claro e iluminación de estudio. El encargo incluyó el iPhone 16 negro, Galaxy Tab S10 Ultra con lápiz, Sony WH-1000XM5 negro, Nintendo Switch OLED blanca, Logitech MX Master 3S grafito y audífonos Bluetooth azules, en ese orden. El catálogo muestra estas imágenes por SKU y da prioridad a una imagen local registrada en A18.

### Completar el catálogo en PostgreSQL local

El cotejo del 2 de diciembre de 2026 encontró 22 SKU en SQL Server y cinco en PostgreSQL. Para incorporar los 17 restantes, ejecuta desde la raíz del proyecto las dos cargas en `tienda_departamental`. PostgreSQL pedirá la contraseña en la terminal.

```powershell
& "C:\Program Files\PostgreSQL\18\bin\psql.exe" -X -h 127.0.0.1 -p 5432 -U postgres -W -d tienda_departamental -v ON_ERROR_STOP=1 -c "SET client_encoding TO 'UTF8';" -f "base-datos/postgresql/08_catalogo_demo.sql" -f "base-datos/postgresql/09_catalogo_audifonos_azules.sql"
```

El [script de audífonos](postgresql/09_catalogo_audifonos_azules.sql) agrega `CAT-SONY-600SONY-AZUL` con precio de $999 MXN, lote `173459` y una entrada identificada de 15 piezas en la ubicación equivalente de Saltillo. Las dos cargas son de apertura. Las operaciones posteriores pertenecen al gestor donde se registraron.

El rol local `siged_web` necesita actualizar los permisos de precios, listas de precios, aceptaciones legales y transferencias para usar esas funciones de escritura. El [configurador de PostgreSQL](../README.md#abrir-la-web-en-visual-studio) concede esos permisos con la contraseña local de `postgres`.

Para aplicar juntos el catálogo, la política de demostración y los permisos pendientes, ejecuta desde la raíz del proyecto:

```powershell
./base-datos/postgresql/Completar-PreparacionLocal.ps1
```

El comando ejecuta las cargas 08 y 09, la [preparación web 10](postgresql/10_preparacion_web_local.sql) y los [permisos de operaciones 11](postgresql/11_permisos_operaciones_administrativas.sql). La política reproduce el umbral de $100,000 MXN de SQL Server y conserva la versión y la fecha de origen. Si PostgreSQL ya tiene una política publicada, conserva esa publicación. El operador captura la contraseña local de `postgres` directamente en la terminal.

En una instalación preparada, aplica solo los permisos de evaluaciones, asignaciones, períodos de nómina y solicitudes de privacidad con `./base-datos/postgresql/Completar-PreparacionLocal.ps1 -SoloOperaciones`.

La verificación de la base local confirmó 22 SKU visibles con precio en MXN, 255 piezas registradas en `DEMO-CAT-REC-1` y 15 en `REP-CAT-SONY-REC-1`. La política publicada quedó vigente y `siged_web` dispone de los permisos de escritura indicados. Queda pendiente asignar un aprobador local distinto del preparador para tramitar decisiones de compra.

## SQL Server

Para aprovisionar las dos cuentas de la futura web, consulta [cuentas y permisos web](../documentacion/PERMISOS-WEB.md). El script pide las contraseñas al ejecutarse y asigna los roles Cliente y Administrador.

Las tablas nuevas aparecen como `dbo.clientes`, `dbo.ventas`, etc. El nombre de la base se elige al crearla. La migración de auditoría conserva el esquema que ya existe. Si las tablas se crearon con una versión anterior en `siged`, ejecutar el esquema nuevo corresponde a una base vacía y no mueve esas tablas existentes.

Conéctate a tu instancia en SSMS, crea una base de pruebas vacía, selecciónala en la conexión y ejecuta los tres archivos de la carpeta [sqlserver](sqlserver/) en orden. Con `sqlcmd`, desde la raíz del proyecto, sustituye el nombre de instancia y de base por los de tu entorno. `-E` usa autenticación integrada de Windows.

```powershell
sqlcmd -S "TU_INSTANCIA" -d "tienda_departamental" -E -b -i "base-datos/sqlserver/01_esquema_SIGED.sql"
sqlcmd -S "TU_INSTANCIA" -d "tienda_departamental" -E -b -i "base-datos/sqlserver/02_muestra_SIGED.sql"
sqlcmd -S "TU_INSTANCIA" -d "tienda_departamental" -E -b -i "base-datos/sqlserver/03_verificar_SIGED.sql"
```

Continúa al archivo siguiente solo si el anterior terminó sin errores. Si usas SSMS, el tercer archivo debe terminar con el mensaje de verificación.

## Migración de auditoría y B50

La versión nueva requiere instalar el DDL nuevo o aplicar la migración 12 de [SQL Server](sqlserver/12_migrar_identidad_auditoria.sql) o [PostgreSQL](postgresql/12_migrar_identidad_auditoria.sql) antes de iniciar la aplicación compilada con este modelo. La migración se ensaya en una copia restaurada con datos.

1. Detén las escrituras y guarda un respaldo de la versión anterior, bajo acceso restringido. El respaldo conserva el texto original de los tres actores.
2. Ejecuta el script 12 del gestor con el propietario del esquema. El cambio es transaccional. Reaplicar el script detecta la versión migrada.
3. Ejecuta el script 13 en una copia cargada. Comprueba 150 PK de una columna, 450 FK de auditoría y 450 rechazos de actores inexistentes. Verifica las líneas de B50 y los movimientos de B27, además del siguiente ID generado.
4. Inicia la aplicación compatible y prueba creación, edición, baja lógica y entrega parcial.

Los IDs existentes de `id_asignacion` pasan a `B50.id`. Las cargas directas registran al sistema base y las escrituras web autenticadas registran el ID de la sesión. Consulta el [diccionario de auditoría](../documentacion/AUDITORIA-TRANSVERSAL.md).

## PostgreSQL

Crea una base vacía con codificación UTF-8 y ejecuta los archivos de [postgresql](postgresql/). En PowerShell, sustituye el usuario y la base. Si tu servidor no está en el puerto local predeterminado, agrega `-h` y `-p` con los valores de tu instalación. Proporciona la contraseña mediante el mecanismo de autenticación de tu entorno.

```powershell
psql -X -U "TU_USUARIO" -d "siged_pruebas" -v ON_ERROR_STOP=1 -f "base-datos/postgresql/01_esquema_SIGED.sql"
psql -X -U "TU_USUARIO" -d "siged_pruebas" -v ON_ERROR_STOP=1 -f "base-datos/postgresql/02_muestra_SIGED.sql"
psql -X -U "TU_USUARIO" -d "siged_pruebas" -v ON_ERROR_STOP=1 -f "base-datos/postgresql/03_verificar_SIGED.sql"
```

## Alcance de esta entrega

- Las columnas reflejan los tres diccionarios por módulo. Las 150 PK se denominan `id` y ocupan la primera columna. B50 conserva la unicidad de `(paquete, partida)` y B27 referencia `B50.id`. Los nombres descriptivos de PK de las fichas ampliadas se usan como referencia conceptual.
- El DDL cubre restricciones estructurales y reglas de una fila. Permanecen pendientes los controles de saldo, pertenencia que cruza varias tablas, vigencias sin solapamiento, autorizaciones, unicidad por referencia derivada, historial y transiciones, deduplicación de operaciones completas y concurrencia. No se han materializado las consultas del saldo o estado derivado ni las operaciones que garantizan esos controles.
- La muestra reducida cubre diez tablas y la carga completa cubre las 150. Siguen pendientes las pruebas completas de integridad, portabilidad, concurrencia, recuperación y cambio de gestor. Los supuestos se registran en la [revisión del modelo](../documentacion/APROBACION-MODELO-DATOS.md).

## Validación

La revisión del 8 de diciembre de 2026 comprobó la vigencia calculada, la actualización de ambas bases operativas y los permisos de los 85 formularios. Las pruebas de FK, consultas y restauración se ejecutaron sobre copias de ensayo. Consulta la [evidencia de Fundamentos](../evidencias/vigencia-fundamentos-20261208.md).

El 7 de diciembre de 2026 se verificaron los respaldos y la migración de las dos bases operativas `tienda_departamental`. Ambos catálogos registraron 150 tablas con `id` como primera columna y única PK, 700 FK activas con 450 de auditoría. El ensayo en copias cargadas comprobó el rechazo de IDs de usuario inexistentes y la entrega parcial. [Migración operativa](../evidencias/migracion-operativa-auditoria-20261207.md) · [Pruebas aisladas](../evidencias/identidad-auditoria-20261207.md).

### Validación histórica del esquema anterior

Se cotejaron los nombres y columnas de las 150 tablas de cada archivo de creación con los diccionarios y se contaron las 250 claves foráneas. Los tres archivos de SQL Server pasaron el analizador sintáctico ScriptDom. La conexión a SQL Server local y a SQLEXPRESS no estuvo disponible y no se ejecutaron contra ese motor.

En PostgreSQL 18.3 se validaron en modo de un solo usuario una instalación nueva y la migración desde el esquema anterior. La instalación nueva verificó 150 tablas, 250 FK, 1,050 columnas de auditoría, la carga ficticia, los rechazos de integridad y la baja lógica. Se comprobaron los bloqueos de `DELETE` y `TRUNCATE`. En la migración se verificaron la conservación de cinco clientes existentes con la marca de migración y el valor de auditoría de un cliente nuevo. Los scripts actualizados de SQL Server pasan ScriptDom. La ejecución de esa versión en una instancia de SQL Server y las pruebas completas de concurrencia y recuperación siguen pendientes.

La carga completa pasó ScriptDom en SQL Server. En una base temporal PostgreSQL 18.3 se ejecutó y se verificaron **907 filas en las 150 tablas**, cinco productos, diez ventas y cinco pólizas balanceadas. Las comprobaciones de concurrencia, recuperación y cambio de gestor siguen pendientes.

El 29 de noviembre de 2026 se creó `tienda_departamental` en el servidor local PostgreSQL 18.3 (`127.0.0.1:5432`). Se ejecutaron `01_esquema_SIGED.sql`, `02_carga_completa_SIGED.sql` y `07_consultas_integrador.sql`. La verificación confirmó 150 tablas en `siged`, 250 claves foráneas, 1,050 columnas de auditoría, 907 registros y un mínimo de cinco por tabla. [Reporte de ejecución y resultados](../evidencias/postgresql/instalacion-20261129-121715.txt).
