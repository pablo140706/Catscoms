# Parte 3.2 · Cuestionario 21 a 40 sobre `universidad_avanzada` (revisión 2027-1)

Prácticas 9, 10, 11 y 12 · Bases de Datos · ESCOM-IPN · Equipo **Catscoms**

Script ejecutable: [`cuestionario-21-40.sql`](cuestionario-21-40.sql)  
Base utilizada: `universidad_avanzada` cargada desde [`DDL_PostgreSQL.sql`](universidad/DDL_PostgreSQL.sql) y [`DML_ANSISQL.sql`](universidad/DML_ANSISQL.sql) (revisión 2027-1).

> En todas las preguntas de máximo (*«el más»* / *«la más»*: 26, 28, 30, 31, 32 y 40) se evitó `LIMIT 1` y se utilizó comparación contra `MAX(...)` para conservar todos los empates si existieran. En la pregunta 36 se empleó la columna oficial `grupos.inscritos`.

---

### 21. Lista el nombre completo de todos los profesores con su departamento
- **Resultado (15 filas):** `P001 Ana García Martínez` (`Ciencias de la Computación`), `P002 Luis Pérez Rodríguez` (`Ciencias de la Computación`), `P003 María López Fernández` (`Matemáticas`), `P004 Carlos Ruiz Sánchez` (`Ingeniería de Software`), `P005 Laura Gómez Torres` (`Ingeniería de Software`), `P006 Jorge Martín Díaz` (`Sistemas de Información`), `P007 Patricia Hernández Cruz` (`Inteligencia Artificial`), `P008 Roberto Silva Moreno` (`Ciencias de la Computación`), `P009 Carmen Vega Ramírez` (`Inteligencia Artificial`), `P010 Miguel Torres Castillo` (`Redes y Telecomunicaciones`), `P011 Elena Jiménez Ortiz` (`Redes y Telecomunicaciones`), `P012 Fernando Castro Mora` (`Seguridad Informática`), `P013 Isabel Ramos Vargas` (`Seguridad Informática`), `P014 Diego Flores Núñez` (`Matemáticas`), `P015 Sofía Mendoza Cruz` (`Sistemas de Información`).

### 22. ¿Cuántos estudiantes están inscritos en asignaturas del departamento `'Ciencias de la Computación'`?
- **Resultado:** `7` estudiantes distintos.

### 23. Muestra todas las asignaturas con sus prerequisitos (nombre de ambas)
- **Resultado (19 pares):**
  - `CS102` Estructuras de Datos $\leftarrow$ `CS101` Introducción a la Programación (obligatorio: `t`)
  - `CS201` Algoritmos Avanzados $\leftarrow$ `CS102` Estructuras de Datos (`t`)
  - `CS202` Bases de Datos $\leftarrow$ `CS102` Estructuras de Datos (`t`)
  - `CS301` Inteligencia Artificial $\leftarrow$ `CS201` Algoritmos Avanzados (`t`), `MA201` Álgebra Lineal (`t`)
  - `CS302` Aprendizaje Automático $\leftarrow$ `CS301` Inteligencia Artificial (`t`), `MA301` Matemáticas Discretas (`t`)
  - `CS401` Deep Learning $\leftarrow$ `CS302` Aprendizaje Automático (`t`)
  - `MA102` Cálculo II $\leftarrow$ `MA101` Cálculo I (`t`)
  - `MA201` Álgebra Lineal $\leftarrow$ `MA102` Cálculo II (`t`)
  - `MA301` Matemáticas Discretas $\leftarrow$ `MA201` Álgebra Lineal (`f`)
  - `NET301` Redes Avanzadas $\leftarrow$ `NET201` Redes de Computadoras (`t`)
  - `SE202` Ingeniería de Software II $\leftarrow$ `SE201` Ingeniería de Software I (`t`)
  - `SE301` Arquitectura de Software $\leftarrow$ `SE202` Ingeniería de Software II (`t`)
  - `SEC301` Criptografía $\leftarrow$ `MA301` Matemáticas Discretas (`t`), `SEC201` Fundamentos de Seguridad (`t`)
  - `SEC401` Ethical Hacking $\leftarrow$ `SEC301` Criptografía (`t`)
  - `SI301` Business Intelligence $\leftarrow$ `CS202` Bases de Datos (`t`), `SI201` Sistemas de Información (`t`)

