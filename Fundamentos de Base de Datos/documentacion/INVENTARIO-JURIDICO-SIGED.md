# Inventario jurídico por columna de SIGED

Complemento del apartado 6.1 y del diccionario del capítulo 3.4. Clasificación inicial a partir del DDL. Los campos condicionales requieren contraste con catálogos, formularios y valores. Acceso, protección y conservación indican políticas propuestas.

Cobertura: 150 tablas, 1889 columnas e igualdad de nombres por tabla en ambos gestores. Incluye 1,050 columnas de auditoría. Conteo por marca: C 1, C/P* 5, C/P*/S* 2, F 1, F* 16, N 174, N/P* 1053, N/P*/S* 38, P 148, P* 450, P/S* 1.

P · Personal. F · Financiero o patrimonial de persona física. S · Sensible. C · Confidencial. N · Sin titular por sí solo. El asterisco indica una condición que debe verificarse.

Fuentes: [inventario maestro](TABLAS.md), [SQL Server](../base-datos/sqlserver/01_esquema_SIGED.sql) y [PostgreSQL](../base-datos/postgresql/01_esquema_SIGED.sql).

El [cotejo funcional y técnico](VALIDACION-JURIDICA-SIGED.md) documenta la verificación de consentimiento, solicitudes ARCO, credenciales, bitácoras y campos protegidos de la interfaz.

Los campos `aud_` registran el actor o la fecha de una operación y el estado de baja lógica. Su consulta corresponde a Seguridad y auditoría autorizada. Se propone conservar esta trazabilidad durante 12 meses, salvo investigación u obligación aplicable. Aplicar mínimo privilegio, limitar exportaciones y bloquear o depurar al concluir el plazo de conservación. Los plazos legales concretos requieren cotejo por serie documental.

## A01 clientes

Compradores. **Titular posible** · Clientes y operadores, según vínculo. **Finalidad** · Venta, pedido o posventa. **Acceso** · Comercial y atención. **Conservación** · Relación comercial y plazo aplicable. Revisar cuentas de clientes tras 24 meses de inactividad.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | P | Parte de un registro identificable. Minimizar el acceso. |
| codigo | varchar(40) | varchar(40) | No | P | Parte de un registro identificable. Minimizar el acceso. |
| nombre | nvarchar(160) | varchar(160) | No | P | Parte de un registro identificable. Minimizar el acceso. |
| registrado | datetimeoffset(6) | timestamp(6) with time zone | No | P | Parte de un registro identificable. Minimizar el acceso. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## A02 direcciones_cliente

Domicilios de entrega y facturación. **Titular posible** · Clientes y operadores, según vínculo. **Finalidad** · Venta, pedido o posventa. **Acceso** · Comercial y atención. **Conservación** · Relación comercial y plazo aplicable. Revisar cuentas de clientes tras 24 meses de inactividad.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | P | Parte de un registro identificable. Minimizar el acceso. |
| cliente | bigint | bigint | No | P | FK a A01 clientes.id. Identificador indirecto. Restringir por función. |
| alias | varchar(40) | varchar(40) | No | P | Parte de un registro identificable. Minimizar el acceso. |
| linea_1 | nvarchar(160) | varchar(160) | No | P | Parte de un registro identificable. Minimizar el acceso. |
| localidad | nvarchar(100) | varchar(100) | No | P | Parte de un registro identificable. Minimizar el acceso. |
| codigo_postal | varchar(12) | varchar(12) | No | P | Parte de un registro identificable. Minimizar el acceso. |
| referencia | nvarchar(160) | varchar(160) | Sí | N/P*/S* | Contenido variable. Minimizar y excluir datos sensibles. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## A03 contactos_cliente

Medios de contacto. **Titular posible** · Clientes y operadores, según vínculo. **Finalidad** · Venta, pedido o posventa. **Acceso** · Comercial y atención. **Conservación** · Relación comercial y plazo aplicable. Revisar cuentas de clientes tras 24 meses de inactividad.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | P | Parte de un registro identificable. Minimizar el acceso. |
| cliente | bigint | bigint | No | P | FK a A01 clientes.id. Identificador indirecto. Restringir por función. |
| tipo | varchar(24) | varchar(24) | No | P | Parte de un registro identificable. Minimizar el acceso. |
| valor | nvarchar(160) | varchar(160) | No | P | Parte de un registro identificable. Minimizar el acceso. |
| verificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | P | Parte de un registro identificable. Minimizar el acceso. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## A04 segmentos_cliente

Clasificación comercial. **Titular posible** · Personal, si figura como actor. **Finalidad** · Catálogos y administración. **Acceso** · Área responsable. **Conservación** · Vigencia de la finalidad operativa y plazos aplicables.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| codigo | varchar(40) | varchar(40) | No | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| descripcion | nvarchar(120) | varchar(120) | No | N/P*/S* | Contenido variable. Minimizar y excluir datos sensibles. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## A05 clientes_segmentos

Asignación de segmentos. **Titular posible** · Clientes y operadores, según vínculo. **Finalidad** · Venta, pedido o posventa. **Acceso** · Comercial y atención. **Conservación** · Relación comercial y plazo aplicable. Revisar cuentas de clientes tras 24 meses de inactividad.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| cliente | bigint | bigint | No | P | FK a A01 clientes.id. Identificador indirecto. Restringir por función. |
| segmento | bigint | bigint | No | N/P* | FK a A04 segmentos_cliente.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| desde | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| hasta | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## A06 cuentas_cliente

Cuentas comerciales. **Titular posible** · Clientes y operadores, según vínculo. **Finalidad** · Venta, pedido o posventa. **Acceso** · Comercial y atención. **Conservación** · Relación comercial y plazo aplicable. Revisar cuentas de clientes tras 24 meses de inactividad.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | P | Parte de un registro identificable. Minimizar el acceso. |
| cliente | bigint | bigint | No | P | FK a A01 clientes.id. Identificador indirecto. Restringir por función. |
| programa | bigint | bigint | Sí | P | FK a A49 programas_fidelizacion.id. Parte de un registro identificable. Minimizar el acceso. |
| afiliada_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | P | Parte de un registro identificable. Minimizar el acceso. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## A07 consentimientos_cliente

Autorizaciones de privacidad. **Titular posible** · Clientes. **Finalidad** · Privacidad. **Acceso** · Jurídico y Privacidad. **Conservación** · Vigencia del consentimiento o atención y plazos aplicables a su evidencia.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | P | Parte de un registro identificable. Minimizar el acceso. |
| cliente | bigint | bigint | No | P | FK a A01 clientes.id. Identificador indirecto. Restringir por función. |
| finalidad | varchar(40) | varchar(40) | No | P | Parte de un registro identificable. Minimizar el acceso. |
| decision | varchar(24) | varchar(24) | No | P | Parte de un registro identificable. Minimizar el acceso. |
| otorgado_en | datetimeoffset(6) | timestamp(6) with time zone | No | P | Parte de un registro identificable. Minimizar el acceso. |
| version_aviso | varchar(40) | varchar(40) | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## A08 solicitudes_datos_personales

Solicitudes ARCO. **Titular posible** · Clientes. **Finalidad** · Privacidad. **Acceso** · Jurídico y Privacidad. **Conservación** · Vigencia del consentimiento o atención y plazos aplicables a su evidencia.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | P | Parte de un registro identificable. Minimizar el acceso. |
| cliente | bigint | bigint | No | P | FK a A01 clientes.id. Identificador indirecto. Restringir por función. |
| folio | varchar(40) | varchar(40) | No | P | Parte de un registro identificable. Minimizar el acceso. |
| tipo | varchar(24) | varchar(24) | No | P | Parte de un registro identificable. Minimizar el acceso. |
| recibida_en | datetimeoffset(6) | timestamp(6) with time zone | No | P | Parte de un registro identificable. Minimizar el acceso. |
| estado | varchar(24) | varchar(24) | No | P | Parte de un registro identificable. Minimizar el acceso. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## A09 metodos_pago_cliente

Referencias tokenizadas. **Titular posible** · Cliente, proveedor o empleado, cuando proceda. **Finalidad** · Finanzas y contabilidad. **Acceso** · Finanzas. **Conservación** · Plazos fiscales, contables o contractuales aplicables.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | P | Parte de un registro identificable. Minimizar el acceso. |
| cliente | bigint | bigint | No | P | FK a A01 clientes.id. Identificador indirecto. Restringir por función. |
| metodo | bigint | bigint | No | N/P* | FK a A26 metodos_pago.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| emisor | varchar(40) | varchar(40) | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| token_protegido | varbinary(512) | bytea | No | C/P* | Excluir de bitácoras y exportaciones. Verificar protección efectiva. |
| registrado_en | datetimeoffset(6) | timestamp(6) with time zone | No | P | Parte de un registro identificable. Minimizar el acceso. |
| revocado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | P | Parte de un registro identificable. Minimizar el acceso. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## A10 preferencias_cliente

Preferencias de comunicación y compra. **Titular posible** · Clientes y operadores, según vínculo. **Finalidad** · Venta, pedido o posventa. **Acceso** · Comercial y atención. **Conservación** · Relación comercial y plazo aplicable. Revisar cuentas de clientes tras 24 meses de inactividad.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | P | Parte de un registro identificable. Minimizar el acceso. |
| cliente | bigint | bigint | No | P | FK a A01 clientes.id. Identificador indirecto. Restringir por función. |
| ambito | varchar(40) | varchar(40) | No | P | Parte de un registro identificable. Minimizar el acceso. |
| habilitada | bit | boolean | No | P | Parte de un registro identificable. Minimizar el acceso. |
| actualizada_en | datetimeoffset(6) | timestamp(6) with time zone | No | P | Parte de un registro identificable. Minimizar el acceso. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## A11 productos

Mercancías. **Titular posible** · Personal, si figura como actor. **Finalidad** · Catálogos y administración. **Acceso** · Área responsable. **Conservación** · Vigencia de la finalidad operativa y plazos aplicables.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| marca | bigint | bigint | No | N | FK a A13 marcas.id. Dato operativo por sí solo. Aplicar el perfil del módulo. |
| categoria | bigint | bigint | No | N | FK a A14 categorias_producto.id. Dato operativo por sí solo. Aplicar el perfil del módulo. |
| nombre | nvarchar(160) | varchar(160) | No | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| descripcion | nvarchar(250) | varchar(250) | Sí | N/P*/S* | Contenido variable. Minimizar y excluir datos sensibles. |
| activo | bit | boolean | No | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## A12 variantes_producto

Presentaciones y SKU. **Titular posible** · Personal, si figura como actor. **Finalidad** · Catálogos y administración. **Acceso** · Área responsable. **Conservación** · Vigencia de la finalidad operativa y plazos aplicables.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| producto | bigint | bigint | No | N | FK a A11 productos.id. Dato operativo por sí solo. Aplicar el perfil del módulo. |
| sku | varchar(64) | varchar(64) | No | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| control_por_lote | bit | boolean | No | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| activo | bit | boolean | No | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## A13 marcas

Marcas comerciales. **Titular posible** · Personal, si figura como actor. **Finalidad** · Catálogos y administración. **Acceso** · Área responsable. **Conservación** · Vigencia de la finalidad operativa y plazos aplicables.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| codigo | varchar(40) | varchar(40) | No | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| nombre | nvarchar(120) | varchar(120) | No | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## A14 categorias_producto

Clasificación jerárquica. **Titular posible** · Personal, si figura como actor. **Finalidad** · Catálogos y administración. **Acceso** · Área responsable. **Conservación** · Vigencia de la finalidad operativa y plazos aplicables.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| codigo | varchar(40) | varchar(40) | No | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| nombre | nvarchar(120) | varchar(120) | No | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| padre | bigint | bigint | Sí | N | FK a A14 categorias_producto.id. Dato operativo por sí solo. Aplicar el perfil del módulo. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## A15 atributos_producto

Definiciones de atributos. **Titular posible** · Personal, si figura como actor. **Finalidad** · Catálogos y administración. **Acceso** · Área responsable. **Conservación** · Vigencia de la finalidad operativa y plazos aplicables.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| codigo | varchar(40) | varchar(40) | No | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| nombre | nvarchar(120) | varchar(120) | No | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## A16 valores_atributo

Valores permitidos. **Titular posible** · Personal, si figura como actor. **Finalidad** · Catálogos y administración. **Acceso** · Área responsable. **Conservación** · Vigencia de la finalidad operativa y plazos aplicables.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| atributo | bigint | bigint | No | N | FK a A15 atributos_producto.id. Dato operativo por sí solo. Aplicar el perfil del módulo. |
| codigo | varchar(40) | varchar(40) | No | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| etiqueta | nvarchar(120) | varchar(120) | No | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## A17 variantes_atributos

