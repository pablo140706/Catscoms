# Parte 2 · Creación, vistas, portabilidad y edición en lote (`portabilidad.md`)

Prácticas 9, 10, 11 y 12 · Bases de Datos · ESCOM-IPN · Equipo **Catscoms** · Proyecto propio: **Gestorix**

---

## Ejercicio 2.1 · La base desde cero (`recrear-base.sh`)

El script [`recrear-base.sh`](recrear-base.sh) ejecuta `DROP DATABASE IF EXISTS gestorix WITH (FORCE)` y `CREATE DATABASE gestorix` con codificación `UTF8` y configuración regional `C`, carga las 90 sesiones planas (`init/00-horario-plano.sql` y `init/01-horario-plano-datos.sql`), aplica en orden todas las migraciones numeradas (`001` a `006`) e imprime el conteo final por tabla.

### Salida real de la segunda corrida consecutiva

Guardada en [`evidencias/segunda-corrida-recrear-base.txt`](evidencias/segunda-corrida-recrear-base.txt):

```text
== Recreando base de datos 'gestorix' desde cero (2026-12-11 02:08:41 UTC) ==
DROP DATABASE
CREATE DATABASE
== Cargando esquema plano y datos iniciales ==
CREATE TABLE
INSERT 0 90
== Aplicando migracion 001-normalizar-horario-plano.sql ==
...
psql:/migraciones/001-normalizar-horario-plano.sql:181: NOTICE:  Sin pérdida: las 90 filas de horario_plano salen igual al reunir las tablas nuevas (faltan 0, sobran 0).
COMMIT
== Aplicando migracion 002-roles-y-vistas.sql ==
...
COMMIT
== Aplicando migracion 003-historico-lote.sql ==
...
COMMIT
== Aplicando migracion 004-rendimiento-100k.sql ==
...
INSERT 0 120000
CREATE INDEX
ANALYZE
COMMIT
== Aplicando migracion 005-disparadores-proyecto.sql ==
...
COMMIT
== Aplicando migracion 006-procedimientos-y-permisos.sql ==
...
COMMIT
== Conteo de renglones por tabla ==
          tabla          | filas  
-------------------------+--------
 carrera                 |      2
 periodo                 |      2
 materia                 |     12
 seriacion               |      3
 profesor                |     19
 bloque                  |      5
 oferta                  |     30
 sesion                  |     90
 cupo                    |     27
 cupo_historico          |      0
 auditoria_cupo          |      0
 registro_solicitud_100k | 120000
 antes.horario_plano     |     90

== Base recreada correctamente ==
```

*(Nota técnica: dado que los roles en PostgreSQL viven a nivel de clúster y sobreviven a `DROP DATABASE`, `002-roles-y-vistas.sql` los crea de forma idempotente y reinicia sus privilegios en cada corrida para que la segunda ejecución nunca falle.)*

---

## Ejercicio 2.2 · Tres vistas (`002-roles-y-vistas.sql` y `pruebas/00-vistas.sql`)

| Vista | Propósito | Tablas involucradas | ¿Actualizable (`information_schema.views`)? |
|---|---|---|---|
| `v_oferta_detalle` | **Reporte:** oculta la reunión de 6 tablas (`oferta`, `periodo`, `materia`, `carrera`, `profesor`, `cupo`) y expone la columna calculada `disponibles`. | 6 | `NO` (`JOIN` múltiple + expresión calculada) |
| `v_profesor_publico` | **Seguridad:** expone solo `id` y `nombre`, omitiendo `mp_calidad`, `mp_recomiendan` y `mp_dificultad`. | 1 (`profesor`) | `YES` (para dueño; `gestorix_consulta` solo tiene `SELECT`) |
| `v_cupo_matutino` | **Actualizable:** proyecta directamente `cupo` filtrada por turno matutino (`substr(grupo, 3, 1) = 'M'`) con `WITH CHECK OPTION`. | 1 (`cupo`) | `YES` (`is_updatable = YES`, `is_insertable_into = YES`) |

### Demostración de seguridad con el rol `gestorix_consulta`

Ejecutado en [`pruebas/00-vistas.sql`](pruebas/00-vistas.sql):

```text
SET ROLE gestorix_consulta;
SELECT COUNT(*) AS filas_v_profesor_publico FROM v_profesor_publico;
-- Resultado: 19

SELECT count(*) FROM profesor;
-- NOTICE: OK: gestorix_consulta bloqueado al intentar leer profesor (permission denied for table profesor).
```

### Por qué `v_cupo_matutino` admite `UPDATE`

PostgreSQL marca una vista como automáticamente actualizable cuando: (1) tiene exactamente una entrada en `FROM` (tabla base `cupo`), (2) no usa `DISTINCT`, `GROUP BY`, `HAVING`, `LIMIT`, funciones agregadas ni de ventana, y (3) incluye la clave primaria de la tabla subyacente (`periodo, grupo, materia`). Al probar `UPDATE v_cupo_matutino SET cupo = cupo + 1 WHERE periodo = '27/1' AND grupo = '1CM1' AND materia = 'C101';` dentro de transacción, devuelve `UPDATE 1` y actualiza `cupo` de `36` a `37`. `WITH CHECK OPTION` impide además modificar el grupo hacia un turno no matutino a través de la vista.

---

## Ejercicio 2.3 · Portabilidad a un segundo gestor (**MariaDB 11**)

