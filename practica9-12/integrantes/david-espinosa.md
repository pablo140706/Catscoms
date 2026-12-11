# Trabajo individual · Espinosa Gómez David Enrique

**Proyecto:** Gestorix · Prácticas 9, 10, 11 y 12 (Bases de Datos, ESCOM-IPN)

---

## Consulta 1 · Reunión y agregación por semestre

**Pregunta:** En `27/1`, ¿cuánto cupo, inscritos y lugares disponibles netos hay por cada semestre?

**Expresión en álgebra relacional:**
```text
γ materia.semestre; sum(cupo.cupo)→cupo_total, sum(cupo.inscritos)→inscritos_total (
  σ periodo = '27/1' (cupo) ⨝ cupo.materia = materia.clave materia
)
```

**SQL:** [`david-espinosa/01-promedio-disponibles-por-semestre.sql`](david-espinosa/01-promedio-disponibles-por-semestre.sql)

**Resultado real (3 filas):**

| semestre | cupo_total | inscritos_total | disponibles_netos |
|---:|---:|---:|---:|
| 1 | 220 | 220 | 0 |
| 2 | 216 | 218 | -2 |
| 8 | 72 | 42 | 30 |

---

## Consulta 2 · Subconsulta correlacionada (`EXISTS` y `NOT EXISTS`)

**Pregunta:** En `27/1`, ¿qué profesores asesoran Trabajo Terminal (`B801`) sin impartir ninguna materia de ISC?

**Expresión en cálculo de tuplas (TRC):**
```text
{ p.id, p.nombre | profesor(p)
  and exists o (oferta(o) and o.profesor = p.id and o.periodo = '27/1' and o.materia = 'B801')
  and not exists o2 (oferta(o2) and exists m2 (materia(m2) and o2.profesor = p.id
                     and o2.periodo = '27/1' and o2.materia = m2.clave and m2.carrera = 'ISC')) }
```

**SQL:** [`david-espinosa/02-correlacionada-profesores-solo-tt.sql`](david-espinosa/02-correlacionada-profesores-solo-tt.sql)

**Resultado real (4 filas):**

| id | nombre |
|---:|---|
| 1 | ALMAZAN FARFAN ROCIO |
| 3 | BAUTISTA ROSALES SANDRA IVETTE |
| 6 | DURÀN CAMARILLO EDMUNDO RENÈ |
| 7 | FIGUEROA DEL PRADO FELIPE DE JESUS |

*(La profesora `RESENDIZ MUÑOZ ROCIO` asesora `8BM1` pero queda excluida porque también da `C101` en ISC.)*

---

## Consulta 3 · Subconsulta escalar sobre dificultad

**Pregunta:** ¿Qué profesores que dieron clase en `26/2` superan el promedio general de dificultad en MisProfesores?

**Expresión en álgebra relacional (para dificultad promedio calculada):**
```text
π profesor.nombre, profesor.mp_dificultad, profesor.mp_calidad (
  σ profesor.mp_dificultad > prom_dif (profesor)
  ⨝ profesor.id = oferta.profesor σ periodo = '26/2' (oferta)
)
```

**SQL:** [`david-espinosa/03-subconsulta-escalar-dificultad.sql`](david-espinosa/03-subconsulta-escalar-dificultad.sql)

**Resultado real (6 filas):**

| nombre | mp_dificultad | mp_calidad |
|---|---:|---:|
| SALINAS HERNANDEZ ENCARNACION | 5.7 | 6.6 |
| REYES BERMEJO TLATOANI DE JESUS | 5.2 | 6.4 |
| RESENDIZ MUÑOZ ROCIO | 5.1 | 5.8 |
| HERRERA YAÑEZ CRISPIN | 4.1 | 5.9 |
| CASTILLO MARRUFO JUAN ANTONIO | 3.9 | 8.2 |
| VIVEROS VELA KARINA | 3.6 | 8.3 |

---

## Explicación de un disparador del equipo: `tg_mantener_total_ofertas` (`AFTER INSERT OR UPDATE OR DELETE`)

En la tabla `profesor` agregamos la columna derivada `total_ofertas` para consultar de inmediato cuántas ofertas históricas tiene asignadas cada docente sin tener que agrupar la tabla `oferta` cada vez que se muestra el directorio de profesores.

Las restricciones declarativas (`CHECK`, `UNIQUE`, `FK`) no pueden actualizar columnas de otra tabla cuando ocurre un `INSERT`, `UPDATE` o `DELETE` en `oferta`. Con el disparador **`tg_mantener_total_ofertas` (`AFTER ... FOR EACH ROW`)**, cada vez que se agrega una oferta se suma `1` al profesor correspondiente, si se elimina se resta `1` y si cambia de profesor en un `UPDATE` se resta al profesor anterior (`OLD.profesor`) y se suma al nuevo (`NEW.profesor`). Si solo cambia el salón o edificio, el disparador no toca el contador.
