# Verificación de Fundamentos del 8 de diciembre de 2026

La revisión coteja los criterios 2.1–2.4 de la rúbrica integral y el apartado 4.2 de la guía técnica. El modelo A01–C50 mantiene los bloques de 50 tablas, las PK `id` y las reglas de unicidad de negocio. La vigencia se calcula desde el instante de baja.

| Verificación | SQL Server | PostgreSQL |
|---|---|---|
| Instalación nueva | DDL ejecutado con 150 tablas y 907 filas de la carga académica | DDL ejecutado con 150 tablas y 907 filas de la carga académica |
| Migración de una base cargada con vigencia almacenada | 150 conversiones. Se conservó la baja previa de una marca. La repetición convirtió 0 tablas. | 150 conversiones. Se conservó la baja previa de una marca. La repetición convirtió 0 tablas. |
| Auditoría | El script 13 rechazó 450 referencias a usuarios inexistentes y comprobó la baja calculada. | El script 13 rechazó 450 referencias a usuarios inexistentes y comprobó la baja calculada. |
| Consultas Q01–Q10 | Mismos 52 resultados en la carga nueva y 51 en la copia con una baja previa. Los importes se compararon por valor decimal. | Mismos resultados y orden que SQL Server en los dos escenarios. |
| Restauración aislada | Se restauró una copia `COPY_ONLY` de la base migrada y volvió a pasar el script 13. | Se restauró un archivo de `pg_dump` con `pg_restore` y volvió a pasar el script 13. |
| Base operativa `tienda_departamental` | 150 tablas, 150 PK simples `id`, 700 FK simples y validadas, 150 vigencias calculadas y permisos en 85 formularios. | 150 tablas, 150 PK simples `id`, 700 FK simples y validadas, 150 vigencias virtuales y permisos en 85 formularios. |

La migración operativa se ejecutó con la web detenida. Los respaldos previos llevan la marca local `20261208_195118`. SQL Server pasó la comprobación de suma con `RESTORE VERIFYONLY`. PostgreSQL pudo leer íntegramente el archivo de respaldo. Las pruebas que intentan escrituras y la restauración se ejecutaron en las bases aisladas.

Para PostgreSQL se comprobaron adicionalmente los 22 permisos que faltaban con `SET ROLE siged_web` en la copia aislada. El catálogo de la base operativa confirmó que la cuenta puede escribir las 85 tablas editables o de preparación.

La compilación Release terminó sin errores ni advertencias. El piloto HTTPS pasó 84 comprobaciones en las bases aisladas. Incluyó listado y detalle de las 150 tablas en cada motor, CRUD genérico, baja lógica, recepción parcial y el cambio SQL Server → PostgreSQL → SQL Server. El piloto permitió consultar las identidades técnicas de C31. El formulario y el servidor protegen sus datos de autenticación y su gestión.

Dos ensayos adicionales pasaron en ambos motores. El primero comprobó quitar y volver a agregar un artículo del carrito conservando el vínculo de la línea. El segundo comprobó el alta, el cambio de nombre y la baja de un administrador, incluida la revocación de sus sesiones.

La restauración por motor y la comparación académica verifican escenarios distintos del traslado de datos operativos entre gestores. Ese traslado y la evidencia de continuidad de un mismo conjunto de datos quedan pendientes de una prueba de corte.