Asignación de atributos. **Titular posible** · Personal, si figura como actor. **Finalidad** · Catálogos y administración. **Acceso** · Área responsable. **Conservación** · Vigencia de la finalidad operativa y plazos aplicables.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| variante | bigint | bigint | No | N | FK a A12 variantes_producto.id. Dato operativo por sí solo. Aplicar el perfil del módulo. |
| valor | bigint | bigint | No | N | FK a A16 valores_atributo.id. Dato operativo por sí solo. Aplicar el perfil del módulo. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## A18 imagenes_producto

Recursos visuales. **Titular posible** · Personal, si figura como actor. **Finalidad** · Catálogos y administración. **Acceso** · Área responsable. **Conservación** · Vigencia de la finalidad operativa y plazos aplicables.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| producto | bigint | bigint | No | N | FK a A11 productos.id. Dato operativo por sí solo. Aplicar el perfil del módulo. |
| ordinal | integer | integer | No | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| referencia_recurso | varchar(200) | varchar(200) | No | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| texto_alternativo | nvarchar(160) | varchar(160) | Sí | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## A19 listas_precio

Políticas y vigencias. **Titular posible** · Personal, si figura como actor. **Finalidad** · Catálogos y administración. **Acceso** · Área responsable. **Conservación** · Vigencia de la finalidad operativa y plazos aplicables.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| codigo | varchar(40) | varchar(40) | No | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| nombre | nvarchar(120) | varchar(120) | No | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| moneda | varchar(3) | varchar(3) | No | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| activa | bit | boolean | No | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## A20 precios_producto

Precios por variante y lista. **Titular posible** · Personal, si figura como actor. **Finalidad** · Catálogos y administración. **Acceso** · Área responsable. **Conservación** · Vigencia de la finalidad operativa y plazos aplicables.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| lista | bigint | bigint | No | N | FK a A19 listas_precio.id. Dato operativo por sí solo. Aplicar el perfil del módulo. |
| variante | bigint | bigint | No | N | FK a A12 variantes_producto.id. Dato operativo por sí solo. Aplicar el perfil del módulo. |
| vigente_desde | datetimeoffset(6) | timestamp(6) with time zone | No | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| vigente_hasta | datetimeoffset(6) | timestamp(6) with time zone | Sí | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| importe | decimal(19,4) | numeric(19,4) | No | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## A21 terminales_venta

Cajas por sucursal. **Titular posible** · Personal, si figura como actor. **Finalidad** · Catálogos y administración. **Acceso** · Área responsable. **Conservación** · Vigencia de la finalidad operativa y plazos aplicables.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| establecimiento | bigint | bigint | No | N | FK a C01 sucursales.id. Dato operativo por sí solo. Aplicar el perfil del módulo. |
| codigo | varchar(40) | varchar(40) | No | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| activa | bit | boolean | No | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## A22 sesiones_caja

Apertura y cierre. **Titular posible** · Clientes y operadores, según vínculo. **Finalidad** · Venta, pedido o posventa. **Acceso** · Comercial y atención. **Conservación** · Relación comercial y plazo aplicable. Revisar cuentas de clientes tras 24 meses de inactividad.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| terminal | bigint | bigint | No | N/P* | FK a A21 terminales_venta.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| operador | bigint | bigint | No | P | FK a C31 usuarios.id. Identificador indirecto. Restringir por función. |
| abierta_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| cerrada_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| fondo_inicial | decimal(19,2) | numeric(19,2) | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## A23 ventas

Ventas de ambos canales. **Titular posible** · Clientes y operadores, según vínculo. **Finalidad** · Venta, pedido o posventa. **Acceso** · Comercial y atención. **Conservación** · Relación comercial y plazo aplicable. Revisar cuentas de clientes tras 24 meses de inactividad.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| folio | varchar(40) | varchar(40) | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| cliente_pos | bigint | bigint | Sí | P | FK a A01 clientes.id. Identificador indirecto. Restringir por función. |
| sesion_caja | bigint | bigint | Sí | N/P* | FK a A22 sesiones_caja.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| pedido | bigint | bigint | Sí | N/P* | FK a A33 pedidos_online.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## A24 detalles_venta

Artículos y precios vendidos. **Titular posible** · Clientes y operadores, según vínculo. **Finalidad** · Venta, pedido o posventa. **Acceso** · Comercial y atención. **Conservación** · Relación comercial y plazo aplicable. Revisar cuentas de clientes tras 24 meses de inactividad.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| venta | bigint | bigint | No | N/P* | FK a A23 ventas.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| numero_linea | integer | integer | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| variante_pos | bigint | bigint | Sí | N/P* | FK a A12 variantes_producto.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| partida_pedido | bigint | bigint | Sí | N/P* | FK a A34 detalles_pedido.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| cantidad | integer | integer | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| precio_pos | decimal(19,4) | numeric(19,4) | Sí | F* | Restringir por función. El vínculo con persona física determina F*. |
| descuento_pos | decimal(19,4) | numeric(19,4) | Sí | F* | Restringir por función. El vínculo con persona física determina F*. |
| impuesto_pos | decimal(19,2) | numeric(19,2) | Sí | F* | Restringir por función. El vínculo con persona física determina F*. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## A25 pagos_venta

Pagos asociados. **Titular posible** · Cliente, proveedor o empleado, cuando proceda. **Finalidad** · Finanzas y contabilidad. **Acceso** · Finanzas. **Conservación** · Plazos fiscales, contables o contractuales aplicables.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| venta_pos | bigint | bigint | Sí | N/P* | FK a A23 ventas.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| metodo_pos | bigint | bigint | Sí | N/P* | FK a A26 metodos_pago.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| referencia_acto | varchar(64) | varchar(64) | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| importe_pos | decimal(19,2) | numeric(19,2) | Sí | F* | Restringir por función. El vínculo con persona física determina F*. |
| captura | bigint | bigint | Sí | N/P* | FK a A38 transacciones_pago.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| aplicado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## A26 metodos_pago

Tipos de pago. **Titular posible** · Personal, si figura como actor. **Finalidad** · Catálogos y administración. **Acceso** · Área responsable. **Conservación** · Vigencia de la finalidad operativa y plazos aplicables.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| codigo | varchar(40) | varchar(40) | No | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| descripcion | nvarchar(120) | varchar(120) | No | N/P*/S* | Contenido variable. Minimizar y excluir datos sensibles. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## A27 movimientos_caja

Entradas y salidas. **Titular posible** · Clientes y operadores, según vínculo. **Finalidad** · Venta, pedido o posventa. **Acceso** · Comercial y atención. **Conservación** · Relación comercial y plazo aplicable. Revisar cuentas de clientes tras 24 meses de inactividad.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| sesion | bigint | bigint | No | N/P* | FK a A22 sesiones_caja.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| referencia | varchar(64) | varchar(64) | No | N/P*/S* | Contenido variable. Minimizar y excluir datos sensibles. |
| tipo | varchar(24) | varchar(24) | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| importe | decimal(19,2) | numeric(19,2) | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| ocurrido_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| motivo | nvarchar(160) | varchar(160) | No | N/P*/S* | Contenido variable. Minimizar y excluir datos sensibles. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## A28 cortes_caja

Conciliaciones de caja. **Titular posible** · Clientes y operadores, según vínculo. **Finalidad** · Venta, pedido o posventa. **Acceso** · Comercial y atención. **Conservación** · Relación comercial y plazo aplicable. Revisar cuentas de clientes tras 24 meses de inactividad.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| sesion | bigint | bigint | No | N/P* | FK a A22 sesiones_caja.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| numero_corte | integer | integer | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| contado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| efectivo_contado | decimal(19,2) | numeric(19,2) | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## A29 comprobantes_venta

Comprobantes simulados. **Titular posible** · Clientes y operadores, según vínculo. **Finalidad** · Venta, pedido o posventa. **Acceso** · Comercial y atención. **Conservación** · Relación comercial y plazo aplicable. Revisar cuentas de clientes tras 24 meses de inactividad.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| venta | bigint | bigint | No | N/P* | FK a A23 ventas.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| folio | varchar(40) | varchar(40) | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| emitido_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| tipo | varchar(24) | varchar(24) | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## A30 historial_estado_venta

Cambios de estado. **Titular posible** · Clientes y operadores, según vínculo. **Finalidad** · Venta, pedido o posventa. **Acceso** · Comercial y atención. **Conservación** · Relación comercial y plazo aplicable. Revisar cuentas de clientes tras 24 meses de inactividad.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| venta | bigint | bigint | No | N/P* | FK a A23 ventas.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| numero_evento | integer | integer | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| estado_destino | varchar(24) | varchar(24) | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| ocurrido_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| referencia_acto | varchar(64) | varchar(64) | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| actor | bigint | bigint | Sí | P | FK a C31 usuarios.id. Identificador indirecto. Restringir por función. |
| captura | bigint | bigint | Sí | N/P* | FK a A38 transacciones_pago.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## A31 carritos_compra

Carritos digitales. **Titular posible** · Clientes y operadores, según vínculo. **Finalidad** · Venta, pedido o posventa. **Acceso** · Comercial y atención. **Conservación** · Relación comercial y plazo aplicable. Revisar cuentas de clientes tras 24 meses de inactividad.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| cuenta | bigint | bigint | No | N/P* | FK a A06 cuentas_cliente.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| cerrado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## A32 articulos_carrito

Productos seleccionados. **Titular posible** · Clientes y operadores, según vínculo. **Finalidad** · Venta, pedido o posventa. **Acceso** · Comercial y atención. **Conservación** · Relación comercial y plazo aplicable. Revisar cuentas de clientes tras 24 meses de inactividad.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| carrito | bigint | bigint | No | N/P* | FK a A31 carritos_compra.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| variante | bigint | bigint | No | N/P* | FK a A12 variantes_producto.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| cantidad | integer | integer | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## A33 pedidos_online

Solicitudes de compra. **Titular posible** · Clientes y operadores, según vínculo. **Finalidad** · Venta, pedido o posventa. **Acceso** · Comercial y atención. **Conservación** · Relación comercial y plazo aplicable. Revisar cuentas de clientes tras 24 meses de inactividad.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| cliente | bigint | bigint | No | P | FK a A01 clientes.id. Identificador indirecto. Restringir por función. |
| folio | varchar(40) | varchar(40) | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| destino_linea | nvarchar(160) | varchar(160) | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| destino_localidad | nvarchar(100) | varchar(100) | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| destino_cp | varchar(12) | varchar(12) | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## A34 detalles_pedido

Partidas de pedidos. **Titular posible** · Clientes y operadores, según vínculo. **Finalidad** · Venta, pedido o posventa. **Acceso** · Comercial y atención. **Conservación** · Relación comercial y plazo aplicable. Revisar cuentas de clientes tras 24 meses de inactividad.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| pedido | bigint | bigint | No | N/P* | FK a A33 pedidos_online.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| numero_linea | integer | integer | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| variante | bigint | bigint | No | N/P* | FK a A12 variantes_producto.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| cantidad_pedida | integer | integer | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| precio_unitario | decimal(19,4) | numeric(19,4) | No | F* | Restringir por función. El vínculo con persona física determina F*. |
| descuento_linea | decimal(19,4) | numeric(19,4) | No | F* | Restringir por función. El vínculo con persona física determina F*. |
| impuesto_linea | decimal(19,2) | numeric(19,2) | No | F* | Restringir por función. El vínculo con persona física determina F*. |
| cantidad_cancelada_al_cierre | integer | integer | Sí | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## A35 historial_estado_pedido

Seguimiento de pedidos. **Titular posible** · Clientes y operadores, según vínculo. **Finalidad** · Venta, pedido o posventa. **Acceso** · Comercial y atención. **Conservación** · Relación comercial y plazo aplicable. Revisar cuentas de clientes tras 24 meses de inactividad.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| pedido | bigint | bigint | No | N/P* | FK a A33 pedidos_online.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| numero_evento | integer | integer | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| estado_destino | varchar(24) | varchar(24) | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| ocurrido_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| referencia_acto | varchar(64) | varchar(64) | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| actor | bigint | bigint | Sí | P | FK a C31 usuarios.id. Identificador indirecto. Restringir por función. |
| captura | bigint | bigint | Sí | N/P* | FK a A38 transacciones_pago.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| envio | bigint | bigint | Sí | N/P* | FK a B33 envios.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| evento_entrega | bigint | bigint | Sí | N/P* | FK a B40 seguimientos_envio.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## A36 reservas_producto

Reservas temporales. **Titular posible** · Clientes y operadores, según vínculo. **Finalidad** · Venta, pedido o posventa. **Acceso** · Comercial y atención. **Conservación** · Relación comercial y plazo aplicable. Revisar cuentas de clientes tras 24 meses de inactividad.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| pedido | bigint | bigint | No | N/P* | FK a A33 pedidos_online.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| creada_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| vence_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## A37 detalles_reserva

