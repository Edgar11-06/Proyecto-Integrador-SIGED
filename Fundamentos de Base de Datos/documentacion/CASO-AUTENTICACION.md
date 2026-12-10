# CU-05 — Autenticación y control de sesión

El alcance aprobado para la primera versión web usa los roles [Cliente y Administrador](PERMISOS-WEB.md). El aprovisionamiento en SQL Server deja las cuentas y los permisos preparados para implementar este caso.

Borrador de la secuencia obligatoria de AMSI, adicional a las cuatro transaccionales. Desarrolla RN-15 a RN-17 y se vincula a C31–C41.

| Campo | Especificación |
|---|---|
| Objetivo | Verificar la identidad, abrir una sesión y comprobar permisos para acceder a recursos. |
| Actores | Usuario cliente o interno. Las operaciones habilitadas dependen de los permisos vigentes. |
| Precondiciones | La aplicación está accesible por un canal protegido. La cuenta se identifica según la modalidad de registro por definir. |
| Poscondición exitosa | C36 registra la sesión con vigencia y referencia protegida. C37 registra el resultado de autenticación. |
| Poscondición de rechazo | Se aplica la política de intentos y se devuelve un mensaje genérico. Se conserva el resultado necesario para auditoría. |

## Secuencia de autenticación

```mermaid
sequenceDiagram
    actor U as Usuario
    participant I as Capa de presentación
    participant C as Controlador de seguridad
    participant H as Servicio criptográfico
    participant R as Repositorio de base de datos

    U->>I: Ingresar identificador y contraseña
    I->>C: Solicitar autenticación por canal protegido
    C->>R: Consultar cuenta y política de intentos
    R-->>C: Estado de cuenta y material para verificación
    C->>H: Verificar credencial con el método aprobado
    H-->>C: Resultado de verificación
    alt Credencial válida y cuenta habilitada
        opt Segundo factor exigido por la política
            C-->>I: Solicitar segundo factor
            U->>I: Presentar segundo factor
            I->>C: Enviar respuesta
            C->>H: Verificar respuesta de segundo factor
            H-->>C: Resultado de segundo factor
        end
        alt Factores exigidos satisfechos
            C->>H: Generar credencial aleatoria de sesión y su representación protegida
            C->>R: Registrar sesión y resultado exitoso
            C-->>I: Entregar credencial de sesión por canal protegido
            U->>I: Solicitar operación protegida
            I->>C: Enviar operación con sesión
            C->>R: Validar sesión vigente y consultar permisos aplicables
            alt Operación permitida
                C-->>I: Autorizar operación
            else Sesión inválida o permiso insuficiente
                C-->>I: Requerir inicio de sesión o denegar operación
            end
        else Segundo factor inválido
            C->>R: Registrar intento fallido
            C-->>I: Mostrar mensaje genérico
        end
    else Credencial inválida o cuenta no habilitada
        C->>R: Registrar resultado de intento
        C-->>I: Mostrar mensaje genérico
    end
```

## Reglas verificables

- C31 conserva un verificador de contraseña generado con un algoritmo de derivación robusto. La contraseña se utiliza solo en la operación de verificación y queda fuera de registros y bitácoras. La selección del algoritmo y parámetros se cerrará en el diseño técnico.
- C36 conserva una representación protegida de la credencial de sesión, asociada a C31, con vigencia y estado de revocación. El cierre de sesión revoca la credencial correspondiente. Los cambios sensibles y el restablecimiento de acceso requieren una política de revocación por definir.
- C34 y C35 materializan la autorización por usuario, rol y permiso. C37 registra resultados de autenticación y puede corresponder a un intento sin cuenta identificada. C40 registra acceso a recursos y C41 registra acciones auditables según alcance aprobado.
- C38 y C39 cubren factores y recuperación. Su uso, vigencia, revocación y protección de secretos se detallarán en casos específicos si el alcance lo requiere.
- Los rechazos de autenticación usan respuestas genéricas y se sujetan a una política de límites de intentos. La verificación de sesiones y permisos se realiza en el lado de la aplicación para cada operación protegida.

| Escenario | Resultado esperado |
|---|---|
| Credenciales y factores exigidos válidos | Se crea una sesión vigente y se registra el intento. |
| Cuenta desconocida o credencial incorrecta | Se devuelve un rechazo genérico y se conserva evidencia mínima del intento. |
| Usuario autenticado sin permiso | La operación solicitada se deniega. |
| Sesión vencida o revocada | Se exige autenticación para acceder al recurso. |

Para Redes, el flujo identifica los enlaces protegidos entre interfaz, aplicación y gestor. Para Legislación, deja trazables la finalidad de los registros y los controles para el tratamiento seguro de credenciales. El fundamento jurídico, la política de retención y los parámetros de seguridad quedan pendientes de revisión por materia.
