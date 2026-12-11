# Parte 4 · Disparadores (`disparadores.md`)

Prácticas 9, 10, 11 y 12 · Bases de Datos · ESCOM-IPN · Equipo **Catscoms**

---

## Ejercicio 4.1 · El dato derivado de la Práctica 5.1 (`universidad_avanzada`)

En una copia limpia de `universidad_avanzada` (`universidad_avanzada_copia`), ejecutando [`pruebas/01-triggers-universidad.sql`](pruebas/01-triggers-universidad.sql):

1. **Recálculo inicial coherente:** se actualizó `grupos.inscritos` (`UPDATE 24`) con el conteo real de `inscripciones` (`0` grupos descuadrados).
2. **Disparador `tg_mantener_inscritos_grupo`:** `AFTER INSERT OR DELETE OR UPDATE OF id_grupo ON inscripciones FOR EACH ROW` ejecutando `fn_mantener_inscritos_grupo()`.
   - *¿Por qué no bastan `CHECK`, `UNIQUE` o una FK?* Ninguna restricción declarativa puede incrementar o decrementar una columna agregada en la tabla padre `grupos` cuando cambia `inscripciones`.
3. **Pruebas verificadas (`0` descuadrados en cada paso):**
   - Alta de inscripción (`2024-001` en grupo `2`), cambio de grupo (`2 -> 3`) y baja (`DELETE` de grupo `3`): `NOTICE: OK operaciones (alta, cambio, baja): 0 grupos descuadrados.`
   - **Experimento d (borrado de estudiante `'2022-005'`, sin registros en `tutorias` que bloqueen por `RESTRICT`):**
     - Antes de borrar: grupo `20` = `2`, grupo `21` = `1`.
     - `DELETE FROM estudiantes WHERE matricula = '2022-005';` activa `ON DELETE CASCADE` hacia `inscripciones`.
     - Después de borrar: grupo `20` = `1`, grupo `21` = `0`.
     - `NOTICE: OK experimento d (ON DELETE CASCADE en PostgreSQL 17): 0 grupos descuadrados.`

### Comportamiento en PostgreSQL 17 vs. MySQL / MariaDB

- **PostgreSQL 17:** el borrado en cascada (`ON DELETE CASCADE`) **sí dispara** los triggers `AFTER DELETE` de la tabla hija (`inscripciones`), manteniendo `grupos.inscritos` exacto (`0` descuadrados).
- **MySQL / MariaDB:** las acciones referenciales en cascada ejecutadas por InnoDB **no activan triggers** sobre la tabla hija. En esos gestores, borrar el estudiante `'2022-005'` dejaría `grupos` `20` y `21` descuadrados; se resolvería encapsulando la baja del estudiante en un **procedimiento almacenado** que borre primero explícitamente sus filas de `inscripciones` (activando el trigger) antes de borrar al estudiante, o agregando un trigger `BEFORE DELETE ON estudiantes` que recalcule/descuente los grupos afectados antes de que InnoDB ejecute la cascada.

---

## Ejercicio 4.2 · Tres disparadores en Gestorix ([`005-disparadores-proyecto.sql`](migraciones/005-disparadores-proyecto.sql))

Todas las pruebas se ejecutan automáticamente en [`pruebas/04-triggers-proyecto.sql`](pruebas/04-triggers-proyecto.sql).

### 1. Trigger `BEFORE` de regla de negocio: `tg_seriacion_sin_ciclos`

- **Tabla y momento:** `BEFORE INSERT OR UPDATE ON seriacion FOR EACH ROW`.
- **Regla del dominio:** El mapa curricular de ESCOM es un grafo acíclico dirigido; ninguna materia puede requerir directa o transitivamente a una materia que ya depende de ella.
- **Por qué no bastan `CHECK` / `UNIQUE` / `FK`:** `CHECK (materia <> requisito)` solo bloquea auto-referencias de un salto, pero no puede recorrer múltiples filas de `seriacion` mediante CTE recursivo (`WITH RECURSIVE`) para detectar ciclos de longitud $\ge 2$ (`C101 -> C201` cuando ya existe `C201 -> C101`).
- **Prueba en que actúa (rechazo con mensaje claro):** `INSERT INTO seriacion VALUES ('C101', 'C201')` $\rightarrow$ `OK Trigger 1 (actua): ciclo rechazado -> Ciclo transitivo en seriacion: agregar (C101 -> C201) cierra un ciclo en el grafo de requisitos.`
- **Prueba en que NO debe actuar:** `INSERT INTO seriacion VALUES ('C206', 'C105')` $\rightarrow$ `INSERT 0 1` (se inserta normalmente y se revierte al finalizar la prueba).
- **Granularidad e impacto con 100,000 filas:** Es **`FOR EACH ROW`** porque inspecciona `(NEW.materia, NEW.requisito)` fila por fila. En una carga masiva de 100,000 aristas, ejecutaría 100,000 recorridos recursivos (costo $O(N \cdot d)$); en cargas iniciales masivas convendría deshabilitar el trigger temporalmente y validar ciclos con una sola consulta `WITH RECURSIVE` al final.

