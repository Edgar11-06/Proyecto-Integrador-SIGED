"""Genera los anexos académicos de SIGED a partir de sus dos DDL."""

import csv
import re
from collections import Counter, defaultdict, deque
from dataclasses import dataclass, field
from itertools import combinations
from pathlib import Path

DOCS = Path(__file__).resolve().parent
ROOT = DOCS.parent
OUT = DOCS / "fundamentos"
MODULES = {"A": "Comercio", "B": "Logística", "C": "Administración"}
SOURCES = {"A": "COMERCIO", "B": "LOGISTICA", "C": "ADMINISTRACION"}
CLASSES = {"C": "catálogo", "E": "entidad maestra", "T": "transacción",
           "R": "asociación", "H": "histórico"}


@dataclass(frozen=True)
class Column:
    sql_type: str
    qualifiers: str
    nullable: bool


@dataclass(frozen=True)
class Unique:
    name: str
    fields: tuple
    where: str


@dataclass(frozen=True)
class Reference:
    name: str
    child: str
    local: tuple
    parent: str
    remote: tuple


@dataclass
class Table:
    id: str
    name: str
    columns: dict = field(default_factory=dict)
    pk: tuple = ()
    checks: dict = field(default_factory=dict)
    unique: list = field(default_factory=list)
    foreign: list = field(default_factory=list)


def read(path):
    return path.read_text(encoding="utf-8-sig")


def verify(condition, detail):
    if not condition:
        raise ValueError(detail)


def fields(value):
    return tuple(part.strip() for part in value.split(","))


def split_top(value, separator):
    """Separa declaraciones o conjunciones fuera de cadenas y paréntesis."""
    depth, start, cursor = 0, 0, 0
    quoted = False
    while cursor < len(value):
        char = value[cursor]
        if char == "'":
            if quoted and value[cursor:cursor+2] == "''":
                cursor += 2
                continue
            quoted = not quoted
        elif not quoted:
            if char == "(":
                depth += 1
            elif char == ")":
                depth -= 1
            elif depth == 0 and value.startswith(separator, cursor):
                yield value[start:cursor].strip()
                cursor += len(separator)
                start = cursor
                continue
        cursor += 1
    yield value[start:].strip()


def definition(line):
    match = re.fullmatch(
        r"(\w+) ((?:timestamp\(6\) with time zone|\w+(?:\(\d+(?:,\d+)?\))?))"
        r"(.*?)(?: (NOT NULL|NULL))?", line)
    verify(match is not None, f"Columna desconocida: {line}")
    name, sql_type, qualifiers, null = match.groups()
    return name, Column(sql_type, qualifiers.strip(), null != "NOT NULL")


def parse(path, schema):
    sql = read(path)
    tables = {}
    for ident, name, body in re.findall(
            rf"-- ([ABC]\d{{2}})\nCREATE TABLE {schema}\.(\w+) \(\n(.*?)\n\);", sql, re.S):
        table = Table(ident, name)
        tables[name] = table
        for line in split_top(body, ","):
            pk = re.fullmatch(r"CONSTRAINT (\w+) PRIMARY KEY \((.+)\)", line, re.S)
            check = re.fullmatch(r"CONSTRAINT (\w+) CHECK \((.+)\)", line, re.S)
            if pk:
                verify(pk[1] == "pk_" + ident.lower(), f"PK inesperada en {ident}")
                table.pk = fields(pk[2])
            elif check:
                table.checks[check[1]] = " ".join(check[2].split())
            else:
                key, column = definition(line)
                verify(key not in table.columns, f"Columna repetida en {ident}: {key}")
                table.columns[key] = column
        verify(table.pk and set(table.pk) <= table.columns.keys(), f"PK incompleta en {ident}")
    for name, table, cols, predicate in re.findall(
            rf"^CREATE UNIQUE INDEX (\w+) ON {schema}\.(\w+) \(([^)]+)\)(?: WHERE (.*?))?;$", sql, re.M):
        tables[table].unique.append(Unique(name, fields(cols), predicate))
    for child, name, local, parent, remote in re.findall(
            rf"^ALTER TABLE {schema}\.(\w+) ADD CONSTRAINT (\w+) FOREIGN KEY \(([^)]+)\) "
            rf"REFERENCES {schema}\.(\w+) \(([^)]+)\);$", sql, re.M):
        tables[child].foreign.append(Reference(name, child, fields(local), parent, fields(remote)))
    verify(len(tables) == len(re.findall(rf"^CREATE TABLE {schema}\.", sql, re.M)), "Faltan tablas en la lectura")
    verify(sum(len(t.unique) for t in tables.values()) == sql.count("CREATE UNIQUE INDEX"), "Faltan índices únicos")
    verify(sum(len(t.foreign) for t in tables.values()) + 3 == sql.count(" FOREIGN KEY "), "Faltan FK")
    verify(all(f"FOREIGN KEY ({key}) REFERENCES {schema}.usuarios(id)" in sql
               for key in ("aud_creado_por", "aud_modificado_por", "aud_eliminado_por")),
           f"Faltan FK transversales en {schema}")
    # Los campos de auditoría se agregan mediante un bloque dinámico en cada DDL.
    audit = {}
    for line in sql.splitlines():
        match = re.match(r"\s*(?:ADD COLUMN )?(aud_\w+ .+?),$", line)
        if not match:
            continue
        core = re.split(r" CONSTRAINT | DEFAULT ", match[1], maxsplit=1)[0]
        name, column = definition(core)
        audit[name] = column
    if schema == "dbo":
        verify("ADD aud_activo AS CONVERT(bit, CASE WHEN aud_eliminado_en IS NULL THEN 1 ELSE 0 END)" in sql,
               "Vigencia calculada ausente del DDL de SQL Server")
        audit["aud_activo"] = Column("bit", "calculado", True)
    else:
        verify("ADD COLUMN aud_activo boolean GENERATED ALWAYS AS (aud_eliminado_en IS NULL) VIRTUAL NOT NULL" in sql,
               "Vigencia virtual ausente del DDL de PostgreSQL")
    verify(tuple(audit) == ("aud_creado_por", "aud_creado_en", "aud_modificado_por",
                           "aud_modificado_en", "aud_eliminado_por", "aud_eliminado_en", "aud_activo"),
           f"El bloque de auditoría cambió en {schema}")
    verify("aud_eliminado_por IS NULL AND aud_eliminado_en IS NULL" in sql
           and "aud_eliminado_en IS NOT NULL AND aud_eliminado_en >= aud_creado_en" in sql,
           f"La dependencia de baja cambió en {schema}")
    return tables, audit


