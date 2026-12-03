# Trabajo individual · Estrada Emiliano

Prácticas 6, 7 y 8 · Bases de Datos · ESCOM

Tres consultas propias sobre la base normalizada de Gestorix, que no repiten las del equipo
([`algebra.md`](../algebra.md)) ni las de otros integrantes: una con **reunión externa izquierda**,
una con **división** y una con **reunión theta y agrupación con suma (`sum`)**. El contenedor las
ejecuta automáticamente desde [`emiliano-estrada/`](emiliano-estrada/), y los resultados mostrados
corresponden a la muestra normalizada.

---

## Consulta 1 · Reunión externa izquierda + agrupación

**Pregunta:** ¿cuántas materias tienen como requisito a cada materia de 1.er semestre, contando también las que no son requisito de ninguna?

```
γ materia.clave, materia.nombre; count(seriacion.materia)→materias_que_la_piden (
  σ semestre = 1 (materia) ⟕ materia.clave = seriacion.requisito seriacion
)
```

📸 Captura de RelaX: ![Consulta 1 - Árbol RelaX](../evidencias/emiliano-1-1.jpg)
![Consulta 1 - Resultado RelaX](../evidencias/emiliano-1-2.png) · SQL: [`emiliano-estrada/01-externa-materias-dependientes.sql`](emiliano-estrada/01-externa-materias-dependientes.sql)

| clave | nombre | materias_que_la_piden |
|---|---|---|
| C101 | Fundamentos de programación | 1 |
| C102 | Matemáticas discretas | 0 |
| C103 | Cálculo | 1 |
| C104 | Análisis vectorial | 1 |
| C105 | Comunicación oral y escrita | 0 |

**Por qué externa:** si se usara una reunión normal (`⨝`), *Matemáticas discretas* (`C102`) y *Comunicación oral y escrita* (`C105`) desaparecerían del resultado porque ninguna materia de 2.º semestre las pide como requisito en la muestra. Con `⟕` se conservan con `null` en `seriacion.materia`, y `count(seriacion.materia)` devuelve `0` porque `count(atributo)` ignora los nulos.

---

## Consulta 2 · División

**Pregunta:** ¿qué profesores dan clase en 27/1 en **todos** los grupos que ofrecen materias de 1.er semestre?

```
π profesor.nombre (
  ρ id←profesor (
    π profesor, grupo (σ periodo = '27/1' (oferta))
    ÷
    π grupo (σ periodo = '27/1' (oferta) ⨝ oferta.materia = materia.clave σ semestre = 1 (materia))
  ) ⨝ profesor
)
```

📸 Captura de RelaX: ![Consulta 2 - Árbol RelaX](../evidencias/emiliano-2-1.jpg)
![Consulta 2 - Resultado RelaX](../evidencias/emiliano-2-2.png)· SQL: [`emiliano-estrada/02-division-profesores-grupos-primero.sql`](emiliano-estrada/02-division-profesores-grupos-primero.sql)

| nombre |
|---|
| FLORES FUENTES NARIA ADRIANA |

El divisor obtiene los grupos que en `27/1` ofrecen materias de 1.er semestre: `{1CM1, 1CM8}`. El dividendo tiene los pares `(profesor, grupo)` de `27/1`. La única profesora que aparece relacionada con ambos grupos es **FLORES FUENTES NARIA ADRIANA** (da Cálculo en `1CM1` y también en el grupo de recurse `1CM8`). En SQL la división se traduce con un doble `NOT EXISTS`.

---

## Consulta 3 · Reunión theta + agrupación con suma (`sum`)

**Pregunta:** en 27/1, ¿cuál es el cupo total y el total de inscritos acumulados por cada grupo de ISC?

```
γ cupo.grupo; sum(cupo.cupo)→cupo_total, sum(cupo.inscritos)→inscritos_total (
  σ periodo = '27/1' (cupo) ⨝ cupo.materia = materia.clave σ carrera = 'ISC' (materia)
)
```

📸 Captura de RelaX: ![Consulta 3 - Árbol RelaX](../evidencias/emiliano-3-1.jpg)
![Consulta 3 - Resultado RelaX](../evidencias/emiliano-3-2.png) · SQL: [`emiliano-estrada/03-agrupacion-cupo-isc.sql`](emiliano-estrada/03-agrupacion-cupo-isc.sql)

| grupo | cupo_total | inscritos_total |
|---|---|---|
| 1CM1 | 183 | 183 |
| 1CM8 | 37 | 37 |
| 2CM1 | 216 | 218 |

Primero se filtran ambas relaciones (`periodo = '27/1'` en `cupo` y `carrera = 'ISC'` en `materia`) para dejar fuera los grupos de Trabajo Terminal de IA (`8BM1` y `8BM2`). Después se reúnen por clave de materia y se agrupa por `grupo` sumando lugares e inscritos. Se aprecia que `1CM1` y `1CM8` están al 100 % de su capacidad, mientras que `2CM1` supera su cupo total (218 inscritos frente a 216 lugares) debido al sobrecupo de SAES en materias como Álgebra lineal, Ética y Fundamentos económicos.

---

## Una descomposición, con mis palabras: por qué `carrera` salió de `materia` (paso a 3FN)

En la tabla plana original (`horario_plano`), cada vez que aparecía una materia se guardaban también los datos completos de su carrera: el código (`ISC`), el nombre completo (`Ingeniería en Sistemas Computacionales`), su letra (`C`) y las cargas mínima, media y máxima en UA (`4, 7, 9`).

Cuando pasamos a 2FN, la materia salió a su propia tabla con llave `clave`, pero seguía arrastrando esos datos de la carrera. El problema ahí es una **dependencia transitiva**:

```
clave → carrera → carrera_nombre, letra, carga_min_ua, carga_media_ua, carga_max_ua
```

Es decir, las cargas en UA o el nombre de la carrera no dependen directamente de la materia (`C101` o `C203`), sino de la **carrera** a la que pertenece esa materia. Si se dejan pegados en `materia`, surgen anomalías claras:
- **Actualización:** si ESCOM cambia la carga máxima de ISC de 9 a 10 UA, habría que actualizar todas las materias de ISC; si se olvida una fila, la base se contradice.
- **Inserción:** no se podría registrar una carrera nueva en el sistema hasta que tuviera al menos una materia dada de alta.

Al llevarlo a **3FN**, sacamos los atributos de la carrera a su propia tabla y dejamos solo la llave foránea en `materia`:

```
carrera(codigo, letra, nombre, carga_min_ua, carga_media_ua, carga_max_ua)   llave: codigo (y letra UNIQUE)
materia(clave, carrera, nombre, tipo, semestre, creditos, ua)                llave: clave
```

Esta descomposición es **sin pérdida** porque el atributo común (`carrera` / `codigo`) es la llave primaria de la tabla `carrera`, y además **preserva todas las dependencias** porque cada una queda entera dentro de su respectiva tabla.