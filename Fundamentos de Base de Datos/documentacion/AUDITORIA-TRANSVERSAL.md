# Auditoría y baja lógica de las 150 tablas

| Atributo | SQL Server | PostgreSQL | Regla |
|---|---|---|---|
| `aud_creado_por` | BIGINT | BIGINT | FK obligatoria a C31.id. La aplicación registra el ID de la sesión autenticada o de la identidad técnica del proceso. La carga directa usa por defecto el sistema base. |
| `aud_creado_en` | DATETIMEOFFSET(6) | TIMESTAMP(6) WITH TIME ZONE | Instante de alta obligatorio. |
| `aud_modificado_por` | BIGINT | BIGINT | FK opcional a C31.id. Identifica la última modificación. |
| `aud_modificado_en` | DATETIMEOFFSET(6) | TIMESTAMP(6) WITH TIME ZONE | Instante de modificación. Se informa junto con su actor. |
| `aud_eliminado_por` | BIGINT | BIGINT | FK opcional a C31.id. Se exige al dar de baja lógicamente. |
| `aud_eliminado_en` | DATETIMEOFFSET(6) | TIMESTAMP(6) WITH TIME ZONE | Instante de baja. Se informa junto con su actor. |
| `aud_activo` | BIT calculado | BOOLEAN virtual | Equivale a `aud_eliminado_en IS NULL`. Se calcula al consultar. |

Cada fila tiene un creador y admite cero o un actor de modificación y de baja. Cada cuenta puede referenciarse en cero o muchas filas por función. C31 incorpora las mismas autorreferencias. Los CHECK exigen fechas coherentes, pares completos y actor de baja para una fila inactiva. Los actores pueden conservarse vinculados después de desactivar su cuenta.

El catálogo de SQL Server admite nulabilidad para la columna calculada. Su expresión siempre devuelve 0 o 1. PostgreSQL declara la columna virtual como `NOT NULL`.

Al dar de baja se actualizan la fecha y el actor de baja y los dos campos de modificación en un solo UPDATE. La fecha determina el estado visible. La creación se conserva. PostgreSQL bloquea DELETE y TRUNCATE mediante disparadores. SQL Server bloquea DELETE mediante disparador y requiere restringir los permisos de TRUNCATE. C41–C42 documentan eventos y cambios puntuales.

## Identidades técnicas

C31 reserva ocho valores negativos para distinguir el sistema base (-1), el registro público (-2), la autenticación sin identidad verificada (-3), la carga de catálogo (-4), la réplica de catálogo (-5), la réplica de configuración (-6), el origen histórico desconocido (-7) y la verificación (-8). Estas identidades carecen de titular humano y el CHECK exige que estén inhabilitadas para iniciar sesión. Los vínculos de roles y sesiones usan IDs positivos.

## Migración

Para bases nuevas, el DDL 01 instala el esquema actualizado. El script 04 queda como antecedente para la versión que carecía por completo de campos de auditoría. El script 12 convierte el esquema que ya tiene valores textuales. El script 14 comprueba que cada vigencia anterior coincide con su fecha de baja y sustituye la bandera almacenada por la columna de solo lectura. En una base operativa, aplícalo en mantenimiento, con respaldo restaurable y una versión compatible de la aplicación. Conserva el respaldo bajo acceso restringido.

Los valores históricos con una referencia identificable se convierten usando C31 del mismo gestor. Los orígenes técnicos conocidos se distinguen de las fuentes sin autor individual acreditado, representadas por -7. Se conservan los instantes. La prueba 13 verifica que las 150 tablas empiecen con id como PK BIGINT, que las FK estén activas y que cada una de las 450 referencias de auditoría rechace un ID inexistente. Úsala sobre una copia cargada.

La [evidencia de migración operativa](../evidencias/migracion-operativa-auditoria-20261207.md) registra el estado de SQL Server y PostgreSQL, los respaldos y la comprobación de B27 y B50.