def expected_pg(column):
    typ = column.sql_type
    if typ == "datetimeoffset(6)":
        return "timestamp(6) with time zone"
    if typ == "bit":
        return "boolean"
    if typ == "varbinary(512)":
        return "bytea"
    return typ.replace("nvarchar", "varchar").replace("decimal", "numeric")


def compare(sql, pg, sql_audit, pg_audit, names):
    verify(list(sql) == list(pg) == names, "El DDL y el inventario difieren en nombres u orden")
    for name, t in sql.items():
        other = pg[name]
        verify((t.id, t.pk, t.unique, t.foreign) == (other.id, other.pk, other.unique, other.foreign), t.id)
        verify(list(t.columns) == list(other.columns), f"Atributos distintos en {t.id}")
        for column_name, column in (t.columns | sql_audit).items():
            target = (other.columns | pg_audit)[column_name]
            verify(target.sql_type == expected_pg(column), f"Tipo distinto en {t.id}.{column_name}")
            nullability_matches = (column.nullable and not target.nullable if column_name == "aud_activo"
                                   else column.nullable == target.nullable)
            verify(nullability_matches, f"Nulabilidad inesperada en {t.id}.{column_name}")
            verify(("IDENTITY" in column.qualifiers) == ("IDENTITY" in target.qualifiers)
                   and ("COLLATE" in column.qualifiers) == ("COLLATE" in target.qualifiers),
                   f"Generación o colación distinta en {t.id}.{column_name}")
        business_checks = [check.replace("activa = 0", "NOT activa") for check in t.checks.values()]
        target_checks = [check for check in other.checks.values()
                         if not re.fullmatch(r"octet_length\(\w+\) <= 512", check)]
        verify(business_checks == target_checks, f"CHECK de negocio distinto en {t.id}")
        binary_columns = [name for name, column in t.columns.items() if column.sql_type == "varbinary(512)"]
        verify(all(f"octet_length({col}) <= 512" in other.checks.values() for col in binary_columns),
               f"Falta límite binario en {t.id}")


def unique_keys(table):
    available = [table.pk] + [u.fields for u in table.unique if not u.where
                              and all(not table.columns[f].nullable for f in u.fields)]
    return [key for key in dict.fromkeys(available)
            if not any(set(other) < set(key) for other in available)]


def parent_capacity(ref, tables):
    child = tables[ref.child]
    upper = 1 if any(set(key) <= set(ref.local) for key in unique_keys(child)) else "N"
    if upper == "N":
        required = {f"{f} IS NOT NULL" for f in ref.local}
        for key in child.unique:
            if set(key.fields) <= set(ref.local) and all(
                    part in required or (part.endswith(" IS NOT NULL") and
                                         not child.columns[part[:-12]].nullable)
                    for part in key.where.split(" AND ") if part):
                upper = 1
                break
    lower_parent = 0 if any(child.columns[f].nullable for f in ref.local) else 1
    return (0, upper), (lower_parent, 1)


def source_rows(prefix, paths):
    entries = {}
    for path in paths:
        for line in read(path).splitlines():
            if re.match(rf"^\| {prefix}\d{{2}}(?: |\|)", line):
                line = re.sub(r"\]\((?!https?://|#)([^)]+\.md(?:#[^)]*)?)\)", r"](../\1)", line)
                parts = [p.strip() for p in line.strip("|").split("|")]
                entries[parts[0][:3]] = parts[1:]
    return entries


def cell(value):
    return str(value).replace("|", "&#124;").replace("\n", " ")


def grid(columns, rows):
    data = [columns, ["---"] * len(columns), *rows]
    return "\n".join("| " + " | ".join(map(cell, row)) + " |" for row in data)


def code(value):
    return f"`{value}`"


def tuple_text(value):
    return "(" + ", ".join(value) + ")"


