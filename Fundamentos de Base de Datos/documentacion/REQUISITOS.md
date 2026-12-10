# Validación preliminar

Para el estado documental actual de FBD, consulta los [anexos cotejados con el esquema vigente](fundamentos/README.md). La matriz siguiente conserva el diagnóstico inicial.

Se cotejó la [guía técnica y normativa del integrador](rubrica/Proyecto-Integrador-V-Semestre-corregido.pdf) en su versión PDF. La [revisión de diseño](VALIDACION-DISENO.md) conserva el análisis de la rúbrica general de Fundamentos de Base de Datos.

| Sección de la guía y requisito | Estado en SIGED |
|---|---|
| Modalidad, §2.1 y §5. Equipos de dos, un repositorio público por persona y 50 tablas por autor. La guía describe 100 tablas para la modalidad de dos. | El usuario confirmó la modalidad de tres integrantes para SIGED. El inventario contiene 150 asignaciones verificadas, 50 por persona. La autoría real deberá quedar en matriz de deslinde, diccionario y encabezados SQL. |
| §2.1. Máximo 25% de catálogos simples, definidos como código identificador y descripción corta. | 10/150 (6.67%) marcados provisionalmente. Revisar con los atributos definitivos. Para el esquema de 150, el máximo entero es 37. |
| §2.1 y §4.2. Integridad referencial activa, sin tablas aisladas, E-R global extendido con especialización/generalización y cardinalidades mínimas y máximas, transformación relacional formal. | Borrador conceptual disponible. Pendiente cerrar cardinalidades, dominios, PK, FK y conectividad. |
| §4.2. Memoria 1FN, 2FN, 3FN y FNBC con dependencias parciales, transitivas y redundancias analizadas. Ficha por tabla con autor, atributos, longitud, nulabilidad, dominios y restricciones. | Ficha piloto disponible. Agregar descripción por campo y clasificación de datos personales y sensibles de §4.4. |
| §4.2. Diez consultas en álgebra relacional básica y extendida con SQL equivalente. | [Expresiones, scripts y evidencias](CONSULTAS-ALGEBRA-SIGED.md). Ejecutadas en las instancias locales de ambos motores. Se cotejaron las 52 filas de la carga compartida. |
| §2.3 y §4.2. SQL Server y motor libre, DDL/DML equivalentes e informe comparativo. | [Informe de portabilidad y sintaxis](COMPARATIVO-SQLSERVER-POSTGRESQL.md). Cotejo de DDL, cobertura del DML y valores de las diez consultas entre SQL Server y PostgreSQL. |
| §4.2. Datos muestra consistentes, con la redacción «mínimo 5 a 10 registros por tabla» en el apartado de SQL Server y DML equivalente en el motor libre. | Carga académica de 907 registros y al menos cinco por tabla. La base de SQL Server incluye también datos de demostración adicionales. |
| §4.2. Hot Swap entre SGBD. | [Cambio de gestor probado en la web](WEB-GESTORES-Y-CRUD.md#selector-y-sesión) con bases de ensayo de ambos motores. Pendiente el traslado de un estado del negocio y la confirmación con el profesorado del alcance de continuidad. |
| §2.2 y §4.1. Autenticación criptográfica, RF/RNF, casos de uso, secuencia de autenticación más cuatro secuencias críticas como mínimo, clases, componentes, despliegue y prototipos. | Pendientes los artefactos. Trazar seguridad, integridad, tiempos de respuesta, concurrencia y disponibilidad en los RNF. |
| §2.4 y §4.3. LAN de tres capas, topologías física y lógica, segmentación VLSM/CIDR, SITE, cableado y simulación en Packet Tracer con seguridad en conmutadores. | Pendiente de diseño y pruebas posteriores. |
| §2.5 y §4.4. Privacidad, contratos, INDAUTOR, licencias y matriz de delitos informáticos con mapeo a controles. | Pendientes los entregables jurídicos y el inventario de datos personales del esquema. |
| §5. Memoria de ocho capítulos, portada institucional, resumen y anexos. | Pendientes la memoria consolidada, los scripts de ambos motores, el archivo de simulación y el manual de instalación. |

Clasificación vigente: 10 C, 47 E, 66 T, 16 R y 11 H. La normalización se evalúa por separado a partir de atributos y dependencias.
## Riesgos a resolver antes de congelar el modelo
- Diferenciar pedidos, ventas, pagos y transacciones de pasarela sin duplicar hechos.
- Definir afiliación a fidelización, asignación de promociones, entrega parcial y relación entre paquetes y partidas; podrían requerir ajustes al inventario.
- Definir variantes, atributos y precios con claves candidatas y vigencias sin solapamiento.
- Precisar fuente de verdad de existencias y movimientos, lotes, reservas y concurrencia.
- Definir vínculo de conductores con empleados, usuarios con clientes/empleados y almacenes con centros de distribución.
- Vincular cuentas por pagar/cobrar y pólizas con operaciones reales; evitar referencias polimórficas sin integridad.
- Separar eventos de auditoría, bitácoras de acceso e intentos de autenticación por propósito.
- Revisar si cada entidad es necesaria y si las clasificaciones de catálogo son correctas.
## Plantilla de diccionario
ID, responsable, propósito, atributos (nombre, dominio, tipo SQL Server/PostgreSQL, nulabilidad, default), PK, claves candidatas, FK, UNIQUE, CHECK, cardinalidades, dependencias funcionales, justificación 1FN–FNBC, reglas y pruebas. Ejemplo A11 productos: id_producto BIGINT PK, id_marca FK, id_categoria FK, nombre, descripcion opcional, activo, fecha_registro. SKU, talla, color, precio y existencias se separan. La FNBC depende de todas las dependencias reales, no solo de la PK.
