# SIGED — Validación de diseño, etapa 1

Registro del 27 de noviembre de 2026. Las decisiones de modelado que se presentan aquí son propuestas para revisión.

## Evidencia académica

Se revisó [Rubrica para Actividades.pdf](rubrica/Rubrica%20para%20Actividades.pdf), que se presenta como rúbrica general para las unidades de Fundamentos de Base de Datos. La guía específica del integrador fue adjuntada en Word y sus requisitos se cotejaron en [REQUISITOS.md](REQUISITOS.md).

| Criterio del Word | Peso | Evidencia exigida para el nivel excelente |
|---|---:|---|
| 1. Corrección, modelado técnico y lógica de datos | 30% | Modelo preciso, integridad de entidad, referencial y de dominio, scripts ejecutables y justificación teórica. Revisar cardinalidades y dominios antes de pasar al SQL. |
| 2. Video explicativo | 20% | Video público en el canal del estudiante, captura legible, rostro visible en la esquina inferior derecha durante la exposición y demostración con dominio técnico. Preparar evidencia en la etapa de entrega. |
| 3. Repositorio | 15% | Repositorio público organizado, README reproducible, fuentes editables y scripts ordenados con control de versiones. La publicación queda sujeta a autorización. |
| 4. Normalización, eficiencia y buenas prácticas | 15% | 3FN/FNBC según el caso, resolución de anomalías, llaves explícitas, convención consistente y SQL legible. SIGED solicita justificar hasta FNBC para cada tabla. |
| 5. Reporte técnico, pruebas y diccionario | 10% | PDF con problema, reglas de negocio, diagramas legibles y de alta resolución, diccionario, capturas de pruebas y conclusiones. Las capturas se obtendrán de ejecuciones reales. |
| 6. Formato, redacción y puntualidad | 10% | Entrega por Teams con enlaces activos a GitHub y YouTube, redacción formal y referencias APA. El Word no fija una fecha concreta. |

La rúbrica general presenta niveles de desempeño por criterio y una escala final de Teams de 95–100, 80–94, 70–79 y 0–69 puntos. Los pesos suman 100. La guía específica establece el reparto, el límite de catálogos, los datos de prueba, los gestores y los entregables de redes y legislación. El usuario confirmó para SIGED la modalidad de tres integrantes, con 50 tablas por persona. El alcance del Hot Swap sigue pendiente de confirmación.

## Comprobaciones del inventario

Se compararon las filas de [TABLAS.md](TABLAS.md) y [tablas.csv](tablas.csv) por ID, nombre, tipo y propósito. Los dos archivos contienen 150 filas coincidentes. Se comprobaron 150 IDs y 150 nombres únicos, las tres secuencias completas y la correspondencia entre prefijo e integrante en el CSV.

| Asignación documental | IDs | Tablas |
|---|---|---:|
| Integrante 1, comercial | A01–A50 | 50 |
| Integrante 2, logística | B01–B50 | 50 |
| Integrante 3, administración | C01–C50 | 50 |

Clasificación vigente: 10 catálogos, 47 entidades, 66 transacciones, 16 relaciones y 11 históricos. Los catálogos marcados representan 6.67%. La etiqueta del inventario requiere revisión por propósito y atributos. Por ejemplo, C21 es un plan de cuentas con jerarquía y uso contable, mientras que A14 está clasificado como catálogo aunque posee jerarquía. El reparto acredita asignación documental. La autoría real requiere evidencias individuales.

## Decisiones de diseño para revisión