Cantidades reservadas. **Titular posible** · Clientes y operadores, según vínculo. **Finalidad** · Venta, pedido o posventa. **Acceso** · Comercial y atención. **Conservación** · Relación comercial y plazo aplicable. Revisar cuentas de clientes tras 24 meses de inactividad.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| reserva | bigint | bigint | No | N/P* | FK a A36 reservas_producto.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| partida | bigint | bigint | No | N/P* | FK a A34 detalles_pedido.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| posicion | bigint | bigint | No | N/P* | FK a B24 existencias_inventario.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| cantidad_reservada | integer | integer | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## A38 transacciones_pago

Pasarela simulada. **Titular posible** · Cliente, proveedor o empleado, cuando proceda. **Finalidad** · Finanzas y contabilidad. **Acceso** · Finanzas. **Conservación** · Plazos fiscales, contables o contractuales aplicables.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| pedido | bigint | bigint | Sí | N/P* | FK a A33 pedidos_online.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| metodo | bigint | bigint | Sí | N/P* | FK a A26 metodos_pago.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| restitucion | bigint | bigint | Sí | N/P* | FK a A48 reembolsos.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| origen | varchar(40) | varchar(40) | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| referencia | varchar(64) | varchar(64) | No | N/P*/S* | Contenido variable. Minimizar y excluir datos sensibles. |
| tipo | varchar(24) | varchar(24) | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| resultado | varchar(24) | varchar(24) | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| ocurrido_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| importe | decimal(19,2) | numeric(19,2) | Sí | F* | Restringir por función. El vínculo con persona física determina F*. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## A39 resenas_producto

Opiniones. **Titular posible** · Clientes y operadores, según vínculo. **Finalidad** · Venta, pedido o posventa. **Acceso** · Comercial y atención. **Conservación** · Relación comercial y plazo aplicable. Revisar cuentas de clientes tras 24 meses de inactividad.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| cliente | bigint | bigint | No | P | FK a A01 clientes.id. Identificador indirecto. Restringir por función. |
| producto | bigint | bigint | No | N/P* | FK a A11 productos.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| calificacion | integer | integer | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| comentario | nvarchar(250) | varchar(250) | Sí | N/P*/S* | Contenido variable. Minimizar y excluir datos sensibles. |
| publicada_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## A40 listas_deseos

Productos guardados. **Titular posible** · Clientes y operadores, según vínculo. **Finalidad** · Venta, pedido o posventa. **Acceso** · Comercial y atención. **Conservación** · Relación comercial y plazo aplicable. Revisar cuentas de clientes tras 24 meses de inactividad.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| cliente | bigint | bigint | No | P | FK a A01 clientes.id. Identificador indirecto. Restringir por función. |
| producto | bigint | bigint | No | N/P* | FK a A11 productos.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| guardado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## A41 promociones

Ofertas y vigencias. **Titular posible** · Personal, si figura como actor. **Finalidad** · Catálogos y administración. **Acceso** · Área responsable. **Conservación** · Vigencia de la finalidad operativa y plazos aplicables.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| codigo | varchar(40) | varchar(40) | No | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| nombre | nvarchar(120) | varchar(120) | No | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| vigente_desde | datetimeoffset(6) | timestamp(6) with time zone | No | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| vigente_hasta | datetimeoffset(6) | timestamp(6) with time zone | No | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## A42 reglas_promocion

Condiciones de descuentos. **Titular posible** · Personal, si figura como actor. **Finalidad** · Catálogos y administración. **Acceso** · Área responsable. **Conservación** · Vigencia de la finalidad operativa y plazos aplicables.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| promocion | bigint | bigint | No | N | FK a A41 promociones.id. Dato operativo por sí solo. Aplicar el perfil del módulo. |
| numero_regla | integer | integer | No | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| tipo | varchar(24) | varchar(24) | No | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| umbral | decimal(19,4) | numeric(19,4) | Sí | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## A43 productos_promocion

Mercancías participantes. **Titular posible** · Personal, si figura como actor. **Finalidad** · Catálogos y administración. **Acceso** · Área responsable. **Conservación** · Vigencia de la finalidad operativa y plazos aplicables.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| promocion | bigint | bigint | No | N | FK a A41 promociones.id. Dato operativo por sí solo. Aplicar el perfil del módulo. |
| variante | bigint | bigint | No | N | FK a A12 variantes_producto.id. Dato operativo por sí solo. Aplicar el perfil del módulo. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## A44 cupones

Códigos promocionales. **Titular posible** · Personal, si figura como actor. **Finalidad** · Catálogos y administración. **Acceso** · Área responsable. **Conservación** · Vigencia de la finalidad operativa y plazos aplicables.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| promocion | bigint | bigint | No | N | FK a A41 promociones.id. Dato operativo por sí solo. Aplicar el perfil del módulo. |
| codigo | varchar(40) | varchar(40) | No | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| limite_usos | integer | integer | Sí | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| emitido_en | datetimeoffset(6) | timestamp(6) with time zone | No | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## A45 redenciones_cupon

Uso de cupones. **Titular posible** · Clientes y operadores, según vínculo. **Finalidad** · Venta, pedido o posventa. **Acceso** · Comercial y atención. **Conservación** · Relación comercial y plazo aplicable. Revisar cuentas de clientes tras 24 meses de inactividad.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| cupon | bigint | bigint | No | N/P* | FK a A44 cupones.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| venta | bigint | bigint | No | N/P* | FK a A23 ventas.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| registrado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## A46 devoluciones_venta

Solicitudes de devolución. **Titular posible** · Clientes y operadores, según vínculo. **Finalidad** · Venta, pedido o posventa. **Acceso** · Comercial y atención. **Conservación** · Relación comercial y plazo aplicable. Revisar cuentas de clientes tras 24 meses de inactividad.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| venta | bigint | bigint | No | N/P* | FK a A23 ventas.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| folio | varchar(40) | varchar(40) | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| solicitada_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| estado | varchar(24) | varchar(24) | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## A47 detalles_devolucion

Mercancías devueltas. **Titular posible** · Clientes y operadores, según vínculo. **Finalidad** · Venta, pedido o posventa. **Acceso** · Comercial y atención. **Conservación** · Relación comercial y plazo aplicable. Revisar cuentas de clientes tras 24 meses de inactividad.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| devolucion | bigint | bigint | No | N/P* | FK a A46 devoluciones_venta.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| partida_venta | bigint | bigint | No | N/P* | FK a A24 detalles_venta.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| cantidad_solicitada | integer | integer | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| cantidad_aceptada | integer | integer | Sí | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| inicio_asignacion | integer | integer | Sí | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## A48 reembolsos

Restitución de pagos. **Titular posible** · Cliente, proveedor o empleado, cuando proceda. **Finalidad** · Finanzas y contabilidad. **Acceso** · Finanzas. **Conservación** · Plazos fiscales, contables o contractuales aplicables.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| pago | bigint | bigint | Sí | N/P* | FK a A25 pagos_venta.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| captura_sin_aplicar | bigint | bigint | Sí | N/P* | FK a A38 transacciones_pago.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| devolucion | bigint | bigint | Sí | N/P* | FK a A46 devoluciones_venta.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| evento_cancelacion | bigint | bigint | Sí | N/P* | FK a A35 historial_estado_pedido.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| referencia | varchar(64) | varchar(64) | No | N/P*/S* | Contenido variable. Minimizar y excluir datos sensibles. |
| importe | decimal(19,2) | numeric(19,2) | Sí | F* | Restringir por función. El vínculo con persona física determina F*. |
| motivo_conciliacion | nvarchar(250) | varchar(250) | Sí | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| registrada_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| estado | varchar(24) | varchar(24) | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## A49 programas_fidelizacion

Planes de recompensas. **Titular posible** · Personal, si figura como actor. **Finalidad** · Catálogos y administración. **Acceso** · Área responsable. **Conservación** · Vigencia de la finalidad operativa y plazos aplicables.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| codigo | varchar(40) | varchar(40) | No | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| nombre | nvarchar(120) | varchar(120) | No | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| activo | bit | boolean | No | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## A50 movimientos_puntos

Acumulación y canje. **Titular posible** · Clientes y operadores, según vínculo. **Finalidad** · Venta, pedido o posventa. **Acceso** · Comercial y atención. **Conservación** · Relación comercial y plazo aplicable. Revisar cuentas de clientes tras 24 meses de inactividad.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| cuenta | bigint | bigint | No | N/P* | FK a A06 cuentas_cliente.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| tipo | varchar(24) | varchar(24) | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| variacion | integer | integer | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| referencia | varchar(64) | varchar(64) | No | N/P*/S* | Contenido variable. Minimizar y excluir datos sensibles. |
| confirmado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## B01 proveedores

Empresas suministradoras. **Titular posible** · Contactos, proveedores físicos y compradores. **Finalidad** · Compras y recepción. **Acceso** · Compras y Finanzas. **Conservación** · Operación y plazos contractuales o fiscales aplicables.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| codigo | varchar(40) | varchar(40) | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| razon_social | nvarchar(200) | varchar(200) | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| activa | bit | boolean | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## B02 contactos_proveedor

Representantes. **Titular posible** · Contactos, proveedores físicos y compradores. **Finalidad** · Compras y recepción. **Acceso** · Compras y Finanzas. **Conservación** · Operación y plazos contractuales o fiscales aplicables.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | P | Parte de un registro identificable. Minimizar el acceso. |
| proveedor | bigint | bigint | No | P | FK a B01 proveedores.id. Parte de un registro identificable. Minimizar el acceso. |
| nombre | nvarchar(160) | varchar(160) | No | P | Parte de un registro identificable. Minimizar el acceso. |
| medio | varchar(24) | varchar(24) | No | P | Parte de un registro identificable. Minimizar el acceso. |
| valor | nvarchar(160) | varchar(160) | No | P | Parte de un registro identificable. Minimizar el acceso. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## B03 direcciones_proveedor

Domicilios. **Titular posible** · Contactos, proveedores físicos y compradores. **Finalidad** · Compras y recepción. **Acceso** · Compras y Finanzas. **Conservación** · Operación y plazos contractuales o fiscales aplicables.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| proveedor | bigint | bigint | No | N/P* | FK a B01 proveedores.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| alias | varchar(40) | varchar(40) | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| domicilio | nvarchar(200) | varchar(200) | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| localidad | nvarchar(100) | varchar(100) | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| codigo_postal | varchar(12) | varchar(12) | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## B04 contratos_proveedor

Acuerdos de suministro. **Titular posible** · Contactos, proveedores físicos y compradores. **Finalidad** · Compras y recepción. **Acceso** · Compras y Finanzas. **Conservación** · Operación y plazos contractuales o fiscales aplicables.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| proveedor | bigint | bigint | No | N/P* | FK a B01 proveedores.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| folio | varchar(40) | varchar(40) | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| inicio | date | date | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| fin | date | date | Sí | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| estado | varchar(24) | varchar(24) | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## B05 productos_proveedor

Mercancías ofrecidas. **Titular posible** · Contactos, proveedores físicos y compradores. **Finalidad** · Compras y recepción. **Acceso** · Compras y Finanzas. **Conservación** · Operación y plazos contractuales o fiscales aplicables.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| proveedor | bigint | bigint | No | N/P* | FK a B01 proveedores.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| variante | bigint | bigint | No | N/P* | FK a A12 variantes_producto.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| sku_proveedor | varchar(64) | varchar(64) | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## B06 cotizaciones_proveedor

Propuestas económicas. **Titular posible** · Contactos, proveedores físicos y compradores. **Finalidad** · Compras y recepción. **Acceso** · Compras y Finanzas. **Conservación** · Operación y plazos contractuales o fiscales aplicables.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| proveedor | bigint | bigint | No | N/P* | FK a B01 proveedores.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| referencia | varchar(64) | varchar(64) | No | N/P*/S* | Contenido variable. Minimizar y excluir datos sensibles. |
| emitida_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| vence_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| moneda | varchar(3) | varchar(3) | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## B07 detalles_cotizacion_proveedor

Partidas cotizadas. **Titular posible** · Contactos, proveedores físicos y compradores. **Finalidad** · Compras y recepción. **Acceso** · Compras y Finanzas. **Conservación** · Operación y plazos contractuales o fiscales aplicables.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| cotizacion | bigint | bigint | No | N/P* | FK a B06 cotizaciones_proveedor.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| numero_linea | integer | integer | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| variante | bigint | bigint | No | N/P* | FK a A12 variantes_producto.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| cantidad | integer | integer | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| costo_unitario | decimal(19,4) | numeric(19,4) | No | F* | Restringir por función. El vínculo con persona física determina F*. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## B08 evaluaciones_proveedor

