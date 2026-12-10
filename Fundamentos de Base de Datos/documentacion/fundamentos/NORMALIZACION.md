# Memoria analítica de normalización

| Módulo | Fichas | Diccionario |
|---|---|---|
| Comercio | [A01–A50](NORMALIZACION-A.md) | [Campos y restricciones](DICCIONARIO-A.md) |
| Logística | [B01–B50](NORMALIZACION-B.md) | [Campos y restricciones](DICCIONARIO-B.md) |
| Administración | [C01–C50](NORMALIZACION-C.md) | [Campos y restricciones](DICCIONARIO-C.md) |

## Método de demostración

Para cada relación se fijó el grano del hecho. La primera forma normal se revisó sobre los dominios escalares y la separación de hechos multivaluados. La segunda forma normal se verificó calculando el cierre de cada subconjunto propio de las candidatas globales identificadas. Si un subconjunto propio determina un atributo no primo, la relación requiere separar ese atributo o justificar que corresponde a un hecho distinto.

Para tercera forma normal, una dependencia no trivial X → A requiere que X sea superclave o que A sea primo. En FNBC, X debe ser superclave incluso si A es primo. Al calcular los cierres, las dependencias generadas por PK y claves alternativas prueban ambas condiciones para esa cobertura. Cada ficha contrasta además el resultado con los determinantes de negocio conocidos y señala las dependencias sujetas a una política o a una proyección por subtipo.

Una PK identifica filas y todas sus columnas, incluidas las de auditoría. Un índice UNIQUE global sobre columnas obligatorias acredita una clave alternativa si es mínimo dentro de la cobertura contrastada. Un índice parcial acredita identificación solo en su predicado. Para una relación con subtipos se revisan la identificación global, las claves de cada ruta y los datos que se recuperan por su origen. Una FK aporta integridad referencial. Por sí sola no demuestra que el atributo local determine el resto de su fila.

El DDL permite demostrar cuáles son las dependencias impuestas por claves y controles declarados. Las reglas semánticas se contrastan con el modelo y los casos de uso. Un conjunto de datos de ejemplo puede refutar una dependencia, pero por sí solo no la establece como regla permanente.

## Eliminación de grupos repetidos

Una ficha de producto con un arreglo de SKU y recursos fotográficos mezcla tres granos. En SIGED, A11 identifica el producto, A12 registra una variante por SKU y A18 registra una imagen en un ordinal del producto. Cada relación puede crecer en filas y conserva sus claves. La variante participa por separado en A17 cuando tiene varios valores de atributo.

## Eliminación de una dependencia parcial

```text
R(producto, nombre_producto, ordinal, referencia_recurso, texto_alternativo)
Clave natural = (producto, ordinal)
producto → nombre_producto
(producto, ordinal) → referencia_recurso, texto_alternativo
```

El nombre depende de una parte de la clave compuesta. Al proyectar en producto A11 con el nombre e imagen A18 con su referencia de producto y ordinal, el determinante parcial deja de repetirse en las filas de imagen. La intersección contiene producto, clave del lado A11. Esto asegura la reunión sin pérdida para los datos de las imágenes. Las dependencias indicadas se conservan en una de las dos relaciones. El producto puede darse de alta antes de incorporar cualquier foto.

## Eliminación de una dependencia transitiva

Si el nombre de la marca se repitiera en A11, habría una dependencia transitiva.

```text
id_producto → marca
marca → nombre_marca
id_producto → nombre_marca por transitividad
```

El nombre se guarda en A13 y en A11 queda la FK de marca. Cada dependencia es verificable en su relación y la reunión se realiza por la PK de A13. La modificación de la marca ocurre en un solo registro. A20 aplica el mismo criterio al obtener la moneda de A19. El precio pactado por unidad en un pedido pertenece a su propia transacción, aunque se haya calculado a partir de una lista vigente.

## Comprobación con dos candidatas

B50 registra un tramo de una partida en un paquete. Sus candidatas globales son `(paquete, partida)` e `id`, que es la PK. Cada una determina la fila. El paquete por separado no determina la cantidad de una partida y la partida por separado no determina lo que se empacó en cada paquete. Los atributos de pedido, variante y envío se consultan por sus relaciones. Las dos candidatas se mantienen como determinantes completos de los datos de la asociación.

## Vigencia calculada y normalización de auditoría

El esquema anterior almacenaba la fecha de baja y la bandera de vigencia. Con la ausencia representada en el dominio opcional, `aud_eliminado_en → aud_activo` identificaba una dependencia de un atributo no primo respecto de un determinante que no era superclave. Esto impedía acreditar 3FN y FNBC de la relación almacenada.

