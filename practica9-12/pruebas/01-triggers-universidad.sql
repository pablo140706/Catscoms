-- =====================================================================
--  Prueba 01 · Triggers en copia de universidad_avanzada (Ej. 4.1)
-- =====================================================================

-- 1. Recalcular grupos.inscritos desde inscripciones para partir de estado coherente
UPDATE grupos g
   SET inscritos = (
       SELECT COUNT(*)
         FROM inscripciones i
        WHERE i.id_grupo = g.id_grupo
   );

-- Verificar 0 grupos descuadrados inicialmente
DO $$
DECLARE
    descuadrados INT;
BEGIN
    SELECT COUNT(*) INTO descuadrados
      FROM grupos g
     WHERE g.inscritos <> (SELECT COUNT(*) FROM inscripciones i WHERE i.id_grupo = g.id_grupo);
    IF descuadrados <> 0 THEN
        RAISE EXCEPTION 'Hay % grupos descuadrados tras recalculo inicial.', descuadrados;
    END IF;
    RAISE NOTICE 'OK inicial: 0 grupos descuadrados tras recalculo.';
END $$;

-- 2. Funcion y disparador para mantener grupos.inscritos al dia
CREATE OR REPLACE FUNCTION fn_mantener_inscritos_grupo()
RETURNS TRIGGER AS $$
BEGIN
    IF TG_OP = 'INSERT' THEN
        UPDATE grupos SET inscritos = inscritos + 1 WHERE id_grupo = NEW.id_grupo;
        RETURN NEW;
    ELSIF TG_OP = 'DELETE' THEN
        UPDATE grupos SET inscritos = GREATEST(inscritos - 1, 0) WHERE id_grupo = OLD.id_grupo;
        RETURN OLD;
    ELSIF TG_OP = 'UPDATE' AND OLD.id_grupo IS DISTINCT FROM NEW.id_grupo THEN
        UPDATE grupos SET inscritos = GREATEST(inscritos - 1, 0) WHERE id_grupo = OLD.id_grupo;
        UPDATE grupos SET inscritos = inscritos + 1 WHERE id_grupo = NEW.id_grupo;
        RETURN NEW;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS tg_mantener_inscritos_grupo ON inscripciones;
CREATE TRIGGER tg_mantener_inscritos_grupo
    AFTER INSERT OR DELETE OR UPDATE OF id_grupo ON inscripciones
    FOR EACH ROW
    EXECUTE FUNCTION fn_mantener_inscritos_grupo();

-- 3. Probar las tres operaciones: alta, cambio de grupo y baja
-- 3a. Alta de inscripcion
INSERT INTO inscripciones (matricula_estudiante, id_grupo, fecha_inscripcion, estado)
VALUES ('2024-001', 2, DATE '2024-08-16', 'Inscrito');

-- 3b. Cambio de grupo
UPDATE inscripciones
   SET id_grupo = 3
 WHERE matricula_estudiante = '2024-001' AND id_grupo = 2;

-- 3c. Baja de inscripcion
DELETE FROM inscripciones
 WHERE matricula_estudiante = '2024-001' AND id_grupo = 3;

DO $$
DECLARE
    descuadrados INT;
BEGIN
    SELECT COUNT(*) INTO descuadrados
      FROM grupos g
     WHERE g.inscritos <> (SELECT COUNT(*) FROM inscripciones i WHERE i.id_grupo = g.id_grupo);
    IF descuadrados <> 0 THEN
        RAISE EXCEPTION 'FALLO: % grupos descuadrados tras alta/cambio/baja.', descuadrados;
    END IF;
    RAISE NOTICE 'OK operaciones (alta, cambio, baja): 0 grupos descuadrados.';
END $$;

-- 4. Experimento d de Practica 5.1: borrar estudiante '2022-005' (ON DELETE CASCADE en inscripciones)
SELECT id_grupo, inscritos AS inscritos_antes_borrado
  FROM grupos
 WHERE id_grupo IN (20, 21)
 ORDER BY id_grupo;

DELETE FROM estudiantes WHERE matricula = '2022-005';

SELECT id_grupo, inscritos AS inscritos_despues_borrado
  FROM grupos
 WHERE id_grupo IN (20, 21)
 ORDER BY id_grupo;

DO $$
DECLARE
    descuadrados INT;
BEGIN
    SELECT COUNT(*) INTO descuadrados
      FROM grupos g
     WHERE g.inscritos <> (SELECT COUNT(*) FROM inscripciones i WHERE i.id_grupo = g.id_grupo);
    IF descuadrados <> 0 THEN
        RAISE EXCEPTION 'FALLO: % grupos descuadrados tras borrar estudiante.', descuadrados;
    END IF;
    RAISE NOTICE 'OK experimento d (ON DELETE CASCADE en PostgreSQL 17): 0 grupos descuadrados.';
END $$;