Se portó el esquema normalizado completo de Gestorix (9 tablas) y 5 consultas representativas al motor **`mariadb:11`** en [`migraciones/portabilidad-mariadb.sql`](migraciones/portabilidad-mariadb.sql).

### Registro de cambios entre PostgreSQL 17 y MariaDB 11

| Elemento | PostgreSQL 17 | MariaDB 11 | Estándar ANSI vs. Extensión |
|---|---|---|---|
| Creación de BD | `CREATE DATABASE ... LC_COLLATE 'C' TEMPLATE template0;` | `CREATE DATABASE ... CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;` | Extensión específica de cada gestor |
| Llave sustituta autoincremental | `SERIAL PRIMARY KEY` | `INT AUTO_INCREMENT PRIMARY KEY` | Extensiones (ANSI estándar usa `GENERATED ALWAYS AS IDENTITY`) |
| Texto con índice `UNIQUE` | `nombre TEXT NOT NULL UNIQUE` | `nombre VARCHAR(120) NOT NULL UNIQUE` | En MariaDB/InnoDB una columna `TEXT` requiere longitud de prefijo para ser `UNIQUE` |
| Expresiones regulares en `CHECK` | `CHECK (codigo ~ '^[0-9]{2}/[12]$')` | `CHECK (codigo REGEXP '^[0-9]{2}/[12]$')` | Extensión de ambos gestores (operador regex distinto) |
| Columna generada | `GENERATED ALWAYS AS (substr(grupo, 3, 1)) STORED` | `GENERATED ALWAYS AS (SUBSTRING(grupo, 3, 1)) STORED` | Estándar SQL:2003 / SQL:2016 (`SUBSTRING` vs `substr`) |
| Concatenación de cadenas | `'C101' \|\| ' - ' \|\| 'ISC'` | `CONCAT('C101', ' - ', 'ISC')` | `\|\|` es estándar ANSI, pero en MariaDB sin `PIPES_AS_CONCAT` actúa como `OR` lógico |

### El peligro silencioso de `||` en MariaDB (comprobado en `mariadb:11`)

Al ejecutar la consulta de demostración **C3** en `mariadb:11` con su `sql_mode` por defecto:

```sql
SELECT CONCAT('C101', ' - ', 'ISC') AS con_concat,
       ('C101' || ' - ' || 'ISC') AS con_doble_pipe;
```

Resultado real en `mariadb:11`:

| con_concat | con_doble_pipe |
|---|---:|
| `C101 - ISC` | `0` |

No arroja ningún error de sintaxis: MariaDB evalúa `'C101' OR ' - ' OR 'ISC'` convirtiendo cada cadena no numérica a `0`, devolviendo `0`.

### Coincidencia de resultados en las 5 consultas portadas

| Consulta | Descripción | PostgreSQL 17 | MariaDB 11 | ¿Coincidió? |
|---|---|---:|---:|---|
| **C1** | Profesores con `mp_calidad IS NULL` | 1 fila (`ARREDONDO SANCHEZ ANA LAURA`) | 1 fila (`ARREDONDO SANCHEZ ANA LAURA`) | Sí |
| **C2** | Sobrecupo en `27/1` con `CONCAT` | 3 filas (`C202` +3, `C205` +1, `C206` +1) | 3 filas (`C202` +3, `C205` +1, `C206` +1) | Sí |
| **C3** | Contraste `CONCAT` vs `\|\|` | `C101 - ISC` | `con_concat = C101 - ISC`, `con_doble_pipe = 0` | Diferencia esperada documentada |
| **C4** | Agrupación con `HAVING COUNT(*) >= 2` | 4 grupos (`1CM1`, `2CM1`, `8BM1`, `8BM2`) | 4 grupos (`1CM1`, `2CM1`, `8BM1`, `8BM2`) | Sí |
| **C5** | División doble `NOT EXISTS` (1.er semestre en `27/1`) | 1 fila (`1CM1`) | 1 fila (`1CM1`) | Sí |

---

## Ejercicio 2.4 · Edición de valores en lote dentro de una transacción

En [`pruebas/02-edicion-lote.sql`](pruebas/02-edicion-lote.sql) se resuelve una situación real de cierre de periodo en Gestorix dentro de una única transacción `BEGIN ... COMMIT`:

1. **`INSERT ... SELECT`**: archiva en `cupo_historico` los 13 registros del periodo cerrado `26/2`.
2. **`UPDATE` con subconsulta (`EXISTS`)**: regulariza el cupo oficial en `27/1` para las 3 materias de `2CM1` que presentaban sobrecupo (`C202`, `C205`, `C206`), siempre que exista su oferta correspondiente.
3. **`DELETE` con subconsulta (`EXISTS`)**: elimina de la tabla operativa `cupo` los 13 registros de `26/2` cuya presencia en `cupo_historico` está confirmada.

### Conteos reales antes y después (sin pérdidas ni duplicados)

| Momento | `total_cupo` | `cupo` en `26/2` | `cupo` en `27/1` | `total_historico` | Total (`cupo + historico`) |
|---|---:|---:|---:|---:|---:|
| **ANTES** | 27 | 13 | 14 | 0 | **27** |
| **DESPUÉS** | 14 | 0 | 14 | 13 | **27** |

Salida verificada de PostgreSQL 17:
`NOTICE: OK lote: cupo=14 + historico=13 = 27 filas sin perdidas ni duplicados.`
