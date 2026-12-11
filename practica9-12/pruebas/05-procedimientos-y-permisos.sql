-- =====================================================================
--  Prueba 05 · Procedimientos almacenados y permisos (Ej. 4.3 y 4.4)
-- =====================================================================

SELECT 'ANTES_SP' AS momento,
       (SELECT COUNT(*) FROM oferta) AS ofertas,
       (SELECT COUNT(*) FROM cupo)   AS cupos;

SET ROLE gestorix_app;

-- 1. Demostrar que gestorix_app ya NO puede escribir directamente en oferta ni en cupo
DO $$
BEGIN
    BEGIN
        INSERT INTO oferta (periodo, grupo, materia, profesor, edificio, salon)
        VALUES ('27/1', '2CM9', 'C201', 17, '1', '007');
        RAISE EXCEPTION 'FALLO DE PERMISOS: gestorix_app pudo insertar directo en oferta!';
    EXCEPTION
        WHEN insufficient_privilege THEN
            RAISE NOTICE 'OK Permisos oferta: escritura directa bloqueada (%).', SQLERRM;
    END;

    BEGIN
        UPDATE cupo SET cupo = 99 WHERE periodo = '27/1' AND grupo = '1CM1' AND materia = 'C101';
        RAISE EXCEPTION 'FALLO DE PERMISOS: gestorix_app pudo actualizar directo cupo!';
    EXCEPTION
        WHEN insufficient_privilege THEN
            RAISE NOTICE 'OK Permisos cupo: escritura directa bloqueada (%).', SQLERRM;
    END;
END $$;

-- 2. Llamada EXITOSA a sp_registrar_oferta_con_cupo (toca oferta y cupo via SECURITY DEFINER)
CALL sp_registrar_oferta_con_cupo('27/1', '2CM2', 'C201', 17, '1', '008', 35::smallint);

-- 3. Llamada EXITOSA a sp_actualizar_cupo_seguro
CALL sp_actualizar_cupo_seguro('27/1', '2CM2', 'C201', 35::smallint, 34::smallint);

RESET ROLE;

SELECT 'TRAS_LLAMADA_EXITOSA' AS momento,
       (SELECT COUNT(*) FROM oferta) AS ofertas,
       (SELECT COUNT(*) FROM cupo)   AS cupos;

-- 4. Llamada RECHAZADA a sp_registrar_oferta_con_cupo (profesor inexistente -> rollback atomico)
SET ROLE gestorix_app;
DO $$
BEGIN
    BEGIN
        CALL sp_registrar_oferta_con_cupo('27/1', '2CM3', 'C201', 99999, '1', '009', 35::smallint);
        RAISE EXCEPTION 'FALLO: sp_registrar_oferta_con_cupo acepto profesor inexistente.';
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLERRM LIKE 'FALLO:%' THEN RAISE; END IF;
            RAISE NOTICE 'OK SP1 rechazada: %', SQLERRM;
    END;
END $$;

-- 5. Llamada RECHAZADA a sp_actualizar_cupo_seguro (sobrecupo > cupo + 5)
DO $$
BEGIN
    BEGIN
        CALL sp_actualizar_cupo_seguro('27/1', '2CM2', 'C201', 35::smallint, 50::smallint);
        RAISE EXCEPTION 'FALLO: sp_actualizar_cupo_seguro acepto sobrecupo excesivo.';
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLERRM LIKE 'FALLO:%' THEN RAISE; END IF;
            RAISE NOTICE 'OK SP2 rechazada: %', SQLERRM;
    END;
END $$;
RESET ROLE;

SELECT 'TRAS_LLAMADAS_RECHAZADAS' AS momento,
       (SELECT COUNT(*) FROM oferta) AS ofertas,
       (SELECT COUNT(*) FROM cupo)   AS cupos;

-- Limpiar fila de prueba 2CM2 para dejar la base con los datos limpios
DELETE FROM cupo WHERE periodo = '27/1' AND grupo = '2CM2' AND materia = 'C201';
DELETE FROM oferta WHERE periodo = '27/1' AND grupo = '2CM2' AND materia = 'C201';
