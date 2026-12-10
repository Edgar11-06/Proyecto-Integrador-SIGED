# SIGED · Despacho de pedidos

En **Tablas del sistema → Envíos (B33) → Despachar pedidos**, un administrador con `WEB_GESTIONAR_INVENTARIO` revisa el destino y las cantidades por SKU. Indica cuántas piezas van en este paquete y confirma. Cada despacho genera un envío con un paquete, y el pedido puede tener varios envíos. El cliente consulta las referencias y las cantidades pedidas, enviadas, recibidas y pendientes en **Mis pedidos**.

La confirmación exige un pedido pagado con captura aplicada y una reserva válida al momento del pago. SIGED coteja las piezas pendientes, el remanente de cada detalle de reserva y las existencias en sus posiciones. La cantidad que queda sin despachar continúa reservada. Un envío sin salida registrada o las partidas canceladas requieren revisión. Reenviar la misma solicitud con las mismas cantidades devuelve el envío registrado.

| Datos | Efecto |
| --- | --- |
| B33, B34 y B50 | Registran el envío, el paquete y sus partidas. |
| B26 y B27 | Registran la salida física y vinculan cada cantidad con la partida de paquete y el detalle de reserva A37 que consume. |
| A35 y B40 | Registran el estado **Despachado** y el primer evento de seguimiento. |

Una transacción serializable registra todos los efectos. El libro de inventario descuenta la salida del saldo físico y del remanente de la reserva, por lo que el saldo disponible conserva el descuento previo.

## Confirmación de entrega

En el detalle de cada envío, el administrador marca que el cliente recibió el paquete y pulsa **Confirmar entrega**. SIGED comprueba que las partidas del paquete coincidan con la salida contabilizada. La misma transacción registra `ENTREGA_EXITOSA` en B40, cambia el envío B33 a **Entregado** y agrega **Entrega parcial** o **Completado** al historial A35. El pedido se completa cuando todas sus piezas están entregadas. Un despacho posterior conserva el estado **Entrega parcial** hasta que se registre la recepción del paquete correspondiente.

Un reenvío recupera el evento anterior. El trámite de entrega actualiza seguimiento y auditoría. Las existencias se contabilizan al despachar.

## Intento fallido y cancelación del remanente

Desde el detalle del envío, el administrador puede pulsar **Registrar intento fallido** cuando el paquete sigue pendiente de entrega. SIGED registra el evento B40 en el mismo paquete y deja disponible **Confirmar entrega** para cuando se complete otro intento. El cliente ve el aviso y la fecha del último intento en **Mis pedidos**. Cada reenvío de la misma confirmación recupera el intento registrado. El inventario conserva la salida original.

En **Revisar pedido → Cancelar remanente**, el administrador puede cancelar todas las piezas que quedan sin despachar de un pedido pagado, siempre que cualquier paquete despachado ya se haya entregado. SIGED conserva la cantidad recibida y registra lo cancelado por partida en A34. El historial A35 queda en **Cierre parcial** cuando hubo entregas o en **Cancelado** cuando todas las piezas se cancelaron antes del despacho. El cierre libera la reserva restante y el saldo físico se conserva.

Si hay un importe que restituir, SIGED registra un reembolso **Pendiente** en A48 y lo vincula con el pago A25 y el cierre A35. El importe usa el precio, descuento e impuesto del pedido. En **Revisar pedido → Ver reembolso por cancelación**, el administrador con permiso de posventa puede abrir el registro A48 y pulsar **Simular reembolso por cancelación**. También puede abrirlo desde **Tablas del sistema → Reembolsos (A48)**.

La confirmación comprueba el cierre, su vínculo con el pago original y el saldo restituible. Una transacción registra el resultado simulado en A38 y deja A48 **Confirmado**. Repetir la confirmación conserva la misma restitución. El cliente puede consultar el importe y el estado junto con las piezas canceladas. Quedan pendientes la asignación de transporte y la programación de reintentos.

Para PostgreSQL local, el configurador web concede inserción en B33, B34, B50 y B40. También concede actualización sobre el estado y la auditoría de modificación de B33 para confirmar la entrega. La cancelación requiere el permiso de actualización para la cantidad cancelada y la auditoría de modificación en A34. Ejecuta el configurador actualizado desde la raíz del proyecto y escribe la contraseña de `postgres` cuando la solicite.

```powershell
dotnet run --project backend/Siged.Web/Siged.Web.csproj -c Release --no-build -- --configurar-postgresql

.\pruebas\Probar-PilotoWeb.ps1 -Configuracion Release -BasePruebas siged_web_pruebas_despacho -Puerto 7325 -ProbarPostgreSql -ProbarDespacho

.\pruebas\Probar-PilotoWeb.ps1 -Configuracion Release -BasePruebas siged_web_pruebas_entrega -Puerto 7327 -ProbarPostgreSql -ProbarEntrega

.\pruebas\Probar-PilotoWeb.ps1 -Configuracion Release -BasePruebas siged_web_pruebas_entrega -Puerto 7331 -ProbarPostgreSql -ProbarEntregaParcial

.\pruebas\Probar-PilotoWeb.ps1 -Configuracion Release -BasePruebas siged_web_pruebas_cierre -Puerto 7332 -ProbarPostgreSql -ProbarCierreParcial

.\pruebas\Probar-PilotoWeb.ps1 -Configuracion Debug -BasePruebas siged_web_pruebas_reintento -Puerto 7333 -ProbarPostgreSql -ProbarEntregaParcial
```

El ensayo con datos ficticios pasó en SQL Server y PostgreSQL. Comprobó el acceso administrativo, el rechazo de pedidos sin pago y de paquetes sin verificar, y el reenvío sin duplicar el envío ni la salida. Las consultas cotejaron las cantidades despachadas con las partidas empacadas y la reserva. La vista del cliente mostró **Despachado** y la referencia del envío.

El ensayo de entrega pasó en ambos gestores. Validó el permiso administrativo, la confirmación del paquete, un solo evento ante reenvíos y la igualdad de los saldos de inventario antes y después de registrar la entrega. La vista del cliente mostró **Completado** y la fecha de entrega.

El ensayo de entrega parcial pasó en SQL Server y PostgreSQL. Para un pedido de cinco piezas, se rechazó un intento de despachar seis y se completaron dos envíos de tres y dos piezas. Después de la primera entrega, el cliente vio tres piezas recibidas y dos pendientes. La segunda entrega completó el pedido. La prueba verificó dos salidas de inventario y que la confirmación de cada entrega conservó el saldo físico y el de la reserva.

Los ensayos de reintento y cierre pasaron por HTTPS en ambos gestores con datos ficticios. Verificaron que repetir el intento fallido conserva un evento, que el cliente recibe el aviso y que un paquete en tránsito impide el cierre. Tras entregar las tres piezas despachadas, se probaron por separado el despacho de las dos restantes y su cancelación. El cierre conservó las tres entregadas, liberó dos reservadas y registró un solo reembolso pendiente por las dos canceladas.

El ensayo Release del cierre verificó en SQL Server y PostgreSQL que solo el personal de posventa puede confirmar el reembolso, que repetir la confirmación conserva una sola restitución, que el cliente ve el resultado y que los saldos de inventario se conservan durante el reembolso.
