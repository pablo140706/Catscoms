# Trabajo individual · Mora Acosta Pablo (`pablo140706`)

**Proyecto:** Gestorix · Prácticas 9, 10, 11 y 12 (Bases de Datos, ESCOM-IPN)

---

## Consulta 1 · Diferencia de conjuntos (`EXCEPT`)

**Pregunta:** ¿Qué profesores impartieron en `27/1` que NO habían impartido en `26/2`?

**Expresión en cálculo de tuplas (TRC):**
```text
{ p.id, p.nombre | profesor(p) and exists o1 (oferta(o1) and o1.profesor = p.id and o1.periodo = '27/1')
                   and not exists o2 (oferta(o2) and o2.profesor = p.id and o2.periodo = '26/2') }
```

**SQL:** [`pablo-mora/01-diferencia-profesores-nuevos-27-1.sql`](pablo-mora/01-diferencia-profesores-nuevos-27-1.sql)

**Resultado real (7 filas):**

| id | nombre |
|---:|---|
| 1 | ALMAZAN FARFAN ROCIO |
| 3 | BAUTISTA ROSALES SANDRA IVETTE |
| 6 | DURÀN CAMARILLO EDMUNDO RENÈ |
| 7 | FIGUEROA DEL PRADO FELIPE DE JESUS |
| 8 | FLORES FUENTES NARIA ADRIANA |
| 14 | RODRIGUEZ VILLARREAL JOSE GREGORIO |
| 18 | VAZQUEZ GONZALEZ LEONOR |

---

## Consulta 2 · Subconsulta correlacionada (`EXISTS`)

**Pregunta:** ¿Qué carreras tienen al menos una oferta en `27/1` sin salón asignado?

**Expresión en cálculo de tuplas (TRC):**
```text
{ c.codigo, c.nombre | carrera(c) and exists m (materia(m) and m.carrera = c.codigo
                       and exists o (oferta(o) and o.materia = m.clave and o.periodo = '27/1' and o.salon = null)) }
```

**SQL:** [`pablo-mora/02-correlacionada-materias-sin-salon-27-1.sql`](pablo-mora/02-correlacionada-materias-sin-salon-27-1.sql)

**Resultado real (2 filas):**

| codigo | nombre |
|---|---|
| IA | Ingeniería en Inteligencia Artificial |
| ISC | Ingeniería en Sistemas Computacionales |

*(IA aparece por los grupos de Trabajo Terminal `8BM1`/`8BM2`, e ISC por el grupo de recurse `1CM8` de Cálculo.)*

---

## Consulta 3 · Función de ventana (`RANK()`)

**Pregunta:** En `27/1`, ¿cómo se ordenan por menor dificultad en MisProfesores los profesores de 1.er semestre?

**Expresión en álgebra relacional (base antes del ordenamiento):**
```text
π profesor.nombre, profesor.mp_dificultad, profesor.mp_calidad (
  profesor ⨝ profesor.id = oferta.profesor (
    σ periodo = '27/1' (oferta) ⨝ oferta.materia = materia.clave σ semestre = 1 (materia)
  )
)
```

**SQL:** [`pablo-mora/03-ventana-dificultad-profesor.sql`](pablo-mora/03-ventana-dificultad-profesor.sql)

**Resultado real (5 filas):**

| nombre | mp_dificultad | mp_calidad | pos_facilidad |
|---|---:|---:|---:|
| SANCHEZ MORENO ADRIANA DE LA P | 0.9 | 9.4 | 1 |
| VAZQUEZ GONZALEZ LEONOR | 3.3 | 8.0 | 2 |
| RODRIGUEZ VILLARREAL JOSE GREGORIO | 4.0 | 7.8 | 3 |
| FLORES FUENTES NARIA ADRIANA | 4.2 | 9.2 | 4 |
| RESENDIZ MUÑOZ ROCIO | 5.1 | 5.8 | 5 |

---

## Explicación de un disparador del equipo: `tg_seriacion_sin_ciclos` (`BEFORE INSERT OR UPDATE`)

En el mapa curricular de ESCOM, la tabla `seriacion(materia, requisito)` modela un grafo dirigido de dependencias: si `C201` requiere `C101`, no puede ocurrir que después `C101` requiera a `C201` ni directa ni indirectamente (`A -> B -> C -> A`).

Una restricción `CHECK (materia <> requisito)` solo evita ciclos de longitud 1 (una materia requiriéndose a sí misma), y ni `UNIQUE` ni una clave foránea pueden recorrer varios saltos en filas distintas de la misma tabla. Por eso implementamos `tg_seriacion_sin_ciclos` como un disparador **`BEFORE INSERT OR UPDATE FOR EACH ROW`**: antes de guardar la nueva arista `(NEW.materia, NEW.requisito)`, lanza una consulta recursiva (`WITH RECURSIVE cadena`) siguiendo la cadena de requisitos desde `NEW.requisito`. Si alcanza `NEW.materia`, aborta con `RAISE EXCEPTION` y ningún ciclo entra a la base de datos, sin importar qué script o aplicación inserte la fila.