ATTRIBUTES = {
    "id": "Identificador técnico de la fila",
    "aud_creado_por": "Identidad que registró el alta",
    "aud_creado_en": "Instante de alta",
    "aud_modificado_por": "Identidad de la última modificación",
    "aud_modificado_en": "Instante de la última modificación",
    "aud_eliminado_por": "Identidad que ejecutó la baja lógica",
    "aud_eliminado_en": "Instante de la baja lógica",
    "aud_activo": "Vigencia de la fila para la baja lógica",
    "sku": "Código comercial global de la variante",
    "codigo_postal": "Código postal declarado",
    "linea_1": "Calle, número y referencia principal del domicilio",
    "localidad": "Localidad declarada para el domicilio",
    "verificador": "Verificador criptográfico de la credencial de acceso",
    "token_protegido": "Referencia protegida del medio de pago",
    "referencia_recurso": "Localizador del recurso asociado a la fila",
    "control_por_lote": "Indica si la variante requiere inventario por lote",
    "version_aviso": "Código de la versión del aviso que se presentó",
    "auditoria": "Información de auditoría",
    "fin_exclusivo": "Primer día que queda fuera del período",
    "en": "Instante del acto registrado",
    "desde": "Inicio de la vigencia o del intervalo",
    "hasta": "Fin de la vigencia o del intervalo",
    "vigente_desde": "Inicio de vigencia",
    "vigente_hasta": "Fin de vigencia",
    "numero_linea": "Posición de la línea dentro de su cabecera",
    "ordinal": "Posición del registro dentro de su conjunto",
    "registrado": "Instante de registro",
    "moneda": "Código de la moneda del importe",
    "descripcion": "Descripción del objeto que registra la tabla",
    "motivo": "Justificación de la operación o del estado",
    "estado": "Etapa del ciclo de vida de la fila",
    "tipo": "Clase del objeto o de la operación registrada",
    "folio": "Folio de negocio para localizar el documento",
    "referencia": "Referencia de negocio o localizador del hecho registrado",
    "codigo": "Código de negocio del objeto registrado",
    "nombre": "Nombre del objeto registrado",
    "activo": "Indica disponibilidad operativa del objeto",
    "activa": "Indica disponibilidad operativa del objeto",
    "alias": "Nombre breve elegido para identificar el domicilio",
    "emisor": "Identificador de quien emitió la referencia del medio de pago",
    "referencia_acto": "Identificador de negocio del acto de origen o confirmación",
    "numero_evento": "Ordinal que identifica el evento dentro de su historial",
    "estado_destino": "Estado alcanzado después de aplicar el evento",
    "importe": "Monto monetario del acto en la moneda aplicable",
    "cantidad": "Número de unidades que registra el acto",
    "precio_unitario": "Precio pactado por unidad antes del ajuste de línea",
    "costo_unitario": "Costo pactado por unidad",
    "costo_neto": "Costo unitario aprobado antes de impuestos",
    "descuento_pos": "Descuento aplicado a la línea de caja",
    "impuesto_pos": "Impuesto aplicado a la línea de caja",
    "importe_pos": "Monto de la aplicación de pago en caja",
    "precio_pos": "Precio unitario aplicado en caja",
    "descuento_linea": "Importe del descuento acordado para la partida",
    "impuesto_linea": "Impuesto registrado para la partida",
    "fondo_inicial": "Efectivo con el que se abrió la sesión de caja",
    "efectivo_contado": "Monto de efectivo observado durante el corte",
    "cantidad_pedida": "Unidades de la variante pedidas en la partida",
    "cantidad_reservada": "Unidades apartadas en la posición para la partida",
    "cantidad_contada": "Unidades observadas durante el conteo físico",
    "cantidad_autorizada": "Unidades cuya compra autoriza la partida",
    "cantidad_revisada": "Unidades sometidas a inspección",
    "cantidad_aceptada": "Unidades admitidas después de la revisión",
    "cantidad_devuelta": "Unidades devueltas al proveedor",
    "cantidad_cancelada_al_cierre": "Unidades canceladas al cerrar el remanente del pedido",
    "destino_linea": "Línea principal de la dirección acordada para la entrega",
    "destino_localidad": "Localidad del destino acordado para la entrega",
    "destino_cp": "Código postal del destino acordado para la entrega",
    "inicio_asignacion": "Primera unidad del rango asignado a la devolución en la línea vendida",
    "motivo_conciliacion": "Explicación para resolver la captura que quedó sin aplicar",
    "razon_social": "Denominación comercial o fiscal del proveedor",
    "sku_proveedor": "Código con que el proveedor identifica la variante",
    "puntuacion": "Valor asignado en la evaluación del proveedor",
    "codigo_lote": "Código que distingue el lote dentro de su variante",
    "etapa_transferencia": "Fase de la transferencia que corresponde al movimiento",
    "referencia_confirmacion": "Clave del acto con el que se confirma la operación",
    "referencia_unidad": "Código de la unidad de transporte",
    "identificador_habilitacion": "Referencia de la habilitación del conductor",
    "dia_semana": "Día de la semana al que corresponde el tramo de apertura",
    "abre": "Hora local de apertura del tramo",
    "cierra": "Hora local de cierre del tramo",
    "numero_empleado": "Código interno asignado al empleado",
    "fecha_contable": "Día de reconocimiento de la póliza",
    "lado": "Lado de la imputación contable, cargo o abono",
    "importe_original": "Monto inicial reconocido en el acto financiero",
    "material_protegido": "Material de autenticación almacenado en forma protegida",
    "operacion": "Acción registrada en el evento de auditoría",
    "campo": "Nombre del atributo alcanzado por el cambio",
    "valor_anterior": "Representación del dato inmediatamente anterior al cambio",
    "valor_nuevo": "Representación del dato inmediatamente posterior al cambio",
    "moneda_umbral": "Moneda en la que se expresa el umbral de aprobación",
    "formula": "Identificador de la fórmula aplicable en la edición de la política",
}

ATTRIBUTES_BY_TABLE = {
    ("A02", "referencia"): "Indicaciones adicionales para localizar el domicilio",
    ("A03", "valor"): "Dirección o valor del medio de contacto según su tipo",
    ("A07", "decision"): "Decisión registrada de consentimiento o retiro",
    ("A07", "finalidad"): "Finalidad del tratamiento a la que se refiere el acto",
    ("A38", "resultado"): "Resultado de la operación de pago simulada",
    ("B17", "aceptada"): "Unidades aceptadas en esta recepción parcial",
    ("B17", "rechazada"): "Unidades rechazadas en esta recepción parcial",
    ("B27", "cantidad"): "Cantidad aplicada en la ruta de inventario que conserva unidades propias",
    ("B50", "cantidad_empacada"): "Unidades de la partida asignadas al paquete",
    ("C31", "identificador"): "Identificador que se presenta al iniciar sesión",
    ("C34", "desde"): "Inicio de vigencia de la asignación del rol",
    ("C37", "resultado"): "Resultado del intento de autenticación",
}


def plain_name(value):
    known = {"codigo": "código", "descripcion": "descripción", "numero": "número", "dia": "día",
             "sesion": "sesión", "nomina": "nómina", "ubicacion": "ubicación",
             "recepcion": "recepción", "solicitud": "solicitud", "devolucion": "devolución",
             "asignacion": "asignación", "deduccion": "deducción", "aprobacion": "aprobación",
             "revision": "revisión", "inspeccion": "inspección", "poliza": "póliza",
             "modificacion": "modificación", "transaccion": "transacción", "pos": "de caja",
             "autenticacion": "autenticación", "referencia": "referencia"}
    return " ".join(known.get(x, x) for x in value.split("_"))


def domain(name, column, foreign, checks):
    if foreign or name == "id" or "IDENTITY" in column.qualifiers or name in AUDIT_ACTOR_FIELDS:
        return "Identificador entero" + (" positivo" if f"{name} > 0" in checks else "")
    typ = column.sql_type
    if typ in {"bigint", "integer"}:
        return "Entero" + (" positivo" if f"{name} > 0" in checks else
                           " no negativo" if f"{name} >= 0" in checks else "")
    if typ.startswith("decimal"):
        return f"Decimal de precisión y escala {typ[7:]}"
    if typ == "bit":
        return "Indicador lógico"
    if typ.startswith("datetimeoffset"):
        return "Instante con precisión de microsegundos"
    if typ == "date":
        return "Fecha de calendario"
    if typ.startswith("time"):
        return "Hora civil con precisión de segundos"
    if typ.startswith("varbinary"):
        return "Binario protegido de hasta 512 bytes"
    length = re.search(r"\((\d+)\)", typ)
    return ("Texto Unicode" if typ.startswith("nvarchar") else "Cadena de código o texto") + f" de hasta {length[1]}"


