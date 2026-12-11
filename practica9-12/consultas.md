# Parte 3 · Consultas en SQL (`consultas.md`)

Prácticas 9, 10, 11 y 12 · Bases de Datos · ESCOM-IPN · Equipo **Catscoms**

---

## Cobertura del Ejercicio 3.1 (27 consultas reales sobre **Gestorix**)

| Tema | Requerido | Entregado | Archivos en [`consultas/`](consultas/) |
|---|---:|---:|---|
| Proyección, duplicados y orden (`DISTINCT`, `ORDER BY` multicolumna) | 2 | 2 | `01`, `02` |
| Condiciones (`LIKE`, `BETWEEN`, `IN`, `NULL`) | 3 | 3 | `03`, `04`, `05` |
| Funciones agregadas (`COUNT/SUM/AVG/MIN/MAX` y nulos) | 2 | 2 | `06`, `07` |
| Agrupación (`GROUP BY` + `HAVING` vs `WHERE`) | 3 | 3 | `08`, `09`, `10` |
| Reunión (interna, externa, self-join, 3+ tablas) | 4 | 4 | `11`, `12`, `13`, `14` |
| Operaciones de conjuntos (`UNION`, `EXCEPT`, `INTERSECT`) | 2 | 2 | `15`, `16` |
| Subconsultas en `WHERE` (escalar, `IN`, `ALL`/`ANY`) | 3 | 3 | `17`, `18`, `19` |
| Subconsultas en `FROM` (tablas derivadas) | 2 | 2 | `20`, `21` |
| Subconsultas correlacionadas (`EXISTS`, `NOT EXISTS`, «todos») | 3 | 3 | `22`, `23`, `24` |
| Consultas analíticas (`WITH` + 2 funciones de ventana) | 3 | 3 | `25`, `26`, `27` |
| **Total** | **27** | **27** | `01` a `27` |

*(Los resultados completos impresos por el contenedor se conservan también en [`evidencias/salida-del-contenedor.txt`](evidencias/salida-del-contenedor.txt).)*

---

## Ejercicio 3.1 · Las 27 consultas verificadas

### 01 · Proyección con `DISTINCT`
- **Pregunta:** ¿Qué combinaciones distintas de edificio y salón se utilizan en el periodo `27/1`?
- **Archivo:** [`consultas/01-proyeccion-distinct.sql`](consultas/01-proyeccion-distinct.sql)
- **Resultado (3 filas):** `(1, 007)`, `(1, 206)`, `(Sin edificio, Sin salon)`.
- **Verificación:** De las 17 ofertas de `27/1`, `1CM1` usa `1-206`, `2CM1` usa `1-007` y `1CM8`/`8BM1`/`8BM2` tienen `NULL` en ambos campos.

### 02 · Proyección con `ORDER BY` multicolumna
- **Pregunta:** ¿Qué profesores tienen evaluación en MisProfesores, ordenados por calidad descendente, dificultad ascendente y nombre?
- **Archivo:** [`consultas/02-proyeccion-orden-multicolumna.sql`](consultas/02-proyeccion-orden-multicolumna.sql)
- **Resultado (18 filas):** Encabeza `SANCHEZ MORENO ADRIANA DE LA P (9.4, dif 0.9)` y cierra `BAUTISTA ROSALES SANDRA IVETTE (4.9, dif 3.8)`; empate en `6.4` desempatado por dificultad (`DURÀN` 3.8 antes que `REYES` 5.2).
- **Verificación:** Los 19 profesores del catálogo menos `ARREDONDO SANCHEZ ANA LAURA` (`NULL`) dan exactamente 18 filas.

### 03 · Condición con `LIKE`
- **Pregunta:** ¿Qué materias contienen `"Cálculo"` o `"programación"` en su nombre y a qué semestre pertenecen?
- **Archivo:** [`consultas/03-condicion-like.sql`](consultas/03-condicion-like.sql)
- **Resultado (3 filas):** `C101 Fundamentos de programación` (sem. 1), `C103 Cálculo` (sem. 1), `C203 Cálculo aplicado` (sem. 2).
- **Verificación:** Revisión directa de las 12 filas de `materia` en `grupo.txt`; respeta sensibilidad a mayúsculas/minúsculas de `LIKE`.