Desempeño. **Titular posible** · Contactos, proveedores físicos y compradores. **Finalidad** · Compras y recepción. **Acceso** · Compras y Finanzas. **Conservación** · Operación y plazos contractuales o fiscales aplicables.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| proveedor | bigint | bigint | No | N/P* | FK a B01 proveedores.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| evaluador | bigint | bigint | No | P | FK a C31 usuarios.id. Identificador indirecto. Restringir por función. |
| realizada_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| puntuacion | integer | integer | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| observacion | nvarchar(250) | varchar(250) | Sí | N/P*/S* | Contenido variable. Minimizar y excluir datos sensibles. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## B09 documentos_proveedor

Documentación. **Titular posible** · Contactos, proveedores físicos y compradores. **Finalidad** · Compras y recepción. **Acceso** · Compras y Finanzas. **Conservación** · Operación y plazos contractuales o fiscales aplicables.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| proveedor | bigint | bigint | No | N/P* | FK a B01 proveedores.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| referencia | varchar(64) | varchar(64) | No | N/P*/S* | Contenido variable. Minimizar y excluir datos sensibles. |
| tipo | varchar(24) | varchar(24) | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| emitido_el | date | date | Sí | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| vence_el | date | date | Sí | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| recurso | varchar(200) | varchar(200) | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## B10 condiciones_comerciales_proveedor

Condiciones de suministro y pago. **Titular posible** · Contactos, proveedores físicos y compradores. **Finalidad** · Compras y recepción. **Acceso** · Compras y Finanzas. **Conservación** · Operación y plazos contractuales o fiscales aplicables.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| contrato | bigint | bigint | No | N/P* | FK a B04 contratos_proveedor.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| tipo | varchar(24) | varchar(24) | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| desde | date | date | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| hasta | date | date | Sí | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| valor | nvarchar(160) | varchar(160) | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## B11 solicitudes_compra

Requerimientos. **Titular posible** · Contactos, proveedores físicos y compradores. **Finalidad** · Compras y recepción. **Acceso** · Compras y Finanzas. **Conservación** · Operación y plazos contractuales o fiscales aplicables.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| folio | varchar(40) | varchar(40) | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| solicitante | bigint | bigint | No | P | FK a C31 usuarios.id. Identificador indirecto. Restringir por función. |
| presentada_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| estado | varchar(24) | varchar(24) | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## B12 detalles_solicitud_compra

Mercancías solicitadas. **Titular posible** · Contactos, proveedores físicos y compradores. **Finalidad** · Compras y recepción. **Acceso** · Compras y Finanzas. **Conservación** · Operación y plazos contractuales o fiscales aplicables.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| solicitud | bigint | bigint | No | N/P* | FK a B11 solicitudes_compra.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| numero_linea | integer | integer | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| variante | bigint | bigint | No | N/P* | FK a A12 variantes_producto.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| cantidad_solicitada | integer | integer | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## B13 ordenes_compra

Órdenes a proveedores. **Titular posible** · Contactos, proveedores físicos y compradores. **Finalidad** · Compras y recepción. **Acceso** · Compras y Finanzas. **Conservación** · Operación y plazos contractuales o fiscales aplicables.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| folio | varchar(40) | varchar(40) | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| numero_revision | integer | integer | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| proveedor | bigint | bigint | No | N/P* | FK a B01 proveedores.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| preparador | bigint | bigint | No | P | FK a C31 usuarios.id. Identificador indirecto. Restringir por función. |
| presentada_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| estado | varchar(24) | varchar(24) | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## B14 detalles_orden_compra

Partidas y costos. **Titular posible** · Contactos, proveedores físicos y compradores. **Finalidad** · Compras y recepción. **Acceso** · Compras y Finanzas. **Conservación** · Operación y plazos contractuales o fiscales aplicables.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| revision | bigint | bigint | No | N/P* | FK a B13 ordenes_compra.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| numero_linea | integer | integer | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| solicitud | bigint | bigint | Sí | N/P* | FK a B12 detalles_solicitud_compra.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| variante_directa | bigint | bigint | Sí | N/P* | FK a A12 variantes_producto.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| cantidad_autorizada | integer | integer | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| costo_neto | decimal(19,4) | numeric(19,4) | No | F* | Restringir por función. El vínculo con persona física determina F*. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## B15 aprobaciones_compra

Autorizaciones. **Titular posible** · Contactos, proveedores físicos y compradores. **Finalidad** · Compras y recepción. **Acceso** · Compras y Finanzas. **Conservación** · Operación y plazos contractuales o fiscales aplicables.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| revision | bigint | bigint | No | N/P* | FK a B13 ordenes_compra.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| nivel | integer | integer | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| aprobador | bigint | bigint | No | P | FK a C31 usuarios.id. Identificador indirecto. Restringir por función. |
| decision | varchar(1) | varchar(1) | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| decidida_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## B16 recepciones_compra

Entradas recibidas. **Titular posible** · Contactos, proveedores físicos y compradores. **Finalidad** · Compras y recepción. **Acceso** · Compras y Finanzas. **Conservación** · Operación y plazos contractuales o fiscales aplicables.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| revision | bigint | bigint | No | N/P* | FK a B13 ordenes_compra.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| referencia | varchar(64) | varchar(64) | No | N/P*/S* | Contenido variable. Minimizar y excluir datos sensibles. |
| recibida_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| confirmada_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| estado | varchar(24) | varchar(24) | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## B17 detalles_recepcion

Cantidades por partida. **Titular posible** · Contactos, proveedores físicos y compradores. **Finalidad** · Compras y recepción. **Acceso** · Compras y Finanzas. **Conservación** · Operación y plazos contractuales o fiscales aplicables.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| recepcion | bigint | bigint | No | N/P* | FK a B16 recepciones_compra.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| partida_orden | bigint | bigint | No | N/P* | FK a B14 detalles_orden_compra.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| aceptada | integer | integer | Sí | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| rechazada | integer | integer | Sí | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## B18 partidas_factura_proveedor

Renglones facturados con cantidades y precios. **Titular posible** · Contactos, proveedores físicos y compradores. **Finalidad** · Compras y recepción. **Acceso** · Compras y Finanzas. **Conservación** · Operación y plazos contractuales o fiscales aplicables.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| documento | bigint | bigint | No | N/P* | FK a B19 facturas_proveedor.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| numero_linea | integer | integer | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| cantidad | integer | integer | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| precio_unitario_neto | decimal(19,4) | numeric(19,4) | No | F* | Restringir por función. El vínculo con persona física determina F*. |
| impuesto_informado | decimal(19,2) | numeric(19,2) | No | F* | Restringir por función. El vínculo con persona física determina F*. |
| linea_original | bigint | bigint | Sí | N/P* | FK a B18 partidas_factura_proveedor.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| detalle_devuelto | bigint | bigint | Sí | N/P* | FK a B46 detalles_devolucion_proveedor.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## B19 facturas_proveedor

Documentos de cobro. **Titular posible** · Contactos, proveedores físicos y compradores. **Finalidad** · Compras y recepción. **Acceso** · Compras y Finanzas. **Conservación** · Operación y plazos contractuales o fiscales aplicables.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| proveedor | bigint | bigint | Sí | N/P* | FK a B01 proveedores.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| referencia | varchar(64) | varchar(64) | No | N/P*/S* | Contenido variable. Minimizar y excluir datos sensibles. |
| tipo | varchar(24) | varchar(24) | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| moneda | varchar(3) | varchar(3) | Sí | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| emitido_el | date | date | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| vence_el | date | date | Sí | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| factura_original | bigint | bigint | Sí | N/P* | FK a B19 facturas_proveedor.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| estado | varchar(24) | varchar(24) | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## B20 conciliaciones_factura_compra

Correspondencia factura compra. **Titular posible** · Contactos, proveedores físicos y compradores. **Finalidad** · Compras y recepción. **Acceso** · Compras y Finanzas. **Conservación** · Operación y plazos contractuales o fiscales aplicables.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| referencia | varchar(64) | varchar(64) | No | N/P*/S* | Contenido variable. Minimizar y excluir datos sensibles. |
| tipo | varchar(24) | varchar(24) | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| autor | bigint | bigint | No | P | FK a C31 usuarios.id. Identificador indirecto. Restringir por función. |
| confirmado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| partida_factura | bigint | bigint | Sí | N/P* | FK a B18 partidas_factura_proveedor.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| detalle_recepcion | bigint | bigint | Sí | N/P* | FK a B17 detalles_recepcion.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| cantidad | integer | integer | Sí | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| aplicacion_original | bigint | bigint | Sí | N/P* | FK a B20 conciliaciones_factura_compra.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| motivo | nvarchar(250) | varchar(250) | Sí | N/P*/S* | Contenido variable. Minimizar y excluir datos sensibles. |
| linea_correctiva | bigint | bigint | Sí | N/P* | FK a B18 partidas_factura_proveedor.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## B21 almacenes

Instalaciones. **Titular posible** · Personal, si figura como actor. **Finalidad** · Catálogos y administración. **Acceso** · Área responsable. **Conservación** · Vigencia de la finalidad operativa y plazos aplicables.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| establecimiento | bigint | bigint | No | N | FK a C01 sucursales.id. Dato operativo por sí solo. Aplicar el perfil del módulo. |
| codigo | varchar(40) | varchar(40) | No | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| nombre | nvarchar(120) | varchar(120) | No | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## B22 zonas_almacen

Divisiones internas. **Titular posible** · Personal, si figura como actor. **Finalidad** · Catálogos y administración. **Acceso** · Área responsable. **Conservación** · Vigencia de la finalidad operativa y plazos aplicables.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| almacen | bigint | bigint | No | N | FK a B21 almacenes.id. Dato operativo por sí solo. Aplicar el perfil del módulo. |
| codigo | varchar(40) | varchar(40) | No | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| nombre | nvarchar(120) | varchar(120) | No | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## B23 ubicaciones_almacen

Posiciones. **Titular posible** · Personal, si figura como actor. **Finalidad** · Catálogos y administración. **Acceso** · Área responsable. **Conservación** · Vigencia de la finalidad operativa y plazos aplicables.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| zona | bigint | bigint | No | N | FK a B22 zonas_almacen.id. Dato operativo por sí solo. Aplicar el perfil del módulo. |
| codigo | varchar(40) | varchar(40) | No | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| activa | bit | boolean | No | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## B24 existencias_inventario

Saldos por ubicación y variante. **Titular posible** · Personal, si figura como actor. **Finalidad** · Catálogos y administración. **Acceso** · Área responsable. **Conservación** · Vigencia de la finalidad operativa y plazos aplicables.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| ubicacion | bigint | bigint | No | N | FK a B23 ubicaciones_almacen.id. Dato operativo por sí solo. Aplicar el perfil del módulo. |
| variante | bigint | bigint | Sí | N | FK a A12 variantes_producto.id. Dato operativo por sí solo. Aplicar el perfil del módulo. |
| lote | bigint | bigint | Sí | N | FK a B25 lotes_inventario.id. Dato operativo por sí solo. Aplicar el perfil del módulo. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## B25 lotes_inventario

Lotes recibidos. **Titular posible** · Personal, si figura como actor. **Finalidad** · Catálogos y administración. **Acceso** · Área responsable. **Conservación** · Vigencia de la finalidad operativa y plazos aplicables.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| variante | bigint | bigint | No | N | FK a A12 variantes_producto.id. Dato operativo por sí solo. Aplicar el perfil del módulo. |
| codigo_lote | varchar(64) | varchar(64) | No | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| fabricado_el | date | date | Sí | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| vence_el | date | date | Sí | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## B26 movimientos_inventario

Entradas y salidas. **Titular posible** · Personal, conductor o destinatario, según vínculo. **Finalidad** · Inventario, almacén y logística. **Acceso** · Almacén y Logística. **Conservación** · Vigencia operativa y plazo aplicable.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| contabilizado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| envio | bigint | bigint | Sí | N/P* | FK a B33 envios.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| recepcion | bigint | bigint | Sí | N/P* | FK a B16 recepciones_compra.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| venta_pos | bigint | bigint | Sí | N/P* | FK a A23 ventas.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| transferencia | bigint | bigint | Sí | N/P* | FK a B31 transferencias_inventario.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| etapa_transferencia | varchar(24) | varchar(24) | Sí | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| devolucion_cliente | bigint | bigint | Sí | N/P* | FK a A46 devoluciones_venta.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| devolucion_proveedor | bigint | bigint | Sí | N/P* | FK a B45 devoluciones_proveedor.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| ajuste | bigint | bigint | Sí | N/P* | FK a B30 ajustes_inventario.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| merma_recuperada | bigint | bigint | Sí | N/P* | FK a B44 mermas_inventario.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| movimiento_original | bigint | bigint | Sí | N/P* | FK a B26 movimientos_inventario.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| referencia_confirmacion | varchar(64) | varchar(64) | Sí | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## B27 detalles_movimiento_inventario