def column_description(table, name, col, tbls):
    matches = [(r, r.local.index(name)) for r in table.foreign if name in r.local]
    if matches:
        return " / ".join(f"{plain_name(name).capitalize()} de referencia a {tbls[r.parent].id}.{r.remote[i]}"
                          for r, i in matches)
    if (table.id, name) in ATTRIBUTES_BY_TABLE:
        return ATTRIBUTES_BY_TABLE[table.id, name]
    if name in ATTRIBUTES:
        return ATTRIBUTES[name]
    for suffix, prefix in (("_en", "Instante de"), ("_el", "Fecha de"), ("_por", "Actor de")):
        if name.endswith(suffix):
            return f"{prefix} {plain_name(name[:-len(suffix)])} del registro"
    if col.sql_type == "bit":
        return f"Indicador de «{plain_name(name)}» para el registro"
    if name.startswith("numero_"):
        return f"Ordinal de {plain_name(name[7:])} dentro de su cabecera o conjunto"
    if name.startswith("cantidad_"):
        return f"Unidades de la operación en el alcance de «{plain_name(name[9:])}»"
    return f"{plain_name(name).capitalize()} del registro de {plain_name(table.name)}"


AUDIT_ACTOR_FIELDS = ("aud_creado_por", "aud_modificado_por", "aud_eliminado_por")

AUDIT_DEFAULTS = {
    "aud_creado_por": ("-1", "-1"),
    "aud_creado_en": ("TODATETIMEOFFSET(SYSUTCDATETIME(), '+00:00')", "CURRENT_TIMESTAMP"),
}

BUSINESS_DECISIONS = {
    "A07": ("El código version_aviso registra la versión presentada en ese acto. La fecha no sustituye la "
            "evidencia de la versión. El DDL solo relaciona el acto con el cliente y carece de FK a C46. "
            "La candidata global acreditada es id. Una futura política que derive siempre la versión por "
            "fecha obligaría a revisar esta ficha."),
    "A12": ("El DDL ubica el control por lote en la variante. Dos SKU de un producto pueden "
            "tomar valores distintos de ese indicador. Si una política futura lo fija por producto, "
            "producto → control_por_lote contradiría la justificación de FNBC de esta proyección."),
    "A20": ("La moneda se obtiene de A19 y el importe pertenece al intervalo identificado por "
            "(lista, variante, vigente_desde). El fin del intervalo puede conservar una retirada explícita. "
            "El no solapamiento se comprueba entre filas."),
    "A23": ("El cliente digital se obtiene de A33. En caja se conserva cliente_pos si se conoce. "
            "La venta digital tiene pedido único en su propio subconjunto."),
    "A24": ("La variante digital se obtiene de A34. La cantidad de A24 es la reconocida en venta. "
            "Si una regla exige igualdad permanente con la cantidad pedida, esa duplicación se debe "
            "revisar. El precio de caja y sus ajustes pertenecen a la línea de venta."),
    "A33": ("Los datos del destino conservan la dirección acordada al crear el pedido. El código postal "
            "declarado no se usa como determinante único de localidad. Una dependencia externa que "
            "impusiera esa regla cambiaría el análisis."),
    "A48": ("Los datos de la restitución directa se obtienen desde su captura A38. En el reembolso "
            "aplicado se conserva el pago y la devolución o el evento de cancelación que lo origina."),
    "B14": ("La variante de la ruta con solicitud se obtiene de B12. La compra directa conserva "
            "variante_directa. El CHECK impone exclusividad y cada ruta se estudia por separado."),
    "B24": ("La variante de una posición con lote se deriva de B25. En la ruta sin lote se "
            "informa variante. La fila identifica una posición y el saldo se calcula con movimientos."),
    "B26": ("Una cabecera conserva el acto de origen que corresponde a su ruta. Los índices parciales "
            "describen candidatas por origen y por confirmación. Las referencias de rutas distintas "
            "no forman una clave global común."),
    "B27": ("En despacho, detalle_reserva permite recuperar la posición. En recepción y venta de caja "
            "la cabecera se obtiene de la procedencia. Para una reversión íntegra, tramo_original "
            "identifica el hecho previo. En las rutas de transferencia, la cabecera y la partida o "
            "tramo deben pertenecer a la misma transferencia. Los identificadores retenidos conservan "
            "el vínculo operativo y sus comprobaciones de coherencia. La FNBC semántica de esas rutas "
            "requiere separar cualquier atributo que una regla operativa determine desde una parte "
            "propia de su clave condicional. Se presenta por separado del resultado global por PK."),
    "B50": ("La PK id identifica la asignación. El par paquete y partida es una clave candidata. Una partida puede repartirse "
            "en varios paquetes y cada paquete puede alojar varias partidas. La cantidad pertenece a "
            "la asociación completa. No se guarda aquí el SKU o la cabecera del pedido."),
    "C22": ("La fecha contable permite identificar un período si el calendario no tiene solapamientos. "
            "La póliza no almacena una copia del período contable. El balance se comprueba sobre C23."),
    "C31": ("El CHECK distingue cuentas técnicas inhabilitadas y cuentas humanas con titular exclusivo. Cada cliente y cada empleado tiene como máximo "
            "una cuenta en su subconjunto mediante índices filtrados. Los atributos personales "
            "pertenecen a A01 o C11. Los roles se asignan mediante C34."),
    "C34": ("La asignación histórica se distingue por usuario, rol e inicio. Los nombres de usuario "
            "y rol se obtienen de sus tablas. Una regla de una asignación vigente por par requiere "
            "controlar solapamientos sin convertir el par en clave de todo el historial."),
}


def display_type(column):
    return code(" ".join(word for word in (column.sql_type, column.qualifiers) if word))


def active_indexes(table):
    return [u for u in table.unique if u.where or any(table.columns[f].nullable for f in u.fields)]


def ranges(ref, tables):
    children, parents = parent_capacity(ref, tables)
    return ["..".join(map(str, value)) for value in (children, parents)]


def reference_row(ref, tables, linked=True):
    child, parent = tables[ref.child], tables[ref.parent]
    children, parents = ranges(ref, tables)
    destination = f"{parent.id} {parent.name}"
    if linked:
        destination = f"[{destination}](DICCIONARIO-{parent.id[0]}.md#{parent.id.lower()}-{parent.name})"
    return [code(ref.name), code(tuple_text(ref.local)), destination, code(tuple_text(ref.remote)), parents, children]


