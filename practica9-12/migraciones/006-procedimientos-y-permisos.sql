-- =====================================================================
--  Migracion 006 · Procedimientos almacenados y permisos (Ej. 4.3 y 4.4)
-- =====================================================================
BEGIN;

-- ---------------------------------------------------------------------
--  Procedimiento 1: Registrar oferta academica y su cupo de forma atomica
--  Toca 2 tablas (oferta y cupo), valida reglas y revierte todo si falla.
-- ---------------------------------------------------------------------
CREATE OR REPLACE PROCEDURE sp_registrar_oferta_con_cupo(
    p_periodo  VARCHAR(4),
    p_grupo    VARCHAR(5),
    p_materia  VARCHAR(5),
    p_profesor INT,
    p_edificio TEXT,
    p_salon    TEXT,
    p_cupo     SMALLINT
)
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
BEGIN
    IF p_cupo IS NULL OR p_cupo <= 0 THEN
        RAISE EXCEPTION 'El cupo debe ser mayor que cero (recibido: %).', p_cupo;
    END IF;

    IF p_grupo !~ '^[1-8][ABC][MVX][1-9][0-9]?$' THEN
        RAISE EXCEPTION 'Formato de grupo invalido: "%" (esperado ej. 1CM1, 8BM2).', p_grupo;
    END IF;

    IF NOT EXISTS (SELECT 1 FROM periodo WHERE codigo = p_periodo) THEN
        RAISE EXCEPTION 'El periodo "%" no existe en el catalogo.', p_periodo;
    END IF;

    IF NOT EXISTS (SELECT 1 FROM materia WHERE clave = p_materia) THEN
        RAISE EXCEPTION 'La materia "%" no existe en el catalogo.', p_materia;
    END IF;

    IF NOT EXISTS (SELECT 1 FROM profesor WHERE id = p_profesor) THEN
        RAISE EXCEPTION 'El profesor con id % no existe.', p_profesor;
    END IF;

    -- Inserta la oferta (activa tg_mantener_total_ofertas)
    INSERT INTO oferta (periodo, grupo, materia, profesor, edificio, salon)
    VALUES (p_periodo, p_grupo, p_materia, p_profesor, p_edificio, p_salon);

    -- Inserta o conserva el cupo compartido del grupo/materia (activa tg_auditoria_cupo)
    INSERT INTO cupo (periodo, grupo, materia, cupo, inscritos)
    VALUES (p_periodo, p_grupo, p_materia, p_cupo, 0)
    ON CONFLICT (periodo, grupo, materia) DO NOTHING;
END;
$$;

-- ---------------------------------------------------------------------
--  Procedimiento 2: Actualizar cupo e inscritos con tolerancia SAES
-- ---------------------------------------------------------------------
CREATE OR REPLACE PROCEDURE sp_actualizar_cupo_seguro(
    p_periodo         VARCHAR(4),
    p_grupo           VARCHAR(5),
    p_materia         VARCHAR(5),
    p_nuevo_cupo      SMALLINT,
    p_nuevo_inscritos SMALLINT
)
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
BEGIN
    IF p_nuevo_cupo IS NULL OR p_nuevo_cupo < 0 THEN
        RAISE EXCEPTION 'El nuevo cupo no puede ser negativo (recibido: %).', p_nuevo_cupo;
    END IF;

    IF p_nuevo_inscritos IS NULL OR p_nuevo_inscritos < 0 THEN
        RAISE EXCEPTION 'Los inscritos no pueden ser negativos (recibido: %).', p_nuevo_inscritos;
    END IF;

    IF p_nuevo_inscritos > p_nuevo_cupo + 5 THEN
        RAISE EXCEPTION 'Sobrecupo excesivo: % inscritos excede la tolerancia maxima de cupo+5 (%).',
            p_nuevo_inscritos, p_nuevo_cupo + 5;
    END IF;

    UPDATE cupo
       SET cupo = p_nuevo_cupo,
           inscritos = p_nuevo_inscritos
     WHERE periodo = p_periodo
       AND grupo = p_grupo
       AND materia = p_materia;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'No existe registro de cupo para (%, %, %).', p_periodo, p_grupo, p_materia;
    END IF;
END;
$$;

-- ---------------------------------------------------------------------
--  Permisos sobre procedimientos (Ej. 4.4)
--  Se retira escritura directa en oferta y cupo a gestorix_app y se le
--  otorga EXECUTE sobre los procedimientos SECURITY DEFINER.
-- ---------------------------------------------------------------------
REVOKE INSERT, UPDATE, DELETE ON oferta, cupo FROM gestorix_app;
REVOKE UPDATE ON v_cupo_matutino FROM gestorix_app;

GRANT SELECT ON oferta, cupo, auditoria_cupo TO gestorix_app;
GRANT EXECUTE ON PROCEDURE sp_registrar_oferta_con_cupo(VARCHAR, VARCHAR, VARCHAR, INT, TEXT, TEXT, SMALLINT) TO gestorix_app;
GRANT EXECUTE ON PROCEDURE sp_actualizar_cupo_seguro(VARCHAR, VARCHAR, VARCHAR, SMALLINT, SMALLINT) TO gestorix_app;

REVOKE ALL ON PROCEDURE sp_registrar_oferta_con_cupo(VARCHAR, VARCHAR, VARCHAR, INT, TEXT, TEXT, SMALLINT) FROM PUBLIC, gestorix_consulta;
REVOKE ALL ON PROCEDURE sp_actualizar_cupo_seguro(VARCHAR, VARCHAR, VARCHAR, SMALLINT, SMALLINT) FROM PUBLIC, gestorix_consulta;

COMMIT;