### 04 · Condiciones con `BETWEEN` e `IN`
- **Pregunta:** ¿Qué ofertas en `27/1` corresponden a materias con `7.5` a `10.5` créditos cuya clave esté en `('C102','C202','C204')`?
- **Archivo:** [`consultas/04-condicion-between-in.sql`](consultas/04-condicion-between-in.sql)
- **Resultado (3 filas):** `1CM1 C102` (10.5 cr, `VAZQUEZ GONZALEZ LEONOR`), `2CM1 C202` (9.0 cr, `GUZMAN AGUILAR FLORENCIO`), `2CM1 C204` (10.5 cr, `SALINAS HERNANDEZ ENCARNACION`).
- **Verificación:** Las tres claves existen una sola vez en `27/1` y sus créditos caen en `[7.5, 10.5]`.

### 05 · Condiciones con manejo correcto de `NULL`
- **Pregunta:** ¿Qué ofertas del periodo `27/1` no tienen salón asignado (`IS NULL`) y cómo se muestran con `COALESCE`?
- **Archivo:** [`consultas/05-condicion-null.sql`](consultas/05-condicion-null.sql)
- **Resultado (6 filas):** oferta `19` (`1CM8 C103`) y ofertas `26`–`30` (`8BM1`/`8BM2` de `B801`), todas con `salon_mostrado = SIN ASIGNAR`.
- **Verificación:** Conteo directo en `01-horario-plano-datos.sql`; usar `salon = NULL` habría devuelto 0 filas porque toda comparación con `NULL` evalúa a `UNKNOWN`.

### 06 · Funciones agregadas y el efecto de `NULL`
- **Pregunta:** ¿Cuántos profesores hay en total frente a cuántos tienen calidad en MisProfesores, y cuál es su promedio real frente a tratar `NULL` como `0`?
- **Archivo:** [`consultas/06-agregada-nulos.sql`](consultas/06-agregada-nulos.sql)
- **Resultado (1 fila):** `total_profesores = 19`, `con_calidad_mp = 18`, `sin_calidad_mp = 1`, `promedio_ignora_null = 7.31`, `promedio_con_cero = 6.92`, `min_calidad = 4.9`, `max_calidad = 9.4`.
- **Verificación:** `AVG(col)` y `COUNT(col)` ignoran `NULL` (dividen entre 18), mientras `COALESCE(col, 0)` divide entre 19 y sesga el promedio a la baja.

### 07 · Funciones agregadas sobre cupos (`SUM`, `AVG`, `MIN`, `MAX`)
- **Pregunta:** ¿Cuál es el cupo total, el total de inscritos, el promedio, mínimo y máximo en el periodo `27/1`?
- **Archivo:** [`consultas/07-agregada-sum-cupos.sql`](consultas/07-agregada-sum-cupos.sql)
- **Resultado (1 fila):** `14` registros, `suma_cupo = 508`, `suma_inscritos = 480`, `balance_disponibles = 28`, `promedio_inscritos = 34.29`, `min_inscritos = 13` (`8BM2`), `max_inscritos = 39` (`2CM1 C202`).
- **Verificación:** Suma manual de los 14 renglones de `27/1` en `grupo.txt` (`183+37+216+72 = 508`; `183+37+218+42 = 480`).

### 08 · Agrupación (`GROUP BY` con `HAVING` vs `WHERE`)
- **Pregunta:** En `27/1` (filtro `WHERE` previo a agrupar), ¿qué materias tienen más de una oferta registrada (filtro `HAVING` posterior)?
- **Archivo:** [`consultas/08-agrupacion-having-vs-where.sql`](consultas/08-agrupacion-having-vs-where.sql)
- **Resultado (2 filas):** `B801 Trabajo terminal II` (`5` ofertas en `2` grupos) y `C103 Cálculo` (`2` ofertas en `2` grupos).
- **Verificación:** `WHERE` descarta las ofertas de `26/2` antes de contar; `HAVING` filtra los grupos ya agregados con `COUNT(*) > 1`.