def legal_marks():
    marks = {}
    ident = None
    for line in read(DOCS / "INVENTARIO-JURIDICO-SIGED.md").splitlines():
        section = re.match(r"^## ([ABC]\d{2}) ", line)
        if section:
            ident = section[1]
        elif ident and line.startswith("| ") and not line.startswith("| Columna "):
            cols = [c.strip().strip("`") for c in line.split("|")[1:-1]]
            if len(cols) == 6:
                marks[ident, cols[0]] = cols[4]
    return marks


def dictionary(prefix, tables, postgres, audit_sql, audit_pg, inventory, source, marks):
    assigned = {
        "A": "Edgar Alejandro Hernández Guajardo",
        "B": "Jordan Andrew Rojas Delgado",
        "C": "Orlando Martínez Villarreal",
    }
    chunks = [
        f"# Diccionario definitivo {MODULES[prefix]}",
        f"Responsable asignado de {prefix}01–{prefix}50 según la matriz de AMSI. {assigned[prefix]}. "
        "Las fichas cotejan ambos DDL y conservan los IDs de la matriz de deslinde.",
        "Los tipos incluyen longitud, precisión, escala y colación cuando corresponden. "
        "Filas de auditoría, referencias y restricciones se reproducen en cada ficha. "
        "La marca P, F, S, C o N y el asterisco siguen el [inventario jurídico](../INVENTARIO-JURIDICO-SIGED.md).",
        "[Modelo E-R y cardinalidades](MODELO-ER.md) · "
        f"[Normalización de {MODULES[prefix]}](NORMALIZACION-{prefix}.md) · [Índice](README.md)"
    ]
    for t in tables.values():
        if not t.id.startswith(prefix):
            continue
        pg = postgres[t.name]
        info = inventory[t.id]
        purpose = source[t.id][0]
        chunks += [f"## {t.id} {t.name}",
                   f"**Propósito.** {purpose.rstrip('.')}."
                   f" **Tipo.** {CLASSES[info['tipo']]}. **Submódulo.** {info['submodulo']}.",
                   f"**PK.** {code(tuple_text(t.pk))}. **Candidatas globales acreditadas.** "
                   + ", ".join(code(tuple_text(k)) for k in unique_keys(t)) + "."]
        all_sql, all_pg = t.columns | audit_sql, pg.columns | audit_pg
        attributes = []
        for name, col in all_sql.items():
            defaults = " / ".join(map(code, AUDIT_DEFAULTS[name])) if name in AUDIT_DEFAULTS else "—"
            if "IDENTITY" in col.qualifiers:
                defaults = "Identidad generada"
            if name == "aud_activo":
                defaults = "Calculado a partir de `aud_eliminado_en IS NULL`"
            verify("DEFAULT" not in col.qualifiers, f"Documentar valor predeterminado en {t.id}.{name}")
            attr = column_description(t, name, col, tables)
            logical = domain(name, col, any(name in r.local for r in t.foreign), t.checks.values())
            mark = marks.get((t.id, name))
            verify(mark is not None, f"Campo ausente del inventario jurídico: {t.id}.{name}")
            nullable = "Sí" if col.nullable else "No"
            if name == "aud_activo":
                nullable = "Catálogo SQL Server: sí. PostgreSQL: no. Siempre devuelve un booleano."
            attributes.append((code(name), attr, logical, display_type(col), display_type(all_pg[name]),
                               nullable, defaults, mark))
        chunks += [grid(["Atributo", "Significado", "Dominio lógico", "SQL Server", "PostgreSQL",
                         "Nulo", "Valor inicial", "Marca"], attributes)]
        if t.foreign:
            chunks += ["**Referencias salientes y cardinalidades por FK.**",
                       grid(["FK", "Origen", "Destino", "Clave destino", "Padres por hija", "Hijas por padre"],
                            [reference_row(r, tables) for r in t.foreign])]
        else:
            chunks += ["**Referencias salientes.** Ninguna. Las entradas se consultan en el modelo E-R."]
        chunks += ["**FK de auditoría.** Los tres actores referencian a C31. El creador es obligatorio. "
                   "Los actores de modificación y baja son opcionales, sujetos al CHECK de auditoría. "
                   "Un usuario puede aparecer en 0..N filas por función."]
        chunks += ["**Unicidad.** " + (
            ", ".join(code(u.name) + " " + code(tuple_text(u.fields)) + (f" con {code(u.where)}" if u.where else "")
                      for u in t.unique) if t.unique else "PK") + "."]
        business = [(code(name), code(list(pg.checks)[list(pg.checks.values()).index(expr.replace("activa = 0", "NOT activa"))]), code(expr))
                    for name, expr in t.checks.items()]
        business.extend(("Longitud en varbinary(512)", code(name), code(expr)) for name, expr in pg.checks.items()
                        if re.fullmatch(r"octet_length\(\w+\) <= 512", expr))
        chunks += ["**CHECK explícitos por motor.**",
                   grid(["SQL Server", "PostgreSQL", "Predicado"], business),
                   "El [CHECK transversal de auditoría](../AUDITORIA-TRANSVERSAL.md) valida actor, "
                   "pares de fecha e identidad, vigencia y precedencia temporal.",
                   f"[Demostración de formas normales](NORMALIZACION-{prefix}.md#{t.id.lower()}-{t.name})"]
    return "\n\n".join(chunks) + "\n"


def reach(fields_in, dependencies):
    result = set(fields_in)
    while True:
        expanded = result.union(*(right for left, right in dependencies if left <= result))
        if result == expanded:
            return result
        result = expanded


