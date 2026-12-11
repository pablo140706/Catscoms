# Parte 1 · Cálculo relacional (`calculo.md`)

Prácticas 9, 10, 11 y 12 · Bases de Datos · ESCOM-IPN · Equipo **Catscoms** · Proyecto propio: **Gestorix**

Todas las consultas operan sobre el esquema normalizado de Gestorix (`relax/grupo.txt`, generado desde la base normalizada tras la migración `001`):

```text
carrera   (codigo, letra, nombre, carga_min_ua, carga_media_ua, carga_max_ua)
materia   (clave, carrera, nombre, tipo, semestre, creditos, ua)
seriacion (materia, requisito)
profesor  (id, nombre, mp_calidad, mp_recomiendan, mp_dificultad)
oferta    (id, periodo, grupo, materia, profesor, turno, edificio, salon)
cupo      (periodo, grupo, materia, cupo, inscritos)
```

> **Nota sobre duplicados (`SELECT DISTINCT`):** En cálculo relacional y álgebra relacional, el resultado es un conjunto matemático sin filas repetidas por definición. En SQL se incluye `DISTINCT` cuando corresponde para garantizar equivalencia de conjunto frente a la expresión TRC.

---

## Ejercicio 1.1 · Cinco consultas en cálculo relacional de tuplas (TRC)

Todas las expresiones son **seguras** (cada variable queda acotada a su relación mediante predicados como `materia(m)` u `oferta(o)`). En RelaX (pestaña **TRC**), dado que la versión de referencia no admite `forall`, la cuantificación universal ($\forall$) se escribe como $\neg\exists\dots\neg$ (`not exists ... not exists`).

### Consulta TRC-1 · Con $\exists$ (`EXISTS`)

- **Pregunta del dominio:** ¿Qué materias de 1.er semestre tienen al menos una oferta en el periodo `27/1` cuyo cupo esté exactamente lleno (`cupo = inscritos`)?
- **Expresión en cálculo de tuplas (RelaX TRC):**

```text
{ m.clave, m.nombre | materia(m) and m.semestre = 1 and exists o (oferta(o) and o.materia = m.clave and o.periodo = '27/1' and exists c (cupo(c) and c.periodo = o.periodo and c.grupo = o.grupo and c.materia = o.materia and c.cupo = c.inscritos)) }
```

- **Captura de RelaX:** ![TRC-1 en RelaX](evidencias/trc-01.png) (`evidencias/trc-01.png`)
- **SQL equivalente:**

```sql
SELECT DISTINCT m.clave, m.nombre
  FROM materia m
 WHERE m.semestre = 1
   AND EXISTS (
       SELECT 1
         FROM oferta o
        WHERE o.materia = m.clave
          AND o.periodo = '27/1'
          AND EXISTS (
              SELECT 1
                FROM cupo c
               WHERE c.periodo = o.periodo
                 AND c.grupo   = o.grupo
                 AND c.materia = o.materia
                 AND c.cupo    = c.inscritos
          )
   )
 ORDER BY m.clave;
```

- **Comprobación (RelaX TRC y PostgreSQL 17 — 5 filas idénticas):** RelaX (TRC) y PostgreSQL 17 devuelven exactamente las mismas 5 filas.

| clave | nombre |
|---|---|
| C101 | Fundamentos de programación |
| C102 | Matemáticas discretas |
| C103 | Cálculo |
| C104 | Análisis vectorial |
| C105 | Comunicación oral y escrita |

---

### Consulta TRC-2 · Con $\forall$ traducida a `NOT EXISTS` (pregunta con «todos»)

- **Pregunta del dominio:** ¿Qué grupos del periodo `27/1` ofrecen **todas** las materias de 2.º semestre?
- **Expresión en cálculo de tuplas (RelaX TRC, $\forall \equiv \neg\exists\dots\neg$):**

```text
{ o.grupo | oferta(o) and o.periodo = '27/1' and not exists m (materia(m) and m.semestre = 2 and not exists x (oferta(x) and x.periodo = '27/1' and x.grupo = o.grupo and x.materia = m.clave)) }
```

- **Captura de RelaX:** ![TRC-2 en RelaX](evidencias/trc-02.png) (`evidencias/trc-02.png`)
- **SQL equivalente:**

```sql
SELECT DISTINCT o.grupo
  FROM oferta o
 WHERE o.periodo = '27/1'
   AND NOT EXISTS (
       SELECT 1
         FROM materia m
        WHERE m.semestre = 2
          AND NOT EXISTS (
              SELECT 1
                FROM oferta x
               WHERE x.periodo = '27/1'
                 AND x.grupo   = o.grupo
                 AND x.materia = m.clave
          )
   )
 ORDER BY o.grupo;
```