### 2. Trigger `AFTER` de auditoría: `tg_auditoria_cupo`

- **Tabla y momento:** `AFTER INSERT OR UPDATE OR DELETE ON cupo FOR EACH ROW`.
- **Regla del dominio:** Registrar en `auditoria_cupo` quién (`session_user` y rol activo), qué (`operacion`, valores `OLD`/`NEW` de `cupo` e `inscritos`) y cuándo (`now()`) modificó la disponibilidad oficial de un grupo.
- **Por qué no bastan `CHECK` / `UNIQUE` / `FK`:** Las restricciones declarativas validan o rechazan una operación sobre la fila actual; no pueden escribir filas históricas en otra tabla ni capturar `session_user`.
- **Prueba en que actúa:** `UPDATE cupo SET cupo = cupo + 1 WHERE ...` $\rightarrow$ `OK Trigger 2 (actua): auditoria_cupo registro las modificaciones.`
- **Prueba en que NO debe actuar:** `UPDATE cupo SET cupo = cupo WHERE periodo = '99/9'` (0 filas afectadas) $\rightarrow$ `OK Trigger 2 (no actua): 0 filas afectadas -> 0 registros en auditoria_cupo.`
- **Granularidad e impacto con 100,000 filas:** Es **`FOR EACH ROW`** para disponer de `OLD` y `NEW` por cada grupo/materia. Si una carga masiva modifica 100,000 filas de `cupo`, generará 100,000 `INSERT` adicionales en `auditoria_cupo` (duplicando el tráfico de escritura/WAL); para lotes masivos de archivo conviene usar `FOR EACH STATEMENT` con tablas de transición (`REFERENCING NEW TABLE`) o suspender auditoría de archivo.

### 3. Trigger `AFTER` de dato derivado: `tg_mantener_total_ofertas`

- **Tabla y momento:** `AFTER INSERT OR UPDATE OR DELETE ON oferta FOR EACH ROW`.
- **Regla del dominio:** Mantiene actualizado el contador derivado `profesor.total_ofertas` cuando se asignan, reasignan o eliminan ofertas académicas.
- **Justificación de guardarlo en lugar de calcularlo:** En listados frecuentes del directorio docente (como la consulta de perfil de profesor), leer `total_ofertas` evita hacer `COUNT(*)` con `LEFT JOIN` sobre `oferta` cada vez que se consulta un docente, manteniendo lectura $O(1)$.
- **Por qué no bastan `CHECK` / `UNIQUE` / `FK`:** Las restricciones declarativas no propagan conteos derivados hacia columnas de la tabla referenciada `profesor`.
- **Prueba en que actúa:** `INSERT` de oferta para profesor `1` sube `total_ofertas` de `1` a `2`; `DELETE` la devuelve a `1` (`OK Trigger 3 (actua): total_ofertas antes=1, tras INSERT=2, tras DELETE=1`).
- **Prueba en que NO debe actuar:** `UPDATE oferta SET salon = '206' WHERE id = 14` (sin cambio en `profesor`) conserva `total_ofertas = 3` sin tocar `profesor` (`OK Trigger 3 (no actua): actualizar salon conserva total_ofertas=3`).
- **Granularidad e impacto con 100,000 filas:** Es **`FOR EACH ROW`**. Si una carga masiva inserta 100,000 ofertas, dispararía 100,000 `UPDATE` individuales sobre `profesor` (generando contención de bloqueos de fila cuando muchos grupos pertenecen al mismo profesor y múltiples tuplas muertas por MVCC en PostgreSQL). Para cargas masivas conviene desactivar el trigger durante la carga y ejecutar al final un único `UPDATE profesor ... FROM (SELECT profesor, COUNT(*) ... GROUP BY profesor)`.