| Prioridad | IDs | Propuesta e impacto |
|---|---|---|
| Alta | A23–A25, A33–A35, A38, A46–A48 | Definir el pedido como solicitud, la venta como hecho comercial, el pago como aplicación y la transacción de pasarela como intento o evento. Aclarar cuándo se reconoce la venta y si un pedido admite varias ventas. Vincular cada devolución a la partida vendida y cada reembolso al pago original para validar límites acumulados. |
| Ajuste incorporado | A34, B33–B34, B40, B50 | B50 asigna partidas a paquetes con cantidad. B40 registra traslado e intentos de entrega. Las claves y restricciones propuestas se detallan en [CU-01](CASO-PEDIDO-PARCIAL.md). |
| Alta | A36–A37, B24–B30, B31–B32, B43–B46 | Determinar si B24 será saldo derivado o saldo mantenido transaccionalmente desde B27. Fijar el grano ubicación–variante–lote y la trazabilidad de reservas, ventas, recepciones, transferencias y ajustes. Separar detección, autorización y movimiento contabilizado de inventario. |
| Alta | A11–A17, A19–A20, A43, B05–B07, B14 | Unificar referencias al SKU en las operaciones de cantidad. Elegir producto o variante explícitamente para promociones y oferta del proveedor. En A17, impedir que una variante reciba dos valores del mismo atributo si la regla comercial es monovalor. Precisar vigencias sin solapamiento para precios por lista y SKU. |
| Alta | B04, B10, B13–B20, C27 | Contrato y condiciones requieren un vínculo y una regla de vigencia. La recepción parcial debe referirse a la partida de compra. Determinar qué concilia B20 y a qué nivel, especialmente cuando hay varias recepciones y facturas. C27 debe rastrear la obligación hasta el documento que la origina. |
| Alta | C21–C30, A23, A25, A48, B19 | Definir vínculos verificables entre pólizas, operaciones bancarias, cuentas por pagar/cobrar y los hechos de origen. Evitar referencias genéricas de tipo e ID sin FK. Decidir si un pago liquida varias obligaciones y si se permiten aplicaciones parciales. |
| Media | C01, C03, C10, C11, B21–B23, B37–B39 | Probar un concepto común de establecimiento para tienda, centro de distribución y oficina dentro de C01, sujeto a aprobación y trazabilidad. Aclarar si B38 es una habilitación de C11 o admite personal externo. Revisar el cruce de vehículos con el registro patrimonial C10. |
| Media | A01, A06, A10, A49–A50, C11, C31 | Delimitar cuenta comercial, identidad de acceso y preferencias. Falta decidir la afiliación a programas y su vigencia. Si A06 representa una cuenta por cliente y programa, evaluar ese alcance antes de proponer una relación adicional. |
| Media | B15, C43–C44, C37, C40–C42, C47 | Resolver si B15 especializa una aprobación común. Delimitar intentos de autenticación, acceso a recursos, acciones auditables y cambios de datos por su hecho de origen. El incidente de seguridad representa un caso que puede agrupar eventos. |

Los cambios de propósito, incorporación de relaciones y fusiones se revisarán con su impacto en los IDs y el reparto. Una fusión deberá justificarse por grano y dependencias funcionales. Cualquier incorporación deberá cubrir un hecho de negocio verificable.

## Borrador del modelo conceptual integrado

| Relación propuesta | Cardinalidad y condición |
|---|---|
| A11 producto → A12 variante | Un producto admite 0..N variantes durante su preparación. Una variante pertenece a un producto. Una regla de publicación podrá exigir al menos una. |
| A01 cliente → A23 venta | Un cliente puede realizar 0..N ventas. Una venta tiene 0..1 cliente. La ausencia de cliente se reserva para POS anónimo. |
| A01 cliente → A33 pedido | Un cliente puede hacer 0..N pedidos. Se propone un cliente por pedido, sujeto a decidir si se admite compra como invitado. |
| A23 venta → A24 partida → A12 variante | Una venta confirmada tiene 1..N partidas. Una partida pertenece a una venta y a una variante. Cada variante puede aparecer en 0..N partidas. |
| A33 pedido → B33 envío → B34 paquete | Un pedido puede generar 0..N envíos y un envío digital corresponde a un pedido. Un envío despachado admite 1..N paquetes. B50 asigna unidades de A34 a B34 y B40 registra el resultado de entrega por paquete. |
| C01 establecimiento → B21 almacén → B22 zona → B23 ubicación | Cada almacén, zona y ubicación pertenece a un padre del nivel superior. Cada padre puede contener 0..N hijos. |
| A12 variante ↔ B23 ubicación | Relación N:M mediante B24, con la dimensión de lote pendiente. A37 y B27 deben operar a un grano compatible. |
| B01 proveedor → B13 orden → B14 partida → B17 recepción de partida | Cada orden tiene un proveedor. Una orden emitida tiene 1..N partidas. Una partida puede recibirse en 0..N fracciones, cada una asociada a una cabecera B16. |
| C11 empleado → C05 asignación de puesto | Un empleado puede tener 0..N asignaciones históricas. Cada asignación identifica un empleado, un puesto C04 y un área C03. Falta definir simultaneidad. |
| C22 póliza → C23 movimiento → C21 cuenta | Una póliza contabilizada tiene al menos dos movimientos. Cada movimiento identifica una póliza y una cuenta. El equilibrio se valida sobre la póliza completa. |
| C31 usuario ↔ C32 rol ↔ C33 permiso | Relaciones N:M materializadas mediante C34 y C35. Los enlaces de identidad con clientes y empleados requieren reglas de titularidad. |