def normal_forms(prefix, tables, notes):
    chunks = [f"# Normalización de {MODULES[prefix]}",
              "[Método y demostraciones de descomposición](NORMALIZACION.md) · "
              f"[Diccionario definitivo](DICCIONARIO-{prefix}.md)",
              "El cierre de atributos se calcula con las dependencias globales de identificación del "
              "DDL. La revisión semántica de cada ficha amplía ese resultado con el grano y el alcance "
              "de negocio. La FK por sí sola no impone una dependencia entre dos atributos de la hija."]
    for t in tables.values():
        if not t.id.startswith(prefix):
            continue
        grain, earlier_key, observation = notes[t.id]
        cols = set(t.columns)
        keys = unique_keys(t)
        fds = [(set(k), cols - set(k)) for k in keys]
        primes = set().union(*(set(k) for k in keys))
        proper_subsets = [subset for key in keys for size in range(len(key))
                          for subset in combinations(key, size)]
        verify(all(reach(k, fds) == cols for k in keys), f"Cierre incompleto de una clave en {t.id}")
        verify(all(not ((reach(subset, fds) - set(subset)) - primes) for subset in proper_subsets),
               f"Dependencia parcial en {t.id}")
        nullable = [code(n) for n, c in t.columns.items() if c.nullable]
        nontrivial = ", ".join(code(tuple_text(k)) + " → todos los atributos de negocio" for k in keys)
        scoped = active_indexes(t)
        chunks += [f"## {t.id} {t.name}", f"**Grano.** {grain}",
                   f"**Dependencias globales de identificación.** {nontrivial}. "
                   f"Atributos primos {', '.join(code(p) for p in t.columns if p in primes)}.",
                   f"**1FN.** Cada fila representa el hecho indicado. Los {len(cols)} campos de negocio "
                   "son escalares del DDL. " + (f"Atributos de negocio opcionales {', '.join(nullable)}."
                                               if nullable else "Todos los atributos de negocio son obligatorios.")]
        if proper_subsets and any(len(k) > 1 for k in keys):
            composite = ", ".join(code(tuple_text(k)) for k in keys if len(k) > 1)
            step2 = (f"Se comprobaron {len(set(proper_subsets))} subconjuntos propios distintos de las "
                     f"candidatas para la cobertura de identificación, incluidas las compuestas {composite}. "
                     "Ningún subconjunto propio determina un atributo no primo en esa cobertura.")
        else:
            step2 = ("Las candidatas globales son simples. En la cobertura de identificación "
                     "no hay dependencia de un atributo no primo sobre parte de una candidata.")
        chunks += [f"**2FN.** {step2} **Contraste de negocio.** {earlier_key}",
                   "**3FN.** Las dependencias de identificación globales tienen superclave como "
                   f"determinante. **Contraste de dependencias transitivas.** "
                   f"{BUSINESS_DECISIONS.get(t.id, observation)}"]
        if scoped:
            chunks += ["**Unicidades de alcance restringido.** " + "; ".join(
                code(tuple_text(u.fields)) + (" para " + code(u.where) if u.where
                                              else " cuando sus atributos identificadores están presentes")
                for u in scoped) + ". Cada conjunto identifica la fila en el ámbito señalado. "
                "Para la forma normal semántica del subtipo se revisan además los determinantes parciales propios de la ruta."]
        chunks += ["**FNBC de la proyección de negocio.** Los determinantes de la cobertura global "
                   "comprobada son superclaves. El dictamen semántico se limita al grano y "
                   "a las condiciones de negocio indicadas en la ficha.",
                   "**Relación con auditoría.** La vigencia se calcula al consultar "
                   "`aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de "
                   "la baja. La proyección de consulta añade `aud_activo` como valor derivado. "
                   "Véase la [demostración transversal](NORMALIZACION.md).",
                   f"[Atributos y restricciones físicas](DICCIONARIO-{prefix}.md#{t.id.lower()}-{t.name})"]
    return "\n\n".join(chunks) + "\n"


def diagram_ref(ref, tables):
    child, parent = tables[ref.child], tables[ref.parent]
    children, parents = parent_capacity(ref, tables)
    left = "||" if parents[0] == 1 else "o|"
    right = "o|" if children[1] == 1 else "o{"
    edge = "--" if set(ref.local) <= set(child.pk) else ".."
    label = "_".join(ref.local)
    return f'    {parent.id} {left}{edge}{right} {child.id} : "{label}"'


