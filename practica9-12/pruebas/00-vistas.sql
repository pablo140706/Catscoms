-- =====================================================================
--  Prueba 00 · Vistas: reporte, seguridad (rol consulta) y actualizable (Ej. 2.2)
-- =====================================================================

-- 1. Vista de reporte (reune 6 tablas)
SELECT oferta_id, periodo, carrera, materia_clave, grupo, profesor, cupo, inscritos, disponibles
  FROM v_oferta_detalle
 WHERE periodo = '27/1'
 ORDER BY grupo, materia_clave, profesor
 LIMIT 8;

-- 2. Vista de seguridad: gestorix_consulta puede leer v_profesor_publico, pero NO profesor
SET ROLE gestorix_consulta;
SELECT COUNT(*) AS filas_v_profesor_publico FROM v_profesor_publico;

DO $$
DECLARE
    v_cnt INT;
BEGIN
    BEGIN
        EXECUTE 'SELECT count(*) FROM profesor' INTO v_cnt;
        RAISE EXCEPTION 'FALLO DE SEGURIDAD: gestorix_consulta pudo leer la tabla profesor!';
    EXCEPTION
        WHEN insufficient_privilege THEN
            RAISE NOTICE 'OK: gestorix_consulta bloqueado al intentar leer profesor (%).', SQLERRM;
    END;
END $$;
RESET ROLE;

-- 3. Vista actualizable: v_cupo_matutino acepta UPDATE (se revierte dentro de transaccion de prueba)
SELECT table_name, is_updatable, is_insertable_into
  FROM information_schema.views
 WHERE table_schema = 'public'
   AND table_name IN ('v_oferta_detalle', 'v_profesor_publico', 'v_cupo_matutino')
 ORDER BY table_name;

BEGIN;
UPDATE v_cupo_matutino
   SET cupo = cupo + 1
 WHERE periodo = '27/1' AND grupo = '1CM1' AND materia = 'C101';
SELECT periodo, grupo, materia, cupo, inscritos
  FROM v_cupo_matutino
 WHERE periodo = '27/1' AND grupo = '1CM1' AND materia = 'C101';
ROLLBACK;