### 09 · Agrupación con `HAVING` sobre sobrecupo
- **Pregunta:** ¿Qué grupos y periodos tienen un total acumulado de inscritos estrictamente mayor que su cupo total?
- **Archivo:** [`consultas/09-agrupacion-sobrecupo-grupo.sql`](consultas/09-agrupacion-sobrecupo-grupo.sql)
- **Resultado (1 fila):** `27/1`, `2CM1`, `cupo_total = 216`, `inscritos_total = 218`, `sobrecupo_neto = 2`.
- **Verificación:** En `26/2`, `2CM1` tiene `210 <= 216` y `1CM1` tiene `179 <= 180`; solo `27/1 2CM1` supera su cupo neto (`-3` en `C202`, `+3` en `C204`, `-1` en `C205`, `-1` en `C206`).

### 10 · Agrupación con `HAVING` sobre carga docente
- **Pregunta:** ¿Qué profesores tienen al menos 2 ofertas entre `26/2` y `27/1` y en cuántos periodos distintos aparecen?
- **Archivo:** [`consultas/10-agrupacion-profesor-carga.sql`](consultas/10-agrupacion-profesor-carga.sql)
- **Resultado (9 filas):** `GUZMAN` y `RESENDIZ` con 3 ofertas en 2 periodos; otros 6 profesores con 2 ofertas en 2 periodos; `FLORES FUENTES` con 2 ofertas en 1 periodo (`27/1`).
- **Verificación:** Suma de `total_ofertas` = 20 de esas 9 personas más 10 profesores con 1 oferta = 30 filas en `oferta`.

### 11 · Reunión interna (`INNER JOIN`)
- **Pregunta:** ¿Qué materias tienen un requisito de seriación y cuál es el nombre de ambas materias?
- **Archivo:** [`consultas/11-reunion-interna.sql`](consultas/11-reunion-interna.sql)
- **Resultado (3 filas):** `C201 <- C101`, `C202 <- C104`, `C203 <- C103`.
- **Verificación:** Coincide con las 3 filas exactas de la tabla `seriacion`.

### 12 · Reunión externa (`LEFT JOIN`) vs reunión interna
- **Pregunta:** ¿Todas las materias de ISC y su requisito previo (si lo tienen), mostrando las que una reunión interna perdería?
- **Archivo:** [`consultas/12-reunion-externa.sql`](consultas/12-reunion-externa.sql)
- **Resultado (11 filas):** Las 5 materias de 1.er semestre (`C101`–`C105`) y 3 materias de 2.º (`C204`–`C206`) aparecen con `requisito = null`; solo `C201`, `C202` y `C203` traen requisito.
- **Verificación:** **Una reunión interna (`INNER JOIN`) perdería 8 de las 11 materias de ISC** (`C101`–`C105` y `C204`–`C206`) al no tener coincidencia en `seriacion`.

### 13 · Reunión de una tabla consigo misma (*self-join*)
- **Pregunta:** ¿Qué pares distintos de profesores comparten exactamente el mismo periodo, grupo y materia (co-asesores)?
- **Archivo:** [`consultas/13-reunion-consigo-misma.sql`](consultas/13-reunion-consigo-misma.sql)
- **Resultado (4 filas):** 3 pares distintos en `27/1 8BM1 B801` (`DURÀN-FIGUEROA`, `DURÀN-RESENDIZ`, `FIGUEROA-RESENDIZ`) y 1 par en `27/1 8BM2 B801` (`ALMAZAN-BAUTISTA`).
- **Verificación:** Con 3 asesores en `8BM1` hay $\binom{3}{2}=3$ pares y con 2 en `8BM2` hay $\binom{2}{2}=1$ par; `o1.profesor < o2.profesor` evita pares duplicados y auto-emparejamientos.