def er_model(tables, inventory, refs):
    chunks = [
        "# Modelo entidad relación y transformación al esquema relacional",
        "[Índice de Fundamentos](README.md) · [Diccionario de Comercio](DICCIONARIO-A.md) · "
        "[Diccionario de Logística](DICCIONARIO-B.md) · [Diccionario de Administración](DICCIONARIO-C.md)",
        "Las quince vistas siguientes representan el mismo esquema. Cada vista tiene diez tablas "
        "propias y añade las entidades externas a las que apuntan. El catálogo de relaciones incluye "
        "las 250 FK de negocio y las dos cardinalidades de cada una. Las 450 FK de auditoría se describen como relaciones transversales. La entidad al extremo izquierdo "
        "en cada enlace del diagrama es el padre.",
        "En el esquema estructural, una fila hija requiere un padre si todos sus campos de FK son "
        "obligatorios. Una FK opcional admite de cero a un padre. Un padre puede aparecer en cero "
        "o más hijas, con máximo uno si la referencia completa satisface una unicidad aplicable. "
        "En el sentido padre a hija, los mínimos operativos pueden ser mayores cuando se confirma "
        "un documento. Las líneas continuas identifican a la hija mediante la FK como parte de su PK.",
        "## Vista global por módulo",
        "Las flechas van de hija a padre. Los conteos resumen las relaciones cruzadas y los enlaces "
        "dentro de cada bloque se enumeran en sus vistas.",
    ]
    crossings = Counter((tables[r.child].id[0], tables[r.parent].id[0]) for r in refs)
    global_graph = ["```mermaid", "flowchart LR"]
    for mod, label in MODULES.items():
        global_graph += [f'    {mod}["{label}<br/>50 tablas<br/>{crossings[mod, mod]} FK internas"]']
    for (source, dest), n in sorted(crossings.items()):
        if source != dest:
            global_graph += [f"    {source} -->|{n} FK| {dest}"]
    chunks += ["\n".join(global_graph + ["```"])]
    groups = {}
    for ident, row in inventory.items():
        groups.setdefault(row["submodulo"], []).append(ident)
    for label, ids in groups.items():
        relations = [r for r in refs if tables[r.child].id in ids]
        external = {tables[r.parent].id for r in relations} - set(ids)
        lines = ["```mermaid", "erDiagram"]
        for ident in sorted(set(ids) | external):
            row = inventory[ident]
            tag = " (referencia externa)" if ident in external else ""
            lines += [f'    {ident}["{ident} {row["tabla"]}{tag}"]']
        lines += [diagram_ref(r, tables) for r in relations]
        chunks += [f"## {label}", "\n".join(lines + ["```"])]
    chunks += [
        "## Especialización y reglas de participación",
        "```mermaid\nflowchart TB\n"
        '    U["C31 Usuario"] --> X{"Titular humano o identidad técnica"}\n'
        '    X --> A["Cuenta de cliente con FK a A01"]\n'
        '    X --> C["Cuenta de empleado con FK a C11"]\n'
        '    X --> T["Identidad técnica inhabilitada para iniciar sesión"]\n'
        '    U --> R["C34 asigna roles C32 y C35 asigna permisos C33"]\n```',
        "Cada C31 humana exige exactamente un titular. C31 admite identidades técnicas inhabilitadas sin titular personal. Las dos FK son opcionales por separado y el CHECK "
        "aplica exclusión. Los índices filtrados limitan la cuenta a un titular por ruta. "
        "El rol de administración es una asignación, independiente del subtipo de titular.",
        "La especialización de B24 exige una variante directa o un lote B25. En la segunda ruta "
        "la variante se recupera del lote. La venta A23 se distingue por sesión de caja o pedido "
        "digital y sus referencias forman rutas excluyentes. En A24 y A25 las referencias, precios "
        "y aplicaciones se ajustan a la ruta. Los CHECK y los índices filtrados de las fichas "
        "documentan el alcance concreto.",
        grid(["Regla operacional", "Cardinalidad y operación", "Referencia"],
             [("Pedido confirmado y despacho", "Pedido confirmado 1..N partidas. Un envío despachado "
               "agrupa 1..N paquetes. B50 vincula partidas A34 con paquetes B34 del mismo pedido.",
               "[CU 01](../CASO-PEDIDO-PARCIAL.md)"),
              ("Recepción parcial", "Revisión de compra emitida 1..N partidas. Una partida admite "
               "0..N recepciones B17 sujetas a la cantidad autorizada.", "[CU 02](../CASO-RECEPCION-PARCIAL.md)"),
              ("Devolución y reembolso", "Cada partida devuelta referencia 1 línea de venta. "
               "Las devoluciones acumuladas se limitan a lo vendido y el importe se valida contra su origen.",
               "[CU 03](../CASO-DEVOLUCION-REEMBOLSO.md)"),
              ("Contabilidad", "Una póliza contabilizada exige al menos dos movimientos cuyo cargo y abono cuadran.",
               "[Esquema operativo](../DISENO-RELACIONAL-OPERATIVO.md)")]),
        "## Transformación formal",
        "Cada entidad se representa con una relación y una PK. Toda asociación 1:N se "
        "transforma trasladando la clave del padre a la hija. Una asociación N:M se "
        "representa con una relación intermedia y dos FK. Una unicidad global sobre las columnas "
        "de una FK impone máximo uno por padre. Una unicidad filtrada se aplica solo en su alcance.",
        "B50 ilustra una relación intermedia con PK id y una clave candidata "
        "(paquete, partida). A14 ilustra una jerarquía autorreferenciada mediante padre opcional. "
        "C31 incorpora una especialización total y disjunta en una sola relación con dos FK y un CHECK. "
        "Las cardinalidades mínimas condicionadas al estado se validan en el flujo correspondiente.",
        "## Esquema de las 150 relaciones",
        "Los atributos entre paréntesis son las columnas de negocio. Cada tabla agrega los siete "
        "[atributos de auditoría](../AUDITORIA-TRANSVERSAL.md). Los dominios, tipos, CHECK y candidatas "
        "se consultan en su ficha.",
    ]
    chunks += [grid(["ID", "Clase", "Relación", "PK", "Ficha"], [
        (t.id, CLASSES[inventory[t.id]["tipo"]], code(t.name + tuple_text(tuple(t.columns))),
         code(tuple_text(t.pk)), f"[Abrir](DICCIONARIO-{t.id[0]}.md#{t.id.lower()}-{t.name})")
        for t in tables.values()])]
    chunks += ["## Relaciones de auditoría",
        "Cada una de las 150 tablas tiene tres FK BIGINT hacia C31.id. Para el creador la tabla hija "
        "tiene exactamente un padre, para modificación y baja puede tener 0..1. "
        "En sentido inverso cada cuenta puede estar relacionada con 0..N registros por función. "
        "En C31 estas relaciones son autorreferencias. Con ellas el modelo declara 700 FK en total."]
    for prefix in MODULES:
        rows = []
        for ref in refs:
            child = tables[ref.child]
            if child.id[0] == prefix:
                rows.append([f"[{child.id}](DICCIONARIO-{prefix}.md#{child.id.lower()}-{child.name})"]
                            + reference_row(ref, tables))
        chunks += [f"## Referencias de {MODULES[prefix]}",
                   grid(["Hija", "FK", "Origen", "Padre", "Destino", "Padres por hija", "Hijas por padre"], rows)]
    return "\n\n".join(chunks) + "\n"