Cantidades afectadas. **Titular posible** · Personal, conductor o destinatario, según vínculo. **Finalidad** · Inventario, almacén y logística. **Acceso** · Almacén y Logística. **Conservación** · Vigencia operativa y plazo aplicable.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| cantidad | integer | integer | Sí | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| movimiento | bigint | bigint | Sí | N/P* | FK a B26 movimientos_inventario.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| posicion | bigint | bigint | Sí | N/P* | FK a B24 existencias_inventario.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| asignacion | bigint | bigint | Sí | N/P* | FK a B50 partidas_paquete.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| detalle_reserva | bigint | bigint | Sí | N/P* | FK a A37 detalles_reserva.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| detalle_recepcion | bigint | bigint | Sí | N/P* | FK a B17 detalles_recepcion.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| partida_venta | bigint | bigint | Sí | N/P* | FK a A24 detalles_venta.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| partida_transferencia | bigint | bigint | Sí | N/P* | FK a B32 detalles_transferencia.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| tramo_salida | bigint | bigint | Sí | N/P* | FK a B27 detalles_movimiento_inventario.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| detalle_devolucion_cliente | bigint | bigint | Sí | N/P* | FK a A47 detalles_devolucion.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| detalle_devolucion_proveedor | bigint | bigint | Sí | N/P* | FK a B46 detalles_devolucion_proveedor.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| tramo_original | bigint | bigint | Sí | N/P* | FK a B27 detalles_movimiento_inventario.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## B28 conteos_fisicos

Sesiones de conteo. **Titular posible** · Personal, conductor o destinatario, según vínculo. **Finalidad** · Inventario, almacén y logística. **Acceso** · Almacén y Logística. **Conservación** · Vigencia operativa y plazo aplicable.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| almacen | bigint | bigint | No | N/P* | FK a B21 almacenes.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| referencia | varchar(64) | varchar(64) | No | N/P*/S* | Contenido variable. Minimizar y excluir datos sensibles. |
| iniciada_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| cerrada_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## B29 detalles_conteo_fisico

Resultados por mercancía. **Titular posible** · Personal, conductor o destinatario, según vínculo. **Finalidad** · Inventario, almacén y logística. **Acceso** · Almacén y Logística. **Conservación** · Vigencia operativa y plazo aplicable.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| conteo | bigint | bigint | No | N/P* | FK a B28 conteos_fisicos.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| posicion | bigint | bigint | No | N/P* | FK a B24 existencias_inventario.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| cantidad_contada | integer | integer | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| medida_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## B30 ajustes_inventario

Correcciones autorizadas. **Titular posible** · Personal, conductor o destinatario, según vínculo. **Finalidad** · Inventario, almacén y logística. **Acceso** · Almacén y Logística. **Conservación** · Vigencia operativa y plazo aplicable.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| aprobacion | bigint | bigint | Sí | N/P* | FK a C44 aprobaciones_administrativas.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| merma | bigint | bigint | Sí | N/P* | FK a B44 mermas_inventario.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| confirmada_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## B31 transferencias_inventario

Traslados. **Titular posible** · Personal, conductor o destinatario, según vínculo. **Finalidad** · Inventario, almacén y logística. **Acceso** · Almacén y Logística. **Conservación** · Vigencia operativa y plazo aplicable.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| almacen_origen | bigint | bigint | No | N/P* | FK a B21 almacenes.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| almacen_destino | bigint | bigint | No | N/P* | FK a B21 almacenes.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| solicitada_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## B32 detalles_transferencia

Mercancías trasladadas. **Titular posible** · Personal, conductor o destinatario, según vínculo. **Finalidad** · Inventario, almacén y logística. **Acceso** · Almacén y Logística. **Conservación** · Vigencia operativa y plazo aplicable.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| transferencia | bigint | bigint | No | N/P* | FK a B31 transferencias_inventario.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| numero_linea | integer | integer | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| variante | bigint | bigint | No | N/P* | FK a A12 variantes_producto.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| cantidad_solicitada | integer | integer | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## B33 envios

Despachos. **Titular posible** · Personal, conductor o destinatario, según vínculo. **Finalidad** · Inventario, almacén y logística. **Acceso** · Almacén y Logística. **Conservación** · Vigencia operativa y plazo aplicable.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| pedido | bigint | bigint | Sí | N/P* | FK a A33 pedidos_online.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| asignacion_transporte | bigint | bigint | Sí | N/P* | FK a B39 asignaciones_transporte.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| referencia | varchar(64) | varchar(64) | No | N/P*/S* | Contenido variable. Minimizar y excluir datos sensibles. |
| estado | varchar(24) | varchar(24) | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| despachado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## B34 paquetes_envio

Bultos. **Titular posible** · Personal, conductor o destinatario, según vínculo. **Finalidad** · Inventario, almacén y logística. **Acceso** · Almacén y Logística. **Conservación** · Vigencia operativa y plazo aplicable.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| envio | bigint | bigint | No | N/P* | FK a B33 envios.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| numero_paquete | integer | integer | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## B35 rutas_distribucion

Trayectos. **Titular posible** · Personal, si figura como actor. **Finalidad** · Catálogos y administración. **Acceso** · Área responsable. **Conservación** · Vigencia de la finalidad operativa y plazos aplicables.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| codigo | varchar(40) | varchar(40) | No | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| numero_edicion | integer | integer | No | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| nombre | nvarchar(120) | varchar(120) | No | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| activa | bit | boolean | No | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## B36 paradas_ruta

Destinos. **Titular posible** · Personal, conductor o destinatario, según vínculo. **Finalidad** · Inventario, almacén y logística. **Acceso** · Almacén y Logística. **Conservación** · Vigencia operativa y plazo aplicable.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| ruta | bigint | bigint | No | N/P* | FK a B35 rutas_distribucion.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| ordinal | integer | integer | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| establecimiento | bigint | bigint | Sí | N/P* | FK a C01 sucursales.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| destino | nvarchar(200) | varchar(200) | Sí | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## B37 vehiculos

Unidades de transporte. **Titular posible** · Personal, conductor o destinatario, según vínculo. **Finalidad** · Inventario, almacén y logística. **Acceso** · Almacén y Logística. **Conservación** · Vigencia operativa y plazo aplicable.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| codigo | varchar(40) | varchar(40) | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| referencia_unidad | varchar(64) | varchar(64) | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| activa | bit | boolean | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## B38 conductores

Personal habilitado. **Titular posible** · Personal, conductor o destinatario, según vínculo. **Finalidad** · Inventario, almacén y logística. **Acceso** · Almacén y Logística. **Conservación** · Vigencia operativa y plazo aplicable.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | P | Parte de un registro identificable. Minimizar el acceso. |
| empleado | bigint | bigint | No | P | FK a C11 empleados.id. Identificador indirecto. Restringir por función. |
| identificador_habilitacion | varchar(64) | varchar(64) | No | P | Parte de un registro identificable. Minimizar el acceso. |
| vence_el | date | date | Sí | P | Parte de un registro identificable. Minimizar el acceso. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## B39 asignaciones_transporte

Vehículos y conductores asignados. **Titular posible** · Personal, conductor o destinatario, según vínculo. **Finalidad** · Inventario, almacén y logística. **Acceso** · Almacén y Logística. **Conservación** · Vigencia operativa y plazo aplicable.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| ruta | bigint | bigint | No | N/P* | FK a B35 rutas_distribucion.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| vehiculo | bigint | bigint | No | N/P* | FK a B37 vehiculos.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| conductor | bigint | bigint | No | P | FK a B38 conductores.id. Identificador indirecto. Restringir por función. |
| desde | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| hasta | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## B40 seguimientos_envio

Eventos de traslado e intentos de entrega por paquete. **Titular posible** · Personal, conductor o destinatario, según vínculo. **Finalidad** · Inventario, almacén y logística. **Acceso** · Almacén y Logística. **Conservación** · Vigencia operativa y plazo aplicable.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| envio | bigint | bigint | Sí | N/P* | FK a B33 envios.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| paquete | bigint | bigint | Sí | N/P* | FK a B34 paquetes_envio.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| aprobacion_correccion | bigint | bigint | Sí | N/P* | FK a C44 aprobaciones_administrativas.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| tipo | varchar(24) | varchar(24) | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| ocurrido_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| origen | varchar(40) | varchar(40) | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| referencia_evento | varchar(64) | varchar(64) | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## B41 inspecciones_calidad

Revisiones. **Titular posible** · Personal, conductor o destinatario, según vínculo. **Finalidad** · Inventario, almacén y logística. **Acceso** · Almacén y Logística. **Conservación** · Vigencia operativa y plazo aplicable.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| inspector | bigint | bigint | No | P | FK a C31 usuarios.id. Identificador indirecto. Restringir por función. |
| iniciada_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| cerrada_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| referencia | varchar(64) | varchar(64) | No | N/P*/S* | Contenido variable. Minimizar y excluir datos sensibles. |
| recepcion | bigint | bigint | Sí | N/P* | FK a B16 recepciones_compra.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| devolucion | bigint | bigint | Sí | N/P* | FK a A46 devoluciones_venta.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| posicion | bigint | bigint | Sí | N/P* | FK a B24 existencias_inventario.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## B42 detalles_inspeccion

Resultados por artículo. **Titular posible** · Personal, conductor o destinatario, según vínculo. **Finalidad** · Inventario, almacén y logística. **Acceso** · Almacén y Logística. **Conservación** · Vigencia operativa y plazo aplicable.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| inspeccion | bigint | bigint | No | N/P* | FK a B41 inspecciones_calidad.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| numero_linea | integer | integer | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| detalle_recepcion | bigint | bigint | Sí | N/P* | FK a B17 detalles_recepcion.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| detalle_devolucion | bigint | bigint | Sí | N/P* | FK a A47 detalles_devolucion.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| cantidad_revisada | integer | integer | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| resultado | varchar(24) | varchar(24) | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## B43 incidencias_inventario

Anomalías de recepción, conteo, almacén, calidad y tránsito. **Titular posible** · Personal, conductor o destinatario, según vínculo. **Finalidad** · Inventario, almacén y logística. **Acceso** · Almacén y Logística. **Conservación** · Vigencia operativa y plazo aplicable.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| autor | bigint | bigint | No | P | FK a C31 usuarios.id. Identificador indirecto. Restringir por función. |
| tipo | varchar(24) | varchar(24) | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| estado | varchar(24) | varchar(24) | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| reportada_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| descripcion | nvarchar(250) | varchar(250) | No | N/P*/S* | Contenido variable. Minimizar y excluir datos sensibles. |
| recepcion | bigint | bigint | Sí | N/P* | FK a B16 recepciones_compra.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| detalle_recepcion | bigint | bigint | Sí | N/P* | FK a B17 detalles_recepcion.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| posicion | bigint | bigint | Sí | N/P* | FK a B24 existencias_inventario.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| conteo | bigint | bigint | Sí | N/P* | FK a B29 detalles_conteo_fisico.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| inspeccion | bigint | bigint | Sí | N/P* | FK a B42 detalles_inspeccion.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| tramo | bigint | bigint | Sí | N/P* | FK a B27 detalles_movimiento_inventario.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## B44 mermas_inventario

Pérdidas. **Titular posible** · Personal, conductor o destinatario, según vínculo. **Finalidad** · Inventario, almacén y logística. **Acceso** · Almacén y Logística. **Conservación** · Vigencia operativa y plazo aplicable.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| aprobacion | bigint | bigint | No | N/P* | FK a C44 aprobaciones_administrativas.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| confirmada_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## B45 devoluciones_proveedor

Retornos al proveedor. **Titular posible** · Contactos, proveedores físicos y compradores. **Finalidad** · Compras y recepción. **Acceso** · Compras y Finanzas. **Conservación** · Operación y plazos contractuales o fiscales aplicables.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| proveedor | bigint | bigint | No | N/P* | FK a B01 proveedores.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| folio | varchar(40) | varchar(40) | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| confirmada_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| estado | varchar(24) | varchar(24) | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## B46 detalles_devolucion_proveedor

Artículos retornados. **Titular posible** · Contactos, proveedores físicos y compradores. **Finalidad** · Compras y recepción. **Acceso** · Compras y Finanzas. **Conservación** · Operación y plazos contractuales o fiscales aplicables.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| devolucion | bigint | bigint | No | N/P* | FK a B45 devoluciones_proveedor.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| numero_linea | integer | integer | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| recepcion | bigint | bigint | No | N/P* | FK a B17 detalles_recepcion.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| cantidad_devuelta | integer | integer | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## B47 ordenes_reposicion