### 14 · Reunión de tres o más tablas (6 tablas)
- **Pregunta:** ¿Cuál es el detalle completo (carrera, materia, profesor, cupo y disponibles) del grupo `2CM1` en el periodo `27/1`?
- **Archivo:** [`consultas/14-reunion-tres-o-mas.sql`](consultas/14-reunion-tres-o-mas.sql)
- **Resultado (6 filas):** `C201` a `C206` con `disponibles`: `0, -3, 0, +3, -1, -1`.
- **Verificación:** Coincide con las 6 materias del bloque `2CM1` de `27/1` en `01-horario-plano-datos.sql`.

### 15 · Operaciones de conjuntos (`UNION`)
- **Pregunta:** ¿Qué profesores imparten clase en `27/1` o tienen calidad `>= 9.0` en MisProfesores (sin duplicados)?
- **Archivo:** [`consultas/15-conjuntos-union.sql`](consultas/15-conjuntos-union.sql)
- **Resultado (15 filas):** Los 15 profesores activos en `27/1` (los 2 con calidad `>= 9.0`, `FLORES` y `SANCHEZ`, ya imparten en `27/1` y `UNION` elimina sus duplicados).
- **Verificación:** `19` totales menos los `4` que solo dieron en `26/2` = `15`.

### 16 · Operaciones de conjuntos (`EXCEPT` e `INTERSECT`)
- **Pregunta:** ¿Qué materias se ofertaron en `27/1` pero NO en `26/2` (`EXCEPT`) y cuáles se ofertaron en ambos (`INTERSECT`)?
- **Archivo:** [`consultas/16-conjuntos-except-intersect.sql`](consultas/16-conjuntos-except-intersect.sql)
- **Resultado (12 filas):** `11` materias de ISC en `INTERSECT` y `1` materia de IA (`B801`) en `EXCEPT`.
- **Verificación:** `11 + 1 = 12`, exactamente el catálogo completo de `materia`.

### 17 · Subconsulta en `WHERE` (escalar de una sola fila)
- **Pregunta:** ¿Qué profesores superan el promedio general de calidad en MisProfesores?
- **Archivo:** [`consultas/17-subconsulta-where-escalar.sql`](consultas/17-subconsulta-where-escalar.sql)
- **Resultado (8 filas):** De `SANCHEZ MORENO` (`9.4`) hasta `RODRIGUEZ VILLARREAL` (`7.8`).
- **Verificación:** El promedio real de la consulta 06 es `7.31`; el siguiente profesor por debajo tiene `7.2` (`TECLA`).

### 18 · Subconsulta en `WHERE` (`IN` con varias filas)
- **Pregunta:** ¿Qué materias funcionan como requisito previo de alguna otra materia según `seriacion`?
- **Archivo:** [`consultas/18-subconsulta-where-in.sql`](consultas/18-subconsulta-where-in.sql)
- **Resultado (3 filas):** `C101`, `C103`, `C104`.
- **Verificación:** Son los 3 valores distintos de `seriacion.requisito`.

### 19 · Subconsulta en `WHERE` (`ALL` con varias filas)
- **Pregunta:** ¿Qué registros de cupo en `27/1` tienen más inscritos que **todos** los grupos de Trabajo Terminal II (`B801`)?
- **Archivo:** [`consultas/19-subconsulta-where-all-any.sql`](consultas/19-subconsulta-where-all-any.sql)
- **Resultado (12 filas):** Los 12 registros de ISC en `27/1` (mínimo `33` en `2CM1 C204`, todos mayores que `MAX(29, 13) = 29` de `B801`).
- **Verificación:** Los 14 registros de `27/1` menos los 2 de `B801` = 12 filas.

### 20 · Subconsulta en `FROM` (tabla derivada: máximo por periodo)
- **Pregunta:** En cada periodo, ¿cuál es el grupo con mayor suma total de inscritos acumulados?
- **Archivo:** [`consultas/20-subconsulta-from-resumen-grupo.sql`](consultas/20-subconsulta-from-resumen-grupo.sql)
- **Resultado (2 filas):** `26/2 -> 2CM1 (210)` y `27/1 -> 2CM1 (218)`.
- **Verificación:** En ambos periodos `2CM1` tiene 6 materias frente a 5 de `1CM1` y 1 de `1CM8`/`8BM1`/`8BM2`.

