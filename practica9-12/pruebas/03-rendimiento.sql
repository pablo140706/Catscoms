-- =====================================================================
--  Prueba 03 · Rendimiento en tabla de 120,000 filas (Ej. 3.3)
-- =====================================================================

-- 1. Medir SIN indice
DROP INDEX IF EXISTS idx_reg_sol_filtro;
ANALYZE registro_solicitud_100k;

\echo '=== PLAN ANTES DEL INDICE (EXPLAIN ANALYZE) ==='
EXPLAIN (ANALYZE, BUFFERS)
SELECT id, boleta, grupo, fecha_solicitud
  FROM registro_solicitud_100k
 WHERE periodo = '27/1'
   AND materia = 'C202'
   AND estado  = 'RECHAZADA';

-- Medir INSERT masivo de 10,000 filas SIN indice (dentro de transaccion revertida)
BEGIN;
DO $$
DECLARE
    t0 TIMESTAMPTZ;
    t1 TIMESTAMPTZ;
BEGIN
    t0 := clock_timestamp();
    INSERT INTO registro_solicitud_100k (periodo, materia, grupo, boleta, estado, fecha_solicitud)
    SELECT '27/1', 'C202', '2CM1', lpad((2025000000 + g)::text, 10, '0'), 'ACEPTADA', now()
      FROM generate_series(1, 10000) g;
    t1 := clock_timestamp();
    RAISE NOTICE 'INSERT 10,000 filas SIN indice: % ms', ROUND(EXTRACT(EPOCH FROM (t1 - t0)) * 1000, 2);
END $$;
ROLLBACK;

-- 2. Crear indice y actualizar estadisticas
CREATE INDEX idx_reg_sol_filtro
    ON registro_solicitud_100k (periodo, materia, estado);
ANALYZE registro_solicitud_100k;

\echo '=== PLAN DESPUES DEL INDICE (EXPLAIN ANALYZE) ==='
EXPLAIN (ANALYZE, BUFFERS)
SELECT id, boleta, grupo, fecha_solicitud
  FROM registro_solicitud_100k
 WHERE periodo = '27/1'
   AND materia = 'C202'
   AND estado  = 'RECHAZADA';

-- 3. Consulta que NO aprovecha el indice (comodin inicial LIKE sobre columna no indexada)
\echo '=== PLAN CONSULTA QUE NO USA EL INDICE ==='
EXPLAIN (ANALYZE, BUFFERS)
SELECT COUNT(*)
  FROM registro_solicitud_100k
 WHERE boleta LIKE '%042%';

-- 4. Tamano de la tabla y del indice
SELECT pg_size_pretty(pg_relation_size('registro_solicitud_100k')) AS tamano_tabla,
       pg_size_pretty(pg_relation_size('idx_reg_sol_filtro'))      AS tamano_indice,
       pg_size_pretty(pg_total_relation_size('registro_solicitud_100k')) AS tamano_total;

-- Medir INSERT masivo de 10,000 filas CON indice (dentro de transaccion revertida)
BEGIN;
DO $$
DECLARE
    t0 TIMESTAMPTZ;
    t1 TIMESTAMPTZ;
BEGIN
    t0 := clock_timestamp();
    INSERT INTO registro_solicitud_100k (periodo, materia, grupo, boleta, estado, fecha_solicitud)
    SELECT '27/1', 'C202', '2CM1', lpad((2025000000 + g)::text, 10, '0'), 'ACEPTADA', now()
      FROM generate_series(1, 10000) g;
    t1 := clock_timestamp();
    RAISE NOTICE 'INSERT 10,000 filas CON indice: % ms', ROUND(EXTRACT(EPOCH FROM (t1 - t0)) * 1000, 2);
END $$;
ROLLBACK;
