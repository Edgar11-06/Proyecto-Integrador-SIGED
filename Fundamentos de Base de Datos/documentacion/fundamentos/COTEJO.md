# Cotejo estructural de los dos DDL

El cotejo lee los scripts de creación y los contrasta con el inventario y las fichas previas. Los resultados describen la estructura declarada. La validación de ejecución está documentada en el [comparativo de gestores](../COMPARATIVO-SQLSERVER-POSTGRESQL.md).

| Comprobación | Resultado |
| --- | --- |
| Tablas y PK | 150 tablas y 150 PK, con correspondencia exacta A01–C50 en ambos DDL |
| Atributos | 839 de negocio y 1,050 de auditoría. 1,889 columnas en cada motor |
| Claves foráneas | 700 FK en total, incluidas 450 de auditoría. Entre las 250 de negocio, 100 opcionales desde la hija. 150 obligatorias. 22 con máximo de una hija por padre |
| Conectividad | Un componente con 150 nodos. 48 FK entre bloques |
| Unicidad | 172 índices únicos adicionales a las PK. 40 filtrados |
| CHECK de negocio | 544 predicados equivalentes y 5 CHECK adicionales en PostgreSQL para los límites físicos de varbinary(512) |
| Auditoría | Seis campos almacenados y uno calculado por tabla. CHECK transversal en ambos DDL |
| Catálogos simples | 7/150 (4.67%). A04, A13, A15, A26, C02, C32, C33. El conteo usa código más nombre o descripción, excluidos el identificador técnico y la auditoría |
| Deslinde | A01–A50, B01–B50 y C01–C50. Hay 50 asignaciones por integrante |

Los tipos físicos se compararon por dominio previsto y nulabilidad. Las diferencias de colación, identidad y valores predeterminados se consignan en las fichas y en el informe comparativo. En particular, la equivalencia de comparaciones de texto con casos límite requiere ejecución en ambos motores.

## Criterios de Fundamentos en la rúbrica integral

| Criterio | Peso | Evidencia |
| --- | --- | --- |
| 2.1 Modelo conceptual y lógico | 20 % | [Modelo E-R y relaciones](MODELO-ER.md) |
| 2.2 Magnitud y normalización | 30 % | [Memoria de normalización y fichas A01–C50](NORMALIZACION.md) |
| 2.3 Diccionario y autoría | 15 % | Diccionarios [A](DICCIONARIO-A.md), [B](DICCIONARIO-B.md) y [C](DICCIONARIO-C.md). Deslinde nominal en la [memoria de Fundamentos](../SIGED-Fundamentos-de-Base-de-Datos.pdf). |
| 2.4 Implementación y álgebra | 35 % | [DDL, DML y pruebas](../../base-datos/README.md), [diez consultas](../CONSULTAS-ALGEBRA-SIGED.md) y [comparación de gestores](../COMPARATIVO-SQLSERVER-POSTGRESQL.md). |

[Rúbrica integral del TecNM, páginas 3 y 4](../rubrica/Rubrica-Integral-Proyecto-Integrador-TecNM.pdf).