## Ficha piloto del diccionario

**A12 — variantes_producto.** Unidad identificable que se vende y almacena. Integrante asignado 1. Tipos y reglas propuestos.

| Atributo | Dominio lógico | SQL Server | PostgreSQL | Nullable | Regla y valor por defecto |
|---|---|---|---|---|---|
| id_variante | Identificador entero positivo | BIGINT | BIGINT | No | PK. Estrategia de generación pendiente. |
| id_producto | Identificador de producto | BIGINT | BIGINT | No | FK a A11. Sin valor por defecto. |
| sku | Código de 1 a 64 caracteres ASCII en mayúsculas | VARCHAR(64) | VARCHAR(64) | No | UNIQUE. Sin valor por defecto. Propuesta de dominio A–Z, 0–9 y guion. |
| activo | Indicador de disponibilidad administrativa | BIT | BOOLEAN | No | Verdadero por defecto. |

Claves candidatas propuestas: `{id_variante}` y `{sku}`. Comprobaciones de dominio: IDs positivos y SKU con longitud y alfabeto acordados. La unicidad y el dominio del SKU deberán evitar diferencias de comparación entre gestores. Cada variante pertenece a un producto y puede aparecer en múltiples existencias y partidas. La combinación de atributos de variante deberá validarse en A17 si el negocio exige unicidad de configuración dentro del producto.

Dependencias funcionales según RN-01 y el grano propuesto: `id_variante → id_producto, sku, activo` y `sku → id_variante, id_producto, activo`. 1FN: cada atributo contiene un valor de su dominio y las asignaciones de atributos viven en A17. 2FN: las dos claves candidatas son simples. 3FN: el grano propuesto no establece dependencias entre atributos no clave. FNBC: los determinantes de las dependencias no triviales identificadas son superclaves. La demostración queda condicionada a validar con el usuario las reglas de SKU y cualquier dependencia adicional. Pruebas de diseño previstas: SKU duplicado, SKU fuera del dominio, producto inexistente y dos SKUs válidos para el mismo producto.

## Orden de validación y aprobación

1. Cotejo realizado con la guía adjunta en Word y referencias por sección. Modalidad de tres integrantes confirmada por el usuario. Aclarar con el profesorado el alcance del Hot Swap.
2. Revisar A01–C50 por grano, necesidad operativa, regla de negocio, participación y propietario de cada hecho. Confirmar catálogos, decidir los cruces de mayor impacto y volver a comprobar el reparto.
3. Completar el ER integrado con los 150 IDs, opcionalidad y cardinalidades en ambas direcciones. Verificar componentes conexos y que cada tabla tenga un camino semántico hacia una operación del modelo. Revisar relaciones N:M, FK compuestas, duplicación de hechos y ciclos de inserción obligatoria.
4. Completar las 150 fichas con dominios y tipos de ambos motores, nulabilidad, defaults, PK, candidatas, FK, UNIQUE, CHECK, cardinalidades, dependencias y justificación de 1FN, 2FN, 3FN y FNBC. Para cada descomposición, verificar reunión sin pérdida y preservación de dependencias o documentar cómo se garantizarán.
5. Revisar escenarios completos de venta física, pedido con entrega parcial, devolución, compra con recepción parcial, ajuste contable y autenticación. Registrar qué reglas requieren comprobaciones entre filas o transacciones. Presentar diseño y diccionario a aprobación antes de implementar.

Comprobaciones ejecutadas: conteo, unicidad, rangos, asignaciones y comparación de inventarios, además de lectura textual de la rúbrica general y la guía específica adjunta en Word. Quedan pendientes la conectividad del ER completo y las pruebas en gestores.
