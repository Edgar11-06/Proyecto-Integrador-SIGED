# CU-04 — Transferencia entre almacenes

Cuarta secuencia transaccional de AMSI y Fundamentos de Base de Datos. Desarrolla RN-07 y RN-12 con referencia al [libro de inventario](DISENO-LIBRO-INVENTARIO.md). La implementación web cubre el despacho y la recepción parcial.

| Campo | Especificación |
|---|---|
| Objetivo | Trasladar mercancía entre almacenes y determinar cuánto queda por despachar o recibir. |
| Actores | Personal autorizado de origen y de destino. |
| Precondiciones | Existen almacenes distintos B21, posiciones válidas B24 y una transferencia B31 con partidas B32. Cada operador tiene permiso para su etapa. |
| Poscondición | Cada despacho y recepción conserva sus movimientos y cantidades. El saldo disponible de destino aumenta cuando se aceptan las unidades recibidas. |

1. Origen registra la transferencia y las cantidades solicitadas por variante.
2. Origen confirma un despacho total o parcial. SIGED comprueba el pendiente y el saldo disponible de las posiciones, registra la salida B26–B27 y marca las cantidades en tránsito.
3. Destino localiza el despacho, comprueba las unidades y confirma la recepción. SIGED aplica una entrada a las posiciones de destino por las cantidades aceptadas.
4. SIGED muestra por partida cuánto queda por despachar y cuánto permanece en tránsito. Si se reporta una diferencia, conserva el saldo en tránsito hasta que se confirme la recepción, el retorno o la resolución autorizada.

## Secuencia transaccional

```mermaid
sequenceDiagram
    actor O as Almacén de origen
    actor T as Almacén de destino
    participant S as SIGED
    participant D as Base de datos

    O->>S: Registrar transferencia de diez unidades
    S->>D: Registrar B31 y B32 con almacenes distintos
    O->>S: Confirmar despacho de seis unidades
    S->>D: Validar pendiente y saldo y aplicar salida una vez
    alt Sin saldo o cantidad fuera del pendiente
        D-->>S: Rechazar sin cambiar saldos
        S-->>O: Mostrar motivo
    else Despacho confirmado
        D-->>S: Seis unidades en tránsito
        T->>S: Identificar despacho y confirmar unidades recibidas
        S->>D: Validar cantidad en tránsito y registrar entrada aceptada
        alt Destino, variante o cantidad inválidos
            D-->>S: Rechazar sin aplicar entrada
            S-->>T: Solicitar corrección
        else Recepción válida
            D-->>S: Confirmar entrada y actualizar remanente
            S-->>T: Mostrar cantidades recibidas y pendientes
        end
    end
```

## Reglas para el modelo integrado

- Una partida B32 pertenece a una transferencia B31. Una partida admite varios despachos y recepciones parciales. Cada recepción debe rastrearse hasta la fracción despachada que la habilita.
- Se propone calcular el tránsito a partir de lo despachado menos lo recibido y lo resuelto por un acto autorizado. La mercancía en tránsito queda fuera del saldo disponible de ambas sedes. La corrección de una diferencia debe conservar un movimiento o una resolución verificable.
- El despacho confirma la salida y la recepción confirma la entrada, cada uno en su propia transacción. Por partida, el total despachado no excede lo solicitado y el total recibido más lo resuelto no excede lo despachado. La comprobación se serializa sobre la partida y la fracción correspondiente.
- La referencia de confirmación distingue un reintento de un despacho o recepción parcial legítima. B26 conserva la clave de confirmación por transferencia y B27 conserva el vínculo al tramo de salida.

| Escenario | Resultado esperado |
|---|---|
| Diez solicitadas, seis despachadas y cuatro recibidas | Cuatro pendientes de despachar, dos en tránsito y cuatro incorporadas al destino. |
| Se intenta recibir tres cuando solo quedan dos en tránsito | Confirmación rechazada. |
| Se repite la misma confirmación | Se devuelve el resultado anterior y el saldo cambia una vez. |
| Origen y destino son el mismo almacén | Transferencia rechazada por RN-12. |

Para Redes, el caso identifica los equipos de ambas sedes que acceden a la aplicación. Para Legislación, identifica los datos de autoría de operaciones y las finalidades de auditoría. Las reglas y escenarios quedan sujetos a revisión de diseño y pruebas posteriores.

## Operación web

Entra como administrador con permiso de inventario y abre **Transferencias**. Selecciona dos almacenes distintos y registra el primer SKU y su cantidad. Puedes agregar partidas antes del primer despacho. Para despachar, selecciona una posición del origen con piezas disponibles. Para recibir, elige el despacho y una ubicación operativa del destino. La recepción conserva el lote de origen y crea la posición de destino cuando hace falta.

La página calcula las cantidades pendientes y en tránsito desde B31, B32, B26 y B27. Cada confirmación de la web incluye una referencia única por transferencia. Reenviar la misma referencia con los mismos datos recupera el movimiento previo. La validación de cantidades usa una transacción serializable y el libro de inventario, incluidas las reservas. Las diferencias quedan en tránsito hasta su resolución. El retorno y la autorización de mermas mantienen su diseño documentado para una etapa posterior de la web.

Para demostrar el recorrido, usa `DEMO-CAT-VASOS4` de la carga adicional. Con 12 piezas iniciales en el almacén de Monclova, solicita 10 hacia Saltillo, despacha 6 y recibe 4. Quedan 4 por despachar y 2 en tránsito. El catálogo puede ofrecer 10 piezas entre ambos almacenes si todavía no hay reservas.

La prueba automatizada levanta la web por HTTPS, inicia sesiones de administrador y cliente, y verifica los movimientos y saldos en bases de prueba. También comprueba los filtros del catálogo, las etiquetas de disponibilidad y el acceso a reportes con el gestor seleccionado.

```powershell
./pruebas/Probar-PilotoWeb.ps1 -Configuracion Release -BasePruebas siged_web_pruebas_transferencias -Puerto 7352 -ProbarTransferencias -ProbarPostgreSql
```

Usa un nombre de base de prueba nuevo para repetir el escenario con el stock inicial. Para actualizar una instalación PostgreSQL existente, ejecuta la configuración de permisos indicada en el [README](../README.md#abrir-la-web-en-visual-studio).

**Verificación del 1 de diciembre de 2026.** En SQL Server y PostgreSQL, el ensayo confirmó la salida de seis piezas, la recepción de cuatro, el tránsito de dos y la conservación del lote. El segundo envío de la confirmación dejó una sola recepción. El intento de recibir tres cuando quedaban dos fue rechazado. Tras cambiar de gestor en el panel, los tres reportes mostraron los mismos valores con datos equivalentes. Las pruebas se hicieron en bases aisladas.