Instrucciones de reabastecimiento. **Titular posible** · Personal, conductor o destinatario, según vínculo. **Finalidad** · Inventario, almacén y logística. **Acceso** · Almacén y Logística. **Conservación** · Vigencia operativa y plazo aplicable.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| almacen_destino | bigint | bigint | No | N/P* | FK a B21 almacenes.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| folio | varchar(40) | varchar(40) | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| solicitada_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| estado | varchar(24) | varchar(24) | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## B48 detalles_reposicion

Cantidades requeridas. **Titular posible** · Personal, conductor o destinatario, según vínculo. **Finalidad** · Inventario, almacén y logística. **Acceso** · Almacén y Logística. **Conservación** · Vigencia operativa y plazo aplicable.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| reposicion | bigint | bigint | No | N/P* | FK a B47 ordenes_reposicion.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| numero_linea | integer | integer | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| variante | bigint | bigint | No | N/P* | FK a A12 variantes_producto.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| cantidad | integer | integer | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## B49 mantenimientos_almacen

Intervenciones. **Titular posible** · Personal, conductor o destinatario, según vínculo. **Finalidad** · Inventario, almacén y logística. **Acceso** · Almacén y Logística. **Conservación** · Vigencia operativa y plazo aplicable.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| almacen | bigint | bigint | No | N/P* | FK a B21 almacenes.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| referencia | varchar(64) | varchar(64) | No | N/P*/S* | Contenido variable. Minimizar y excluir datos sensibles. |
| programado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| terminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| descripcion | nvarchar(250) | varchar(250) | No | N/P*/S* | Contenido variable. Minimizar y excluir datos sensibles. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## B50 partidas_paquete

Cantidad de cada partida del pedido incluida en un paquete. **Titular posible** · Personal, conductor o destinatario, según vínculo. **Finalidad** · Inventario, almacén y logística. **Acceso** · Almacén y Logística. **Conservación** · Vigencia operativa y plazo aplicable.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| paquete | bigint | bigint | No | N/P* | FK a B34 paquetes_envio.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| partida | bigint | bigint | No | N/P* | FK a A34 detalles_pedido.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| id | bigint | bigint | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| cantidad_empacada | integer | integer | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## C01 sucursales

Establecimientos. **Titular posible** · Personal, si figura como actor. **Finalidad** · Catálogos y administración. **Acceso** · Área responsable. **Conservación** · Vigencia de la finalidad operativa y plazos aplicables.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| codigo | varchar(40) | varchar(40) | No | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| nombre | nvarchar(160) | varchar(160) | No | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| tipo | varchar(24) | varchar(24) | No | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## C02 departamentos_organizacionales

Divisiones administrativas. **Titular posible** · Personal, si figura como actor. **Finalidad** · Catálogos y administración. **Acceso** · Área responsable. **Conservación** · Vigencia de la finalidad operativa y plazos aplicables.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| codigo | varchar(40) | varchar(40) | No | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| nombre | nvarchar(120) | varchar(120) | No | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## C03 areas_sucursal

Áreas por sucursal. **Titular posible** · Personal, si figura como actor. **Finalidad** · Catálogos y administración. **Acceso** · Área responsable. **Conservación** · Vigencia de la finalidad operativa y plazos aplicables.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| establecimiento | bigint | bigint | No | N | FK a C01 sucursales.id. Dato operativo por sí solo. Aplicar el perfil del módulo. |
| departamento | bigint | bigint | No | N | FK a C02 departamentos_organizacionales.id. Dato operativo por sí solo. Aplicar el perfil del módulo. |
| codigo | varchar(40) | varchar(40) | No | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| nombre | nvarchar(120) | varchar(120) | No | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## C04 puestos_trabajo

Puestos. **Titular posible** · Personal, si figura como actor. **Finalidad** · Catálogos y administración. **Acceso** · Área responsable. **Conservación** · Vigencia de la finalidad operativa y plazos aplicables.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| codigo | varchar(40) | varchar(40) | No | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| nombre | nvarchar(120) | varchar(120) | No | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| descripcion | nvarchar(250) | varchar(250) | Sí | N/P*/S* | Contenido variable. Minimizar y excluir datos sensibles. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## C05 asignaciones_puesto

Historial laboral. **Titular posible** · Empleados. **Finalidad** · Recurso humano y nómina. **Acceso** · RH y Nómina. **Conservación** · Relación laboral y plazo aplicable al expediente.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | P | Parte de un registro identificable. Minimizar el acceso. |
| empleado | bigint | bigint | No | P | FK a C11 empleados.id. Identificador indirecto. Restringir por función. |
| puesto | bigint | bigint | No | P | FK a C04 puestos_trabajo.id. Parte de un registro identificable. Minimizar el acceso. |
| area | bigint | bigint | No | P | FK a C03 areas_sucursal.id. Parte de un registro identificable. Minimizar el acceso. |
| desde | date | date | No | P | Parte de un registro identificable. Minimizar el acceso. |
| hasta | date | date | Sí | P | Parte de un registro identificable. Minimizar el acceso. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## C06 horarios_sucursal

Horarios operativos. **Titular posible** · Personal, si figura como actor. **Finalidad** · Catálogos y administración. **Acceso** · Área responsable. **Conservación** · Vigencia de la finalidad operativa y plazos aplicables.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| establecimiento | bigint | bigint | No | N | FK a C01 sucursales.id. Dato operativo por sí solo. Aplicar el perfil del módulo. |
| dia_semana | integer | integer | No | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| ordinal | integer | integer | No | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| abre | time(0) | time(0) | No | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| cierra | time(0) | time(0) | No | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## C07 calendarios_operativos

Fechas operativas. **Titular posible** · Personal, si figura como actor. **Finalidad** · Catálogos y administración. **Acceso** · Área responsable. **Conservación** · Vigencia de la finalidad operativa y plazos aplicables.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| establecimiento | bigint | bigint | No | N | FK a C01 sucursales.id. Dato operativo por sí solo. Aplicar el perfil del módulo. |
| fecha | date | date | No | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| tipo | varchar(24) | varchar(24) | No | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| motivo | nvarchar(160) | varchar(160) | Sí | N/P*/S* | Contenido variable. Minimizar y excluir datos sensibles. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## C08 centros_costo

Unidades presupuestales. **Titular posible** · Personal, si figura como actor. **Finalidad** · Catálogos y administración. **Acceso** · Área responsable. **Conservación** · Vigencia de la finalidad operativa y plazos aplicables.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| codigo | varchar(40) | varchar(40) | No | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| nombre | nvarchar(120) | varchar(120) | No | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| activo | bit | boolean | No | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## C09 asignaciones_centro_costo

Distribución de centros. **Titular posible** · Personal, si figura como actor. **Finalidad** · Catálogos y administración. **Acceso** · Área responsable. **Conservación** · Vigencia de la finalidad operativa y plazos aplicables.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| centro | bigint | bigint | No | N | FK a C08 centros_costo.id. Dato operativo por sí solo. Aplicar el perfil del módulo. |
| area | bigint | bigint | No | N | FK a C03 areas_sucursal.id. Dato operativo por sí solo. Aplicar el perfil del módulo. |
| desde | date | date | No | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| hasta | date | date | Sí | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## C10 activos_sucursal

Bienes e infraestructura. **Titular posible** · Personal, si figura como actor. **Finalidad** · Catálogos y administración. **Acceso** · Área responsable. **Conservación** · Vigencia de la finalidad operativa y plazos aplicables.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| establecimiento | bigint | bigint | No | N | FK a C01 sucursales.id. Dato operativo por sí solo. Aplicar el perfil del módulo. |
| codigo | varchar(40) | varchar(40) | No | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| nombre | nvarchar(160) | varchar(160) | No | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| alta_el | date | date | No | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| baja_el | date | date | Sí | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## C11 empleados

Personal. **Titular posible** · Empleados. **Finalidad** · Recurso humano y nómina. **Acceso** · RH y Nómina. **Conservación** · Relación laboral y plazo aplicable al expediente.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | P | Parte de un registro identificable. Minimizar el acceso. |
| numero_empleado | varchar(40) | varchar(40) | No | P | Parte de un registro identificable. Minimizar el acceso. |
| nombre | nvarchar(160) | varchar(160) | No | P | Parte de un registro identificable. Minimizar el acceso. |
| alta_el | date | date | No | P | Parte de un registro identificable. Minimizar el acceso. |
| baja_el | date | date | Sí | P | Parte de un registro identificable. Minimizar el acceso. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## C12 contratos_laborales

Contratación. **Titular posible** · Empleados. **Finalidad** · Recurso humano y nómina. **Acceso** · RH y Nómina. **Conservación** · Relación laboral y plazo aplicable al expediente.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | P | Parte de un registro identificable. Minimizar el acceso. |
| empleado | bigint | bigint | No | P | FK a C11 empleados.id. Identificador indirecto. Restringir por función. |
| folio | varchar(40) | varchar(40) | No | P | Parte de un registro identificable. Minimizar el acceso. |
| tipo | varchar(24) | varchar(24) | No | P | Parte de un registro identificable. Minimizar el acceso. |
| inicio | date | date | No | P | Parte de un registro identificable. Minimizar el acceso. |
| fin | date | date | Sí | P | Parte de un registro identificable. Minimizar el acceso. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## C13 turnos_empleado

Jornadas. **Titular posible** · Empleados. **Finalidad** · Recurso humano y nómina. **Acceso** · RH y Nómina. **Conservación** · Relación laboral y plazo aplicable al expediente.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | P | Parte de un registro identificable. Minimizar el acceso. |
| empleado | bigint | bigint | No | P | FK a C11 empleados.id. Identificador indirecto. Restringir por función. |
| area | bigint | bigint | No | P | FK a C03 areas_sucursal.id. Parte de un registro identificable. Minimizar el acceso. |
| inicio | datetimeoffset(6) | timestamp(6) with time zone | No | P | Parte de un registro identificable. Minimizar el acceso. |
| fin | datetimeoffset(6) | timestamp(6) with time zone | No | P | Parte de un registro identificable. Minimizar el acceso. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## C14 asistencias

Entradas y salidas. **Titular posible** · Empleados. **Finalidad** · Recurso humano y nómina. **Acceso** · RH y Nómina. **Conservación** · Relación laboral y plazo aplicable al expediente.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | P | Parte de un registro identificable. Minimizar el acceso. |
| turno | bigint | bigint | No | P | FK a C13 turnos_empleado.id. Parte de un registro identificable. Minimizar el acceso. |
| tipo | varchar(24) | varchar(24) | No | P | Parte de un registro identificable. Minimizar el acceso. |
| ocurrido_en | datetimeoffset(6) | timestamp(6) with time zone | No | P | Parte de un registro identificable. Minimizar el acceso. |
| referencia | varchar(64) | varchar(64) | No | N/P*/S* | Contenido variable. Minimizar y excluir datos sensibles. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## C15 ausencias

Incidencias. **Titular posible** · Empleados. **Finalidad** · Recurso humano y nómina. **Acceso** · RH y Nómina. **Conservación** · Relación laboral y plazo aplicable al expediente.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | P | Parte de un registro identificable. Minimizar el acceso. |
| empleado | bigint | bigint | No | P | FK a C11 empleados.id. Identificador indirecto. Restringir por función. |
| desde | date | date | No | P | Parte de un registro identificable. Minimizar el acceso. |
| hasta_exclusiva | date | date | No | P | Parte de un registro identificable. Minimizar el acceso. |
| tipo | varchar(24) | varchar(24) | No | P/S* | Revisar valores del catálogo. Excluir diagnósticos y valores que revelen salud. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## C16 solicitudes_vacaciones

Permisos. **Titular posible** · Empleados. **Finalidad** · Recurso humano y nómina. **Acceso** · RH y Nómina. **Conservación** · Relación laboral y plazo aplicable al expediente.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | P | Parte de un registro identificable. Minimizar el acceso. |
| empleado | bigint | bigint | No | P | FK a C11 empleados.id. Identificador indirecto. Restringir por función. |
| folio | varchar(40) | varchar(40) | No | P | Parte de un registro identificable. Minimizar el acceso. |
| desde | date | date | No | P | Parte de un registro identificable. Minimizar el acceso. |
| hasta_exclusiva | date | date | No | P | Parte de un registro identificable. Minimizar el acceso. |
| estado | varchar(24) | varchar(24) | No | P | Parte de un registro identificable. Minimizar el acceso. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## C17 periodos_nomina

