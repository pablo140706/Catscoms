-- =====================================================================
--  Migracion 003 · Tabla historica para edicion en lote (Ej. 2.4)
-- =====================================================================
BEGIN;

CREATE TABLE IF NOT EXISTS cupo_historico (
    periodo       VARCHAR(4)  NOT NULL,
    grupo         VARCHAR(5)  NOT NULL,
    materia       VARCHAR(5)  NOT NULL,
    cupo          SMALLINT    NOT NULL CHECK (cupo >= 0),
    inscritos     SMALLINT    NOT NULL CHECK (inscritos >= 0),
    archivado_en  TIMESTAMPTZ NOT NULL DEFAULT now(),
    PRIMARY KEY (periodo, grupo, materia)
);

GRANT SELECT, INSERT, UPDATE, DELETE ON cupo_historico TO gestorix_app;
GRANT SELECT ON cupo_historico TO gestorix_consulta;

COMMIT;
