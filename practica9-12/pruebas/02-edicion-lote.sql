-- =====================================================================
--  Prueba 02 · Edicion en lote dentro de transaccion (Ej. 2.4)
-- =====================================================================

SELECT 'ANTES' AS momento,
       (SELECT COUNT(*) FROM cupo) AS total_cupo,
       (SELECT COUNT(*) FROM cupo WHERE periodo = '26/2') AS cupo_26_2,
       (SELECT COUNT(*) FROM cupo WHERE periodo = '27/1') AS cupo_27_1,
       (SELECT COUNT(*) FROM cupo_historico) AS total_historico;

BEGIN;

-- 1. INSERT desde consulta: archivar el periodo anterior 26/2
INSERT INTO cupo_historico (periodo, grupo, materia, cupo, inscritos)
SELECT periodo, grupo, materia, cupo, inscritos
  FROM cupo
 WHERE periodo = '26/2'
ON CONFLICT (periodo, grupo, materia) DO NOTHING;

-- 2. UPDATE con subconsulta: ajustar cupo de 27/1 en materias con sobrecupo
UPDATE cupo c
   SET cupo = c.inscritos
 WHERE c.periodo = '27/1'
   AND c.inscritos > c.cupo
   AND EXISTS (
       SELECT 1
         FROM oferta o
        WHERE o.periodo = c.periodo
          AND o.grupo   = c.grupo
          AND o.materia = c.materia
   );

-- 3. DELETE con subconsulta: retirar de cupo activo las filas ya archivadas en cupo_historico
DELETE FROM cupo c
 WHERE c.periodo = '26/2'
   AND EXISTS (
       SELECT 1
         FROM cupo_historico h
        WHERE h.periodo = c.periodo
          AND h.grupo   = c.grupo
          AND h.materia = c.materia
   );

DO $$
DECLARE
    v_cupo INT;
    v_hist INT;
    v_26_2 INT;
BEGIN
    SELECT COUNT(*) INTO v_cupo FROM cupo;
    SELECT COUNT(*) INTO v_hist FROM cupo_historico;
    SELECT COUNT(*) INTO v_26_2 FROM cupo WHERE periodo = '26/2';

    IF v_26_2 <> 0 THEN
        RAISE EXCEPTION 'Quedaron % filas de 26/2 en cupo.', v_26_2;
    END IF;
    IF v_cupo + v_hist <> 27 THEN
        RAISE EXCEPTION 'Perdida o duplicacion: cupo (%) + historico (%) <> 27.', v_cupo, v_hist;
    END IF;
    RAISE NOTICE 'OK lote: cupo=% + historico=% = 27 filas sin perdidas ni duplicados.', v_cupo, v_hist;
END $$;

COMMIT;

SELECT 'DESPUES' AS momento,
       (SELECT COUNT(*) FROM cupo) AS total_cupo,
       (SELECT COUNT(*) FROM cupo WHERE periodo = '26/2') AS cupo_26_2,
       (SELECT COUNT(*) FROM cupo WHERE periodo = '27/1') AS cupo_27_1,
       (SELECT COUNT(*) FROM cupo_historico) AS total_historico;
