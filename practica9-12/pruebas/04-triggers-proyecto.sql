-- =====================================================================
--  Prueba 04 · Disparadores del proyecto propio (Ej. 4.2)
-- =====================================================================

-- ---------------------------------------------------------------------
--  1. Trigger BEFORE (tg_seriacion_sin_ciclos)
-- ---------------------------------------------------------------------
-- Actua: C201 ya requiere C101; intentar C101 -> C201 forma ciclo y debe fallar
DO $$
BEGIN
    BEGIN
        INSERT INTO seriacion (materia, requisito) VALUES ('C101', 'C201');
        RAISE EXCEPTION 'FALLO: el trigger BEFORE permitio un ciclo en seriacion.';
    EXCEPTION
        WHEN check_violation THEN
            RAISE NOTICE 'OK Trigger 1 (actua): ciclo rechazado -> %', SQLERRM;
    END;
END $$;

-- No actua: una dependencia valida (C206 -> C105) se inserta sin ciclo y se revierte
BEGIN;
INSERT INTO seriacion (materia, requisito) VALUES ('C206', 'C105');
SELECT * FROM seriacion WHERE materia = 'C206' AND requisito = 'C105';
ROLLBACK;

-- ---------------------------------------------------------------------
--  2. Trigger AFTER de auditoria (tg_auditoria_cupo)
-- ---------------------------------------------------------------------
-- Actua: modificar un cupo deja huella en auditoria_cupo
DO $$
DECLARE
    antes INT;
    despues INT;
BEGIN
    SELECT COUNT(*) INTO antes FROM auditoria_cupo;
    UPDATE cupo SET cupo = cupo + 1
     WHERE periodo = '27/1' AND grupo = '1CM1' AND materia = 'C101';
    SELECT COUNT(*) INTO despues FROM auditoria_cupo;
    IF despues <> antes + 1 THEN
        RAISE EXCEPTION 'FALLO: tg_auditoria_cupo no registro la modificacion.';
    END IF;
    -- Restaurar valor original (esto agrega otra fila de auditoria)
    UPDATE cupo SET cupo = cupo - 1
     WHERE periodo = '27/1' AND grupo = '1CM1' AND materia = 'C101';
    RAISE NOTICE 'OK Trigger 2 (actua): auditoria_cupo registro las modificaciones.';
END $$;

-- No actua: una sentencia UPDATE que afecta 0 filas NO dispara trigger FOR EACH ROW
DO $$
DECLARE
    antes INT;
    despues INT;
BEGIN
    SELECT COUNT(*) INTO antes FROM auditoria_cupo;
    UPDATE cupo SET cupo = cupo WHERE periodo = '99/9';
    SELECT COUNT(*) INTO despues FROM auditoria_cupo;
    IF despues <> antes THEN
        RAISE EXCEPTION 'FALLO: tg_auditoria_cupo actuo sin filas afectadas.';
    END IF;
    RAISE NOTICE 'OK Trigger 2 (no actua): 0 filas afectadas -> 0 registros en auditoria_cupo.';
END $$;

-- ---------------------------------------------------------------------
--  3. Trigger AFTER de dato derivado (tg_mantener_total_ofertas)
-- ---------------------------------------------------------------------
-- Actua: insertar oferta incrementa profesor.total_ofertas; borrarla lo decrementa
DO $$
DECLARE
    t_antes   INT;
    t_durante INT;
    t_despues INT;
    v_id      INT;
BEGIN
    SELECT total_ofertas INTO t_antes FROM profesor WHERE id = 1;

    INSERT INTO oferta (periodo, grupo, materia, profesor, edificio, salon)
    VALUES ('27/1', '1CM9', 'C101', 1, '1', '101')
    RETURNING id INTO v_id;

    SELECT total_ofertas INTO t_durante FROM profesor WHERE id = 1;

    DELETE FROM oferta WHERE id = v_id;

    SELECT total_ofertas INTO t_despues FROM profesor WHERE id = 1;

    IF t_durante <> t_antes + 1 OR t_despues <> t_antes THEN
        RAISE EXCEPTION 'FALLO: total_ofertas antes=%, durante=%, despues=%', t_antes, t_durante, t_despues;
    END IF;
    RAISE NOTICE 'OK Trigger 3 (actua): total_ofertas antes=%, tras INSERT=%, tras DELETE=%', t_antes, t_durante, t_despues;
END $$;

-- No actua: cambiar solo el salon de una oferta NO cambia total_ofertas
DO $$
DECLARE
    t_antes INT;
    t_despues INT;
BEGIN
    SELECT total_ofertas INTO t_antes FROM profesor WHERE id = 12;
    UPDATE oferta SET salon = '206' WHERE id = 14;
    SELECT total_ofertas INTO t_despues FROM profesor WHERE id = 12;
    IF t_despues <> t_antes THEN
        RAISE EXCEPTION 'FALLO: total_ofertas cambio al actualizar salon.';
    END IF;
    RAISE NOTICE 'OK Trigger 3 (no actua): actualizar salon conserva total_ofertas=%', t_despues;
END $$;