Periodos de cálculo. **Titular posible** · Personal, si figura como actor. **Finalidad** · Catálogos y administración. **Acceso** · Área responsable. **Conservación** · Vigencia de la finalidad operativa y plazos aplicables.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| codigo | varchar(40) | varchar(40) | No | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| inicio | date | date | No | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| fin_exclusivo | date | date | No | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| estado | varchar(24) | varchar(24) | No | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## C18 recibos_nomina

Remuneraciones. **Titular posible** · Empleados. **Finalidad** · Recurso humano y nómina. **Acceso** · RH y Nómina. **Conservación** · Relación laboral y plazo aplicable al expediente.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | P | Parte de un registro identificable. Minimizar el acceso. |
| empleado | bigint | bigint | No | P | FK a C11 empleados.id. Identificador indirecto. Restringir por función. |
| periodo | bigint | bigint | No | P | FK a C17 periodos_nomina.id. Parte de un registro identificable. Minimizar el acceso. |
| folio | varchar(40) | varchar(40) | No | P | Parte de un registro identificable. Minimizar el acceso. |
| emitido_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | P | Parte de un registro identificable. Minimizar el acceso. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## C19 conceptos_nomina

Percepciones y deducciones. **Titular posible** · Personal, si figura como actor. **Finalidad** · Catálogos y administración. **Acceso** · Área responsable. **Conservación** · Vigencia de la finalidad operativa y plazos aplicables.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| codigo | varchar(40) | varchar(40) | No | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| descripcion | nvarchar(120) | varchar(120) | No | N/P*/S* | Contenido variable. Minimizar y excluir datos sensibles. |
| tipo | varchar(24) | varchar(24) | No | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## C20 detalles_recibo_nomina

Importes por concepto. **Titular posible** · Empleados. **Finalidad** · Recurso humano y nómina. **Acceso** · RH y Nómina. **Conservación** · Relación laboral y plazo aplicable al expediente.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | P | Parte de un registro identificable. Minimizar el acceso. |
| recibo | bigint | bigint | No | P | FK a C18 recibos_nomina.id. Parte de un registro identificable. Minimizar el acceso. |
| numero_linea | integer | integer | No | P | Parte de un registro identificable. Minimizar el acceso. |
| concepto | bigint | bigint | No | P | FK a C19 conceptos_nomina.id. Parte de un registro identificable. Minimizar el acceso. |
| importe | decimal(19,2) | numeric(19,2) | No | F | Restringir por función. El vínculo con persona física determina F*. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## C21 cuentas_contables

Plan de cuentas. **Titular posible** · Personal, si figura como actor. **Finalidad** · Catálogos y administración. **Acceso** · Área responsable. **Conservación** · Vigencia de la finalidad operativa y plazos aplicables.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| codigo | varchar(40) | varchar(40) | No | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| nombre | nvarchar(120) | varchar(120) | No | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| padre | bigint | bigint | Sí | N | FK a C21 cuentas_contables.id. Dato operativo por sí solo. Aplicar el perfil del módulo. |
| activa | bit | boolean | No | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## C22 polizas_contables

Asientos. **Titular posible** · Cliente, proveedor o empleado, cuando proceda. **Finalidad** · Finanzas y contabilidad. **Acceso** · Finanzas. **Conservación** · Plazos fiscales, contables o contractuales aplicables.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| folio | varchar(40) | varchar(40) | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| fecha_contable | date | date | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| tipo | varchar(24) | varchar(24) | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| concepto | nvarchar(250) | varchar(250) | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| venta | bigint | bigint | Sí | N/P* | FK a A23 ventas.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| factura | bigint | bigint | Sí | N/P* | FK a B19 facturas_proveedor.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| poliza_original | bigint | bigint | Sí | N/P* | FK a C22 polizas_contables.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| estado | varchar(24) | varchar(24) | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## C23 movimientos_poliza

Cargos y abonos. **Titular posible** · Cliente, proveedor o empleado, cuando proceda. **Finalidad** · Finanzas y contabilidad. **Acceso** · Finanzas. **Conservación** · Plazos fiscales, contables o contractuales aplicables.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| poliza | bigint | bigint | No | N/P* | FK a C22 polizas_contables.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| numero_linea | integer | integer | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| cuenta | bigint | bigint | No | N/P* | FK a C21 cuentas_contables.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| lado | varchar(1) | varchar(1) | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| importe | decimal(19,4) | numeric(19,4) | No | F* | Restringir por función. El vínculo con persona física determina F*. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## C24 periodos_contables

Periodos financieros. **Titular posible** · Personal, si figura como actor. **Finalidad** · Catálogos y administración. **Acceso** · Área responsable. **Conservación** · Vigencia de la finalidad operativa y plazos aplicables.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| fecha_inicio | date | date | No | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| fecha_fin_exclusiva | date | date | No | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| estado | varchar(1) | varchar(1) | No | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## C25 cuentas_bancarias_empresa

Cuentas simuladas. **Titular posible** · Cliente, proveedor o empleado, cuando proceda. **Finalidad** · Finanzas y contabilidad. **Acceso** · Finanzas. **Conservación** · Plazos fiscales, contables o contractuales aplicables.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| institucion | varchar(40) | varchar(40) | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| referencia_cuenta | varchar(64) | varchar(64) | No | C | Excluir de bitácoras y exportaciones. Verificar protección efectiva. |
| moneda | varchar(3) | varchar(3) | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| activa | bit | boolean | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## C26 movimientos_bancarios

Operaciones simuladas. **Titular posible** · Cliente, proveedor o empleado, cuando proceda. **Finalidad** · Finanzas y contabilidad. **Acceso** · Finanzas. **Conservación** · Plazos fiscales, contables o contractuales aplicables.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| cuenta | bigint | bigint | Sí | N/P* | FK a C25 cuentas_bancarias_empresa.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| referencia_acto | varchar(64) | varchar(64) | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| tipo | varchar(24) | varchar(24) | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| importe | decimal(19,2) | numeric(19,2) | Sí | F* | Restringir por función. El vínculo con persona física determina F*. |
| estado | varchar(24) | varchar(24) | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| por_pagar | bigint | bigint | Sí | N/P* | FK a C27 cuentas_por_pagar.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| por_cobrar | bigint | bigint | Sí | N/P* | FK a C28 cuentas_por_cobrar.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| movimiento_original | bigint | bigint | Sí | N/P* | FK a C26 movimientos_bancarios.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## C27 cuentas_por_pagar

Obligaciones. **Titular posible** · Cliente, proveedor o empleado, cuando proceda. **Finalidad** · Finanzas y contabilidad. **Acceso** · Finanzas. **Conservación** · Plazos fiscales, contables o contractuales aplicables.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| factura | bigint | bigint | Sí | N/P* | FK a B19 facturas_proveedor.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| reconocida_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## C28 cuentas_por_cobrar

Derechos de cobro. **Titular posible** · Cliente, proveedor o empleado, cuando proceda. **Finalidad** · Finanzas y contabilidad. **Acceso** · Finanzas. **Conservación** · Plazos fiscales, contables o contractuales aplicables.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| nota_credito | bigint | bigint | Sí | N/P* | FK a B19 facturas_proveedor.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| reconocido_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| importe_original | decimal(19,2) | numeric(19,2) | No | F* | Restringir por función. El vínculo con persona física determina F*. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## C29 presupuestos

Planes financieros. **Titular posible** · Personal, si figura como actor. **Finalidad** · Catálogos y administración. **Acceso** · Área responsable. **Conservación** · Vigencia de la finalidad operativa y plazos aplicables.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| codigo | varchar(40) | varchar(40) | No | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| periodo | bigint | bigint | No | N | FK a C24 periodos_contables.id. Dato operativo por sí solo. Aplicar el perfil del módulo. |
| moneda | varchar(3) | varchar(3) | No | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| estado | varchar(24) | varchar(24) | No | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## C30 partidas_presupuesto

Importes asignados. **Titular posible** · Personal, si figura como actor. **Finalidad** · Catálogos y administración. **Acceso** · Área responsable. **Conservación** · Vigencia de la finalidad operativa y plazos aplicables.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| presupuesto | bigint | bigint | No | N | FK a C29 presupuestos.id. Dato operativo por sí solo. Aplicar el perfil del módulo. |
| numero_linea | integer | integer | No | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| centro | bigint | bigint | No | N | FK a C08 centros_costo.id. Dato operativo por sí solo. Aplicar el perfil del módulo. |
| cuenta | bigint | bigint | No | N | FK a C21 cuentas_contables.id. Dato operativo por sí solo. Aplicar el perfil del módulo. |
| importe | decimal(19,2) | numeric(19,2) | No | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## C31 usuarios

Identidades. **Titular posible** · Usuarios y actores identificables. **Finalidad** · Identidad, seguridad y auditoría. **Acceso** · Identidad, Seguridad o auditor autorizado. **Conservación** · Bitácoras 12 meses como política propuesta, salvo investigación u obligación. Credenciales hasta sustitución o baja. Sesiones y tokens hasta expiración, uso o revocación.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | P | Parte de un registro identificable. Minimizar el acceso. |
| identificador | varchar(64) | varchar(64) | No | P | Parte de un registro identificable. Minimizar el acceso. |
| verificador | varbinary(512) | bytea | No | C/P* | Excluir de bitácoras y exportaciones. Verificar protección efectiva. |
| cliente | bigint | bigint | Sí | P | FK a A01 clientes.id. Identificador indirecto. Restringir por función. |
| empleado | bigint | bigint | Sí | P | FK a C11 empleados.id. Identificador indirecto. Restringir por función. |
| activa | bit | boolean | No | P | Parte de un registro identificable. Minimizar el acceso. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## C32 roles

Perfiles. **Titular posible** · Personal, si figura como actor. **Finalidad** · Catálogos y administración. **Acceso** · Área responsable. **Conservación** · Vigencia de la finalidad operativa y plazos aplicables.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| codigo | varchar(40) | varchar(40) | No | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| descripcion | nvarchar(120) | varchar(120) | No | N/P*/S* | Contenido variable. Minimizar y excluir datos sensibles. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## C33 permisos

Operaciones autorizables. **Titular posible** · Personal, si figura como actor. **Finalidad** · Catálogos y administración. **Acceso** · Área responsable. **Conservación** · Vigencia de la finalidad operativa y plazos aplicables.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| codigo | varchar(40) | varchar(40) | No | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| descripcion | nvarchar(120) | varchar(120) | No | N/P*/S* | Contenido variable. Minimizar y excluir datos sensibles. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## C34 usuarios_roles

Asignación de roles. **Titular posible** · Usuarios y actores identificables. **Finalidad** · Identidad, seguridad y auditoría. **Acceso** · Identidad, Seguridad o auditor autorizado. **Conservación** · Bitácoras 12 meses como política propuesta, salvo investigación u obligación. Credenciales hasta sustitución o baja. Sesiones y tokens hasta expiración, uso o revocación.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | P | Parte de un registro identificable. Minimizar el acceso. |
| usuario | bigint | bigint | No | P | FK a C31 usuarios.id. Identificador indirecto. Restringir por función. |
| rol | bigint | bigint | No | P | FK a C32 roles.id. Parte de un registro identificable. Minimizar el acceso. |
| desde | datetimeoffset(6) | timestamp(6) with time zone | No | P | Parte de un registro identificable. Minimizar el acceso. |
| hasta | datetimeoffset(6) | timestamp(6) with time zone | Sí | P | Parte de un registro identificable. Minimizar el acceso. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## C35 roles_permisos

Permisos por rol. **Titular posible** · Personal, si figura como actor. **Finalidad** · Catálogos y administración. **Acceso** · Área responsable. **Conservación** · Vigencia de la finalidad operativa y plazos aplicables.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | N | Dato operativo por sí solo. Aplicar el perfil del módulo. |
| rol | bigint | bigint | No | N | FK a C32 roles.id. Dato operativo por sí solo. Aplicar el perfil del módulo. |
| permiso | bigint | bigint | No | N | FK a C33 permisos.id. Dato operativo por sí solo. Aplicar el perfil del módulo. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## C36 sesiones_usuario

Sesiones. **Titular posible** · Usuarios y actores identificables. **Finalidad** · Identidad, seguridad y auditoría. **Acceso** · Identidad, Seguridad o auditor autorizado. **Conservación** · Bitácoras 12 meses como política propuesta, salvo investigación u obligación. Credenciales hasta sustitución o baja. Sesiones y tokens hasta expiración, uso o revocación.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | P | Parte de un registro identificable. Minimizar el acceso. |
| usuario | bigint | bigint | No | P | FK a C31 usuarios.id. Identificador indirecto. Restringir por función. |
| referencia_protegida | varbinary(512) | bytea | No | C/P* | Excluir de bitácoras y exportaciones. Verificar protección efectiva. |
| iniciada_en | datetimeoffset(6) | timestamp(6) with time zone | No | P | Parte de un registro identificable. Minimizar el acceso. |
| vence_en | datetimeoffset(6) | timestamp(6) with time zone | No | P | Parte de un registro identificable. Minimizar el acceso. |
| revocada_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | P | Parte de un registro identificable. Minimizar el acceso. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## C37 intentos_acceso

