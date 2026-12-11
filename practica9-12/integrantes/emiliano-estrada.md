# Trabajo individual · Estrada Sánchez Emiliano

**Proyecto:** Gestorix · Prácticas 9, 10, 11 y 12 (Bases de Datos, ESCOM-IPN)

---

## Consulta 1 · Agrupación con `HAVING` sobre sesiones

**Pregunta:** En `26/2`, ¿qué edificios concentran más de 10 sesiones semanales registradas?

**Expresión en álgebra relacional:**
```text
σ total_sesiones > 10 (
  γ oferta.edificio; count(*)→total_sesiones (
    σ periodo = '26/2' (oferta) ⨝ oferta.id = sesion.oferta sesion
  )
)
```

**SQL:** [`emiliano-estrada/01-agrupacion-edificios-26-2.sql`](emiliano-estrada/01-agrupacion-edificios-26-2.sql)

**Resultado real (1 fila):**

| edificio | total_sesiones |
|---|---:|
| 1 | 35 |

---

## Consulta 2 · Subconsulta correlacionada (máximo por semestre)

**Pregunta:** ¿Qué materias tienen la mayor cantidad de créditos dentro de su propio semestre?

**Expresión en cálculo de tuplas (TRC):**
```text
{ m.semestre, m.clave, m.nombre, m.creditos | materia(m)
  and not exists m2 (materia(m2) and m2.semestre = m.semestre and m2.creditos > m.creditos) }
```

**SQL:** [`emiliano-estrada/02-correlacionada-max-creditos-semestre.sql`](emiliano-estrada/02-correlacionada-max-creditos-semestre.sql)

**Resultado real (3 filas):**

| semestre | clave | nombre | creditos |
|---:|---|---|---:|
| 1 | C102 | Matemáticas discretas | 10.5 |
| 2 | C204 | Mecánica y electromagnetismo | 10.5 |
| 8 | B801 | Trabajo terminal II | 12.0 |

---

## Consulta 3 · Reunión externa (`LEFT JOIN` sobre bloques)

**Pregunta:** ¿Cuántas sesiones hay en cada bloque horario del catálogo durante `27/1`, incluyendo bloques sin uso?

**Expresión en álgebra relacional:**
```text
γ bloque.numero, bloque.inicio, bloque.fin; count(s.oferta)→sesiones_en_27_1 (
  bloque ⟕ bloque.numero = s.bloque (
    π sesion.oferta, sesion.bloque (sesion ⨝ sesion.oferta = oferta.id σ periodo = '27/1' (oferta))
  )
)
```

**SQL:** [`emiliano-estrada/03-externa-bloques-sin-uso-27-1.sql`](emiliano-estrada/03-externa-bloques-sin-uso-27-1.sql)

**Resultado real (5 filas):**

| numero | inicio | fin | sesiones_en_27_1 |
|---:|---|---|---:|
| 1 | 07:00:00 | 08:30:00 | 18 |
| 2 | 08:30:00 | 10:00:00 | 13 |
| 3 | 10:30:00 | 12:00:00 | 10 |
| 4 | 12:00:00 | 13:30:00 | 7 |
| 5 | 13:30:00 | 15:00:00 | 0 |

*(Con una reunión interna el bloque 5 de `13:30–15:00` desaparecería del resultado.)*

---

## Explicación de un disparador del equipo: `tg_auditoria_cupo` (`AFTER INSERT OR UPDATE OR DELETE`)

Cuando cambia el cupo o el número de inscritos de un grupo (por ejemplo, en ajustes de SAES o mediante el procedimiento `sp_actualizar_cupo_seguro`), sobrescribir la tabla `cupo` borra el valor anterior si no se guarda un historial.

Una restricción declarativa (`CHECK`, `UNIQUE` o clave foránea) solo sirve para aceptar o rechazar la operación actual, nunca para escribir un registro secundario en otra tabla. Por eso usamos el disparador **`tg_auditoria_cupo` (`AFTER ... FOR EACH ROW`)**: únicamente cuando la modificación sobre `cupo` ya pasó todas las restricciones, la función `fn_auditar_cupo()` inserta una fila en `auditoria_cupo` guardando qué operación ocurrió (`INSERT`, `UPDATE` o `DELETE`), los valores `OLD` y `NEW` de `cupo` e `inscritos`, el usuario real de sesión (`session_user`) y la marca de tiempo (`now()`).
