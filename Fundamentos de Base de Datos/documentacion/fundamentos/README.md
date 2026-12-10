# Anexos de diseño de Fundamentos de Base de Datos

Estos anexos desarrollan las secciones 3.1 a 3.4 de la memoria técnica conforme al apartado 4.2 de la guía del proyecto integrador. Cubren el esquema A01–C50 de SQL Server y PostgreSQL.

| Entregable | Contenido |
|---|---|
| [Modelo E-R y transformación relacional](MODELO-ER.md) | Vista global, quince diagramas de diez tablas, especialización, esquema de las 150 relaciones y matriz de 250 FK de negocio y cardinalidades de las 450 FK de auditoría. |
| [Diccionario de Comercio](DICCIONARIO-A.md) | A01–A50, asignadas al integrante 1. |
| [Diccionario de Logística](DICCIONARIO-B.md) | B01–B50, asignadas al integrante 2. |
| [Diccionario de Administración](DICCIONARIO-C.md) | C01–C50, asignadas al integrante 3. |
| [Memoria de normalización](NORMALIZACION.md) | Método de 1FN a FNBC, descomposición sin pérdida, preservación de dependencias y redundancia controlada de auditoría. |
| [Fichas de normalización de Comercio](NORMALIZACION-A.md) | Dependencias, candidatas y análisis A01–A50. |
| [Fichas de normalización de Logística](NORMALIZACION-B.md) | Dependencias, candidatas y análisis B01–B50. |
| [Fichas de normalización de Administración](NORMALIZACION-C.md) | Dependencias, candidatas y análisis C01–C50. |
| [Cotejo estructural](COTEJO.md) | Cobertura comprobada, equivalencias físicas, grafo de FK y criterios de clasificación de catálogos. |

Los tres diccionarios formalizan el esquema vigente. Identifican los dominios, tipos y longitudes en ambos motores, nulabilidad, PK, candidatas globales, índices únicos por subconjunto, FK, cardinalidades y CHECK. La asignación de 50 tablas por persona conserva la matriz de deslinde y requiere la evidencia nominal de autoría para la entrega.

Los diagramas usan Mermaid y tienen una matriz textual equivalente para consultarlos en lectores que no rendericen esa notación. Los diccionarios enlazan las fichas de normalización y viceversa.

## Reproducción y fuentes

El [generador de anexos](../Generar-AnexosFbd.py) lee el inventario, los DDL y la documentación de negocio. Ejecuta las comprobaciones antes de escribir los anexos derivados. Se puede correr desde la raíz del proyecto con `python documentacion/Generar-AnexosFbd.py`.

[Guía del proyecto integrador](../rubrica/Proyecto-Integrador-V-Semestre-corregido.pdf) · [Rúbrica](../rubrica/Rubrica%20para%20Actividades.pdf) · [Memoria en PDF](../SIGED-Fundamentos-de-Base-de-Datos.pdf) · [Memoria editable](../SIGED-Fundamentos-de-Base-de-Datos.pdf)