- **Comprobación (RelaX TRC y PostgreSQL 17 — 1 fila idéntica):** RelaX (TRC) y PostgreSQL 17 devuelven exactamente la misma fila.

| grupo |
|---|
| 2CM1 |

*(En `27/1`, `2CM1` oferta las 6 materias `C201`–`C206` de 2.º semestre.)*

---

### Consulta TRC-3 · Con $\exists$ y filtro numérico (`mp_calidad >= 8.5`)

- **Pregunta del dominio:** ¿Qué profesores con calificación `>= 8.5` en MisProfesores imparten al menos una clase en `27/1`?
- **Expresión en cálculo de tuplas (RelaX TRC):**

```text
{ p.nombre, p.mp_calidad | profesor(p) and p.mp_calidad >= 8.5 and exists o (oferta(o) and o.profesor = p.id and o.periodo = '27/1') }
```

- **Captura de RelaX:** ![TRC-3 en RelaX](evidencias/trc-03.png) (`evidencias/trc-03.png`)
- **SQL equivalente:**

```sql
SELECT DISTINCT p.nombre, p.mp_calidad
  FROM profesor p
 WHERE p.mp_calidad >= 8.5
   AND EXISTS (
       SELECT 1
         FROM oferta o
        WHERE o.profesor = p.id
          AND o.periodo  = '27/1'
   )
 ORDER BY p.mp_calidad DESC, p.nombre;
```

- **Comprobación (RelaX TRC y PostgreSQL 17 — 2 filas idénticas):** RelaX (TRC) y PostgreSQL 17 devuelven exactamente las mismas 2 filas.

| nombre | mp_calidad |
|---|---:|
| SANCHEZ MORENO ADRIANA DE LA P | 9.4 |
| FLORES FUENTES NARIA ADRIANA | 9.2 |

*(El profesor `LEAL PACHECO CHRISTIAN RENE` tiene `8.7`, pero solo impartió en `26/2`.)*

---

### Consulta TRC-4 · Negación existencial ($\neg\exists$ / `NOT EXISTS`)

- **Pregunta del dominio:** ¿Qué materias del catálogo **no** son requisito previo de ninguna otra materia en `seriacion`?
- **Expresión en cálculo de tuplas (RelaX TRC):**

```text
{ m.clave, m.nombre | materia(m) and not exists s (seriacion(s) and s.requisito = m.clave) }
```

- **Captura de RelaX:** ![TRC-4 en RelaX](evidencias/trc-04.png) (`evidencias/trc-04.png`)
- **SQL equivalente:**

```sql
SELECT DISTINCT m.clave, m.nombre
  FROM materia m
 WHERE NOT EXISTS (
       SELECT 1
         FROM seriacion s
        WHERE s.requisito = m.clave
 )
 ORDER BY m.clave;
```

- **Comprobación (RelaX TRC y PostgreSQL 17 — 9 filas idénticas):** RelaX (TRC) y PostgreSQL 17 devuelven exactamente las mismas 9 filas.

| clave | nombre |
|---|---|
| B801 | Trabajo terminal II |
| C102 | Matemáticas discretas |
| C105 | Comunicación oral y escrita |
| C201 | Algoritmos y estructura de datos |
| C202 | Álgebra lineal |
| C203 | Cálculo aplicado |
| C204 | Mecánica y electromagnetismo |
| C205 | Ingeniería, ética y sociedad |
| C206 | Fundamentos económicos |

*(Quedan fuera `C101`, `C103` y `C104`, que sí figuran en `seriacion.requisito`.)*

---

### Consulta TRC-5 · Con $\exists$ sobre sobrecupo en `27/1`

- **Pregunta del dominio:** ¿Qué materias tienen al menos un grupo en sobrecupo (`inscritos > cupo`) durante `27/1`?
- **Expresión en cálculo de tuplas (RelaX TRC):**

```text
{ m.clave, m.nombre | materia(m) and exists c (cupo(c) and c.materia = m.clave and c.periodo = '27/1' and c.inscritos > c.cupo) }
```

- **Captura de RelaX:** ![TRC-5 en RelaX](evidencias/trc-05.png) (`evidencias/trc-05.png`)
- **SQL equivalente:**

```sql
SELECT DISTINCT m.clave, m.nombre
  FROM materia m
 WHERE EXISTS (
       SELECT 1
         FROM cupo c
        WHERE c.materia  = m.clave
          AND c.periodo  = '27/1'
          AND c.inscritos > c.cupo
 )
 ORDER BY m.clave;
```

