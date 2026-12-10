# Verificación de identidad y auditoría de SIGED

7 de diciembre de 2026. Las verificaciones de escritura se realizaron en bases aisladas.

| Comprobación | SQL Server | PostgreSQL |
|---|---|---|
| Instalación nueva y carga académica | Ejecutadas en el piloto web. | Ejecutadas en el piloto web sobre un clúster aislado. |
| Migración desde el DDL anterior y repetición del script 12 | Correctas. | Correctas. |
| PK id BIGINT en primera posición en las 150 tablas migradas | Verificado por catálogo. | Verificado por catálogo. |
| FK de auditoría contra usuario inexistente | 450 rechazos verificados en la copia migrada y en la instalación nueva. | 450 rechazos verificados en la copia migrada. |
| Alta y edición con actores diferentes | El registro conservó el creador y guardó el editor de la última modificación. | El registro conservó el creador y guardó el editor de la última modificación. |
| Origen histórico desconocido | Una marca sintética no atribuible se convirtió en -7. | Una marca sintética no atribuible se convirtió en -7. |
| B50 y entrega parcial | La migración conservó cinco asignaciones, con IDs 1 a 5. El piloto completó un pedido de cinco piezas con entregas de tres y dos. | La migración conservó cinco asignaciones, con IDs 1 a 5. El piloto completó el mismo escenario de entrega parcial. |
| Auditoría web y permisos | Pasaron el CRUD de B08, C05 y C17, las operaciones de facturas B18 y B19 y los eventos de privacidad A08/C41. Las bitácoras protegidas rechazaron escrituras web. | Pasaron los mismos escenarios tras el cambio desde SQL Server. |

La solución compiló en Debug sin errores ni advertencias. El piloto usó el caso `-ProbarEntregaParcial -ProbarPostgreSql`. El script 13 de cada motor comprueba el catálogo y ejecuta las escrituras de prueba. La aplicación a las bases `tienda_departamental` y sus respaldos se registraron en la [evidencia de migración operativa](migracion-operativa-auditoria-20261207.md).