### 21 · Subconsulta en `FROM` (tabla derivada: brecha contra promedio de grupo)
- **Pregunta:** En `27/1`, ¿cuánto difiere la calidad de cada profesor respecto al promedio de calidad de su propio grupo?
- **Archivo:** [`consultas/21-subconsulta-from-brecha-mp.sql`](consultas/21-subconsulta-from-brecha-mp.sql)
- **Resultado (17 filas):** Por ejemplo en `1CM1` (promedio `8.04`), `SANCHEZ MORENO` (`+1.36`) frente a `RESENDIZ MUÑOZ` (`-2.24`); `ARREDONDO` queda con `dif_vs_grupo = null` por no tener calificación.
- **Verificación:** Las sumas de diferencias por grupo respecto a su promedio valen `0.00`.

### 22 · Subconsulta correlacionada (`EXISTS`)
- **Pregunta:** ¿Qué materias del periodo `27/1` tienen al menos una sesión programada los lunes (`dia = 1`) en el bloque 1?
- **Archivo:** [`consultas/22-correlacionada-exists.sql`](consultas/22-correlacionada-exists.sql)
- **Resultado (4 filas):** `B801`, `C103`, `C104`, `C201`.
- **Verificación:** Verificado en `01-horario-plano-datos.sql` líneas 56 (`C104`), 62 (`C103`), 65 (`C201`) y 88 (`B801`).

### 23 · Subconsulta correlacionada (`NOT EXISTS`)
- **Pregunta:** ¿Qué profesores del catálogo NO tienen ninguna oferta asignada en el periodo `27/1`?
- **Archivo:** [`consultas/23-correlacionada-not-exists.sql`](consultas/23-correlacionada-not-exists.sql)
- **Resultado (4 filas):** `DORANTES VILLA CLAUDIA JISELA`, `HERRERA YAÑEZ CRISPIN`, `LEAL PACHECO CHRISTIAN RENE`, `REYES BERMEJO TLATOANI DE JESUS`.
- **Verificación:** Complemento exacto de los 15 profesores activos en `27/1` (`15 + 4 = 19`).

### 24 · Subconsulta correlacionada (pregunta con «todos» mediante doble `NOT EXISTS`)
- **Pregunta:** ¿Qué periodos tienen oferta académica registrada para **todas** las carreras del catálogo?
- **Archivo:** [`consultas/24-correlacionada-todos.sql`](consultas/24-correlacionada-todos.sql)
- **Resultado (1 fila):** `27/1` (`2026-08-24` a `2026-12-18`).
- **Verificación:** En `26/2` solo existe oferta de `ISC` (falta `IA`), mientras en `27/1` hay oferta de `ISC` e `IA`.

### 25 · Consulta analítica con expresión `WITH` (CTE)
- **Pregunta:** Usando CTE, ¿cuál es el porcentaje de ocupación de cada grupo en `27/1` comparado con el promedio del periodo?
- **Archivo:** [`consultas/25-analitica-cte-with.sql`](consultas/25-analitica-cte-with.sql)
- **Resultado (5 filas):** `2CM1` `100.93%` (`+17.41` sobre el promedio de `83.52%`), `1CM1` y `1CM8` `100.00%`, `8BM1` `80.56%`, `8BM2` `36.11%`.
- **Verificación:** Promedio aritmético de `(100.93 + 100 + 100 + 80.56 + 36.11) / 5 = 83.52%`.

### 26 · Consulta analítica con función de ventana (`DENSE_RANK()`)
- **Pregunta:** En `27/1`, ¿cómo se clasifican los profesores por calidad de MisProfesores dentro de cada grupo?
- **Archivo:** [`consultas/26-analitica-ventana-ranking.sql`](consultas/26-analitica-ventana-ranking.sql)
- **Resultado (17 filas):** Rankea sin huecos dentro de `1CM1` (1–5), `1CM8` (1), `2CM1` (1–6 con `NULL` al final), `8BM1` (1–3) y `8BM2` (1–2).
- **Verificación:** Las 17 ofertas de `27/1` conservadas íntegramente con `NULLS LAST`.

