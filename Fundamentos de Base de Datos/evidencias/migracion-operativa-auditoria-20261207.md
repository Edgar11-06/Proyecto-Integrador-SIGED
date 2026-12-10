# Migración operativa de B50 y auditoría

La revisión se aplicó a `tienda_departamental` de SQL Server Express y PostgreSQL local el 7 de diciembre de 2026, hora de Ciudad de México. Los nombres de los respaldos usan la marca UTC `20261208013837`.

| Comprobación | SQL Server | PostgreSQL |
|---|---|---|
| Respaldo anterior a la migración | `tienda_departamental_pre_auditoria_20261208013837.bak` en la carpeta de respaldos predeterminada de la instancia. Copia `COPY_ONLY` con suma de comprobación y `RESTORE VERIFYONLY WITH CHECKSUM` satisfactorio. | `tienda_departamental_pre_auditoria_20261208013837.dump` en la carpeta SIGED de respaldos locales. Inventario y lectura íntegra con `pg_restore` verificados. |
| Tablas y PK | 150 tablas con `id` BIGINT como primera columna y única PK. | 150 tablas con la misma regla. |
| Integridad referencial | 700 FK activas y confiables, incluidas las 450 de auditoría. | 700 FK validadas, incluidas las 450 de auditoría. |
| B50 y B27 | 21 asignaciones y 21 referencias preservadas. Cero duplicados y cero referencias huérfanas. | Cinco asignaciones preservadas. Firmas de B50 y de sus referencias desde B27 idénticas antes y después. |
| Registros existentes | Los conteos de las 150 tablas coinciden con los valores anteriores, con ocho nuevas identidades técnicas en C31. | Se verificaron los datos de B50 y de sus referencias, y los permisos de lectura, inserción y uso del generador de ID con `siged_web`. |

En SQL Server se identificaron ocho marcas de procedencia de un mismo formato que carecían de coincidencia con una cuenta. La migración usa la identidad técnica de origen histórico desconocido y conserva el texto previo en el respaldo.

La compilación Release pasó sin advertencias ni errores. La pantalla de inicio de sesión respondió con HTTP 200 en un arranque de verificación por localhost. Las pruebas de escritura y de rechazo de IDs inexistentes se ejecutaron sobre copias aisladas, descritas en la [evidencia de identidad y auditoría](identidad-auditoria-20261207.md). La revisión operativa comprobó el catálogo, los permisos y las referencias sin insertar registros funcionales de prueba.