Intentos de autenticación. **Titular posible** · Usuarios y actores identificables. **Finalidad** · Identidad, seguridad y auditoría. **Acceso** · Identidad, Seguridad o auditor autorizado. **Conservación** · Bitácoras 12 meses como política propuesta, salvo investigación u obligación. Credenciales hasta sustitución o baja. Sesiones y tokens hasta expiración, uso o revocación.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| usuario | bigint | bigint | Sí | P | FK a C31 usuarios.id. Identificador indirecto. Restringir por función. |
| referencia | varchar(64) | varchar(64) | No | N/P*/S* | Contenido variable. Minimizar y excluir datos sensibles. |
| ocurrido_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| resultado | varchar(24) | varchar(24) | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## C38 factores_autenticacion

Factores adicionales. **Titular posible** · Usuarios y actores identificables. **Finalidad** · Identidad, seguridad y auditoría. **Acceso** · Identidad, Seguridad o auditor autorizado. **Conservación** · Bitácoras 12 meses como política propuesta, salvo investigación u obligación. Credenciales hasta sustitución o baja. Sesiones y tokens hasta expiración, uso o revocación.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | P | Parte de un registro identificable. Minimizar el acceso. |
| usuario | bigint | bigint | No | P | FK a C31 usuarios.id. Identificador indirecto. Restringir por función. |
| tipo | varchar(24) | varchar(24) | No | P | Parte de un registro identificable. Minimizar el acceso. |
| referencia | varchar(64) | varchar(64) | No | N/P*/S* | Contenido variable. Minimizar y excluir datos sensibles. |
| material_protegido | varbinary(512) | bytea | Sí | C/P* | Excluir de bitácoras y exportaciones. Verificar protección efectiva. |
| registrado_en | datetimeoffset(6) | timestamp(6) with time zone | No | P | Parte de un registro identificable. Minimizar el acceso. |
| revocado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | P | Parte de un registro identificable. Minimizar el acceso. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## C39 tokens_recuperacion

Recuperación de acceso. **Titular posible** · Usuarios y actores identificables. **Finalidad** · Identidad, seguridad y auditoría. **Acceso** · Identidad, Seguridad o auditor autorizado. **Conservación** · Bitácoras 12 meses como política propuesta, salvo investigación u obligación. Credenciales hasta sustitución o baja. Sesiones y tokens hasta expiración, uso o revocación.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | P | Parte de un registro identificable. Minimizar el acceso. |
| usuario | bigint | bigint | No | P | FK a C31 usuarios.id. Identificador indirecto. Restringir por función. |
| referencia_protegida | varbinary(512) | bytea | No | C/P* | Excluir de bitácoras y exportaciones. Verificar protección efectiva. |
| emitida_en | datetimeoffset(6) | timestamp(6) with time zone | No | P | Parte de un registro identificable. Minimizar el acceso. |
| vence_en | datetimeoffset(6) | timestamp(6) with time zone | No | P | Parte de un registro identificable. Minimizar el acceso. |
| usada_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | P | Parte de un registro identificable. Minimizar el acceso. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## C40 bitacoras_acceso

Acceso a recursos. **Titular posible** · Usuarios y actores identificables. **Finalidad** · Identidad, seguridad y auditoría. **Acceso** · Identidad, Seguridad o auditor autorizado. **Conservación** · Bitácoras 12 meses como política propuesta, salvo investigación u obligación. Credenciales hasta sustitución o baja. Sesiones y tokens hasta expiración, uso o revocación.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | P | Parte de un registro identificable. Minimizar el acceso. |
| usuario | bigint | bigint | Sí | P | FK a C31 usuarios.id. Identificador indirecto. Restringir por función. |
| recurso | varchar(64) | varchar(64) | No | P | Parte de un registro identificable. Minimizar el acceso. |
| operacion | varchar(40) | varchar(40) | No | P | Parte de un registro identificable. Minimizar el acceso. |
| ocurrido_en | datetimeoffset(6) | timestamp(6) with time zone | No | P | Parte de un registro identificable. Minimizar el acceso. |
| resultado | varchar(24) | varchar(24) | No | P | Parte de un registro identificable. Minimizar el acceso. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## C41 eventos_auditoria

Acciones auditables. **Titular posible** · Usuarios y actores identificables. **Finalidad** · Identidad, seguridad y auditoría. **Acceso** · Identidad, Seguridad o auditor autorizado. **Conservación** · Bitácoras 12 meses como política propuesta, salvo investigación u obligación. Credenciales hasta sustitución o baja. Sesiones y tokens hasta expiración, uso o revocación.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| referencia_acto | varchar(64) | varchar(64) | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| actor | bigint | bigint | Sí | P | FK a C31 usuarios.id. Identificador indirecto. Restringir por función. |
| tipo | varchar(24) | varchar(24) | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| ocurrido_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| incidente | bigint | bigint | Sí | N/P* | FK a C47 incidentes_seguridad.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| evidencia | bigint | bigint | Sí | N/P* | FK a C41 eventos_auditoria.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| revision_compra | bigint | bigint | Sí | N/P* | FK a B13 ordenes_compra.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| movimiento_inventario | bigint | bigint | Sí | N/P* | FK a B26 movimientos_inventario.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| poliza | bigint | bigint | Sí | N/P* | FK a C22 polizas_contables.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## C42 cambios_datos_auditados

Cambios de registros. **Titular posible** · Usuarios y actores identificables. **Finalidad** · Identidad, seguridad y auditoría. **Acceso** · Identidad, Seguridad o auditor autorizado. **Conservación** · Bitácoras 12 meses como política propuesta, salvo investigación u obligación. Credenciales hasta sustitución o baja. Sesiones y tokens hasta expiración, uso o revocación.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| evento | bigint | bigint | No | N/P* | FK a C41 eventos_auditoria.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| numero_cambio | integer | integer | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| campo | varchar(64) | varchar(64) | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| valor_anterior | nvarchar(250) | varchar(250) | Sí | C/P*/S* | Enmascarar o excluir según el atributo de origen. |
| valor_nuevo | nvarchar(250) | varchar(250) | Sí | C/P*/S* | Enmascarar o excluir según el atributo de origen. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## C43 solicitudes_autorizacion

Solicitudes administrativas. **Titular posible** · Personal, si figura como actor. **Finalidad** · Catálogos y administración. **Acceso** · Área responsable. **Conservación** · Vigencia de la finalidad operativa y plazos aplicables.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| solicitante | bigint | bigint | No | P | FK a C31 usuarios.id. Identificador indirecto. Restringir por función. |
| tipo | varchar(24) | varchar(24) | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| presentada_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| posicion | bigint | bigint | Sí | N/P* | FK a B24 existencias_inventario.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| detalle_conteo | bigint | bigint | Sí | N/P* | FK a B29 detalles_conteo_fisico.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| tramo_salida | bigint | bigint | Sí | N/P* | FK a B27 detalles_movimiento_inventario.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| exito_entrega | bigint | bigint | Sí | N/P* | FK a B40 seguimientos_envio.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| cantidad | integer | integer | Sí | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| variacion | integer | integer | Sí | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| motivo | nvarchar(250) | varchar(250) | Sí | N/P*/S* | Contenido variable. Minimizar y excluir datos sensibles. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## C44 aprobaciones_administrativas

Resoluciones. **Titular posible** · Personal, si figura como actor. **Finalidad** · Catálogos y administración. **Acceso** · Área responsable. **Conservación** · Vigencia de la finalidad operativa y plazos aplicables.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| solicitud | bigint | bigint | No | N/P* | FK a C43 solicitudes_autorizacion.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| aprobador | bigint | bigint | No | P | FK a C31 usuarios.id. Identificador indirecto. Restringir por función. |
| decision | varchar(1) | varchar(1) | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| decidida_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| observacion | nvarchar(250) | varchar(250) | Sí | N/P*/S* | Contenido variable. Minimizar y excluir datos sensibles. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## C45 documentos_corporativos

Documentación. **Titular posible** · Personal, si figura como actor. **Finalidad** · Catálogos y administración. **Acceso** · Área responsable. **Conservación** · Vigencia de la finalidad operativa y plazos aplicables.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| codigo | varchar(40) | varchar(40) | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| titulo | nvarchar(200) | varchar(200) | No | N/P*/S* | Contenido variable. Minimizar y excluir datos sensibles. |
| clase | varchar(24) | varchar(24) | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## C46 versiones_documento

Historial documental. **Titular posible** · Personal, si figura como actor. **Finalidad** · Catálogos y administración. **Acceso** · Área responsable. **Conservación** · Vigencia de la finalidad operativa y plazos aplicables.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| documento | bigint | bigint | No | N/P* | FK a C45 documentos_corporativos.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| numero_version | integer | integer | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| publicador | bigint | bigint | Sí | P | FK a C31 usuarios.id. Identificador indirecto. Restringir por función. |
| publicada_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| vigente_desde | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| moneda_umbral | varchar(3) | varchar(3) | Sí | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| umbral | decimal(19,4) | numeric(19,4) | Sí | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| formula | varchar(40) | varchar(40) | Sí | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## C47 incidentes_seguridad

Incidentes. **Titular posible** · Usuarios y actores identificables. **Finalidad** · Identidad, seguridad y auditoría. **Acceso** · Identidad, Seguridad o auditor autorizado. **Conservación** · Bitácoras 12 meses como política propuesta, salvo investigación u obligación. Credenciales hasta sustitución o baja. Sesiones y tokens hasta expiración, uso o revocación.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| referencia | varchar(64) | varchar(64) | No | N/P*/S* | Contenido variable. Minimizar y excluir datos sensibles. |
| reportante | bigint | bigint | Sí | P | FK a C31 usuarios.id. Identificador indirecto. Restringir por función. |
| abierto_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| estado | varchar(24) | varchar(24) | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## C48 acciones_correctivas

Medidas de atención. **Titular posible** · Usuarios y actores identificables. **Finalidad** · Identidad, seguridad y auditoría. **Acceso** · Identidad, Seguridad o auditor autorizado. **Conservación** · Bitácoras 12 meses como política propuesta, salvo investigación u obligación. Credenciales hasta sustitución o baja. Sesiones y tokens hasta expiración, uso o revocación.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| incidente | bigint | bigint | No | N/P* | FK a C47 incidentes_seguridad.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| numero_accion | integer | integer | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| responsable | bigint | bigint | No | P | FK a C31 usuarios.id. Identificador indirecto. Restringir por función. |
| descripcion | nvarchar(250) | varchar(250) | No | N/P*/S* | Contenido variable. Minimizar y excluir datos sensibles. |
| registrada_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| completada_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## C49 notificaciones_sistema

Avisos. **Titular posible** · Personal, si figura como actor. **Finalidad** · Catálogos y administración. **Acceso** · Área responsable. **Conservación** · Vigencia de la finalidad operativa y plazos aplicables.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| referencia | varchar(64) | varchar(64) | No | N/P*/S* | Contenido variable. Minimizar y excluir datos sensibles. |
| tipo | varchar(24) | varchar(24) | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| mensaje | nvarchar(250) | varchar(250) | No | N/P*/S* | Contenido variable. Minimizar y excluir datos sensibles. |
| creada_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |

## C50 destinatarios_notificacion

Receptores. **Titular posible** · Personal, si figura como actor. **Finalidad** · Catálogos y administración. **Acceso** · Área responsable. **Conservación** · Vigencia de la finalidad operativa y plazos aplicables.

| Columna | SQL Server | PostgreSQL | Admite nulos | Marca | Relación y protección propuesta |
|---|---|---|---|---|---|
| id | bigint | bigint | No | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| notificacion | bigint | bigint | No | N/P* | FK a C49 notificaciones_sistema.id. Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| usuario | bigint | bigint | No | P | FK a C31 usuarios.id. Identificador indirecto. Restringir por función. |
| leida_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Puede ser identificable por relación. Revisar el vínculo y restringir por función. |
| aud_creado_por | bigint | bigint | No | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_creado_en | datetimeoffset(6) | timestamp(6) with time zone | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_modificado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_por | bigint | bigint | Sí | P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_eliminado_en | datetimeoffset(6) | timestamp(6) with time zone | Sí | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
| aud_activo | bit | boolean | No | N/P* | Auditoría. Restringir a Seguridad. Identificable al asociarlo con un actor humano o una fila personal. |