### 24. ¿Cuántos profesores de categoría `'TIT'` imparten grupos en semestre `2024-1`?
- **Resultado:** `6` profesores distintos (`P001, P003, P005, P007, P010, P012`).

### 25. ¿Cuántos estudiantes tienen como tutor a un profesor del departamento `'Matemáticas'`?
- **Resultado:** `2` estudiantes (`2023-004` y `2023-005`, tutorados por `P003`).

### 26. ¿Cuál es el nombre del profesor con el salario más alto? *(con soporte a empates)*
- **Resultado (1 fila):** `Patricia Hernández Cruz` (`P007`, salario `$60,000.00`).

### 27. ¿Cuántos profesores ganan más que el salario promedio?
- **Resultado:** `6` profesores.

### 28. ¿Cuál es el nombre del estudiante con el promedio más alto? *(con soporte a empates)*
- **Resultado (1 fila):** `Carmen Flores Vega` (`2022-001`, promedio `9.50`).

### 29. ¿Cuántas asignaturas tienen más créditos totales (`teoría + práctica`) que el promedio?
- **Resultado:** `6` asignaturas.

### 30. ¿Qué departamento tiene el mayor presupuesto? *(con soporte a empates)*
- **Resultado (1 fila):** `Inteligencia Artificial` (`id_departamento = 5`, presupuesto `$600,000.00`).

### 31. ¿Qué departamento tiene más profesores? *(nombre y cantidad, con soporte a empates)*
- **Resultado (1 fila):** `Ciencias de la Computación` con `3` profesores (`P001, P002, P008`).

### 32. ¿Qué profesor imparte más grupos en semestre `2024-1`? *(nombre completo, con soporte a empates)*
- **Resultado (1 fila):** `Ana García Martínez` con `4` grupos (`CS101-A`, `CS102-A`, `CS102-B`, `CS202-A` tras la revisión 2027-1).

### 33. ¿Cuántos estudiantes tiene cada tutor? *(solo tutores con más de 2 estudiantes)*
- **Resultado (1 fila):** `Ana García Martínez` (`P001`) con `3` tutorados (`2023-001`, `2023-002`, `2021-003`).

### 34. ¿Cuál es el promedio de calificaciones finales de estudiantes aprobados?
- **Resultado:** `8.88`.

### 35. ¿Cuántas asignaturas hay por cada nivel?
- **Resultado (4 filas):**

| nivel | total_asignaturas |
|---|---:|
| Básico | 4 |
| Intermedio | 8 |
| Avanzado | 7 |
| Especialización | 2 |

### 36. ¿Cuántos grupos están al límite o sobrecupo (`inscritos >= cupo`)?
- **Resultado:** `2` grupos (`CS101-B`: 40/40 y `MA101-B`: 46/45, usando `grupos.inscritos` según la revisión 2027-1).

### 37. ¿Cuántas asignaturas NO tienen prerequisitos?
- **Resultado:** `6` asignaturas (`CS101`, `MA101`, `SE201`, `SI201`, `NET201`, `SEC201`).

### 38. ¿Cuántos profesores NO imparten grupos en el semestre `2024-1`?
- **Resultado:** `1` profesor (`P008 Roberto Silva Moreno`, tras la reasignación de `CS102-B` en la revisión 2027-1).

### 39. ¿Cuántos estudiantes tienen promedio superior al promedio general?
- **Resultado:** `8` estudiantes.

### 40. ¿Cuál es la asignatura más popular (más inscripciones) en semestre `2024-1`? *(con soporte a empates)*
- **Resultado (1 fila):** `CS102` (`Estructuras de Datos`) con `3` inscripciones registradas en la tabla `inscripciones`.
