# Parte 3.3 · Rendimiento con 120,000 renglones e índices (`rendimiento.md`)

Prácticas 9, 10, 11 y 12 · Bases de Datos · ESCOM-IPN · Equipo **Catscoms** · Proyecto propio: **Gestorix**

En [`migraciones/004-rendimiento-100k.sql`](migraciones/004-rendimiento-100k.sql) se creó la tabla `registro_solicitud_100k` con **120,000 filas** de solicitudes de inscripción de Gestorix (`periodo`, `materia`, `grupo`, `boleta`, `estado`, `fecha_solicitud`). Todas las mediciones siguientes se obtuvieron ejecutando [`pruebas/03-rendimiento.sql`](pruebas/03-rendimiento.sql) en PostgreSQL 17 dentro del contenedor.

Consulta bajo prueba:

```sql
SELECT id, boleta, grupo, fecha_solicitud
  FROM registro_solicitud_100k
 WHERE periodo = '27/1'
   AND materia = 'C202'
   AND estado  = 'RECHAZADA';
```

---

## 1. Plan de ejecución ANTES de crear el índice (`EXPLAIN (ANALYZE, BUFFERS)`)

```text
Seq Scan on registro_solicitud_100k  (cost=0.00..3338.00 rows=424 width=32) (actual time=0.025..13.150 rows=421 loops=1)
  Filter: (((periodo)::text = '27/1'::text) AND ((materia)::text = 'C202'::text) AND ((estado)::text = 'RECHAZADA'::text))
  Rows Removed by Filter: 119579
  Buffers: shared hit=1238
Planning:
  Buffers: shared hit=32
Planning Time: 0.291 ms
Execution Time: 13.197 ms
```

- Lee las 120,000 filas (`1,238` páginas en memoria), descarta `119,579` y entrega `421` filas en **13.197 ms**.

---

## 2. Plan de ejecución DESPUÉS de `CREATE INDEX` + `ANALYZE`

```sql
CREATE INDEX idx_reg_sol_filtro
    ON registro_solicitud_100k (periodo, materia, estado);
ANALYZE registro_solicitud_100k;
```

```text
Bitmap Heap Scan on registro_solicitud_100k  (cost=9.72..910.85 rows=426 width=32) (actual time=0.116..0.627 rows=421 loops=1)
  Recheck Cond: (((periodo)::text = '27/1'::text) AND ((materia)::text = 'C202'::text) AND ((estado)::text = 'RECHAZADA'::text))
  Heap Blocks: exact=421
  Buffers: shared hit=421 read=3
  ->  Bitmap Index Scan on idx_reg_sol_filtro  (cost=0.00..9.62 rows=426 width=0) (actual time=0.054..0.055 rows=421 loops=1)
        Index Cond: (((periodo)::text = '27/1'::text) AND ((materia)::text = 'C202'::text) AND ((estado)::text = 'RECHAZADA'::text))
        Buffers: shared read=3
Planning:
  Buffers: shared hit=32 read=1
Planning Time: 0.227 ms
Execution Time: 0.661 ms
```

---

## 3. Qué operador cambió y cuántas veces mejoró el tiempo

- **Cambio de operador:** pasó de **`Seq Scan`** (recorrido completo de la tabla) a **`Bitmap Index Scan` + `Bitmap Heap Scan`** sobre `idx_reg_sol_filtro`, reduciendo las páginas leídas de `1,238` a `424` (`421` de heap + `3` de índice).
- **Factor de mejora:** $\frac{13.197\text{ ms}}{0.661\text{ ms}} \approx \mathbf{19.97\times}$ más rápida la ejecución.

---

## 4. Consulta que NO aprovecha ese índice y por qué

```sql
EXPLAIN (ANALYZE, BUFFERS)
SELECT COUNT(*)
  FROM registro_solicitud_100k
 WHERE boleta LIKE '%042%';
```

Plan obtenido:

```text
Aggregate  (cost=2841.03..2841.04 rows=1 width=8) (actual time=16.060..16.061 rows=1 loops=1)
  Buffers: shared hit=1341
  ->  Seq Scan on registro_solicitud_100k  (cost=0.00..2841.00 rows=12 width=0) (actual time=0.015..16.009 rows=256 loops=1)
        Filter: (boleta ~~ '%042%'::text)
        Rows Removed by Filter: 119744
        Buffers: shared hit=1341
Planning Time: 0.108 ms
Execution Time: 16.081 ms
```

**Por qué:** primero, `boleta` no forma parte de las columnas de `idx_reg_sol_filtro (periodo, materia, estado)`; segundo, aun si existiera un índice B-tree sobre `boleta`, un patrón con comodín inicial (`'%042%'`) impide acotar un rango ordenado desde el inicio de la cadena, obligando a un `Seq Scan`.

---

## 5. El costo: espacio en disco y penalización en `INSERT` masivo

Mediciones reales de [`pruebas/03-rendimiento.sql`](pruebas/03-rendimiento.sql):

| Métrica | Valor observado |
|---|---|
| Tamaño de la tabla (`pg_relation_size`) | **10 MB** |
| Tamaño del índice `idx_reg_sol_filtro` | **864 kB** |
| Tamaño total de la relación | **14 MB** |
| `INSERT` masivo de 10,000 filas **SIN** índice | **31.51 ms** |
| `INSERT` masivo de 10,000 filas **CON** índice | **38.73 ms** *(+22.9% de sobrecosto por actualización del árbol B)* |