- **Comprobación (RelaX TRC y PostgreSQL 17 — 3 filas idénticas sobre la base inicial antes del ajuste en lote):** RelaX (TRC) y PostgreSQL 17 devuelven exactamente las mismas 3 filas.

| clave | nombre |
|---|---|
| C202 | Álgebra lineal |
| C205 | Ingeniería, ética y sociedad |
| C206 | Fundamentos económicos |

---

## Ejercicio 1.2 · Cálculo relacional de dominios (DRC)

Tomamos la consulta **TRC-4** (*"¿Qué materias del catálogo no son requisito previo de ninguna otra materia?"*) y la expresamos en **cálculo relacional de dominios (DRC)**:

$$
\{\langle cl, nom \rangle \mid \exists ca, ti, sem, cr, ua \,(\text{materia}(cl, ca, nom, ti, sem, cr, ua) \land \neg\exists mat \,(\text{seriacion}(mat, cl)))\}
$$

### Comparación entre TRC y DRC

| Aspecto | Cálculo de Tuplas (TRC) | Cálculo de Dominios (DRC) |
|---|---|---|
| **Variables usadas** | Variables de **tupla** completas: `m` (sobre `materia`) y `s` (sobre `seriacion`). Se accede a atributos por nombre (`m.clave`, `s.requisito`). | Variables **escalares** (una por columna/dominio): `cl, ca, nom, ti, sem, cr, ua` para `materia`, y `mat` para `seriacion`, ligadas posicionalmente. |
| **Legibilidad** | **Más clara y mantenible:** no obliga a recordar el orden posicional de las 7 columnas de `materia` ni a inventar variables mudas (`ca, ti, sem, cr, ua`) que ni siquiera aparecen en el resultado. | Más verbosa en tablas anchas: si cambia el orden o se agrega una columna a `materia`, la fórmula posicional queda desalineada. |

---

## Ejercicio 1.3 · Una pregunta en tres lenguajes (División)

Tomamos la consulta de división de `practica6-8/consultas/13-division.sql`:

> **Pregunta:** ¿Qué grupos ofrecen en `27/1` **todas** las materias de 1.er semestre?

### 1. Álgebra relacional (lenguaje **procedimental**)

$$
\pi_{\text{grupo}, \text{materia}}\left(\sigma_{\text{periodo} = \text{'27/1'}}(\text{oferta})\right) \div \rho_{\text{materia} \leftarrow \text{clave}}\left(\pi_{\text{clave}}\left(\sigma_{\text{semestre} = 1}(\text{materia})\right)\right)
$$

### 2. Cálculo relacional de tuplas — TRC (lenguaje **declarativo**)

```text
{ o.grupo | oferta(o) and o.periodo = '27/1' and not exists m (materia(m) and m.semestre = 1 and not exists x (oferta(x) and x.periodo = '27/1' and x.grupo = o.grupo and x.materia = m.clave)) }
```

### 3. SQL (lenguaje **declarativo**, doble `NOT EXISTS`)

```sql
SELECT DISTINCT o.grupo
  FROM oferta o
 WHERE o.periodo = '27/1'
   AND NOT EXISTS (
         SELECT 1
           FROM materia m
          WHERE m.semestre = 1
            AND NOT EXISTS (
                  SELECT 1
                    FROM oferta x
                   WHERE x.periodo = '27/1'
                     AND x.grupo   = o.grupo
                     AND x.materia = m.clave
            )
   )
 ORDER BY o.grupo;
```

### Procedimental vs. declarativo y comprobación de igualdad

- **Cómo obtener el resultado (procedimental):** El **álgebra relacional** indica paso a paso *cómo* construir el resultado: primero filtra `oferta` por `periodo = '27/1'` y `materia` por `semestre = 1`, proyecta las columnas necesarias, renombra `clave` a `materia` y aplica la operación de división ($\div$).
- **Qué se quiere obtener (declarativo):** El **cálculo relacional (TRC)** y **SQL** describen *qué* propiedad debe cumplir cada fila resultante (*"grupos en `27/1` para los que no existe ninguna materia de 1.º que no ofrezcan"*), dejando al optimizador del gestor elegir el algoritmo físico de evaluación (hash join, anti-join, índice, etc.).
- **Captura de RelaX:** ![División TRC en RelaX](evidencias/trc-division.png) (`evidencias/trc-division.png`)
- **Comprobación (Álgebra relacional, RelaX TRC y PostgreSQL 17 — 1 fila idéntica):** Los tres lenguajes devuelven exactamente la misma fila (`1CM1`).

| grupo |
|---|
| 1CM1 |

*(En `27/1`, `1CM1` oferta `C101`–`C105` completas; `1CM8` solo oferta `C103`, por lo que queda descartado.)*