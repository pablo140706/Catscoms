-- =====================================================================
--  Migracion 005 · Disparadores del proyecto propio (Ej. 4.2)
-- =====================================================================
BEGIN;

-- Columna derivada en profesor: total_ofertas (Ej. 4.2.3)
ALTER TABLE profesor
    ADD COLUMN IF NOT EXISTS total_ofertas INT NOT NULL DEFAULT 0;

UPDATE profesor p
   SET total_ofertas = (
       SELECT count(*) FROM oferta o WHERE o.profesor = p.id
   );

-- Tabla de auditoria sobre cupo (Ej. 4.2.2)
CREATE TABLE IF NOT EXISTS auditoria_cupo (
    id                BIGSERIAL    PRIMARY KEY,
    periodo           VARCHAR(4)   NOT NULL,
    grupo             VARCHAR(5)   NOT NULL,
    materia           VARCHAR(5)   NOT NULL,
    operacion         VARCHAR(10)  NOT NULL,
    cupo_antes        SMALLINT,
    cupo_despues      SMALLINT,
    inscritos_antes   SMALLINT,
    inscritos_despues SMALLINT,
    usuario           TEXT         NOT NULL,
    fecha             TIMESTAMPTZ  NOT NULL DEFAULT now()
);

GRANT SELECT ON auditoria_cupo TO gestorix_app, gestorix_consulta;

-- ---------------------------------------------------------------------
--  Trigger 1 (BEFORE): Impedir ciclos directos o transitivos en seriacion
-- ---------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fn_evitar_ciclo_seriacion()
RETURNS TRIGGER AS $$
DECLARE
    hay_ciclo BOOLEAN;
BEGIN
    IF NEW.materia = NEW.requisito THEN
        RAISE EXCEPTION 'Ciclo directo en seriacion: % no puede ser requisito de si misma.', NEW.materia
            USING ERRCODE = 'check_violation';
    END IF;

    WITH RECURSIVE cadena(nodo) AS (
        SELECT s.requisito
          FROM seriacion s
         WHERE s.materia = NEW.requisito
        UNION
        SELECT s2.requisito
          FROM seriacion s2
          JOIN cadena c ON c.nodo = s2.materia
    )
    SELECT EXISTS (
        SELECT 1 FROM cadena WHERE nodo = NEW.materia
    ) INTO hay_ciclo;

    IF hay_ciclo THEN
        RAISE EXCEPTION 'Ciclo transitivo en seriacion: agregar (% -> %) cierra un ciclo en el grafo de requisitos.',
            NEW.materia, NEW.requisito
            USING ERRCODE = 'check_violation';
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS tg_seriacion_sin_ciclos ON seriacion;
CREATE TRIGGER tg_seriacion_sin_ciclos
    BEFORE INSERT OR UPDATE ON seriacion
    FOR EACH ROW
    EXECUTE FUNCTION fn_evitar_ciclo_seriacion();

-- ---------------------------------------------------------------------
--  Trigger 2 (AFTER): Auditoria de cambios en cupo
-- ---------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fn_auditar_cupo()
RETURNS TRIGGER AS $$
BEGIN
    IF TG_OP = 'INSERT' THEN
        INSERT INTO auditoria_cupo (
            periodo, grupo, materia, operacion,
            cupo_antes, cupo_despues, inscritos_antes, inscritos_despues, usuario
        ) VALUES (
            NEW.periodo, NEW.grupo, NEW.materia, 'INSERT',
            NULL, NEW.cupo, NULL, NEW.inscritos,
            session_user || ' (rol: ' || current_user || ')'
        );
        RETURN NEW;
    ELSIF TG_OP = 'UPDATE' THEN
        INSERT INTO auditoria_cupo (
            periodo, grupo, materia, operacion,
            cupo_antes, cupo_despues, inscritos_antes, inscritos_despues, usuario
        ) VALUES (
            NEW.periodo, NEW.grupo, NEW.materia, 'UPDATE',
            OLD.cupo, NEW.cupo, OLD.inscritos, NEW.inscritos,
            session_user || ' (rol: ' || current_user || ')'
        );
        RETURN NEW;
    ELSIF TG_OP = 'DELETE' THEN
        INSERT INTO auditoria_cupo (
            periodo, grupo, materia, operacion,
            cupo_antes, cupo_despues, inscritos_antes, inscritos_despues, usuario
        ) VALUES (
            OLD.periodo, OLD.grupo, OLD.materia, 'DELETE',
            OLD.cupo, NULL, OLD.inscritos, NULL,
            session_user || ' (rol: ' || current_user || ')'
        );
        RETURN OLD;
    END IF;
    RETURN NULL;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS tg_auditoria_cupo ON cupo;
CREATE TRIGGER tg_auditoria_cupo
    AFTER INSERT OR UPDATE OR DELETE ON cupo
    FOR EACH ROW
    EXECUTE FUNCTION fn_auditar_cupo();

-- ---------------------------------------------------------------------
--  Trigger 3 (AFTER): Mantener dato derivado profesor.total_ofertas
-- ---------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fn_mantener_total_ofertas()
RETURNS TRIGGER AS $$
BEGIN
    IF TG_OP = 'INSERT' THEN
        UPDATE profesor
           SET total_ofertas = total_ofertas + 1
         WHERE id = NEW.profesor;
        RETURN NEW;
    ELSIF TG_OP = 'DELETE' THEN
        UPDATE profesor
           SET total_ofertas = GREATEST(total_ofertas - 1, 0)
         WHERE id = OLD.profesor;
        RETURN OLD;
    ELSIF TG_OP = 'UPDATE' AND OLD.profesor IS DISTINCT FROM NEW.profesor THEN
        UPDATE profesor
           SET total_ofertas = GREATEST(total_ofertas - 1, 0)
         WHERE id = OLD.profesor;
        UPDATE profesor
           SET total_ofertas = total_ofertas + 1
         WHERE id = NEW.profesor;
        RETURN NEW;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS tg_mantener_total_ofertas ON oferta;
CREATE TRIGGER tg_mantener_total_ofertas
    AFTER INSERT OR UPDATE OR DELETE ON oferta
    FOR EACH ROW
    EXECUTE FUNCTION fn_mantener_total_ofertas();

COMMIT;