def main():
    with (DOCS / "tablas.csv").open(encoding="utf-8-sig", newline="") as stream:
        inventory = {row["id"]: row for row in csv.DictReader(stream)}
    verify(list(inventory) == [f"{m}{n:02}" for m in MODULES for n in range(1, 51)], "Rangos del inventario")
    verify(Counter(r["integrante"] for r in inventory.values()) == {"1": 50, "2": 50, "3": 50},
           "Distribución por integrante")
    sql, sql_aud = parse(ROOT / "base-datos/sqlserver/01_esquema_SIGED.sql", "dbo")
    pg, pg_aud = parse(ROOT / "base-datos/postgresql/01_esquema_SIGED.sql", "siged")
    compare(sql, pg, sql_aud, pg_aud, [r["tabla"] for r in inventory.values()])
    verify(all(t.id == list(inventory)[i] for i, t in enumerate(sql.values())), "Correspondencia por ID")
    references = [r for t in sql.values() for r in t.foreign]
    verify(len({r.name for r in references}) == len(references) == 250, "Identidad de las FK")
    adjacency = defaultdict(set)
    for ref in references:
        child, parent = sql[ref.child], sql[ref.parent]
        verify(ref.remote in unique_keys(parent), f"Destino no acreditado en {ref.name}")
        verify([child.columns[k].sql_type for k in ref.local] == [parent.columns[k].sql_type for k in ref.remote],
               f"Dominios de referencia distintos en {ref.name}")
        if child.name != parent.name:
            adjacency[child.name].add(parent.name)
            adjacency[parent.name].add(child.name)
    pending, visited = deque(["clientes"]), {"clientes"}
    while pending:
        for neighbor in adjacency[pending.popleft()] - visited:
            visited.add(neighbor)
            pending.append(neighbor)
    verify(len(visited) == len(sql), "Existen tablas aisladas o componentes separados")
    simple = [t.id for t in sql.values() if set(t.columns) - {"id"} in (
        {"codigo", "nombre"}, {"codigo", "descripcion"})]
    counts = dict(
        tables=len(sql), attrs=sum(len(t.columns) for t in sql.values()), audit=len(sql) * len(sql_aud),
        idx=sum(len(t.unique) for t in sql.values()),
        partial=sum(bool(u.where) for t in sql.values() for u in t.unique),
        checks=sum(len(t.checks) for t in sql.values()), pg_checks=sum(len(t.checks) for t in pg.values()),
        optional=sum(ranges(r, sql)[1] == "0..1" for r in references),
        to_one=sum(ranges(r, sql)[0] == "0..1" for r in references),
        cross=sum(sql[r.child].id[0] != sql[r.parent].id[0] for r in references),
        simple=len(simple))
    verify(all(Counter(r["submodulo"] for r in inventory.values())[s] == 10
               for s in {r["submodulo"] for r in inventory.values()}), "Grupos del diagrama")
    verify(len({r["submodulo"] for r in inventory.values()}) == 15, "Número de diagramas")
    marks = legal_marks()
    verify(len(marks) == counts["attrs"] + counts["audit"], "Cobertura del inventario jurídico")
    outputs = {"MODELO-ER.md": er_model(sql, inventory, references)}
    for m in MODULES:
        d = source_rows(m, [DOCS / f"DICCIONARIO-{SOURCES[m]}.md"])
        n = source_rows(m, [DOCS / f"REVISION-NORMALIZACION-{SOURCES[m]}.md"])
        expected = {key for key in inventory if key.startswith(m)}
        verify(set(d) == set(n) == expected and all(len(parts) == 3 for parts in n.values()),
               f"Cobertura de las fichas previas de {MODULES[m]}")
        outputs[f"DICCIONARIO-{m}.md"] = dictionary(m, sql, pg, sql_aud, pg_aud, inventory, d, marks)
        outputs[f"NORMALIZACION-{m}.md"] = normal_forms(m, sql, n)

    out_model = outputs["MODELO-ER.md"]
    verify(len(re.findall(r"(?m)^    [ABC]\d{2} [o|]{2}(?:--|\.\.)[o|{]{2} [ABC]\d{2} :", out_model))
           == len(references), "El diagrama omitió una FK")
    for prefix in MODULES:
        for part in ("DICCIONARIO", "NORMALIZACION"):
            ids = re.findall(r"(?m)^## ([ABC]\d{2}) ", outputs[f"{part}-{prefix}.md"])
            verify(ids == [ident for ident in inventory if ident.startswith(prefix)], "Fichas duplicadas o ausentes")
    outputs["COTEJO.md"] = (
        "# Cotejo estructural de los dos DDL\n\n"
        "El cotejo lee los scripts de creación y los contrasta con el inventario y las fichas previas. "
        "Los resultados describen la estructura declarada. La validación de ejecución está documentada "
        "en el [comparativo de gestores](../COMPARATIVO-SQLSERVER-POSTGRESQL.md).\n\n"
        + grid(["Comprobación", "Resultado"], [
            ("Tablas y PK", "150 tablas y 150 PK, con correspondencia exacta A01–C50 en ambos DDL"),
            ("Atributos", f'{counts["attrs"]:,} de negocio y {counts["audit"]:,} de auditoría. '
             f'{counts["attrs"]+counts["audit"]:,} columnas en cada motor'),
            ("Claves foráneas", f'700 FK en total, incluidas 450 de auditoría. Entre las 250 de negocio, {counts["optional"]} opcionales desde la hija. '
             f'{250-counts["optional"]} obligatorias. {counts["to_one"]} con máximo de una hija por padre'),
            ("Conectividad", f'Un componente con 150 nodos. {counts["cross"]} FK entre bloques'),
            ("Unicidad", f'{counts["idx"]} índices únicos adicionales a las PK. {counts["partial"]} filtrados'),
            ("CHECK de negocio", f'{counts["checks"]} predicados equivalentes y {counts["pg_checks"]-counts["checks"]} '
             "CHECK adicionales en PostgreSQL para los límites físicos de varbinary(512)"),
            ("Auditoría", "Seis campos almacenados y uno calculado por tabla. CHECK transversal en ambos DDL"),
            ("Catálogos simples", f'{len(simple)}/150 ({len(simple)/150:.2%}). ' + ", ".join(simple) +
             ". El conteo usa código más nombre o descripción, excluidos el identificador técnico y la auditoría"),
            ("Deslinde", "A01–A50, B01–B50 y C01–C50. Hay 50 asignaciones por integrante"),
        ]) + "\n\nLos tipos físicos se compararon por dominio previsto y nulabilidad. "
        "Las diferencias de colación, identidad y valores predeterminados se consignan en las fichas y en "
        "el informe comparativo. En particular, la equivalencia de comparaciones de texto con casos límite "
        "requiere ejecución en ambos motores.\n\n"
        "## Criterios de Fundamentos en la rúbrica integral\n\n"
        + grid(["Criterio", "Peso", "Evidencia"], [
            ("2.1 Modelo conceptual y lógico", "20 %", "[Modelo E-R y relaciones](MODELO-ER.md)"),
            ("2.2 Magnitud y normalización", "30 %",
             "[Memoria de normalización y fichas A01–C50](NORMALIZACION.md)"),
            ("2.3 Diccionario y autoría", "15 %",
             "Diccionarios [A](DICCIONARIO-A.md), [B](DICCIONARIO-B.md) y [C](DICCIONARIO-C.md). "
             "Deslinde nominal en la [memoria de Fundamentos](../SIGED-Fundamentos-de-Base-de-Datos.pdf)."),
            ("2.4 Implementación y álgebra", "35 %",
             "[DDL, DML y pruebas](../../base-datos/README.md), [diez consultas](../CONSULTAS-ALGEBRA-SIGED.md) "
             "y [comparación de gestores](../COMPARATIVO-SQLSERVER-POSTGRESQL.md)."),
        ]) + "\n\n[Rúbrica integral del TecNM, páginas 3 y 4](../rubrica/Rubrica-Integral-Proyecto-Integrador-TecNM.pdf).\n")
    OUT.mkdir(exist_ok=True)
    for name, contents in outputs.items():
        (OUT / name).write_text(contents, encoding="utf-8", newline="\n")
    print(f"150 tablas; 250 FK; {counts}; fichas generadas en {OUT}")


if __name__ == "__main__":
    main()
