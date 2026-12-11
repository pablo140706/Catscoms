-- =====================================================================
--  Migracion 002 · Roles base (Practica 4) y tres vistas (Ej. 2.2)
-- =====================================================================
BEGIN;

-- Roles de la aplicacion y consulta (idempotente para re-ejecuciones)
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'gestorix_consulta') THEN
        CREATE ROLE gestorix_consulta LOGIN PASSWORD 'solo-para-pruebas';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'gestorix_app') THEN
        CREATE ROLE gestorix_app LOGIN PASSWORD 'solo-para-pruebas';
    END IF;
END $$;

REVOKE ALL ON ALL TABLES IN SCHEMA public FROM PUBLIC, gestorix_consulta, gestorix_app;
REVOKE ALL ON ALL SEQUENCES IN SCHEMA public FROM PUBLIC, gestorix_consulta, gestorix_app;
GRANT USAGE ON SCHEMA public TO gestorix_consulta, gestorix_app;

-- Permisos de consulta (Practica 4): lectura en tablas academicas, SIN acceso a profesor (metricas mp_*)
GRANT SELECT ON carrera, periodo, materia, seriacion, bloque, oferta, sesion, cupo
   TO gestorix_consulta;

-- Permisos iniciales de la aplicacion (Practica 4): lectura y escritura completa
GRANT SELECT, INSERT, UPDATE, DELETE ON carrera, periodo, materia, seriacion, profesor, bloque, oferta, sesion, cupo
   TO gestorix_app;
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA public TO gestorix_app;

-- ---------------------------------------------------------------------
--  Vista 1 (Reporte): reune 6 tablas ocultando la complejidad de joins
-- ---------------------------------------------------------------------
CREATE OR REPLACE VIEW v_oferta_detalle AS
SELECT o.id                AS oferta_id,
       o.periodo,
       pe.inicio           AS periodo_inicio,
       pe.fin              AS periodo_fin,
       c.codigo            AS carrera,
       c.nombre            AS carrera_nombre,
       m.clave             AS materia_clave,
       m.nombre            AS materia_nombre,
       m.semestre,
       m.tipo,
       o.grupo,
       o.turno,
       p.nombre            AS profesor,
       o.edificio,
       o.salon,
       cu.cupo,
       cu.inscritos,
       (cu.cupo - cu.inscritos) AS disponibles
  FROM oferta o
  JOIN periodo pe ON pe.codigo = o.periodo
  JOIN materia m  ON m.clave = o.materia
  JOIN carrera c  ON c.codigo = m.carrera
  JOIN profesor p ON p.id = o.profesor
  JOIN cupo cu    ON (cu.periodo, cu.grupo, cu.materia) = (o.periodo, o.grupo, o.materia);

GRANT SELECT ON v_oferta_detalle TO gestorix_consulta, gestorix_app;

-- ---------------------------------------------------------------------
--  Vista 2 (Seguridad): omite columnas sensibles (mp_calidad, mp_recomiendan, mp_dificultad)
-- ---------------------------------------------------------------------
CREATE OR REPLACE VIEW v_profesor_publico AS
SELECT id, nombre
  FROM profesor;

GRANT SELECT ON v_profesor_publico TO gestorix_consulta, gestorix_app;

-- ---------------------------------------------------------------------
--  Vista 3 (Actualizable): vista simple sobre cupo matutino
--  Admite UPDATE en PostgreSQL porque proyecta una sola tabla base,
--  sin DISTINCT, GROUP BY, agregaciones ni subconsultas en SELECT,
--  e incluye su clave primaria (periodo, grupo, materia).
-- ---------------------------------------------------------------------
CREATE OR REPLACE VIEW v_cupo_matutino AS
SELECT periodo, grupo, materia, cupo, inscritos
  FROM cupo
 WHERE substr(grupo, 3, 1) = 'M'
  WITH CHECK OPTION;

GRANT SELECT, UPDATE ON v_cupo_matutino TO gestorix_app;
GRANT SELECT ON v_cupo_matutino TO gestorix_consulta;

COMMIT;