### 27 · Consulta analítica con funciones de ventana (`SUM(...) OVER`)
- **Pregunta:** En `27/1`, ¿cuál es el acumulado de inscritos por grupo y el porcentaje que aporta cada materia al total de su grupo?
- **Archivo:** [`consultas/27-analitica-ventana-acumulado.sql`](consultas/27-analitica-ventana-acumulado.sql)
- **Resultado (14 filas):** Muestra `total_inscritos_grupo` (`183` en `1CM1`, `37` en `1CM8`, `218` en `2CM1`, `29` en `8BM1`, `13` en `8BM2`), acumulado creciente y porcentaje de aporte.
- **Verificación:** El último valor de `acumulado_inscritos` de cada grupo iguala a `total_inscritos_grupo` y los porcentajes suman `100%`.

---

## Ejercicio 3.4 · Consultas analíticas sobre el almacén asignado (`Seismic-Data-Visualization-System`, base `datawarehouse`)

Script ejecutable: [`consultas-sismos.sql`](consultas-sismos.sql)  
Salida verificada contra el contenedor `seismic-data-visualization-system-db-1`: [`evidencias/salida-sismos.txt`](evidencias/salida-sismos.txt)

### Consulta S1 · Dimensión Zona (`dim_zonas`): frecuencia, impacto y ranking nacional

Agrupa `fact_impacto_sismos_imputed` con `dim_zonas` y `dim_sismos` usando `DENSE_RANK() OVER (ORDER BY COUNT(*) DESC)` y `SUM(COUNT(*)) OVER ()`:

| entidad | población censo (`dim_zonas`) | sismos en hechos | mag. prom | mag. máx | suma `poblacion_afectada` (tablero) | impacto económico total | ranking | % nacional |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| Oaxaca | 4,132,148 | 112,905 | 3.62 | 7.8 | 466,540,169,940 | 150,503,611,696.99 | 1 | 57.44% |
| Guerrero | 3,540,685 | 50,596 | 3.58 | 7.8 | 179,144,498,260 | 42,775,203,646.44 | 2 | 25.74% |
| Jalisco | 8,348,151 | 11,101 | 3.57 | 8.2 | 92,672,824,251 | 120,498,284,174.78 | 3 | 5.65% |
| Colima | 731,391 | 9,244 | 3.44 | 8.0 | 6,760,978,404 | 5,520,700,977.46 | 4 | 4.70% |
| Baja California Sur | 798,447 | 4,642 | 3.81 | 7.1 | 3,706,390,974 | 3,931,605,885.33 | 5 | 2.36% |

*(Oaxaca y Guerrero concentran juntos **83.18%** de los 196,576 sismos imputados.)*

### Consulta S2 · Dimensión Tiempo (`dim_tiempo`, 2015–2025): acumulado móvil y variación interanual (`LAG`)

| año | total sismos | $M \ge 5.0$ | mag. máx | impacto anual | acumulado 2015–2025 | variación vs año anterior |
|---:|---:|---:|---:|---:|---:|---:|
| 2015 | 6,546 | 17 | 6.6 | 10,241,340,256.44 | 6,546 | — |
| 2016 | 10,848 | 22 | 6.6 | 19,226,925,541.16 | 17,394 | +4,302 |
| 2017 | 18,595 | 47 | 7.1 | 29,927,257,789.77 | 35,989 | +7,747 |
| 2018 | 25,250 | 32 | 7.2 | 39,801,786,493.07 | 61,239 | +6,655 |
| 2019 | 20,505 | 23 | 5.8 | 33,087,796,679.93 | 81,744 | -4,745 |
| 2020 | 20,647 | 21 | 7.4 | 38,507,304,446.48 | 102,391 | +142 |
| 2021 | 19,991 | 21 | 7.1 | 43,793,413,606.07 | 122,382 | -656 |
| 2022 | 18,540 | 19 | 6.3 | 39,263,046,698.73 | 140,922 | -1,451 |
| 2023 | 14,162 | 15 | 6.4 | 27,980,037,572.22 | 155,084 | -4,378 |
| 2024 | 8,908 | 10 | 5.6 | 18,975,833,747.32 | 163,992 | -5,254 |
| 2025 | 25 | 0 | 3.8 | 39,202,964.09 | 164,017 | -8,883 |