La relación actual guarda el actor y el instante de baja. El CHECK exige que ambos estén presentes o que ambos falten, y verifica que la fecha no sea anterior al alta. La columna calculada de SQL Server y la columna virtual de PostgreSQL exponen `aud_activo = (aud_eliminado_en IS NULL)`. La dependencia existe en la proyección de consulta y se elimina de los atributos almacenados. No se divide la relación ni se pierden filas, claves o referencias. Para la validación de 3FN y FNBC se siguen aplicando los determinantes de negocio y las condiciones indicadas en cada ficha.

## Determinantes que requieren una regla de negocio

- **A07** conserva la versión presentada y el instante del consentimiento. El código de versión carece de FK a C46 en el esquema actual. Considerar que el instante siempre determina la versión alteraría el grano y exigiría otra prueba.
- **B27** registra tramos de diversos orígenes. Cada índice parcial identifica la fila dentro de una ruta. Para comprobar FNBC semántica de cada ruta se evalúa si un subconjunto de la clave condicional determina otro dato dentro de la proyección. Las FK simples permiten comprobar el origen y las reglas del flujo preservan la coherencia entre cabeceras.
- **C31** identifica globalmente por `id` e `identificador`. `cliente` o `empleado` identifica además la fila dentro de su subconjunto. El CHECK exige un solo titular a las cuentas humanas y permite identidades técnicas inhabilitadas sin titular personal. Las unicidades se mantienen por ruta.

## Demostración por rutas del tramo de inventario B27

El CHECK selecciona una combinación de campos por ruta. Al proyectar el subtipo se retiran los campos que siempre quedan ausentes. En cada proyección, `id` y la combinación de la segunda columna identifican el tramo. Los datos en la última columna pertenecen a las relaciones de origen o se obtienen de ellas.

| Ruta | Candidata de negocio en la ruta | Justificación del grano y datos obtenidos por relación |
|---|---|---|
| Despacho de pedido | (asignacion, detalle_reserva) | Una asignación puede consumir varios detalles de reserva y cada detalle puede dividirse entre asignaciones. La cantidad aplicada depende del par. La posición se consulta en A37 y el envío a través de B50 y B34. |
| Entrada de compra | (detalle_recepcion, posicion) | La cantidad es el tramo del detalle que entra en una posición. La cabecera de recepción se obtiene por B17. La posición puede intervenir en recepciones distintas. |
| Salida de caja | (partida_venta, posicion) | La línea puede surtirse desde más de una posición. La cabecera de venta se obtiene por A24. Las unidades de un tramo se distinguen por línea y posición. |
| Salida de transferencia | (movimiento, partida_transferencia, posicion) | La partida puede repartirse por posición y por confirmaciones. La referencia al traslado proviene de B32 y se coteja con B26. La cantidad corresponde a la confirmación en esa posición. |
| Recepción de transferencia | (movimiento, tramo_salida, posicion) | Una salida admite confirmaciones parciales. El tramo identifica el origen, mientras la posición de destino corresponde al tramo recibido. La coincidencia de transferencias se valida como regla entre relaciones. |
| Devolución de cliente | (movimiento, detalle_devolucion_cliente, posicion) | El detalle identifica la partida devuelta y la confirmación identifica el acto de inventario. La posición y la cantidad corresponden al reparto de esa confirmación. |
| Devolución a proveedor | (movimiento, detalle_devolucion_proveedor, posicion) | El detalle identifica lo devuelto al proveedor y la posición distingue su reparto en una confirmación. La orden y el proveedor se consultan en las cabeceras de origen. |
| Tramo identificado por cabecera sin posición directa | (movimiento) | La ruta identifica un solo tramo por movimiento. Su posición y cantidad se recuperan desde el acto que respalda el movimiento. |
| Tramo genérico con posición directa | (movimiento, posicion) | La cantidad corresponde a un tramo por posición dentro de la confirmación. La cabecera conserva el origen. |
| Reversión íntegra | (tramo_original) | Un tramo admite una sola reversión íntegra en esta ruta. La posición y cantidad se recuperan del tramo original. |

El cierre por cada determinante de la tabla depende de su predicado de unicidad. Para rutas con candidatas compuestas, las cantidades se atribuyen a la combinación completa descrita en el grano. Si una ruta futura fija un campo del tramo desde una parte propia de su clave, esa dependencia debe incorporarse al análisis. La matriz estructura la demostración por subtipo y conserva la restricción de auditoría aplicable a la fila física.

[Modelo E-R](MODELO-ER.md) · [Cotejo de los DDL](COTEJO.md) · [Índice de Fundamentos](README.md)