### Consulta S3 · Dimensión Economía (`dim_economia`): ranking de impacto y Pareto acumulado

| posición | entidad | producción bruta INEGI | sismos | impacto acumulado | z-score prom. | acumulado Pareto |
|---:|---|---:|---:|---:|---:|---:|
| 1 | Oaxaca | 1,333,011.04 | 112,905 | 150,503,611,697.07 | -0.0325 | 150,503,611,697.07 |
| 2 | Jalisco | 10,854,723.37 | 11,101 | 120,498,284,174.78 | 3.5328 | 271,001,895,871.85 |
| 3 | Guerrero | 845,426.59 | 50,596 | 42,775,203,646.45 | -0.3481 | 313,777,099,518.29 |
| 4 | Sonora | 4,086,788.04 | 2,651 | 10,834,075,104.64 | 0.1466 | 324,611,174,622.94 |
| 5 | Puebla | 5,256,714.70 | 1,443 | 7,585,439,317.87 | 1.6894 | 332,196,613,940.81 |

### Comparación con lo que reportan el tablero (`Seismic-Data-Visualization-System`) y el artículo (`Seismic_Data_Geosciences`) y explicación de diferencias

1. **Diferencia entre catálogo (`319,592`) y tabla de hechos (`196,576`):** La consulta de control en `datawarehouse` comprobó que **`123,016` sismos de `dim_sismos` no tienen fila en `fact_impacto_sismos_imputed`** (por ejemplo, epicentros marinos o entidades sin mapeo a `dim_zonas`/`dim_economia`). Los tableros `datos_sismicos.php` y `std.php` hacen `INNER JOIN` contra la tabla de hechos, por lo que silenciosamente dejan fuera el 38.5% del catálogo histórico del SSN.
2. **Sobreconteo de `poblacion_afectada` en el tablero:** En `datos_sismicos.php` (`getPopulationData`) y `std.php`, el sistema ejecuta `SUM(f.poblacion_afectada)`. Como cada fila de `fact_impacto_sismos_imputed` repite la población estatal (`pobtot`), sumar sobre Oaxaca da **`466,540,169,940`** (466 mil millones, ~112,905 veces su población real de `4,132,148`), mientras `std2.php` lee `dim_zonas.pobtot` directamente.
3. **Bug de clave en `sismo.php` y `sismos.php`:** Esas dos pantallas unen directamente `dim_sismos ds JOIN dim_tiempo dt ON ds.id_sismo = dt.id_tiempo` sin pasar por la tabla de hechos; funciona solo porque ambos catálogos comparten secuencia 1..319,592, pero rompe el modelo estrella dimensional.
4. **Contraste con el artículo del 2.º parcial (`Seismic_Data_Geosciences`):** El artículo en revisión (*Computers & Geosciences*) trabaja con **287,936 registros** de cuatro catálogos de Norteamérica (USGS, NRCan y SSN, 170,880 registros del SSN con $M \ge 3.5$) y no estima daños económicos ni población afectada; en cambio `datawarehouse` (`Seismic-Data-Visualization-System`, artículo *AZCATL* 2026) contiene 319,592 registros SSN (1900–2025, con corte parcial de 25 registros en 2025) cruzados con variables socioeconómicas del INEGI, y además muestra que Jalisco ocupa el 2.º lugar en impacto económico (`120.50 mil M`, z-score `+3.5328`) pese a ser 3.º en frecuencia (`11,101` sismos), por el peso de su producción bruta (`10.85 M`).
